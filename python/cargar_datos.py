import pandas as pd
from database import EQUIVALENCIAS_MATERIAS, inicializar_base_datos, obtener_conexion


# Flechas de las retículas adjuntas. La clave izquierda debe estar aprobada
# antes de poder cursar la materia derecha; los requisitos se agrupan por destino.
PRERREQUISITOS = (
    ("ACF0901", "ACF0902"),  # Cálculo Diferencial -> Integral
    ("ACF0902", "ACF0904"),  # Cálculo Integral -> Cálculo Vectorial
    ("ACF0903", "ACF0904"),  # Álgebra Lineal -> Cálculo Vectorial
    ("ACF0904", "ACF0905"),  # Cálculo Vectorial -> Ecuaciones Diferenciales
    ("ACF0903", "SCC1013"),  # Álgebra Lineal -> Investigación de Operaciones
    ("AED1285", "AED1286"),  # Fundamentos -> Programación orientada a objetos
    ("AED1286", "AED1026"),  # Programación orientada -> Estructura de Datos
    ("AED1026", "SCD1027"),  # Estructura de Datos -> Tópicos Avanzados
    ("AEF1031", "SCA1025"),  # Fundamentos de BD -> Taller de BD
    ("SCA1025", "SCB1001"),  # Taller de BD -> Administración de BD
    ("SCC1007", "SCD1011"),  # Fundamentos de Ingeniería -> Ingeniería de Software
    ("SCD1011", "SCG1009"),  # Ingeniería de Software -> Gestión de Proyectos
    ("SCG1009", "COC2402"),  # Gestión de Proyectos -> Inteligencia de Negocios I (COE)
    ("COC2402", "COC2404"),  # Inteligencia de Negocios I -> II (COE)
    ("COH2401", "COC2403"),  # Despliegue de Aplicaciones -> Servicios en la Nube (COE)
    ("COC2403", "COB2406"),  # Servicios en la Nube -> Proyecto Integrador (COE)
    ("COH2405", "COB2406"),  # Desarrollo de Aplicaciones -> Proyecto Integrador (COE)
    ("SCG1009", "SID2402"),  # Gestión de Proyectos -> Lingüística Computacional (SIA)
    ("SID2401", "SID2402"),  # Machine Learning -> Lingüística Computacional (SIA)
    ("SID2401", "SID2403"),  # Machine Learning -> Softcomputing (SIA)
    ("SID2403", "SID2405"),  # Softcomputing -> Computación Cuántica (SIA)
    ("SID2404", "SID2405"),  # Procesamiento Digital -> Computación Cuántica (SIA)
    ("AEC1034", "SCD1021"),  # Fundamentos de Telecomunicaciones -> Redes
    ("SCD1021", "SCD1004"),  # Redes -> Conmutación y Enrutamiento
    ("SCF1006", "SCD1018"),  # Física General -> Principios Eléctricos
    ("SCD1018", "SCD1003"),  # Principios Eléctricos -> Arquitectura de Computadoras
    ("SCD1003", "SCC1014"),  # Arquitectura -> Lenguajes de Interfaz
    ("SCC1014", "SCC1023"),  # Lenguajes de Interfaz -> Sistemas Programables
    ("SCD1015", "SCD1016"),  # Lenguajes y Autómatas I -> II
    ("AEC1061", "SCA1026"),  # Sistemas Operativos -> Taller de Sistemas Operativos
    ("ACA0909", "ACA0910"),  # Taller de Investigación I -> II
    ("ACT0000", "S1"),  # Acreditar actividades complementarias -> Servicio Social
    ("S1", "R1"),  # Acreditar Servicio Social -> Residencia Profesional
    ("SCA1002", "R1"),  # Administración de Redes -> Residencia
)

MATERIAS_ESPECIALIDAD = {
    "ISIE-COE-2024-02": {
        "COC2402", "COC2403", "COH2401", "COH2405", "COB2406", "COC2404"
    },
    "ISIE-SIA-2024-03": {
        "SID2401", "SID2402", "SID2403", "SID2404", "SID2405"
    },
}

# Semestre de ubicación de las materias según las columnas I a IX de las
# retículas. Se usa para ordenar el análisis, no para autorizar materias.
SEMESTRE_POR_CLAVE = {
    clave: semestre
    for semestre, claves in {
        1: ("ACF0901", "AEF1041", "AED1285", "SCH1024", "ACC0906", "ACA0907"),
        2: ("ACF0902", "ACF0903", "AED1286", "AEC1008", "AEC1058", "AEF1052"),
        3: ("ACF0904", "SCC1013", "AED1026", "SCC1005", "ACD0908", "SCF1006"),
        4: ("ACF0905", "AEF1031", "SCD1027", "SCC1017", "AEC1034", "SCD1018"),
        5: ("SCC1007", "SCA1025", "SCC1012", "AEC1061", "SCD1003", "SCD1021", "ACT0000"),
        6: ("SCD1011", "SCB1001", "SCD1015", "SCA1026", "SCC1014", "SCD1004"),
        7: ("SCG1009", "COH2401", "SCD1016", "AEB1055", "SCC1010", "SCC1023", "SID2401"),
        8: ("COC2402", "COC2403", "COH2405", "ACA0909", "SCA1002", "SID2402", "SID2403", "SID2404", "S1"),
        9: ("COC2404", "COB2406", "ACA0910", "SCC1019", "SCD1022", "R1", "SID2405"),
    }.items()
    for clave in claves
}
CLAVES_RETICULA = frozenset(SEMESTRE_POR_CLAVE)

ALIAS_CLAVES = {
    clave: equivalentes
    for grupo in EQUIVALENCIAS_MATERIAS
    for clave in grupo
    for equivalentes in (grupo,)
}
CLAVE_CANONICA = {
    equivalente: grupo[0]
    for grupo in EQUIVALENCIAS_MATERIAS
    for equivalente in grupo
}


def _buscar_materia_reticula(conn, clave: str, reticula_id: int):
    """Busca en la retícula aceptando una clave histórica conocida."""
    for equivalente in ALIAS_CLAVES.get(clave, (clave,)):
        fila = conn.execute(
            """SELECT mr.id FROM materias_reticula mr
               JOIN materias m ON m.id = mr.materia_id
               WHERE UPPER(REPLACE(m.clave, '-', '')) = ?
                 AND mr.reticula_id = ?""",
            (equivalente, reticula_id),
        ).fetchone()
        if fila:
            return fila
    return None


def poblar_desde_excel(
    ruta_excel: str = "matriz sistemas agodic26.xlsx",
    incluir_datos_prueba: bool = False,
):
    """Carga las dos retículas; los alumnos de ejemplo son opcionales."""
    inicializar_base_datos()
    df = pd.read_excel(ruta_excel, sheet_name="sistemas")
    claves_archivo = set()
    for valor in df.iloc[:, 0].dropna():
        clave = str(valor).strip().replace("-", "").replace(" ", "").upper()
        claves_archivo.add(CLAVE_CANONICA.get(clave, clave))
    desconocidas = claves_archivo - CLAVES_RETICULA
    faltantes = CLAVES_RETICULA - claves_archivo
    if desconocidas or faltantes:
        detalle = []
        if desconocidas:
            detalle.append("claves ajenas: " + ", ".join(sorted(desconocidas)))
        if faltantes:
            detalle.append("claves faltantes: " + ", ".join(sorted(faltantes)))
        raise ValueError("El catálogo no coincide con las retículas: " + "; ".join(detalle))

    with obtener_conexion() as conn:
        reticulas = conn.execute(
            "SELECT id, clave, especialidad_id FROM reticulas WHERE clave IN (?, ?) ORDER BY clave",
            ("ISIE-COE-2024-02", "ISIE-SIA-2024-03"),
        ).fetchall()
        if len(reticulas) != 2:
            raise ValueError("No están configuradas las retículas COE y SIA.")

        # Reconstruir el catálogo de ambas retículas para corregir categorías
        # antiguas y eliminar prerrequisitos de ejemplo que ya no aplican.
        conn.executemany(
            "DELETE FROM materias_reticula WHERE reticula_id = ?",
            [(reticula["id"],) for reticula in reticulas],
        )

        # 1. Insertar materias comunes en ambas retículas y las de especialidad
        # exclusivamente en la retícula a la que pertenecen.
        # El orden de filas del archivo no representa el semestre; no se debe
        # inventar uno a partir del índice porque la retícula no está ordenada así.
        for nodo, fila in df.iterrows():
            clave = str(fila.iloc[0]).strip().replace("-", "").replace(" ", "").upper()
            clave = CLAVE_CANONICA.get(clave, clave)
            nombre = str(fila.iloc[1]).strip()
            if not clave or clave.lower() == "nan" or not nombre or nombre.lower() == "nan":
                continue

            conn.execute(
                "INSERT OR IGNORE INTO materias (clave, nombre) VALUES (?, ?)",
                (clave, nombre),
            )
            mat_id = conn.execute(
                "SELECT id FROM materias WHERE clave = ?", (clave,)
            ).fetchone()["id"]

            for reticula in reticulas:
                propias = MATERIAS_ESPECIALIDAD[reticula["clave"]]
                pertenece_a_otra = any(
                    clave in materias
                    for clave_reticula, materias in MATERIAS_ESPECIALIDAD.items()
                    if clave_reticula != reticula["clave"]
                )
                if pertenece_a_otra:
                    continue
                categoria = "especialidad" if clave in propias else "generica"
                conn.execute(
                    """
                    INSERT OR IGNORE INTO materias_reticula
                        (reticula_id, materia_id, numero_nodo, semestre_sugerido,
                         creditos, categoria)
                    VALUES (?, ?, ?, ?, 5, ?)
                    """,
                    (
                        reticula["id"],
                        mat_id,
                        nodo + 1,
                        SEMESTRE_POR_CLAVE.get(clave),
                        categoria,
                    ),
                )

        # 2. Registrar las relaciones dibujadas con flechas en la retícula.
        for reticula in reticulas:
            propias = MATERIAS_ESPECIALIDAD[reticula["clave"]]
            otras_especialidades = set().union(
                *(
                    materias
                    for clave_reticula, materias in MATERIAS_ESPECIALIDAD.items()
                    if clave_reticula != reticula["clave"]
                )
            )
            cargadas = {
                fila["clave"]
                for fila in conn.execute(
                    """SELECT m.clave FROM materias_reticula mr
                       JOIN materias m ON m.id = mr.materia_id
                       WHERE mr.reticula_id = ? AND mr.categoria = 'especialidad'""",
                    (reticula["id"],),
                ).fetchall()
            }
            faltantes = propias - cargadas
            if faltantes:
                raise ValueError(
                    f"Faltan materias de especialidad en {reticula['clave']}: "
                    + ", ".join(sorted(faltantes))
                )

            for requisito_clave, materia_clave in PRERREQUISITOS:
                if requisito_clave in otras_especialidades or materia_clave in otras_especialidades:
                    continue
                requisito = _buscar_materia_reticula(conn, requisito_clave, reticula["id"])
                materia = _buscar_materia_reticula(conn, materia_clave, reticula["id"])
                if not requisito or not materia:
                    raise ValueError(
                        f"No se pudo aplicar la flecha {requisito_clave} -> "
                        f"{materia_clave} en {reticula['clave']}. Revisa las claves "
                        "del catálogo."
                    )
                conn.execute(
                    "INSERT OR IGNORE INTO prerrequisitos VALUES (?, ?, ?)",
                    (reticula["id"], materia["id"], requisito["id"]),
                )

        if incluir_datos_prueba:
            programa = conn.execute("SELECT id FROM programas LIMIT 1").fetchone()
            reticula_sia = next(
                reticula for reticula in reticulas
                if reticula["clave"] == "ISIE-SIA-2024-03"
            )
            conn.execute(
                """INSERT OR IGNORE INTO alumnos
                   (matricula, nombre, programa_id, especialidad_actual_id, semestre_actual)
                   VALUES (?, ?, ?, ?, ?)""",
                ("21240001", "Ana López", programa["id"], reticula_sia["especialidad_id"], 8),
            )
            conn.execute(
                """INSERT OR IGNORE INTO alumnos
                   (matricula, nombre, programa_id, especialidad_actual_id, semestre_actual)
                   VALUES (?, ?, ?, ?, ?)""",
                ("20240099", "Carlos Ruiz", programa["id"], reticula_sia["especialidad_id"], 10),
            )

            carlos_id = conn.execute(
                "SELECT id FROM alumnos WHERE matricula = '20240099'"
            ).fetchone()["id"]
            for clave_esp in ("ACF0901", "AED1285"):
                m_id = conn.execute(
                    "SELECT id FROM materias WHERE clave = ?", (clave_esp,)
                ).fetchone()["id"]
                conn.execute(
                    """INSERT OR IGNORE INTO intentos_academicos
                       (alumno_id, materia_id, numero_intento, periodo, tipo_intento,
                        calificacion_numerica, resultado)
                       VALUES (?, ?, 3, '2026-1', 'especial', 60, 'reprobada')""",
                    (carlos_id, m_id),
                )


if __name__ == "__main__":
    poblar_desde_excel()
    print("Base de datos poblada correctamente.")
