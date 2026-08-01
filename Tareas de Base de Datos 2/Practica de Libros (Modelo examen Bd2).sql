create database practicandoLibros
use practicandoLibros;

CREATE TABLE Estante (
    nro_est INT PRIMARY KEY,
    descripcion VARCHAR(100),
    cant_filas INT
);

CREATE TABLE Fila (
    nro_fila INT,
    nro_est INT,
    cant_posiciones INT,
    PRIMARY KEY (nro_fila, nro_est),
    FOREIGN KEY (nro_est) REFERENCES Estante(nro_est)
);

CREATE TABLE Posicion (
    nro_posicion INT,
    nro_fila INT,
    nro_est INT,
    PRIMARY KEY (nro_posicion, nro_fila, nro_est),
    FOREIGN KEY (nro_fila, nro_est) REFERENCES Fila(nro_fila, nro_est)
);

CREATE TABLE Libro (
    codigo INT PRIMARY KEY,
    titulo VARCHAR(100),
    edicion VARCHAR(20),
    nro_posicion INT,
    nro_fila INT,
    nro_est INT,
    FOREIGN KEY (nro_posicion, nro_fila, nro_est)
        REFERENCES Posicion(nro_posicion, nro_fila, nro_est)
);

CREATE TABLE Lector (
    registro INT PRIMARY KEY,
    nombre VARCHAR(50),
    paterno VARCHAR(50),
    materno VARCHAR(50)
);

CREATE TABLE Prestamo (
    nro_prestamo INT PRIMARY KEY,
    fechaEntrega DATE,
    fechaDevolucion DATE,
    devuelto BIT,  -- 0 = No, 1 = Sí
    registro INT,
    FOREIGN KEY (registro) REFERENCES Lector(registro)
);

CREATE TABLE DetallePrestamo (
    nro_prestamo INT,
    codigo INT,
    PRIMARY KEY (nro_prestamo, codigo),
    FOREIGN KEY (nro_prestamo) REFERENCES Prestamo(nro_prestamo),
    FOREIGN KEY (codigo) REFERENCES Libro(codigo)
);

CREATE TABLE LibrosPrestados (
    Cod_Libro INT,
    Titulo_libro VARCHAR(100),
    NroEstante INT,
    NroFila INT,
    NroPosicion INT,
    fechaDevolucion DATE,
    Lector VARCHAR(150)
);


------triggers de la base de datos
---trigger 1
--1. Crear un disparador sobre la tabla detallePrestamo, que cuando se registre los préstamos de 
--libros, pueda insertar los datos de los libros prestados en la siguiente tabla
--LibrosPrestados
--Cod_Libro Titulo libro NroEstante NroFila NroPosicion fechaDevolución Lector
--100 Fundamentos de base 
--de datos
--1 2 2 20/02/2016 Carlos Días
--101 El lenguaje unificado 
--de modelado
--10 1 1 20/02/2016 Carlos Días
--insert into prestamo values (1,’15/02/2016’, ’20/02/2016’,0,1)
--insert into detallePrestamo values (1,100)
--insert into detallePrestamo values (1,101)

CREATE TRIGGER trg_InsertarLibrosPrestados
ON DetallePrestamo
AFTER INSERT
AS
BEGIN
    INSERT INTO LibrosPrestados (Cod_Libro, Titulo_libro, NroEstante, NroFila, NroPosicion, fechaDevolucion, Lector)
    SELECT 
        l.codigo,
        l.titulo,
        l.nro_est,
        l.nro_fila,
        l.nro_posicion,
        p.fechaDevolucion,
        le.nombre + ' ' + le.paterno
    FROM 
        inserted i
        JOIN Libro l ON l.codigo = i.codigo
        JOIN Prestamo p ON p.nro_prestamo = i.nro_prestamo
        JOIN Lector le ON le.registro = p.registro;
END;
---trigger 2
--2. Hacer un disparador sobre la tabla préstamos, que cuando se devuelta los préstamos de libros 
--(modificando el campo devuelto con valor igual a 1), se eliminen todos sus libros prestados que 
--están registrados en la tabla LibrosPrestados
--update prestamo set devuelto =1 where nro_prestamo=1
--NOTA: Tomar en cuenta que se tiene que devolver todos los libros préstamos en la fecha de devolución asignada. 
--Al insertar el prestamos el campo devuelto obtiene el valor 0 y cuando se devuelve 1.

CREATE TRIGGER trg_DevolverLibros
ON Prestamo
AFTER UPDATE
AS 
BEGIN
    DELETE FROM LibrosPrestados
    WHERE 
        fechaDevolucion IN (
            SELECT fechaDevolucion FROM inserted WHERE devuelto = 1
        )
        AND Lector IN (
            SELECT le.nombre + ' ' + le.paterno
            FROM inserted i
            JOIN Lector le ON i.registro = le.registro
            WHERE i.devuelto = 1
        );
END;


----poblada de pruba
-- Estantes
INSERT INTO Estante VALUES (1, 'Estante A', 5);
INSERT INTO Estante VALUES (10, 'Estante B', 5);

-- Filas
INSERT INTO Fila VALUES (2, 1, 10);
INSERT INTO Fila VALUES (1, 10, 10);

-- Posiciones
INSERT INTO Posicion VALUES (2, 2, 1);
INSERT INTO Posicion VALUES (1, 1, 10);

-- Libros
INSERT INTO Libro VALUES (100, 'Fundamentos de base de datos', '1ra', 2, 2, 1);
INSERT INTO Libro VALUES (101, 'El lenguaje unificado de modelado', '1ra', 1, 1, 10);

-- Lector
INSERT INTO Lector VALUES (1, 'Carlos', 'Días', 'Pérez');

-- Préstamo
INSERT INTO Prestamo VALUES (1, '2016-02-15', '2016-02-20', 0, 1);

-- Detalles
INSERT INTO DetallePrestamo VALUES (1, 100);
INSERT INTO DetallePrestamo VALUES (1, 101);
---verificacion
select * from LibrosPrestados

update Prestamo set devuelto=1 where nro_prestamo=1;

-- Agregar nuevos estantes
INSERT INTO Estante VALUES (2, 'Estante C', 4);
INSERT INTO Estante VALUES (3, 'Estante D', 6);
-- Nuevas filas
INSERT INTO Fila VALUES (3, 2, 8);
INSERT INTO Fila VALUES (1, 3, 10);
-- Nuevas posiciones
INSERT INTO Posicion VALUES (1, 3, 2);
INSERT INTO Posicion VALUES (3, 1, 3);
-- Nuevos libros
INSERT INTO Libro VALUES (102, 'Estructura de Datos', '2da', 1, 3, 2);
INSERT INTO Libro VALUES (103, 'Compiladores: Principios y Técnicas', '3ra', 3, 1, 3);
-- Lectores nuevos
INSERT INTO Lector VALUES (2, 'Lucía', 'Fernández', 'Ramírez');
INSERT INTO Lector VALUES (3, 'Pedro', 'García', 'Lopez');
-- Nuevo préstamo
INSERT INTO Prestamo VALUES (2, '2025-09-25', '2025-10-01', 0, 2);
-- Detalle
INSERT INTO DetallePrestamo VALUES (2, 102);
-- Nuevo préstamo
INSERT INTO Prestamo VALUES (3, '2025-09-28', '2025-10-05', 0, 3);
-- Detalle
INSERT INTO DetallePrestamo VALUES (3, 103);
 