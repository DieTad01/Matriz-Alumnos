-- Ejemplo construido solo con el historial del alumno 24240360.
-- La especialidad actual queda sin asignar (NULL).
-- El semestre 6 es estimado para que la aplicación pueda procesar el ejemplo.
BEGIN TRANSACTION;
CREATE TABLE alumnos (
    id INTEGER PRIMARY KEY,
    matricula TEXT NOT NULL UNIQUE,
    nombre TEXT NOT NULL,
    programa_id INTEGER NOT NULL REFERENCES programas(id),
    especialidad_actual_id INTEGER REFERENCES especialidades(id),
    semestre_actual INTEGER CHECK (
        semestre_actual IS NULL OR semestre_actual > 0
    ),
    grupo TEXT,
    turno TEXT,
    campus TEXT,
    fecha_corte TEXT
);
INSERT INTO "alumnos" VALUES(1,'24240360','Alumno de ejemplo 24240360',1,NULL,6,NULL,NULL,NULL,NULL);
CREATE TABLE especialidades (
    id INTEGER PRIMARY KEY,
    clave TEXT NOT NULL UNIQUE,
    nombre TEXT NOT NULL,
    version_reticula TEXT NOT NULL,
    creditos_totales REAL CHECK (creditos_totales IS NULL OR creditos_totales > 0)
);
INSERT INTO "especialidades" VALUES(1,'ISIE-COE-2024-02','Cómputo Empresarial','2024-02',25.0);
INSERT INTO "especialidades" VALUES(2,'ISIE-SIA-2024-03','Sistemas basados en Inteligencia Artificial','2024-03',25.0);
CREATE TABLE intentos_academicos (
    id INTEGER PRIMARY KEY,
    alumno_id INTEGER NOT NULL REFERENCES alumnos(id) ON DELETE CASCADE,
    materia_id INTEGER NOT NULL REFERENCES materias(id),
    numero_intento INTEGER NOT NULL CHECK (numero_intento > 0),
    periodo TEXT NOT NULL,
    semestre_cursado INTEGER CHECK (
        semestre_cursado IS NULL OR semestre_cursado > 0
    ),
    tipo_intento TEXT NOT NULL
        CHECK (tipo_intento IN ('ordinario', 'repeticion', 'especial')),
    calificacion_numerica REAL,
    calificacion_textual TEXT,
    resultado TEXT NOT NULL
        CHECK (resultado IN ('aprobada', 'reprobada', 'en_curso')),
    observaciones TEXT,
    UNIQUE (alumno_id, materia_id, numero_intento)
);
INSERT INTO "intentos_academicos" VALUES(1,1,5,1,'24/2',NULL,'ordinario',81.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(2,1,7,1,'25/1',NULL,'ordinario',95.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(3,1,17,1,'25/2',NULL,'ordinario',93.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(4,1,19,1,'26/V',NULL,'ordinario',85.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(5,1,36,1,'24/2',NULL,'ordinario',NULL,'ACA','aprobada','Calificación textual ACA');
INSERT INTO "intentos_academicos" VALUES(6,1,1,1,'24/2',NULL,'ordinario',84.0,NULL,'aprobada','Clave del PDF ACF2301, normalizada a ACF0901');
INSERT INTO "intentos_academicos" VALUES(7,1,8,1,'25/1',NULL,'repeticion',0.0,NULL,'reprobada','El PDF indica Op: REP');
INSERT INTO "intentos_academicos" VALUES(8,1,13,1,'26/1',NULL,'ordinario',80.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(9,1,22,1,'26/1',NULL,'ordinario',97.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(10,1,6,1,'24/2',NULL,'ordinario',74.0,NULL,'aprobada','Clave del PDF ACH2307, normalizada a ACA0907');
INSERT INTO "intentos_academicos" VALUES(11,1,10,1,'25/1',NULL,'ordinario',85.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(12,1,15,1,'25/2',NULL,'ordinario',77.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(13,1,23,1,'26/1',NULL,'ordinario',83.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(14,1,2,1,'24/2',NULL,'ordinario',85.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(15,1,11,1,'25/1',NULL,'ordinario',99.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(16,1,18,1,'25/2',NULL,'ordinario',95.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(17,1,24,1,'26/1',NULL,'ordinario',96.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(18,1,3,1,'24/2',NULL,'ordinario',97.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(19,1,9,1,'25/1',NULL,'ordinario',96.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(20,1,21,1,'26/1',NULL,'ordinario',96.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(21,1,4,1,'24/2',NULL,'ordinario',84.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(22,1,12,1,'25/1',NULL,'ordinario',71.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(23,1,16,1,'25/2',NULL,'ordinario',86.0,NULL,'aprobada',NULL);
INSERT INTO "intentos_academicos" VALUES(24,1,20,1,'26/1',NULL,'ordinario',95.0,NULL,'aprobada',NULL);
CREATE TABLE materias (
    id INTEGER PRIMARY KEY,
    clave TEXT NOT NULL UNIQUE,
    nombre TEXT NOT NULL
);
INSERT INTO "materias" VALUES(1,'ACF0901','Calculo Diferecial');
INSERT INTO "materias" VALUES(2,'AED1285','Fundamentos de Programacion');
INSERT INTO "materias" VALUES(3,'AEF1041','Matematicas Discretas');
INSERT INTO "materias" VALUES(4,'SCH1024','Taller de Administracion');
INSERT INTO "materias" VALUES(5,'ACC0906','Fundamentos de Investigacion');
INSERT INTO "materias" VALUES(6,'ACA0907','Taller de Etica');
INSERT INTO "materias" VALUES(7,'ACF0902','Calculo Integral');
INSERT INTO "materias" VALUES(8,'ACF0903','Algebra Lineal');
INSERT INTO "materias" VALUES(9,'AED1286','Programacion Orientada a Objetos');
INSERT INTO "materias" VALUES(10,'AEC1008','Contbilidad Financiera');
INSERT INTO "materias" VALUES(11,'AEC1058','Quimica');
INSERT INTO "materias" VALUES(12,'AEF1052','Probabilidad y Estadistica');
INSERT INTO "materias" VALUES(13,'ACF0904','Calculo Vectorial');
INSERT INTO "materias" VALUES(14,'SCC1013','Investigacion de Operaciones');
INSERT INTO "materias" VALUES(15,'AED1026','Estructura de Datos');
INSERT INTO "materias" VALUES(16,'SCF1006','Fisica General');
INSERT INTO "materias" VALUES(17,'ACD0908','Desarrollo Sustentble');
INSERT INTO "materias" VALUES(18,'SCC1005','Cultura Empresarial');
INSERT INTO "materias" VALUES(19,'ACF0905','Ecuaciones Diferenciales');
INSERT INTO "materias" VALUES(20,'SCD1027','Topicos Avanzados de Programacion');
INSERT INTO "materias" VALUES(21,'SCD1018','Pricipios Electricos y Aplicaciones Digitales');
INSERT INTO "materias" VALUES(22,'AEC1034','Fundamentos de Telecomunicaciones');
INSERT INTO "materias" VALUES(23,'AEF1031','Fundamentos de Base de Datos');
INSERT INTO "materias" VALUES(24,'SCC1017','Metodos Numericos');
INSERT INTO "materias" VALUES(25,'SCD1003','Arquitectura de Computadoras');
INSERT INTO "materias" VALUES(26,'SCD1021','Redes de Computadoras');
INSERT INTO "materias" VALUES(27,'SCA1025','Taller de Base de Datos');
INSERT INTO "materias" VALUES(28,'SCC1007','Fundamentos de Ingenieia de Software');
INSERT INTO "materias" VALUES(29,'SCC1012','Inteligencia Artificial');
INSERT INTO "materias" VALUES(30,'AEC1061','Sistemas Operativos');
INSERT INTO "materias" VALUES(31,'SCC1014','Lenguajes de interfaz');
INSERT INTO "materias" VALUES(32,'SCD1004','Conmutacion y Enrutamiento de Redes de Datos');
INSERT INTO "materias" VALUES(33,'SCA1026','Taller de Sistemas Operativos');
INSERT INTO "materias" VALUES(34,'SCB1001','Administracion de Base de Datos');
INSERT INTO "materias" VALUES(35,'SCD1011','Ingenieria de Software');
INSERT INTO "materias" VALUES(36,'ACT0000','Actividades complementarias');
INSERT INTO "materias" VALUES(37,'SCD1015','Lenguajes y Automatas I');
INSERT INTO "materias" VALUES(38,'SCC1023','Sistemas Programables');
INSERT INTO "materias" VALUES(40,'SCG1009','Gestion de Proyectos de Software');
INSERT INTO "materias" VALUES(41,'SCD1016','Lenguajes y Automatas II');
INSERT INTO "materias" VALUES(43,'SID2401','MACHINE LEARNING');
INSERT INTO "materias" VALUES(44,'COH2401','TOPICOS PARA EL DESPLIEGUE DE APLICACIONES');
INSERT INTO "materias" VALUES(45,'AEB1055','Programacion Web');
INSERT INTO "materias" VALUES(46,'SCC1010','Graficacion');
INSERT INTO "materias" VALUES(50,'SID2402','LINGUISTICA COMPUTACIONAL');
INSERT INTO "materias" VALUES(51,'SID2403','SOFTCOMPUTING');
INSERT INTO "materias" VALUES(52,'S1','Servicio Social');
INSERT INTO "materias" VALUES(53,'COC2403','SERVICIOS EN LA NUBE');
INSERT INTO "materias" VALUES(54,'COH2405','DESARROLLO DE APLICACIONES MOVILES');
INSERT INTO "materias" VALUES(57,'COC2402','INTELIGENCIA DE NEGOCIOS I');
INSERT INTO "materias" VALUES(58,'SID2404','PROCESAMIENTO DIGITAL DE SEÅALES');
INSERT INTO "materias" VALUES(59,'ACA0909','Taller de Investigacion I');
INSERT INTO "materias" VALUES(60,'SCA1002','Administracion de Redes');
INSERT INTO "materias" VALUES(61,'SCC1019','Programacion Logica y Funcional');
INSERT INTO "materias" VALUES(62,'COB2406','PROYECTO INTEGRADOR PARA APLICACIONES EMPRESARIALES');
INSERT INTO "materias" VALUES(65,'COC2404','INTELIGENCIA DE NEGOCIOS II');
INSERT INTO "materias" VALUES(66,'SID2405','INTRODUCCION A LA COMPUTACION CUANTICA');
INSERT INTO "materias" VALUES(67,'ACA0910','Taller de Investigacion II');
INSERT INTO "materias" VALUES(70,'SCD1022','Simulacion');
INSERT INTO "materias" VALUES(71,'R1','Residencia');
CREATE TABLE materias_reticula (
    id INTEGER PRIMARY KEY,
    reticula_id INTEGER NOT NULL REFERENCES reticulas(id) ON DELETE CASCADE,
    materia_id INTEGER NOT NULL REFERENCES materias(id),
    numero_nodo INTEGER,
    semestre_sugerido INTEGER CHECK (
        semestre_sugerido IS NULL OR semestre_sugerido > 0
    ),
    creditos REAL NOT NULL CHECK (creditos > 0),
    categoria TEXT NOT NULL DEFAULT 'generica'
        CHECK (categoria IN (
            'generica', 'especialidad', 'actividad_complementaria',
            'servicio_social', 'residencia'
        )),
    UNIQUE (reticula_id, materia_id),
    UNIQUE (reticula_id, numero_nodo),
    UNIQUE (id, reticula_id)
);
INSERT INTO "materias_reticula" VALUES(1,1,1,1,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(2,1,2,2,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(3,1,3,3,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(4,1,4,4,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(5,1,5,5,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(6,1,6,6,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(7,1,7,7,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(8,1,8,8,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(9,1,9,9,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(10,1,10,10,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(11,1,11,11,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(12,1,12,12,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(13,1,13,13,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(14,1,14,14,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(15,1,15,15,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(16,1,16,16,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(17,1,17,17,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(18,1,18,18,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(19,1,19,19,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(20,1,20,20,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(21,1,21,21,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(22,1,22,22,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(23,1,23,23,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(24,1,24,24,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(25,1,25,25,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(26,1,26,26,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(27,1,27,27,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(28,1,28,28,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(29,1,29,29,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(30,1,30,30,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(31,1,36,36,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(32,1,31,31,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(33,1,32,32,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(34,1,33,33,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(35,1,34,34,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(36,1,35,35,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(37,1,37,37,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(38,1,38,38,7,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(39,1,40,40,7,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(40,1,41,41,7,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(41,1,44,44,7,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(42,1,45,45,7,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(43,1,46,46,7,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(44,1,52,52,8,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(45,1,53,53,8,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(46,1,54,54,8,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(47,1,57,57,8,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(48,1,59,59,8,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(49,1,60,60,8,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(50,1,61,61,9,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(51,1,62,62,9,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(52,1,65,65,9,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(53,1,67,67,9,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(54,1,70,70,9,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(55,1,71,71,9,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(56,2,1,1,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(57,2,2,2,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(58,2,3,3,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(59,2,4,4,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(60,2,5,5,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(61,2,6,6,1,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(62,2,7,7,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(63,2,8,8,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(64,2,9,9,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(65,2,10,10,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(66,2,11,11,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(67,2,12,12,2,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(68,2,13,13,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(69,2,14,14,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(70,2,15,15,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(71,2,16,16,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(72,2,17,17,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(73,2,18,18,3,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(74,2,19,19,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(75,2,20,20,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(76,2,21,21,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(77,2,22,22,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(78,2,23,23,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(79,2,24,24,4,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(80,2,25,25,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(81,2,26,26,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(82,2,27,27,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(83,2,28,28,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(84,2,29,29,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(85,2,30,30,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(86,2,36,36,5,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(87,2,31,31,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(88,2,32,32,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(89,2,33,33,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(90,2,34,34,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(91,2,35,35,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(92,2,37,37,6,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(93,2,38,38,7,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(94,2,40,40,7,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(95,2,41,41,7,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(96,2,43,43,7,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(97,2,45,45,7,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(98,2,46,46,7,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(99,2,50,50,8,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(100,2,51,51,8,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(101,2,52,52,8,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(102,2,58,58,8,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(103,2,59,59,8,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(104,2,60,60,8,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(105,2,61,61,9,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(106,2,66,66,9,5.0,'especialidad');
INSERT INTO "materias_reticula" VALUES(107,2,67,67,9,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(108,2,70,70,9,5.0,'generica');
INSERT INTO "materias_reticula" VALUES(109,2,71,71,9,5.0,'generica');
CREATE TABLE prerrequisitos (
    reticula_id INTEGER NOT NULL REFERENCES reticulas(id) ON DELETE CASCADE,
    materia_reticula_id INTEGER NOT NULL,
    requisito_reticula_id INTEGER NOT NULL,
    PRIMARY KEY (reticula_id, materia_reticula_id, requisito_reticula_id),
    FOREIGN KEY (materia_reticula_id, reticula_id)
        REFERENCES materias_reticula(id, reticula_id) ON DELETE CASCADE,
    FOREIGN KEY (requisito_reticula_id, reticula_id)
        REFERENCES materias_reticula(id, reticula_id) ON DELETE CASCADE,
    CHECK (materia_reticula_id <> requisito_reticula_id)
);
INSERT INTO "prerrequisitos" VALUES(1,7,1);
INSERT INTO "prerrequisitos" VALUES(1,13,7);
INSERT INTO "prerrequisitos" VALUES(1,13,8);
INSERT INTO "prerrequisitos" VALUES(1,19,13);
INSERT INTO "prerrequisitos" VALUES(1,14,8);
INSERT INTO "prerrequisitos" VALUES(1,9,2);
INSERT INTO "prerrequisitos" VALUES(1,15,9);
INSERT INTO "prerrequisitos" VALUES(1,20,15);
INSERT INTO "prerrequisitos" VALUES(1,27,23);
INSERT INTO "prerrequisitos" VALUES(1,35,27);
INSERT INTO "prerrequisitos" VALUES(1,36,28);
INSERT INTO "prerrequisitos" VALUES(1,39,36);
INSERT INTO "prerrequisitos" VALUES(1,47,39);
INSERT INTO "prerrequisitos" VALUES(1,52,47);
INSERT INTO "prerrequisitos" VALUES(1,45,41);
INSERT INTO "prerrequisitos" VALUES(1,51,45);
INSERT INTO "prerrequisitos" VALUES(1,51,46);
INSERT INTO "prerrequisitos" VALUES(1,26,22);
INSERT INTO "prerrequisitos" VALUES(1,33,26);
INSERT INTO "prerrequisitos" VALUES(1,21,16);
INSERT INTO "prerrequisitos" VALUES(1,25,21);
INSERT INTO "prerrequisitos" VALUES(1,32,25);
INSERT INTO "prerrequisitos" VALUES(1,38,32);
INSERT INTO "prerrequisitos" VALUES(1,40,37);
INSERT INTO "prerrequisitos" VALUES(1,34,30);
INSERT INTO "prerrequisitos" VALUES(1,53,48);
INSERT INTO "prerrequisitos" VALUES(1,44,31);
INSERT INTO "prerrequisitos" VALUES(1,55,44);
INSERT INTO "prerrequisitos" VALUES(1,55,49);
INSERT INTO "prerrequisitos" VALUES(2,62,56);
INSERT INTO "prerrequisitos" VALUES(2,68,62);
INSERT INTO "prerrequisitos" VALUES(2,68,63);
INSERT INTO "prerrequisitos" VALUES(2,74,68);
INSERT INTO "prerrequisitos" VALUES(2,69,63);
INSERT INTO "prerrequisitos" VALUES(2,64,57);
INSERT INTO "prerrequisitos" VALUES(2,70,64);
INSERT INTO "prerrequisitos" VALUES(2,75,70);
INSERT INTO "prerrequisitos" VALUES(2,82,78);
INSERT INTO "prerrequisitos" VALUES(2,90,82);
INSERT INTO "prerrequisitos" VALUES(2,91,83);
INSERT INTO "prerrequisitos" VALUES(2,94,91);
INSERT INTO "prerrequisitos" VALUES(2,99,94);
INSERT INTO "prerrequisitos" VALUES(2,99,96);
INSERT INTO "prerrequisitos" VALUES(2,100,96);
INSERT INTO "prerrequisitos" VALUES(2,106,100);
INSERT INTO "prerrequisitos" VALUES(2,106,102);
INSERT INTO "prerrequisitos" VALUES(2,81,77);
INSERT INTO "prerrequisitos" VALUES(2,88,81);
INSERT INTO "prerrequisitos" VALUES(2,76,71);
INSERT INTO "prerrequisitos" VALUES(2,80,76);
INSERT INTO "prerrequisitos" VALUES(2,87,80);
INSERT INTO "prerrequisitos" VALUES(2,93,87);
INSERT INTO "prerrequisitos" VALUES(2,95,92);
INSERT INTO "prerrequisitos" VALUES(2,89,85);
INSERT INTO "prerrequisitos" VALUES(2,107,103);
INSERT INTO "prerrequisitos" VALUES(2,101,86);
INSERT INTO "prerrequisitos" VALUES(2,109,101);
INSERT INTO "prerrequisitos" VALUES(2,109,104);
CREATE TABLE programas (
    id INTEGER PRIMARY KEY,
    clave TEXT NOT NULL UNIQUE,
    nombre TEXT NOT NULL
);
INSERT INTO "programas" VALUES(1,'ISIC-2010-224','Ingeniería en Sistemas Computacionales');
CREATE TABLE reticulas (
    id INTEGER PRIMARY KEY,
    clave TEXT NOT NULL UNIQUE,
    programa_id INTEGER NOT NULL REFERENCES programas(id),
    especialidad_id INTEGER REFERENCES especialidades(id),
    version TEXT NOT NULL,
    fecha_actualizacion TEXT,
    CHECK (especialidad_id IS NULL OR especialidad_id > 0)
);
INSERT INTO "reticulas" VALUES(1,'ISIE-COE-2024-02',1,1,'2024-02','2023-12-14');
INSERT INTO "reticulas" VALUES(2,'ISIE-SIA-2024-03',1,2,'2024-03','2023-12-14');
CREATE INDEX idx_intentos_alumno
    ON intentos_academicos(alumno_id);
CREATE INDEX idx_intentos_materia
    ON intentos_academicos(materia_id);
CREATE INDEX idx_materias_reticula
    ON materias_reticula(reticula_id);
COMMIT;
