from itertools import combinations

from database import EQUIVALENCIAS_MATERIAS, RUTA_BASE_DATOS, obtener_conexion


def _reticulas_del_alumno(conn, alumno: dict) -> list:
    """Obtiene las retículas compatibles con la especialidad del alumno."""
    if alumno["especialidad_actual_id"] is None:
        return conn.execute(
            """
            SELECT id, especialidad_id FROM reticulas
            WHERE programa_id = ? ORDER BY id
            """,
            (alumno["programa_id"],),
        ).fetchall()

    return conn.execute(
        """
        SELECT id, especialidad_id FROM reticulas
        WHERE programa_id = ? AND (especialidad_id = ? OR especialidad_id IS NULL)
        ORDER BY CASE WHEN especialidad_id = ? THEN 0 ELSE 1 END, id
        """,
        (
            alumno["programa_id"],
            alumno["especialidad_actual_id"],
            alumno["especialidad_actual_id"],
        ),
    ).fetchall()


def evaluar_alumno(conn, alumno: dict) -> dict:
    """Calcula todas las materias que el alumno tiene derecho a cursar."""
    alumno_id = alumno["id"]
    aprobadas = {
        fila["materia_id"]
        for fila in conn.execute(
            """
            SELECT DISTINCT materia_id FROM intentos_academicos
            WHERE alumno_id = ? AND resultado = 'aprobada'
            """,
            (alumno_id,),
        ).fetchall()
    }
    # Las claves antiguas y actuales de una misma materia deben reconocer la
    # misma aprobación para no volver a contarla como pendiente.
    for equivalentes in EQUIVALENCIAS_MATERIAS:
        ids_equivalentes = {
            fila["id"]
            for fila in conn.execute(
                f"SELECT id FROM materias WHERE clave IN ({','.join('?' for _ in equivalentes)})",
                equivalentes,
            ).fetchall()
        }
        if aprobadas & ids_equivalentes:
            aprobadas.update(ids_equivalentes)

    reticulas = _reticulas_del_alumno(conn, alumno)
    # Las materias cursadas como especiales solo restringen opciones si
    # pertenecen al módulo de especialidad de la retícula seleccionada.
    # Los alumnos sin especialidad no reciben materias extra.
    especiales = []
    if alumno["especialidad_actual_id"] is not None and reticulas:
        claves_intentos = {
            fila["clave"]
            for fila in conn.execute(
                """SELECT DISTINCT m.clave
                   FROM intentos_academicos i
                   JOIN materias m ON m.id = i.materia_id
                   WHERE i.alumno_id = ? AND i.tipo_intento = 'especial'""",
                (alumno_id,),
            ).fetchall()
        }
        equivalentes = {
            clave: grupo
            for grupo in EQUIVALENCIAS_MATERIAS
            for clave in grupo
        }
        claves_intentos = set().union(
            *(equivalentes.get(clave, (clave,)) for clave in claves_intentos)
        )
        reticula_ids = [reticula["id"] for reticula in reticulas]
        marcas = ",".join("?" for _ in reticula_ids)
        filas_especialidad = conn.execute(
            f"""SELECT DISTINCT m.id AS materia_id, m.clave, m.nombre,
                       mr.creditos, mr.semestre_sugerido, mr.categoria
                FROM materias_reticula mr
                JOIN materias m ON m.id = mr.materia_id
                WHERE mr.reticula_id IN ({marcas})
                  AND mr.categoria = 'especialidad'
                ORDER BY m.clave""",
            reticula_ids,
        ).fetchall()
        especiales = [
            dict(fila)
            for fila in filas_especialidad
            if fila["clave"] in claves_intentos
            and fila["materia_id"] not in aprobadas
        ]
    ids_especiales = {materia["materia_id"] for materia in especiales}

    # Sin especialidad seleccionada solo son seguras las materias que aparecen
    # en todas las retículas disponibles. Así no se presentan como comunes las
    # materias exclusivas de COE o SIA, aunque estén mal categorizadas al importar.
    regulares_por_reticula = []
    for reticula in reticulas:
        catalogo = conn.execute(
            """
            SELECT mr.id AS mr_id, m.id AS materia_id, m.clave, m.nombre,
                   mr.semestre_sugerido, mr.creditos, mr.categoria
            FROM materias_reticula mr
            JOIN materias m ON m.id = mr.materia_id
            WHERE mr.reticula_id = ?
              AND (? = 1 OR mr.categoria = 'generica')
            """,
            (reticula["id"], int(alumno["especialidad_actual_id"] is not None)),
        ).fetchall()

        requisitos = {}
        for fila in conn.execute(
            """
            SELECT p.materia_reticula_id, req.materia_id AS requisito_id
            FROM prerrequisitos p
            JOIN materias_reticula req ON req.id = p.requisito_reticula_id
            WHERE p.reticula_id = ?
            """,
            (reticula["id"],),
        ).fetchall():
            requisitos.setdefault(fila["materia_reticula_id"], set()).add(
                fila["requisito_id"]
            )

        elegibles_reticula = {}
        for materia in catalogo:
            materia = dict(materia)
            if materia["materia_id"] in aprobadas | ids_especiales:
                continue
            prerequisitos = requisitos.get(materia["mr_id"], set())
            if not prerequisitos.issubset(aprobadas):
                continue

            anterior = elegibles_reticula.get(materia["materia_id"])
            semestre = materia["semestre_sugerido"] or 99
            if anterior is None or semestre < (anterior["semestre_sugerido"] or 99):
                elegibles_reticula[materia["materia_id"]] = materia
        regulares_por_reticula.append(elegibles_reticula)

    if alumno["especialidad_actual_id"] is None and regulares_por_reticula:
        # Materias que solo existen en una de las especialidades no se mezclan
        # en el grupo de alumnos que aún no tiene especialidad asignada.
        ids_comunes = set.intersection(
            *(set(reticula) for reticula in regulares_por_reticula)
        )
        regulares_por_id = {
            materia_id: regulares_por_reticula[0][materia_id]
            for materia_id in ids_comunes
        }
    else:
        # Para un alumno con especialidad, _reticulas_del_alumno prioriza su
        # retícula y puede incluir una retícula genérica compartida.
        regulares_por_id = {}
        for candidatas in regulares_por_reticula:
            for materia_id, materia in candidatas.items():
                anterior = regulares_por_id.get(materia_id)
                if anterior is None or (materia["semestre_sugerido"] or 99) < (
                    anterior["semestre_sugerido"] or 99
                ):
                    regulares_por_id[materia_id] = materia

    regulares = sorted(
        regulares_por_id.values(),
        key=lambda materia: (materia["semestre_sugerido"] or 99, materia["clave"]),
    )

    # Dos o más materias en modalidad especial restringen las opciones, pero
    # todas se conservan en materias_elegibles para que la matriz cuente cada una.
    restringido_por_especiales = len(especiales) >= 2
    if restringido_por_especiales:
        elegibles = especiales
        carga_ideal = especiales[:2]
        margen_opciones = []
        motivo = (
            "Tiene dos o más materias especiales; solo puede elegir entre ellas "
            "y cursar hasta dos."
        )
    else:
        ordenadas = especiales + regulares
        elegibles = list({m["materia_id"]: m for m in reversed(ordenadas)}.values())
        elegibles.sort(key=lambda materia: (materia["semestre_sugerido"] or 99, materia["clave"]))
        carga_ideal = elegibles[:8]
        inicio_margen = max(0, 8 - len(especiales))
        margen_opciones = regulares[inicio_margen : inicio_margen + 4]
        motivo = "Materias elegibles según aprobaciones y prerrequisitos; la matriz no limita la carga."

    creditos_ideales = sum(materia["creditos"] for materia in carga_ideal)
    return {
        "detenido": restringido_por_especiales,
        "motivo": motivo,
        "materias_elegibles": sorted(elegibles, key=lambda materia: materia["clave"]),
        "carga_ideal": carga_ideal,
        "margen_opciones": margen_opciones,
        "creditos_ideales": creditos_ideales,
        "cumple_minimo": creditos_ideales >= 20,
    }


def generar_proyeccion_global(ruta=RUTA_BASE_DATOS) -> dict:
    """Evalúa alumnos y cuenta materias y pares elegibles para la matriz."""
    with obtener_conexion(ruta) as conn:
        alumnos = conn.execute(
            """
            SELECT a.id, a.matricula, a.nombre, a.semestre_actual, a.programa_id,
                   a.especialidad_actual_id,
                   COALESCE(AVG(i.calificacion_numerica), 0) AS promedio
            FROM alumnos a
            LEFT JOIN intentos_academicos i ON i.alumno_id = a.id
            WHERE a.semestre_actual <= 14
            GROUP BY a.id
            ORDER BY a.semestre_actual DESC, promedio DESC
            """
        ).fetchall()

        resultados = []
        matriz_coocurrencia = {}
        for alumno in alumnos:
            evaluacion = evaluar_alumno(conn, dict(alumno))
            resultados.append({"alumno": dict(alumno), **evaluacion})

            # La matriz cuenta todas las materias que este alumno puede cursar,
            # tras excluir aprobadas y verificar sus prerrequisitos.
            claves = sorted(materia["clave"] for materia in evaluacion["materias_elegibles"])
            for c1, c2 in combinations(claves, 2):
                par = f"{c1} <-> {c2}"
                matriz_coocurrencia[par] = matriz_coocurrencia.get(par, 0) + 1

    choques_ordenados = sorted(
        matriz_coocurrencia.items(), key=lambda x: x[1], reverse=True
    )
    return {"proyecciones": resultados, "choques_potenciales": choques_ordenados}
