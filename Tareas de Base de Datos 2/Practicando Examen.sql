create database PracticandoExamen
use PracticandoExamen
-- TABLA SUCURSAL
CREATE TABLE Sucursal (
    id_sucursal INT PRIMARY KEY,
    nombre NVARCHAR(100),
    ubicacion NVARCHAR(150)
);

-- TABLA ALMACEN
CREATE TABLE Almacen (
    id_almacen INT PRIMARY KEY,
    nombre NVARCHAR(100),
    descripcion NVARCHAR(200),
    id_sucursal INT,
    FOREIGN KEY (id_sucursal) REFERENCES Sucursal(id_sucursal)
);

-- TABLA MARCA
CREATE TABLE Marca (
    id_marca INT PRIMARY KEY,
    nombre NVARCHAR(100)
);

-- TABLA CATEGORIA
CREATE TABLE Categoria (
    id_categoria INT PRIMARY KEY,
    nombre NVARCHAR(100)
);

-- TABLA UNIDAD
CREATE TABLE Unidad (
    id_medida INT PRIMARY KEY,
    nombre NVARCHAR(50)
);

-- TABLA PRODUCTO
CREATE TABLE Producto (
    id_producto INT PRIMARY KEY,
    nombre NVARCHAR(100),
    descripcion NVARCHAR(200),
    precio1 DECIMAL(10,2),
    precio2 DECIMAL(10,2),
    fechaVto DATE,
    codigobarra NVARCHAR(50),
    id_marca INT,
    id_categoria INT,
    id_medida INT,
    FOREIGN KEY (id_marca) REFERENCES Marca(id_marca),
    FOREIGN KEY (id_categoria) REFERENCES Categoria(id_categoria),
    FOREIGN KEY (id_medida) REFERENCES Unidad(id_medida)
);

-- TABLA PRODUCTO_ALMACEN
CREATE TABLE ProductoAlmacen (
    id_producto INT,
    id_almacen INT,
    stock INT,
    PRIMARY KEY (id_producto, id_almacen),
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto),
    FOREIGN KEY (id_almacen) REFERENCES Almacen(id_almacen)
);

-- TABLA TRASPASO
CREATE TABLE Traspaso (
    id_traspaso INT PRIMARY KEY,
    fecha DATE,
    glosa NVARCHAR(200),
    id_almacen_origen INT,
    id_almacen_destino INT,
    FOREIGN KEY (id_almacen_origen) REFERENCES Almacen(id_almacen),
    FOREIGN KEY (id_almacen_destino) REFERENCES Almacen(id_almacen)
);
-- TABLA DETALLE_TRASPASO
CREATE TABLE DetalleTraspaso (
    id_traspaso INT,
    id_producto INT,
    id_almacen INT,
    cantidad INT,
    PRIMARY KEY (id_traspaso, id_producto, id_almacen),
    FOREIGN KEY (id_traspaso) REFERENCES Traspaso(id_traspaso),
    FOREIGN KEY (id_producto, id_almacen) REFERENCES ProductoAlmacen(id_producto, id_almacen)
);


--hacer un procedimiento almacenado para insertar un traspaso dado el id del almacen origen e id del almacen destino, fecha,
--glosa del traspaso, y la cantidad de productos que se va a traspasar del almacen origen al almacen destino. Tomar en cuenta que, al 
--momento de registrar el traspaso, la cantidad debe actualizarse en el stock del almacen origen y en el almacen destino
CREATE PROCEDURE InsertarTraspaso
    @id_almacen_origen INT,
    @id_almacen_destino INT,
    @fecha DATE,
    @glosa NVARCHAR(200),
    @id_producto INT,
    @cantidad INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @id_traspaso INT;
        -- Generar nuevo id_traspaso (puedes usar IDENTITY si cambias tu tabla)
        SELECT @id_traspaso = ISNULL(MAX(id_traspaso), 0) + 1 FROM Traspaso;

        -- Insertar cabecera del traspaso
        INSERT INTO Traspaso (id_traspaso, fecha, glosa, id_almacen_origen, id_almacen_destino)
        VALUES (@id_traspaso, @fecha, @glosa, @id_almacen_origen, @id_almacen_destino);

        -- Validar que el stock en el origen sea suficiente
        IF NOT EXISTS (
            SELECT 1
            FROM ProductoAlmacen
            WHERE id_producto = @id_producto
              AND id_almacen = @id_almacen_origen
              AND stock >= @cantidad
        )
        BEGIN
            RAISERROR('Stock insuficiente en el almacén origen.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Insertar en detalle
        INSERT INTO DetalleTraspaso (id_traspaso, id_producto, id_almacen, cantidad)
        VALUES (@id_traspaso, @id_producto, @id_almacen_origen, @cantidad);

        -- Descontar stock del origen
        UPDATE ProductoAlmacen
        SET stock = stock - @cantidad
        WHERE id_producto = @id_producto
          AND id_almacen = @id_almacen_origen;

        -- Si el producto no existe en el destino, crearlo con stock 0
        IF NOT EXISTS (
            SELECT 1
            FROM ProductoAlmacen
            WHERE id_producto = @id_producto
              AND id_almacen = @id_almacen_destino
        )
        BEGIN
            INSERT INTO ProductoAlmacen (id_producto, id_almacen, stock)
            VALUES (@id_producto, @id_almacen_destino, 0);
        END

        -- Sumar stock en el destino
        UPDATE ProductoAlmacen
        SET stock = stock + @cantidad
        WHERE id_producto = @id_producto
          AND id_almacen = @id_almacen_destino;

        COMMIT TRANSACTION;
        PRINT 'Traspaso realizado correctamente.';

    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT ERROR_MESSAGE();
    END CATCH
END;
GO



