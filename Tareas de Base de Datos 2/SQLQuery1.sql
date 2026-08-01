create database Practico_Cursores
use Practico_Cursores

-- Crear tabla Usuario
------------
CREATE TABLE Usuario (
    idUsuario INT PRIMARY KEY,
    --nombre NVARCHAR(100) NOT NULL,
    login_ NVARCHAR(50) NOT NULL UNIQUE,
    password_ NVARCHAR(100) NOT NULL
);
-- Crear tabla Bitacora
CREATE TABLE Bitacora (
    idBitacora INT   PRIMARY KEY,
    fecha DATETIME NOT NULL,
	hora datetime2 not null, 
    tabla NVARCHAR(50) NOT NULL,
    codigoTabla INT NOT NULL,
	transaccion varchar(100),
	idUsuario int not null,
    FOREIGN KEY (idUsuario) REFERENCES Usuario(idUsuario)
);
-- Crear tabla Categoria
CREATE TABLE Categoria (
    idCategoria INT  PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL
);
-- Crear tabla Almacen
CREATE TABLE Almacen (
    idAlmacen INT  PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    descripcion NVARCHAR(255)
);
-- Crear tabla Producto
CREATE TABLE Producto (
    idProducto INT  PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
	foto varbinary(100),
    descripcion NVARCHAR(255),
    precio1 DECIMAL(10,2) NOT NULL,
    precio2 DECIMAL(10,2),
	fechaVcto date not null,
    codigoBarra NVARCHAR(50),
    idCategoria INT NOT NULL,
    FOREIGN KEY (idCategoria) REFERENCES Categoria(idCategoria)
);
-- Crear tabla ProductoAlmacen
CREATE TABLE ProductoAlmacen (
    producto_id INT NOT NULL,
    almacen_id INT NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    PRIMARY KEY (producto_id, almacen_id),
    FOREIGN KEY (producto_id) REFERENCES Producto(idProducto),
    FOREIGN KEY (almacen_id) REFERENCES Almacen(idAlmacen)
);
-- Crear tabla NotaEgreso
CREATE TABLE NotaEgreso (
    idNotaEgreso INT PRIMARY KEY,
    fecha DATETIME NOT NULL,
    glosa NVARCHAR(200)not null,
    nroDoc NVARCHAR(50) not null,
    estado NVARCHAR(20) NOT NULL,
	idUsuario int not null,
	foreign key (idUsuario) references Usuario(idUsuario)
);
-- Crear tabla DetalleEgreso
CREATE TABLE DetalleEgreso (
    cantidad INT NOT NULL,
    idNotaEgreso INT NOT NULL,
    producto_id INT NOT NULL,
    almacen_id INT NOT NULL,
	PRIMARY KEY (idNotaEgreso,producto_id,almacen_id),
    FOREIGN KEY (idNotaEgreso) REFERENCES NotaEgreso(idNotaEgreso),
    FOREIGN KEY (producto_id, almacen_id) REFERENCES ProductoAlmacen(producto_id, almacen_id)
);
-- Crear tabla NotaIngreso
CREATE TABLE NotaIngreso (
    idNotaIngreso INT  PRIMARY KEY,
    fecha DATETIME NOT NULL,
    glosa NVARCHAR(200) not null,
    nroDoc NVARCHAR(50) not null,
	estado varchar(50) not null,
	idUsuario int not null, 
	foreign key (idUsuario) references Usuario(idUsuario)
);
-- Crear tabla DetalleIngreso
CREATE TABLE DetalleIngreso (
    cantidad INT NOT NULL,
    idNotaIngreso INT NOT NULL,
    producto_id INT NOT NULL,
    almacen_id INT NOT NULL,
	PRIMARY KEY (idNotaIngreso,producto_id, almacen_id),
    FOREIGN KEY (idNotaIngreso) REFERENCES NotaIngreso(idNotaIngreso),
    FOREIGN KEY (producto_id, almacen_id) REFERENCES ProductoAlmacen(producto_id, almacen_id)
);

--1. Realizar un procedimiento almacenado que cuando se inserte los datos de una nota de ingreso y detalle
--de ingreso pueda guardar los respectivos datos en todos los atributos de la tabla bitácora y actualizar el stock
--de productoAlmacén. Utilizar mínimamente un cursor.

CREATE OR ALTER PROCEDURE sp_InsertarNotaIngreso
    @idNotaIngreso INT,
    @fecha DATETIME,
    @glosa NVARCHAR(200),
    @nroDoc NVARCHAR(50),
    @estado NVARCHAR(50),
    @idUsuario INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @idExistente INT;
    SET @idExistente = (SELECT COUNT(*) FROM NotaIngreso WHERE idNotaIngreso = @idNotaIngreso);

    IF @idExistente > 0
    BEGIN
        PRINT ' Ya existe una Nota de Ingreso con ese ID.';
        RETURN;
    END;

    -- 1️⃣ Insertar la cabecera de NotaIngreso
    INSERT INTO NotaIngreso (idNotaIngreso, fecha, glosa, nroDoc, estado, idUsuario)
    VALUES (@idNotaIngreso, @fecha, @glosa, @nroDoc, @estado, @idUsuario);

    PRINT ' Nota de ingreso registrada.';

    -- Verificar si existen detalles asociados
    IF NOT EXISTS (SELECT 1 FROM DetalleIngreso WHERE idNotaIngreso = @idNotaIngreso)
    BEGIN
        PRINT ' No existen detalles para esta nota de ingreso.';
        RETURN;
    END;

    -- 2️⃣ Cursor para recorrer los detalles
    DECLARE curDetalle CURSOR FOR
        SELECT producto_id, almacen_id, cantidad
        FROM DetalleIngreso
        WHERE idNotaIngreso = @idNotaIngreso;

    DECLARE @idProd INT, @idAlm INT, @cant INT;

    OPEN curDetalle;
    FETCH NEXT FROM curDetalle INTO @idProd, @idAlm, @cant;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Verificar existencia del producto en el almacén
        IF EXISTS (SELECT 1 FROM ProductoAlmacen WHERE producto_id = @idProd AND almacen_id = @idAlm)
        BEGIN
            UPDATE ProductoAlmacen
            SET stock = stock + @cant
            WHERE producto_id = @idProd AND almacen_id = @idAlm;

            PRINT CONCAT(' Stock actualizado: Producto ', @idProd, ' en Almacén ', @idAlm, ' (+', @cant, ')');
        END
        ELSE
        BEGIN
            PRINT CONCAT(' Producto ', @idProd, ' no existe en almacén ', @idAlm, '. No se actualiza stock.');
        END;

        -- Insertar registro en Bitácora
        DECLARE @idBitacora INT = (SELECT ISNULL(MAX(idBitacora), 0) + 1 FROM Bitacora);

        INSERT INTO Bitacora (idBitacora, fecha, hora, tabla, codigoTabla, transaccion, idUsuario)
        VALUES (
            @idBitacora,
            GETDATE(),
            SYSDATETIME(),
            'DetalleIngreso',
            @idNotaIngreso,
            CONCAT('Ingreso de producto ', @idProd, ' al almacén ', @idAlm, ' cantidad ', @cant),
            @idUsuario
        );

        FETCH NEXT FROM curDetalle INTO @idProd, @idAlm, @cant;
    END;

    CLOSE curDetalle;
    DEALLOCATE curDetalle;

    PRINT ' Procedimiento completado correctamente.';
END;
GO

--2. Añadir el atributo estado a la tabla producto (valores 0 ó 1) luego hacer un procedimiento almacenado que
--dada la fecha de vencimiento del producto modifique el estado de los productos que se vencieron a la fecha
--de hoy (es decir, que ponga valor de 0 en estado). Luego pueda crear un registro de egreso y detalleEgreso,
--actualizando el stock en ProductoAlmacen. Utilizar mínimamente un cursor

CREATE OR ALTER PROCEDURE sp_ProcesarProductosVencidos
    @idUsuario INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @fechaHoy DATE = CAST(GETDATE() AS DATE);
    DECLARE @idNotaEgreso INT = (SELECT ISNULL(MAX(idNotaEgreso), 0) + 1 FROM NotaEgreso);

    -- Verificar si existen productos vencidos
    IF NOT EXISTS (SELECT 1 FROM Producto WHERE fechaVcto <= @fechaHoy AND estado = 1)
    BEGIN
        PRINT ' No existen productos vencidos a la fecha.';
        RETURN;
    END;

    -- 1️⃣ Crear nota de egreso
    INSERT INTO NotaEgreso (idNotaEgreso, fecha, glosa, nroDoc, estado, idUsuario)
    VALUES (
        @idNotaEgreso,
        GETDATE(),
        CONCAT('Egreso automático por vencimiento al ', CONVERT(VARCHAR, @fechaHoy, 23)),
        CONCAT('NE-', @idNotaEgreso),
        'PROCESADO',
        @idUsuario
    );

    PRINT CONCAT('Nota de egreso creada: NE-', @idNotaEgreso);

    -- 2️⃣ Cursor principal: recorrer productos vencidos
    DECLARE curProd CURSOR FOR
        SELECT idProducto
        FROM Producto
        WHERE fechaVcto <= @fechaHoy AND estado = 1;

    DECLARE @idProd INT;

    OPEN curProd;
    FETCH NEXT FROM curProd INTO @idProd;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Cambiar estado del producto
        UPDATE Producto SET estado = 0 WHERE idProducto = @idProd;

        PRINT CONCAT('Producto ', @idProd, ' marcado como vencido.');

        -- Cursor interno: recorrer almacenes con stock
        DECLARE curAlm CURSOR FOR
            SELECT almacen_id, stock
            FROM ProductoAlmacen
            WHERE producto_id = @idProd AND stock > 0;

        DECLARE @idAlm INT, @stock INT;

        OPEN curAlm;
        FETCH NEXT FROM curAlm INTO @idAlm, @stock;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Insertar detalle de egreso
            INSERT INTO DetalleEgreso (cantidad, idNotaEgreso, producto_id, almacen_id)
            VALUES (@stock, @idNotaEgreso, @idProd, @idAlm);

            -- Descontar stock
            UPDATE ProductoAlmacen
            SET stock = stock - @stock
            WHERE producto_id = @idProd AND almacen_id = @idAlm;

            PRINT CONCAT(' Egreso de producto ', @idProd, ' del almacén ', @idAlm, ' cantidad ', @stock);

            -- Insertar en Bitácora
            DECLARE @idBitacora INT = (SELECT ISNULL(MAX(idBitacora), 0) + 1 FROM Bitacora);
            INSERT INTO Bitacora (idBitacora, fecha, hora, tabla, codigoTabla, transaccion, idUsuario)
            VALUES (
                @idBitacora,
                GETDATE(),
                SYSDATETIME(),
                'Egreso por vencimiento',
                @idNotaEgreso,
                CONCAT('Producto ', @idProd, ' retirado por vencimiento desde almacén ', @idAlm),
                @idUsuario
            );

            FETCH NEXT FROM curAlm INTO @idAlm, @stock;
        END;

        CLOSE curAlm;
        DEALLOCATE curAlm;

        FETCH NEXT FROM curProd INTO @idProd;
    END;

    CLOSE curProd;
    DEALLOCATE curProd;

    PRINT ' Productos vencidos procesados correctamente.';
END;
-- ===========================================
-- 1️ USUARIOS
-- ===========================================
INSERT INTO Usuario (idUsuario, login_, password_)
VALUES 
(1, 'admin', '1234'),
(2, 'vendedor1', 'abcd'),
(3, 'operador', 'pass123');
-- ===========================================
-- 2️ CATEGORÍAS
-- ===========================================
INSERT INTO Categoria (idCategoria, nombre)
VALUES 
(1, 'Zapatillas'),
(2, 'Botines'),
(3, 'Sandalias');
-- ===========================================
-- 3️ ALMACENES
-- ===========================================
INSERT INTO Almacen (idAlmacen, nombre, descripcion)
VALUES 
(1, 'Almacen Central', 'Almacen principal de la empresa'),
(2, 'Sucursal Norte', 'Depósito sucursal norte'),
(3, 'Sucursal Sur', 'Depósito sucursal sur');
-- ===========================================
-- 4️ PRODUCTOS
-- ===========================================
-- Se incluye fechaVcto futura y pasada para probar el cursor del ejercicio 2
INSERT INTO Producto (idProducto, nombre, foto, descripcion, precio1, precio2, fechaVcto, codigoBarra, idCategoria)
VALUES
(1, 'Nike Air Zoom', NULL, 'Zapatillas deportivas de alto rendimiento', 750, 800, '2026-01-10', 'COD001', 1),
(2, 'Adidas Predator', NULL, 'Botines profesionales de fútbol', 620, 650, '2025-09-01', 'COD002', 2),
(3, 'Puma Runner', NULL, 'Zapatillas ligeras para correr', 500, 550, '2024-12-31', 'COD003', 1),
(4, 'Crocs Classic', NULL, 'Sandalias cómodas y livianas', 220, 250, '2025-10-21', 'COD004', 3),
(5, 'Nike Mercurial', NULL, 'Botines edición limitada', 700, 750, '2025-05-15', 'COD005', 2);
-- ===========================================
-- 5️ PRODUCTO - ALMACÉN
-- ===========================================
INSERT INTO ProductoAlmacen (producto_id, almacen_id, stock)
VALUES
(1, 1, 30),
(2, 1, 15),
(3, 2, 20),
(4, 2, 10),
(5, 3, 25);
-- ===========================================
-- 6️ NOTA DE INGRESO
-- ===========================================
INSERT INTO NotaIngreso (idNotaIngreso, fecha, glosa, nroDoc, estado, idUsuario)
VALUES
(1, GETDATE(), 'Ingreso inicial de productos nuevos', 'NI-001', 'ACTIVO', 1),
(2, GETDATE(), 'Reposición de stock', 'NI-002', 'ACTIVO', 2);
-- ===========================================
-- 7️ DETALLE DE INGRESO
-- ===========================================
INSERT INTO DetalleIngreso (cantidad, idNotaIngreso, producto_id, almacen_id)
VALUES
(10, 1, 1, 1),
(5, 1, 2, 1),
(8, 2, 3, 2),
(12, 2, 4, 2);
-- ===========================================
-- 8️ NOTA DE EGRESO
-- ===========================================
INSERT INTO NotaEgreso (idNotaEgreso, fecha, glosa, nroDoc, estado, idUsuario)
VALUES
(1, GETDATE(), 'Egreso por venta local', 'NE-001', 'ACTIVO', 2),
(2, GETDATE(), 'Egreso por traslado de productos', 'NE-002', 'ACTIVO', 3);

-- ===========================================
-- 9️ DETALLE DE EGRESO
-- ===========================================
INSERT INTO DetalleEgreso (cantidad, idNotaEgreso, producto_id, almacen_id)
VALUES
(3, 1, 1, 1),
(2, 1, 2, 1),
(5, 2, 3, 2),
(4, 2, 4, 2);
-- ===========================================
--  BITÁCORA (vacía por ahora; se llenará por los procedimientos)
SELECT * FROM Usuario;
SELECT * FROM Categoria;
SELECT * FROM Almacen;
SELECT * FROM Producto;
SELECT * FROM ProductoAlmacen;
SELECT * FROM NotaIngreso;
SELECT * FROM DetalleIngreso;
SELECT * FROM NotaEgreso;
SELECT * FROM DetalleEgreso;

