create database PrestamosLibrosExamen
use PrestamosLibrosExamen

-- Crear tablas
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
    edicion VARCHAR(50),
    nro_posicion INT,
    nro_fila INT,
    nro_est INT,
    FOREIGN KEY (nro_posicion, nro_fila, nro_est) REFERENCES Posicion(nro_posicion, nro_fila, nro_est)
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
    devuelto BIT,
    registro_lector INT,
    FOREIGN KEY (registro_lector) REFERENCES Lector(registro)
);

-- Tabla intermedia para relación muchos a muchos entre Libro y Prestamo
CREATE TABLE LibroPrestamo (
    nro_prestamo INT,
    codigo_libro INT,
    PRIMARY KEY (nro_prestamo, codigo_libro),
    FOREIGN KEY (nro_prestamo) REFERENCES Prestamo(nro_prestamo),
    FOREIGN KEY (codigo_libro) REFERENCES Libro(codigo)
);

-- Procedimiento almacenado CORREGIDO con unión de tablas en WHERE
CREATE PROCEDURE RegistrarPrestamo
    @nro_prestamo INT,
    @fechaEntrega DATE,
    @fechaDevolucion DATE,
    @devuelto BIT,
    @registro_lector INT,
    @codigo_libro INT
AS
BEGIN
    -- Insertar en Prestamo
    INSERT INTO Prestamo (nro_prestamo, fechaEntrega, fechaDevolucion, devuelto, registro_lector)
    VALUES (@nro_prestamo, @fechaEntrega, @fechaDevolucion, @devuelto, @registro_lector);

    -- Insertar en la tabla intermedia LibroPrestamo
    INSERT INTO LibroPrestamo (nro_prestamo, codigo_libro)
    VALUES (@nro_prestamo, @codigo_libro);

    -- Mostrar los datos del préstamo registrado (uniendo tablas en WHERE)
    SELECT 
        l.codigo AS 'Cod_Libro',
        l.titulo AS 'Título libro',
        l.nro_est AS 'NroEstante',
        l.nro_fila AS 'NroFila',
        l.nro_posicion AS 'NroPosicion',
        p.fechaDevolucion AS 'fechaDevolución',
        p.registro_lector AS 'Lector'
    FROM Libro l, Prestamo p, LibroPrestamo lp
    WHERE l.codigo = lp.codigo_libro 
      AND p.nro_prestamo = lp.nro_prestamo
      AND lp.nro_prestamo = @nro_prestamo
      AND lp.codigo_libro = @codigo_libro;
END;
select * from LibroPrestamo
-- Ejecutar el procedimiento almacenado
EXEC RegistrarPrestamo 
    @nro_prestamo = 1005,
    @fechaEntrega = '2024-06-01',
    @fechaDevolucion = '2024-06-15',
    @devuelto = 0,
    @registro_lector = 5003,
    @codigo_libro = 105;

select * from Prestamo
-- Poblado de la base de datos PrestamosLibrosExamen

-- 1. Insertar datos en Estante
INSERT INTO Estante (nro_est, descripcion, cant_filas) VALUES
(1, 'Estante de Literatura', 3),
(2, 'Estante de Ciencia', 2),
(3, 'Estante de Historia', 2);

-- 2. Insertar datos en Fila
INSERT INTO Fila (nro_fila, nro_est, cant_posiciones) VALUES
(1, 1, 5),
(2, 1, 5),
(3, 1, 5),
(1, 2, 4),
(2, 2, 4),
(1, 3, 3),
(2, 3, 3);

-- 3. Insertar datos en Posicion
INSERT INTO Posicion (nro_posicion, nro_fila, nro_est) VALUES
-- Estante 1
(1, 1, 1), (2, 1, 1), (3, 1, 1), (4, 1, 1), (5, 1, 1),
(1, 2, 1), (2, 2, 1), (3, 2, 1), (4, 2, 1), (5, 2, 1),
(1, 3, 1), (2, 3, 1), (3, 3, 1), (4, 3, 1), (5, 3, 1),
-- Estante 2
(1, 1, 2), (2, 1, 2), (3, 1, 2), (4, 1, 2),
(1, 2, 2), (2, 2, 2), (3, 2, 2), (4, 2, 2),
-- Estante 3
(1, 1, 3), (2, 1, 3), (3, 1, 3),
(1, 2, 3), (2, 2, 3), (3, 2, 3);

-- 4. Insertar datos en Libro
INSERT INTO Libro (codigo, titulo, edicion, nro_posicion, nro_fila, nro_est) VALUES
(101, 'Cien años de soledad', '3ra Edición', 1, 1, 1),
(102, 'El principito', 'Edición Especial', 2, 1, 1),
(103, 'Física Universitaria', '12va Edición', 1, 1, 2),
(104, 'Breve historia del mundo', '1ra Edición', 1, 1, 3),
(105, 'Don Quijote de la Mancha', 'Edición Aniversario', 3, 1, 1);

-- 5. Insertar datos en Lector
INSERT INTO Lector (registro, nombre, paterno, materno) VALUES
(5001, 'Juan', 'Pérez', 'López'),
(5002, 'María', 'Gómez', 'Siles'),
(5003, 'Carlos', 'Linares', 'Torrez');

-- 6. Insertar datos en Prestamo (algunos préstamos previos)
INSERT INTO Prestamo (nro_prestamo, fechaEntrega, fechaDevolucion, devuelto, registro_lector) VALUES
(1005, '2024-01-16', '2024-02-01', 0, 5003),
(1001, '2024-01-15', '2024-01-30', 1, 5001),
(1002, '2024-02-10', '2024-02-25', 1, 5002);


-- 7. Insertar datos en LibroPrestamo (préstamos previos)
INSERT INTO LibroPrestamo (nro_prestamo, codigo_libro) VALUES
(1001, 101),
(1002, 103);


create procedure cantidadPrestados(
	@registro int, 
	@fechaInicio date,
	@fechaFinal date
)
as 
begin
	--if exists (select fechaEntrega from Prestamo where )
	--begin 
	--end 
	select count(lp.nro_prestamo) as 'cantidad de libros prestados'
	from LibroPrestamo lp, Prestamo p, Lector l
	where p.registro_lector=l.registro and p.nro_prestamo=lp.nro_prestamo and 
	l.registro=@registro and p.fechaEntrega between @fechaInicio and @fechaFinal
end;


exec cantidadPrestados 5003,'2024-01-16', '2024-02-01' ;
