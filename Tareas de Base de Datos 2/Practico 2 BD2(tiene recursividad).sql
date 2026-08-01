create database Practico2BD2
use Practico2BD2

-- =============================================
-- TABLA: Alumno
-- =============================================
CREATE TABLE Alumno (
    cod_alumno INT PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    paterno VARCHAR(100) NOT NULL,
    materno VARCHAR(100) NULL,
    mail VARCHAR(150) NULL
);

-- =============================================
-- TABLA: Docente
-- =============================================
CREATE TABLE Docente (
    cod_docente INT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    paterno VARCHAR(100) NOT NULL,
    materno VARCHAR(100) NULL,
    telefono VARCHAR(20) NULL
);

-- =============================================
-- TABLA: Carrera
-- =============================================
CREATE TABLE Carrera (
    cod_carrera INT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL
);

-- =============================================
-- TABLA: Materia
-- =============================================
CREATE TABLE Materia (
    sigla VARCHAR(20) PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    creditos INT NOT NULL
);

-- =============================================
-- TABLA: MateriaCarrera (relación N:M entre Materia y Carrera)
-- =============================================
CREATE TABLE MateriaCarrera (
    cod_carrera INT NOT NULL,
    sigla VARCHAR(20) NOT NULL,
    semestre INT NOT NULL,
    PRIMARY KEY (cod_carrera, sigla),
    FOREIGN KEY (cod_carrera) REFERENCES Carrera(cod_carrera),
    FOREIGN KEY (sigla) REFERENCES Materia(sigla)
);

-- =============================================
-- TABLA: Grupo 
-- (PK = nro_grupo; FK = cod_docente, (cod_carrera, sigla))
-- =============================================
CREATE TABLE Grupo (
    nro_grupo INT PRIMARY KEY,
    fecha_inicio DATE NOT NULL,
    fecha_final DATE NOT NULL,
    gestion VARCHAR(20) NOT NULL,
    cod_docente INT NOT NULL,
    cod_carrera INT NOT NULL,
    sigla VARCHAR(20) NOT NULL,
    FOREIGN KEY (cod_docente) REFERENCES Docente(cod_docente),
    FOREIGN KEY (cod_carrera, sigla) REFERENCES MateriaCarrera(cod_carrera, sigla)
);

-- =============================================
-- TABLA: GrupoAlumno (relación N:M entre Grupo y Alumno)
-- =============================================
CREATE TABLE GrupoAlumno (
    cod_alumno INT NOT NULL,
    nro_grupo INT NOT NULL,
    nota DECIMAL(5,2) NULL,
    PRIMARY KEY (cod_alumno, nro_grupo),
    FOREIGN KEY (cod_alumno) REFERENCES Alumno(cod_alumno),
    FOREIGN KEY (nro_grupo) REFERENCES Grupo(nro_grupo)
);

-- =============================================
-- TABLA: Prerequisito (recursividad en Materia)
-- =============================================
CREATE TABLE Prerequisito (
    sigla_materia VARCHAR(20) NOT NULL,
    sigla_requisito VARCHAR(20) NOT NULL,
    PRIMARY KEY (sigla_materia, sigla_requisito),
    FOREIGN KEY (sigla_materia) REFERENCES Materia(sigla),
    FOREIGN KEY (sigla_requisito) REFERENCES Materia(sigla)
);


--consulta 1 del practico
-- Alter para añadir fecha de nacimiento a Alumno
ALTER TABLE Alumno ADD fecha_nacimiento DATE;

-- Consulta
SELECT 
    a.nombres,
    a.mail,
    DATEDIFF(YEAR, a.fecha_nacimiento, GETDATE()) AS edad,
    m.nombre AS materia
FROM Alumno a
JOIN GrupoAlumno ga ON a.cod_alumno = ga.cod_alumno
JOIN Grupo g ON ga.nro_grupo = g.nro_grupo
JOIN MateriaCarrera mc ON g.cod_carrera = mc.cod_carrera AND g.sigla = mc.sigla
JOIN Materia m ON mc.sigla = m.sigla
WHERE 
    DATEDIFF(YEAR, a.fecha_nacimiento, GETDATE()) > 20
    AND a.mail LIKE '%@hotmail.com'
    AND m.nombre = 'Programación 1';

--consulta 2 del practico
SELECT 
    a.nombres,
    a.paterno,
    m.sigla,
    m.nombre AS materia,
    ga.nota
FROM Alumno a
JOIN GrupoAlumno ga ON a.cod_alumno = ga.cod_alumno
JOIN Grupo g ON ga.nro_grupo = g.nro_grupo
JOIN MateriaCarrera mc ON g.cod_carrera = mc.cod_carrera AND g.sigla = mc.sigla
JOIN Materia m ON mc.sigla = m.sigla
WHERE ga.nota BETWEEN 40 AND 50;

--consulta 3 del practico
SELECT TOP 1
    a.nombres,
    c.nombre AS carrera,
    m.nombre AS materia,
    ga.nota
FROM Alumno a
JOIN GrupoAlumno ga ON a.cod_alumno = ga.cod_alumno
JOIN Grupo g ON ga.nro_grupo = g.nro_grupo
JOIN MateriaCarrera mc ON g.cod_carrera = mc.cod_carrera AND g.sigla = mc.sigla
JOIN Carrera c ON mc.cod_carrera = c.cod_carrera
JOIN Materia m ON mc.sigla = m.sigla
WHERE m.nombre = 'Base de datos 1'
  AND mc.semestre = 5
ORDER BY ga.nota DESC;