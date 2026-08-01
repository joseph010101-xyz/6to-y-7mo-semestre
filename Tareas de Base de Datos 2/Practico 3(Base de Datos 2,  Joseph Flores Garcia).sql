create database Practico3BD2z
use Practico3BD2z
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
----Poblada de la base de datos 
-- Poblar tabla Usuario (10 registros, IDs manuales)
INSERT INTO Usuario (idUsuario, login_, password_) VALUES
(1, 'admin1', 'pass123'),
(2, 'user2', 'secret456'),
(3, 'manager3', 'admin789'),
(4, 'employee4', 'emp000'),
(5, 'staff5', 'staff111'),
(6, 'operator6', 'op222'),
(7, 'clerk7', 'clerk333'),
(8, 'supervisor8', 'sup444'),
(9, 'auditor9', 'audit555'),
(10, 'guest10', 'guest666');
-- Poblar tabla Categoria (10 registros, IDs manuales)
INSERT INTO Categoria (idCategoria, nombre) VALUES
(1, 'Electrónicos'),
(2, 'Libros'),
(3, 'Ropa'),
(4, 'Alimentos'),
(5, 'Juguetes'),
(6, 'Muebles'),
(7, 'Deportes'),
(8, 'Belleza'),
(9, 'Automotriz'),
(10, 'Hogar');
-- Poblar tabla Almacen (10 registros, IDs manuales)
INSERT INTO Almacen (idAlmacen, nombre, descripcion) VALUES
(1, 'Almacén Principal', 'Almacén central de la empresa'),
(2, 'Almacén Norte', 'Almacén en el sector norte'),
(3, 'Almacén Sur', 'Almacén en el sector sur'),
(4, 'Almacén Este', 'Almacén en el sector este'),
(5, 'Almacén Oeste', 'Almacén en el sector oeste'),
(6, 'Almacén Temporal', 'Almacén para productos temporales'),
(7, 'Almacén Frío', 'Almacén refrigerado para alimentos'),
(8, 'Almacén Seguro', 'Almacén para items de alto valor'),
(9, 'Almacén Logístico', 'Almacén para distribución'),
(10, 'Almacén Reserva', 'Almacén de respaldo');
INSERT INTO Producto (idProducto, nombre, foto, descripcion, precio1, precio2, fechaVcto, codigoBarra, idCategoria) VALUES
(1, 'Laptop Dell', NULL, 'Laptop de alto rendimiento', 1500.00, 1400.00, '2026-12-31', '1234567890', 1),
(2, 'Libro de Programación', NULL, 'Guía de Python', 25.00, NULL, '2025-06-30', '0987654321', 2),
(3, 'Camisa Casual', NULL, 'Camisa de algodón', 30.00, 25.00, '2025-09-30', '1122334455', 3),
(4, 'Leche Entera', NULL, 'Paquete de leche 1L', 2.50, NULL, '2025-10-15', '5566778899', 4),
(5, 'Muñeco Lego', NULL, 'Set de construcción', 50.00, 45.00, '2026-03-31', '9988776655', 5),
(6, 'Silla Ergonómica', NULL, 'Silla de oficina', 200.00, 180.00, '2026-01-15', '3344556677', 6),
(7, 'Pelota Fútbol', NULL, 'Pelota oficial', 15.00, NULL, '2025-11-30', '7788990011', 7),
(8, 'Crema Hidratante', NULL, 'Crema para piel seca', 10.00, 8.00, '2025-08-31', '2233445566', 8),
(9, 'Aceite Motor', NULL, 'Aceite sintético 5L', 40.00, 35.00, '2026-02-28', '6677889900', 9),
(10, 'Lámpara LED', NULL, 'Lámpara de escritorio', 20.00, NULL, '2025-12-31', '4455667788', 10);
-- Poblar tabla ProductoAlmacen (10 registros, uno por producto en almacén 1 con stock inicial)
INSERT INTO ProductoAlmacen (producto_id, almacen_id, stock) VALUES
(1, 1, 50),
(2, 1, 100),
(3, 1, 200),
(4, 1, 500),
(5, 1, 75),
(6, 1, 30),
(7, 1, 150),
(8, 1, 300),
(9, 1, 80),
(10, 1, 60);
-- Poblar tabla Bitacora (10 registros, IDs manuales)
INSERT INTO Bitacora (idBitacora, fecha, hora, tabla, codigoTabla, transaccion, idUsuario) VALUES
(1, '2025-09-01', '2025-09-01 10:00:00', 'Producto', 1, 'INSERT', 1),
(2, '2025-09-02', '2025-09-02 11:30:00', 'Categoria', 1, 'UPDATE', 2),
(3, '2025-09-03', '2025-09-03 14:15:00', 'Almacen', 1, 'INSERT', 3),
(4, '2025-09-04', '2025-09-04 09:45:00', 'Usuario', 1, 'LOGIN', 4),
(5, '2025-09-05', '2025-09-05 16:20:00', 'ProductoAlmacen', 1, 'UPDATE STOCK', 5),
(6, '2025-09-06', '2025-09-06 12:10:00', 'NotaEgreso', 1, 'INSERT', 6),
(7, '2025-09-07', '2025-09-07 13:55:00', 'NotaIngreso', 1, 'INSERT', 7),
(8, '2025-09-08', '2025-09-08 08:30:00', 'DetalleEgreso', 1, 'INSERT', 8),
(9, '2025-09-09', '2025-09-09 15:40:00', 'DetalleIngreso', 1, 'UPDATE', 9),
(10, '2025-09-10', '2025-09-10 17:25:00', 'Bitacora', 1, 'AUDIT', 10);
INSERT INTO NotaIngreso (idNotaIngreso, fecha, glosa, nroDoc, estado, idUsuario) VALUES
(1, '2025-09-15', 'Ingreso por compra a proveedor', 'ING001', 'Aprobado', 1),
(2, '2025-09-16', 'Ingreso por devolución de cliente', 'ING002', 'Pendiente', 2),
(3, '2025-09-17', 'Ingreso por producción interna', 'ING003', 'Aprobado', 3),
(4, '2025-09-18', 'Ingreso por donación recibida', 'ING004', 'Pendiente', 4),
(5, '2025-09-19', 'Ingreso por traslado desde otro almacén', 'ING005', 'Aprobado', 5),
(6, '2025-09-20', 'Ingreso por importación', 'ING006', 'Pendiente', 6),
(7, '2025-09-21', 'Ingreso por ajuste de inventario', 'ING007', 'Aprobado', 7),
(8, '2025-09-22', 'Ingreso por reparación completada', 'ING008', 'Pendiente', 8),
(9, '2025-09-23', 'Ingreso por promoción terminada', 'ING009', 'Aprobado', 9),
(10, '2025-09-24', 'Ingreso por nueva adquisición', 'ING010', 'Pendiente', 10);
INSERT INTO NotaEgreso (idNotaEgreso, fecha, glosa, nroDoc, estado, idUsuario) VALUES
(1, '2025-09-15', 'Egreso por venta al por menor', 'EGR001', 'Pendiente', 1),
(2, '2025-09-16', 'Egreso para taller de reparación', 'EGR002', 'Aprobado', 2),
(3, '2025-09-17', 'Egreso por devolución de cliente', 'EGR003', 'Pendiente', 3),
(4, '2025-09-18', 'Egreso para evento corporativo', 'EGR004', 'Aprobado', 4),
(5, '2025-09-19', 'Egreso por mantenimiento', 'EGR005', 'Pendiente', 5),
(6, '2025-09-20', 'Egreso para sucursal remota', 'EGR006', 'Aprobado', 6),
(7, '2025-09-21', 'Egreso por promoción', 'EGR007', 'Pendiente', 7),
(8, '2025-09-22', 'Egreso para donación', 'EGR008', 'Aprobado', 8),
(9, '2025-09-23', 'Egreso por error de inventario', 'EGR009', 'Pendiente', 9),
(10, '2025-09-24', 'Egreso para prueba de calidad', 'EGR010', 'Aprobado', 10);
-- Poblar tabla DetalleEgreso (10 registros, distribuidos en las notas)
INSERT INTO DetalleEgreso (cantidad, idNotaEgreso, producto_id, almacen_id) VALUES
(5, 1, 1, 1),
(10, 1, 2, 1),
(3, 2, 3, 1),
(20, 2, 4, 1),
(2, 3, 5, 1),
(15, 3, 6, 1),
(8, 4, 7, 1),
(25, 4, 8, 1),
(4, 5, 9, 1),
(12, 5, 10, 1);
-- Poblar tabla DetalleIngreso (10 registros, distribuidos en las notas)
INSERT INTO DetalleIngreso (cantidad, idNotaIngreso, producto_id, almacen_id) VALUES
(10, 1, 1, 1),
(20, 1, 2, 1),
(5, 2, 3, 1),
(30, 2, 4, 1),
(3, 3, 5, 1),
(25, 3, 6, 1),
(15, 4, 7, 1),
(40, 4, 8, 1),
(6, 5, 9, 1),
(18, 5, 10, 1);
-- Agregar 2 nuevas notas de egreso en febrero de 2025 (IDs se generarán con IDENTITY)
INSERT INTO NotaEgreso (idNotaEgreso,fecha, glosa, nroDoc, estado, idUsuario) VALUES
(11,'2025-02-10', 'Egreso por venta mensual', 'EGR011', 'Aprobado', 1),
(12,'2025-02-20', 'Egreso para inventario', 'EGR012', 'Pendiente', 2);
-- Agregar detalles de egreso para estas notas (usando productos y almacén existentes)
INSERT INTO DetalleEgreso (cantidad, idNotaEgreso, producto_id, almacen_id) VALUES
(3, 11, 1, 1),  -- Nota 11, Producto 1, Almacén 1
(5, 11, 3, 1),  -- Nota 11, Producto 3, Almacén 1
(2, 12, 2, 1),  -- Nota 12, Producto 2, Almacén 1
(4, 12, 4, 1);  -- Nota 12, Producto 4, Almacén 1
-----Consultas y Procedimientos Almacenados--
--1.-Mostrar fecha de egreso, login del usuario, cantidad, stock e id del producto de todos los egresos 
--realizados en el mes de febrero de 2025.
SELECT ne.fecha AS fecha_egreso, u.login_, de.cantidad, pa.stock, de.producto_id AS id_producto
FROM NotaEgreso ne
JOIN Usuario u ON ne.idUsuario = u.idUsuario
JOIN DetalleEgreso de ON de.idNotaEgreso = ne.idNotaEgreso
JOIN ProductoAlmacen pa ON de.producto_id = pa.producto_id   AND   de.almacen_id = pa.almacen_id
WHERE YEAR(ne.fecha) = 2025 AND MONTH(ne.fecha) = 2
ORDER BY ne.fecha, de.producto_id;
--2.-Dado el id de una nota de ingreso y la fecha hacer un procedimiento almacenado para eliminar dicha nota 
--de ingreso (es decir colocar 0 al estado de la nota de ingreso)
CREATE PROCEDURE EliminarNotaIngreso(
    @idNotaIngreso INT,
    @fecha DATETIME)
AS
BEGIN
    SET NOCOUNT ON;  
    -- Verificar si existe la nota con el ID y la fecha proporcionada
    IF EXISTS (SELECT 1 FROM NotaIngreso WHERE idNotaIngreso = @idNotaIngreso AND fecha = @fecha)
    BEGIN
        -- Actualizar el estado a '0' (simulando eliminación)
        UPDATE NotaIngreso
        SET estado = '0'
        WHERE idNotaIngreso = @idNotaIngreso AND fecha = @fecha;        
        PRINT 'Nota de ingreso eliminada exitosamente (estado actualizado a 0).';
    END
    ELSE
    BEGIN
        PRINT 'No se encontró la nota de ingreso con el ID y fecha proporcionados.';
    END
END;
-- Ejemplo de ejecución del procedimiento almacenado
EXEC EliminarNotaIngreso @idNotaIngreso = 1, @fecha = '2025-09-15';
select * from NotaIngreso
--3.Realizar un procedimiento almacenado que cuando se inserte los datos de una nota de ingreso, pueda 
--guardar los respectivos datos en todos los atributos de la tabla bitácora.
CREATE PROCEDURE InsertarNotaIngresoConBitacora
    @fecha DATETIME,
    @glosa NVARCHAR(200),
    @nroDoc NVARCHAR(50),
    @estado VARCHAR(50),
    @idUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @newIdNotaIngreso INT;
    DECLARE @newIdBitacora INT;
    DECLARE @currentDateTime DATETIME2 = SYSDATETIME();
    
    -- Generar ID para NotaIngreso (manual, sin IDENTITY)
    SET @newIdNotaIngreso = ISNULL((SELECT MAX(idNotaIngreso) FROM NotaIngreso), 0) + 1;
    
    -- Insertar en NotaIngreso
    INSERT INTO NotaIngreso (idNotaIngreso, fecha, glosa, nroDoc, estado, idUsuario)
    VALUES (@newIdNotaIngreso, @fecha, @glosa, @nroDoc, @estado, @idUsuario);
    
    -- Generar ID para Bitacora (manual)
    SET @newIdBitacora = ISNULL((SELECT MAX(idBitacora) FROM Bitacora), 0) + 1;
    
    -- Insertar en Bitacora
    INSERT INTO Bitacora (idBitacora, fecha, hora, tabla, codigoTabla, transaccion, idUsuario)
    VALUES (@newIdBitacora, CAST(@currentDateTime AS DATETIME), @currentDateTime, 'NotaIngreso', @newIdNotaIngreso, 'INSERT', @idUsuario);
    
    -- Retornar el ID de la nota insertada
    SELECT @newIdNotaIngreso AS IdNotaIngresoCreada;
END;
-- Ejemplo de ejecución del procedimiento almacenado
EXEC InsertarNotaIngresoConBitacora 
    @fecha = '2025-09-25', 
    @glosa = 'Ingreso por nueva adquisición de productos', 
    @nroDoc = 'ING011', 
    @estado = 'Aprobado', 
    @idUsuario = 1;
select * from NotaIngreso
--4.-Añadir el atributo estado a la tabla producto (valores 0 ó 1) luego hacer un procedimiento almacenado que 
--dada la fecha actual elimine todos los productos que se vencieron (es decir, que ponga el valor de 0 en 
--estado)
-- Añadir el atributo 'estado' a la tabla Producto (BIT para 0 o 1, por defecto 1)
ALTER TABLE Producto
ADD estado BIT NOT NULL default 1;

-- Actualizar el estado inicial de productos existentes a 1 (por si acaso)
UPDATE Producto SET estado = 1;

-- Crear el procedimiento almacenado
CREATE PROCEDURE ActualizarProductosVencidos
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @fechaActual DATETIME = GETDATE();
    DECLARE @productosActualizados INT;
    
    -- Actualizar estado a 0 para productos vencidos (fechaVcto < fecha actual)
    UPDATE Producto
    SET estado = 0
    WHERE fechaVcto < @fechaActual;
    
    SET @productosActualizados = @@ROWCOUNT;
    
    -- Mensaje de confirmación
    PRINT 'Se actualizaron ' + CAST(@productosActualizados AS VARCHAR(10)) + ' productos vencidos al estado 0.';
END;
EXEC ActualizarProductosVencidos;
select * from Producto



use master
drop database ExamenFinalDeBD2

CREATE DATABASE ExamenFinalDeBD2;
GO
USE ExamenFinalDeBD2;
-- Crear tablas (en orden de dependencias)
CREATE TABLE Persona (
    id INT PRIMARY KEY,
    nombres VARCHAR(50),
    paterno VARCHAR(50),
    materno VARCHAR(50),
    email VARCHAR(50)
);

CREATE TABLE Mesa (
    id INT PRIMARY KEY,
    descripcion VARCHAR(50),
    capacidad INT,
    ubicacion VARCHAR(100),
    ocupado BIT
);

CREATE TABLE Categoria (
    id INT PRIMARY KEY,
    nombre VARCHAR(50)
);

CREATE TABLE Menu (
    id INT PRIMARY KEY,
    fecha DATE
);

-- HERENCIA: Cliente hereda de Persona (relación 1:1)
CREATE TABLE Cliente (
    idCliente INT PRIMARY KEY,
    telefono VARCHAR(30),
    direccion VARCHAR(60),
    FOREIGN KEY (idCliente) REFERENCES Persona(id)
);

-- HERENCIA: Usuario hereda de Persona (relación 1:1)
CREATE TABLE Usuario (
    idUsuario INT PRIMARY KEY,
    loogin VARCHAR(30),
    passsword VARCHAR(60),
    FOREIGN KEY (idUsuario) REFERENCES Persona(id)
);

CREATE TABLE Producto (
    id INT PRIMARY KEY,
    nombre VARCHAR(60),
    descripcion VARCHAR(60),
    foto VARCHAR(60),
    precio FLOAT,
    idCategoria INT,
    FOREIGN KEY (idCategoria) REFERENCES Categoria(id)
);

-- COMPOSICIÓN: Precios es parte de Producto (dependencia fuerte)
CREATE TABLE Precios (
    idPrecio INT,
    idProducto INT,
    precio FLOAT,
    fecha DATE,
    PRIMARY KEY (idPrecio, idProducto),
    FOREIGN KEY (idProducto) REFERENCES Producto(id) 
);

-- COMPOSICIÓN: ListaMenu es parte de Menu (dependencia fuerte)
CREATE TABLE ListaMenu (
    stock INT,
    idMenu INT,
    idProducto INT,
    PRIMARY KEY (idMenu, idProducto),
    FOREIGN KEY (idMenu) REFERENCES Menu(id),
    FOREIGN KEY (idProducto) REFERENCES Producto(id)
);

CREATE TABLE OrdenAtencion (
    id INT PRIMARY KEY,
    fecha DATE,
    montoTotal FLOAT,
    idCliente INT,
    idUsuario INT,
    idMesa INT,
    FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente),
    FOREIGN KEY (idUsuario) REFERENCES Usuario(idUsuario),
    FOREIGN KEY (idMesa) REFERENCES Mesa(id)
);

-- COMPOSICIÓN: DetalleOrden es parte de OrdenAtencion (dependencia fuerte)
CREATE TABLE DetalleOrden (
    cantidad INT,
    idOrden INT,
    idProducto INT,
    idMenu INT,
    FOREIGN KEY ( idMenu,idProducto) REFERENCES ListaMenu( idMenu,idProducto),
    FOREIGN KEY (idOrden) REFERENCES OrdenAtencion(id) 
);

CREATE TABLE Bitacora (
    id INT PRIMARY KEY,
    fecha DATE,
    hora DATETIME,
    tabla VARCHAR(50),
    codigoTabla INT,
    transaccion VARCHAR(40)
);



--Hacer un disparador que cuando se ordene un producto de la lista de menu correspondiente a la fecha actual, pueda registrar dicha 
--orden actualizando el stock del producto de acuerdo a su cantidad solicitada, El numero de mesa seleccionado sera el 5 y codigo del 
--cliente 10 
--NOTA.- Para la revision de la respuesta se consideraran los siguientes puntos:
--a)seleccion y uso de la tabla que hace referencia el disparador
--b)inserccion de todos los registros de la orden
--c)actualizacion del stock del producto de la lista de menu

create trigger actualizarStock
on DetalleOrden
for insert
begin
	declare @idOrden int=(select isnull(max(idOrden),0)+1 from inserted);
	
	if exists (select 1 from ListaMenu lm
	where lm.idMenu=inserted.idMenu and lm.idProducto=inserted.idProducto and inserted.cantidad<lm.stock)
	begin
		insert into OrdenAtencion(id, fecha,montoTotal,idCliente,idUsuario,idMesa)
		values(
			@idOrden,
			getdate(),
			100.10,
			10,
			10,
			5);

			update lm
			set lm.stock=lm.stock - inserted.cantidad
			from ListaMenu lm
			where lm.idMenu=inserted.idMenu and lm.idProducto=inserted.idProducto;

	end
	else
		begin 
			return
			rollback transaction
		end

end;


------------------
CREATE TRIGGER trg_RegistrarOrden
ON DetalleOrden
AFTER INSERT
AS
BEGIN
    -- Variables necesarias
    DECLARE @idProducto INT, @idMenu INT, @cantidad INT, @idOrden INT;
    DECLARE @stockActual INT, @precioProducto FLOAT;
    DECLARE @fechaActual DATE;
    
    -- Obtener valores del primer registro insertado (asumiendo una orden a la vez)
    SELECT @idProducto = idProducto, @idMenu = idMenu, @cantidad = cantidad, @idOrden = idOrden
    FROM inserted;
    
    -- Obtener fecha actual
    SET @fechaActual = GETDATE();
    
    -- 1. Verificar que el menú sea de hoy
    DECLARE @fechaMenu DATE;
    SELECT @fechaMenu = fecha FROM Menu WHERE id = @idMenu;
    
    IF @fechaMenu <> @fechaActual
    BEGIN
        PRINT 'Error: El menú no es de hoy';
        ROLLBACK TRANSACTION;
        RETURN;
    END
    
    -- 2. Verificar stock suficiente
    SELECT @stockActual = stock FROM ListaMenu WHERE idProducto = @idProducto AND idMenu = @idMenu;
    
    IF @stockActual < @cantidad
    BEGIN
        PRINT 'Error: Stock insuficiente';
        ROLLBACK TRANSACTION;
        RETURN;
    END
    
    -- 3. Actualizar stock
    UPDATE ListaMenu
    SET stock = stock - @cantidad
    WHERE idProducto = @idProducto AND idMenu = @idMenu;
    
    -- 4. Obtener precio del producto
    SELECT @precioProducto = precio FROM Producto WHERE id = @idProducto;
    
    -- 5. Actualizar monto total
    UPDATE OrdenAtencion
    SET montoTotal = montoTotal + (@cantidad * @precioProducto)
    WHERE id = @idOrden;
    
    -- 6. Marcar mesa 5 como ocupada
    UPDATE Mesa
    SET ocupado = 1
    WHERE id = 5;
    
    PRINT 'Orden registrada exitosamente';
END;
GO


--ejercicio del examen de bd2
create trigger ordenasProductoHoy
on DetalleOrden
for insert 
as 
begin
	declare @fecha date = getdate();
	declare @idMenuAhora int= (select id from Menu where fecha=@fecha);
	
	if @idMenuAhora is null 
	begin 
		print 'error no hay menu para hoy';
		rollback transaction;
		return;
	end 

	declare @idOrden int = (select id from OrdenAtencion where idMesa=5 and idCliente=10 and fecha=@fecha);
	
	if @idOrden is null 
	begin
		set @idOrden= (select isnull(max(id),0)+1 from OrdenAtencion); 
		insert into OrdenAtencion(id,fecha,montoTotal,idCliente,idUsuario,idMesa) 
		values(@idOrden,@fecha,0,10,1,5);
	end 
	declare @idProducto int,@cantidad int;
	
	select top 1 @idProducto=idProducto, @cantidad=cantidad from inserted i
	
	update lm
	set lm.stock= lm.stock-@cantidad
	from ListaMenu  lm
 	where  lm.idMenu=@idMenuAhora and lm.idProducto=@idProducto

	declare @precioProducto float= (select precio from Producto where id=@idProducto);
	update oa
	set oa.montoTotal= oa.montoTotal + (@cantidad*@precioProducto)
	from OrdenAtencion oa
	where oa.id=@idOrden;


	INSERT INTO Bitacora (id, fecha, hora, tabla, codigoTabla, transaccion)
    SELECT 
        ISNULL(MAX(id), 0) + 1,
        @fecha,
        GETDATE(),
        'OrdenAtencion',
        @idOrden,
        'ORDEN_REGISTRADA'
    FROM Bitacora;
end;