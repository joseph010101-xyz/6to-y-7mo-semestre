-- =============================================
-- BASE DE DATOS FARMACORP - ESTRUCTURA FINAL
-- Sistema Transaccional para Farmacia
-- Montero, Santa Cruz - Bolivia
-- =============================================

CREATE DATABASE FarmacorpOLTP;
GO

USE FarmacorpOLTP;
GO

-- =============================================
-- TABLAS PRINCIPALES
-- =============================================

-- 1. SUCURSALES
CREATE TABLE Sucursales (
    ID_Sucursal INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(100) NOT NULL,
    Direccion NVARCHAR(200),
    Ciudad NVARCHAR(50) DEFAULT 'Montero',
    Zona NVARCHAR(50),
    Telefono NVARCHAR(20),
    Fecha_Apertura DATE,
    Tamaño NVARCHAR(20) CHECK (Tamaño IN ('Pequeña', 'Mediana', 'Grande')),
    Activa BIT DEFAULT 1
);

-- 2. CATEGORÍAS DE PRODUCTOS
CREATE TABLE Categorias (
    ID_Categoria INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(50) NOT NULL,
    Descripcion NVARCHAR(200)
);

-- 3. PROVEEDORES
CREATE TABLE Proveedores (
    ID_Proveedor INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(100) NOT NULL,
    Contacto NVARCHAR(100),
    Telefono NVARCHAR(20),
    Email NVARCHAR(100),
    Direccion NVARCHAR(200),
    Ciudad NVARCHAR(50),
    Especialidad NVARCHAR(50),
    Activo BIT DEFAULT 1
);

-- 4. PRODUCTOS (Sin relación directa con sucursal)
CREATE TABLE Productos (
    ID_Producto INT PRIMARY KEY IDENTITY(1,1),
    Codigo_Producto NVARCHAR(50) UNIQUE NOT NULL,
    Nombre NVARCHAR(100) NOT NULL,
    Descripcion NVARCHAR(200),
    ID_Categoria INT FOREIGN KEY REFERENCES Categorias(ID_Categoria),
    Principio_Activo NVARCHAR(100),
    Presentacion NVARCHAR(50), -- Tabletas, Jarabe, Cápsula, Crema, etc.
    Precio_Venta DECIMAL(10,2) CHECK (Precio_Venta >= 0),
    Precio_Costo DECIMAL(10,2) CHECK (Precio_Costo >= 0),
    Requiere_Receta BIT DEFAULT 0,
    Activo BIT DEFAULT 1,
    Fecha_Creacion DATETIME DEFAULT GETDATE()
);

-- 5. ALMACÉN (Uno por sucursal)
CREATE TABLE Almacenes (
    ID_Almacen INT PRIMARY KEY IDENTITY(1,1),
    ID_Sucursal INT FOREIGN KEY REFERENCES Sucursales(ID_Sucursal),
    Nombre_Almacen NVARCHAR(100) NOT NULL,
    Capacidad_Maxima INT, -- Capacidad en unidades
    Responsable NVARCHAR(100),
    Activo BIT DEFAULT 1,
    UNIQUE(ID_Sucursal) -- Cada sucursal tiene un almacén
);

-- 6. PRODUCTO_ALMACEN (Relación Producto-Almacén con STOCK)
CREATE TABLE Producto_Almacen (
    ID_Producto_Almacen INT PRIMARY KEY IDENTITY(1,1),
    ID_Producto INT FOREIGN KEY REFERENCES Productos(ID_Producto),
    ID_Almacen INT FOREIGN KEY REFERENCES Almacenes(ID_Almacen),
    Stock_Actual INT CHECK (Stock_Actual >= 0) DEFAULT 0,
    Stock_Minimo INT DEFAULT 10,
    Stock_Maximo INT DEFAULT 100,
    Ubicacion_Fisica NVARCHAR(50), -- Estante, pasillo, etc.
    Lote NVARCHAR(50),
    Fecha_Vencimiento DATE,
    Fecha_Ultima_Actualizacion DATETIME DEFAULT GETDATE(),
    UNIQUE(ID_Producto, ID_Almacen, Lote) -- Un producto puede estar en varios almacenes con diferentes lotes
);

-- 7. CLIENTES
CREATE TABLE Clientes (
    ID_Cliente INT PRIMARY KEY IDENTITY(1,1),
    Numero_Documento NVARCHAR(20) UNIQUE,
    Tipo_Documento NVARCHAR(20) CHECK (Tipo_Documento IN ('CI', 'NIT', 'Pasaporte')),
    Nombre NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100),
    Telefono NVARCHAR(20),
    Fecha_Nacimiento DATE,
    Sexo CHAR(1) CHECK (Sexo IN ('M', 'F', 'O')),
    Direccion NVARCHAR(200),
    Ciudad NVARCHAR(50) DEFAULT 'Montero',
    Fecha_Registro DATE DEFAULT GETDATE(),
    Fidelizado BIT DEFAULT 0,
    Historial_Alergias NVARCHAR(500),
    Activo BIT DEFAULT 1
);

-- 8. EMPLEADOS
CREATE TABLE Empleados (
    ID_Empleado INT PRIMARY KEY IDENTITY(1,1),
    Numero_Documento NVARCHAR(20) UNIQUE NOT NULL,
    Nombre NVARCHAR(100) NOT NULL,
    Cargo NVARCHAR(50) CHECK (Cargo IN ('Farmacéutico', 'Vendedor', 'Gerente', 'Auxiliar')),
    ID_Sucursal INT FOREIGN KEY REFERENCES Sucursales(ID_Sucursal),
    Telefono NVARCHAR(20),
    Salario DECIMAL(10,2),
    Fecha_Contratacion DATE,
    Turno NVARCHAR(20) CHECK (Turno IN ('Mañana', 'Tarde', 'Noche', 'Rotativo')),
    Activo BIT DEFAULT 1
);

-- =============================================
-- TABLAS TRANSACCIONALES
-- =============================================

-- 9. COMPRAS A PROVEEDORES (Cabecera)
CREATE TABLE Compras (
    ID_Compra INT PRIMARY KEY IDENTITY(1,1),
    Numero_Compra NVARCHAR(50) UNIQUE NOT NULL,
    Fecha_Compra DATETIME DEFAULT GETDATE(),
    ID_Proveedor INT FOREIGN KEY REFERENCES Proveedores(ID_Proveedor),
    ID_Almacen INT FOREIGN KEY REFERENCES Almacenes(ID_Almacen), -- Se compra para un almacén específico
    ID_Empleado INT FOREIGN KEY REFERENCES Empleados(ID_Empleado), -- Quien registra la compra
    Subtotal DECIMAL(12,2),
    Impuesto DECIMAL(12,2) DEFAULT 0,
    Total DECIMAL(12,2) CHECK (Total >= 0),
    Estado NVARCHAR(20) CHECK (Estado IN ('Pendiente', 'Recibida', 'Parcial', 'Cancelada')) DEFAULT 'Pendiente',
    Fecha_Entrega_Esperada DATE,
    Fecha_Entrega_Real DATE,
    Observaciones NVARCHAR(500)
);

-- 10. DETALLE DE COMPRAS
CREATE TABLE Detalle_Compras (
    ID_Detalle_Compra INT PRIMARY KEY IDENTITY(1,1),
    ID_Compra INT FOREIGN KEY REFERENCES Compras(ID_Compra),
    ID_Producto INT FOREIGN KEY REFERENCES Productos(ID_Producto),
    Cantidad_Pedida INT CHECK (Cantidad_Pedida > 0),
    Cantidad_Recibida INT DEFAULT 0 CHECK (Cantidad_Recibida >= 0),
    Precio_Costo_Unitario DECIMAL(10,2) CHECK (Precio_Costo_Unitario >= 0),
    Subtotal DECIMAL(12,2),
    Lote NVARCHAR(50),
    Fecha_Vencimiento DATE,
    Fecha_Creacion DATETIME DEFAULT GETDATE()
);

-- 11. VENTAS (Cabecera)
CREATE TABLE Ventas (
    ID_Venta INT PRIMARY KEY IDENTITY(1,1),
    Numero_Venta NVARCHAR(50) UNIQUE NOT NULL,
    Fecha_Venta DATETIME DEFAULT GETDATE(),
    ID_Cliente INT FOREIGN KEY REFERENCES Clientes(ID_Cliente),
    ID_Sucursal INT FOREIGN KEY REFERENCES Sucursales(ID_Sucursal),
    ID_Empleado INT FOREIGN KEY REFERENCES Empleados(ID_Empleado),
    Subtotal DECIMAL(12,2),
    Descuento DECIMAL(10,2) DEFAULT 0,
    Total DECIMAL(10,2) CHECK (Total >= 0),
    Tipo_Pago NVARCHAR(20) CHECK (Tipo_Pago IN ('Efectivo', 'Tarjeta', 'Transferencia', 'QR')),
    Estado NVARCHAR(20) CHECK (Estado IN ('Completada', 'Anulada')) DEFAULT 'Completada',
    Observaciones NVARCHAR(500)
);

-- 12. DETALLE DE VENTAS
CREATE TABLE Detalle_Ventas (
    ID_Detalle_Venta INT PRIMARY KEY IDENTITY(1,1),
    ID_Venta INT FOREIGN KEY REFERENCES Ventas(ID_Venta),
    ID_Producto INT FOREIGN KEY REFERENCES Productos(ID_Producto),
    ID_Producto_Almacen INT FOREIGN KEY REFERENCES Producto_Almacen(ID_Producto_Almacen), -- Rastrea de qué almacén sale
    Cantidad INT CHECK (Cantidad > 0),
    Precio_Unitario DECIMAL(10,2) CHECK (Precio_Unitario >= 0),
    Descuento_Producto DECIMAL(10,2) DEFAULT 0,
    Subtotal DECIMAL(12,2),
    Fecha_Creacion DATETIME DEFAULT GETDATE()
);


SELECT COUNT(*) as clientes FROM Clientes
SELECT COUNT(*) as Empleados FROM Empleados
SELECT COUNT(*) as productos FROM Productos


SELECT top 100 * FROM Ventas





-- =============================================
-- POBLACIÓN COMPLETA FARMACORP - 3 AÑOS
-- Datos realistas bolivianos (2022-2024)
-- Montero, Santa Cruz - 2 Sucursales
-- =============================================
USE Farmacorp;
GO
-- =============================================
-- 1. SUCURSALES (2 en Montero)
-- =============================================
SET IDENTITY_INSERT Sucursales ON;
INSERT INTO Sucursales (ID_Sucursal, Nombre, Direccion, Ciudad, Zona, Telefono, Fecha_Apertura, Tamaño, Activa) VALUES 
(1, 'Farmacorp Montero Centro', 'Av. San Martín #456, entre Busch y Ballivián', 'Montero', 'Centro', '+591 69234567', '2020-03-15', 'Grande', 1),
(2, 'Farmacorp Barrio Norte', 'Calle Junín #234, frente al Parque', 'Montero', 'Norte', '+591 69234568', '2021-08-22', 'Mediana', 1);
SET IDENTITY_INSERT Sucursales OFF;
PRINT '✅ Sucursales insertadas: 2';

-- =============================================
-- 2. CATEGORÍAS (Enfocadas en estacionalidad)
-- =============================================
SET IDENTITY_INSERT Categorias ON;
INSERT INTO Categorias (ID_Categoria, Nombre, Descripcion) VALUES
(1, 'Analgésicos', 'Medicamentos para el dolor y fiebre - Demanda constante'),
(2, 'Antibióticos', 'Medicamentos para infecciones - ALTA en invierno'),
(3, 'Antigripales', 'Gripe, tos y resfrío - ALTA Mayo-Agosto'),
(4, 'Digestivos', 'Problemas estomacales - ALTA en verano'),
(5, 'Vitaminas', 'Suplementos vitamínicos - Constante, sube en invierno'),
(6, 'Cuidado Personal', 'Jabones, shampoos, desodorantes - Constante'),
(7, 'Cuidado Infantil', 'Pañales, leches, productos bebés - Constante'),
(8, 'Primeros Auxilios', 'Curitas, gasas, alcohol - Constante'),
(9, 'Dermatológicos', 'Cremas para piel - ALTA en verano'),
(10, 'Cardiovasculares', 'Presión y corazón - Constante'),
(11, 'Antihistamínicos', 'Alergias - ALTA en primavera'),
(12, 'Respiratorios', 'Asma, bronquitis - ALTA en invierno');
SET IDENTITY_INSERT Categorias OFF;
PRINT '✅ Categorías insertadas: 12';

-- =============================================
-- 3. PROVEEDORES (10 proveedores bolivianos)
-- =============================================
SET IDENTITY_INSERT Proveedores ON;
INSERT INTO Proveedores (ID_Proveedor, Nombre, Contacto, Telefono, Email, Direccion, Ciudad, Especialidad, Activo) VALUES
(1, 'Laboratorio Bago Bolivia', 'Lic. Carlos Mendoza', '+591 3 3365456', 'ventas@bago.bo', 'Av. Cristo Redentor', 'Santa Cruz', 'Medicamentos Generales', 1),
(2, 'Laboratorio Lafrancol', 'Dra. Maria Rojas', '+591 3 3365987', 'info@lafrancol.bo', 'Av. Banzer Km 7', 'Santa Cruz', 'Antibióticos', 1),
(3, 'Laboratorio Sanitas', 'Ing. Jorge Silva', '+591 3 3365123', 'sanitas@sanitas.bo', 'Calle Warnes #234', 'Santa Cruz', 'Analgésicos', 1),
(4, 'Droguería Industrial', 'Sra. Rosa Paz', '+591 3 3365789', 'ventas@drogueriaindustrial.bo', '4to Anillo', 'Santa Cruz', 'Productos Varios', 1),
(5, 'Distribuidora Farmacorp', 'Sr. Miguel Angel', '+591 3 3365234', 'distribucion@farmacorp.bo', 'Parque Industrial', 'Santa Cruz', 'Distribución Nacional', 1),
(6, 'Laboratorio Beta', 'Lic. Ana Fernandez', '+591 3 3365567', 'beta@beta.bo', 'Av. Grigotá', 'Santa Cruz', 'Vitaminas y Suplementos', 1),
(7, 'Importadora Cruz', 'Sr. Roberto Cruz', '+591 3 3365890', 'importadora@cruz.bo', 'Zona Norte', 'Santa Cruz', 'Productos Importados', 1),
(8, 'Laboratorio Inti', 'Dra. Laura Vargas', '+591 2 2445678', 'inti@laboratorio.bo', 'Av. Buenos Aires', 'La Paz', 'Medicamentos Nacionales', 1),
(9, 'Droguería Santa Cruz', 'Sra. Carmen Lopez', '+591 3 3365678', 'santacruz@drogueria.bo', '3er Anillo Externo', 'Santa Cruz', 'Distribución Regional', 1),
(10, 'Laboratorio Vita', 'Dr. Carlos Ardaya', '+591 3 3365901', 'vita@laboratorio.bo', 'Equipetrol Norte', 'Santa Cruz', 'Productos Naturales', 1);
SET IDENTITY_INSERT Proveedores OFF;
PRINT '✅ Proveedores insertados: 10';

-- =============================================
-- 4. PRODUCTOS (150 productos)
-- =============================================
SET IDENTITY_INSERT Productos ON;

-- ANALGÉSICOS (Categoría 1) - 15 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(1, 'ANA001', 'Paracetamol 500mg', 'Analgésico y antipirético', 1, 'Paracetamol', 'Caja x 10 tabletas', 8.50, 4.50, 0, 1),
(2, 'ANA002', 'Ibuprofeno 400mg', 'Antiinflamatorio analgésico', 1, 'Ibuprofeno', 'Caja x 20 tabletas', 15.00, 8.00, 0, 1),
(3, 'ANA003', 'Aspirina 100mg', 'Ácido acetilsalicílico', 1, 'ASA', 'Caja x 30 tabletas', 12.00, 6.50, 0, 1),
(4, 'ANA004', 'Dolex Forte 1g', 'Analgésico potente', 1, 'Paracetamol', 'Caja x 12 tabletas', 18.50, 10.00, 0, 1),
(5, 'ANA005', 'Termalgín 500mg', 'Para dolor y fiebre', 1, 'Paracetamol', 'Caja x 16 tabletas', 14.00, 7.50, 0, 1),
(6, 'ANA006', 'Naproxeno 500mg', 'Antiinflamatorio', 1, 'Naproxeno', 'Caja x 10 tabletas', 22.00, 12.00, 0, 1),
(7, 'ANA007', 'Diclofenaco 50mg', 'Antiinflamatorio potente', 1, 'Diclofenaco', 'Caja x 20 tabletas', 20.00, 11.00, 0, 1),
(8, 'ANA008', 'Ketoprofeno Gel', 'Antiinflamatorio tópico', 1, 'Ketoprofeno', 'Tubo 60g', 35.00, 19.00, 0, 1),
(9, 'ANA009', 'Meloxicam 15mg', 'Antiinflamatorio selectivo', 1, 'Meloxicam', 'Caja x 10 tabletas', 28.00, 15.50, 0, 1),
(10, 'ANA010', 'Piroxicam 20mg', 'Para dolor crónico', 1, 'Piroxicam', 'Caja x 15 tabletas', 32.00, 18.00, 0, 1),
(11, 'ANA011', 'Tramadol 50mg', 'Analgésico opioide', 1, 'Tramadol', 'Caja x 10 cápsulas', 45.00, 25.00, 1, 1),
(12, 'ANA012', 'Migral Forte', 'Para migraña', 1, 'Paracetamol+Cafeína', 'Caja x 12 tabletas', 25.00, 14.00, 0, 1),
(13, 'ANA013', 'Voltaren Emulgel', 'Gel antiinflamatorio', 1, 'Diclofenaco', 'Tubo 50g', 42.00, 23.00, 0, 1),
(14, 'ANA014', 'Flanax 550mg', 'Analgésico antiinflamatorio', 1, 'Naproxeno', 'Caja x 20 tabletas', 38.00, 21.00, 0, 1),
(15, 'ANA015', 'Cataflam 50mg', 'Antiinflamatorio rápido', 1, 'Diclofenaco', 'Caja x 20 tabletas', 35.00, 19.50, 0, 1);

-- ANTIBIÓTICOS (Categoría 2) - 12 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(16, 'ANT001', 'Amoxicilina 500mg', 'Antibiótico amplio espectro', 2, 'Amoxicilina', 'Caja x 21 cápsulas', 35.00, 19.00, 1, 1),
(17, 'ANT002', 'Azitromicina 500mg', 'Antibiótico macrólido', 2, 'Azitromicina', 'Caja x 6 tabletas', 48.00, 26.00, 1, 1),
(18, 'ANT003', 'Ciprofloxacino 500mg', 'Antibiótico quinolona', 2, 'Ciprofloxacino', 'Caja x 10 tabletas', 42.00, 23.00, 1, 1),
(19, 'ANT004', 'Amoxicilina+Clavulánico 875mg', 'Antibiótico potenciado', 2, 'Amoxicilina', 'Caja x 14 tabletas', 65.00, 36.00, 1, 1),
(20, 'ANT005', 'Cefalexina 500mg', 'Cefalosporina', 2, 'Cefalexina', 'Caja x 21 cápsulas', 45.00, 25.00, 1, 1),
(21, 'ANT006', 'Claritromicina 500mg', 'Para infecciones respiratorias', 2, 'Claritromicina', 'Caja x 14 tabletas', 72.00, 40.00, 1, 1),
(22, 'ANT007', 'Levofloxacino 500mg', 'Quinolona de tercera generación', 2, 'Levofloxacino', 'Caja x 7 tabletas', 58.00, 32.00, 1, 1),
(23, 'ANT008', 'Trimetoprima+Sulfametoxazol', 'Antibiótico combinado', 2, 'TMP+SMX', 'Caja x 20 tabletas', 28.00, 16.00, 1, 1),
(24, 'ANT009', 'Doxiciclina 100mg', 'Tetraciclina', 2, 'Doxiciclina', 'Caja x 10 cápsulas', 32.00, 18.00, 1, 1),
(25, 'ANT010', 'Metronidazol 500mg', 'Antiparasitario', 2, 'Metronidazol', 'Caja x 20 tabletas', 25.00, 14.00, 1, 1),
(26, 'ANT011', 'Ceftriaxona 1g', 'Cefalosporina inyectable', 2, 'Ceftriaxona', 'Ampolla', 15.00, 8.50, 1, 1),
(27, 'ANT012', 'Eritromicina 500mg', 'Macrólido clásico', 2, 'Eritromicina', 'Caja x 16 tabletas', 38.00, 21.00, 1, 1);

-- ANTIGRIPALES (Categoría 3) - 12 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(28, 'GRI001', 'Antigripal Max', 'Paracetamol + Fenilefrina', 3, 'Multicomponente', 'Caja x 12 tabletas', 28.00, 15.50, 0, 1),
(29, 'GRI002', 'Tabcin Día/Noche', 'Tratamiento completo', 3, 'Multicomponente', 'Caja x 12 tabletas', 35.00, 19.00, 0, 1),
(30, 'GRI003', 'Desenfriol-D', 'Con descongestivo', 3, 'Paracetamol+Fenilefrina', 'Caja x 16 cápsulas', 32.00, 17.50, 0, 1),
(31, 'GRI004', 'Vick Vaporub 50g', 'Ungüento descongestionante', 3, 'Alcanfor+Mentol', 'Pote 50g', 22.00, 12.50, 0, 1),
(32, 'GRI005', 'Jarabe Tukol', 'Jarabe para tos', 3, 'Dextrometorfano', 'Frasco 120ml', 38.00, 21.00, 0, 1),
(33, 'GRI006', 'Jarabe Broncolin', 'Expectorante natural', 3, 'Extractos naturales', 'Frasco 240ml', 32.00, 18.00, 0, 1),
(34, 'GRI007', 'Ambroxol Jarabe', 'Mucolítico', 3, 'Ambroxol', 'Frasco 120ml', 28.00, 16.00, 0, 1),
(35, 'GRI008', 'Loratadina 10mg', 'Antihistamínico', 3, 'Loratadina', 'Caja x 10 tabletas', 18.00, 10.00, 0, 1),
(36, 'GRI009', 'Clorfenamina 4mg', 'Antialérgico clásico', 3, 'Clorfenamina', 'Caja x 20 tabletas', 12.00, 7.00, 0, 1),
(37, 'GRI010', 'Nastizol Spray Nasal', 'Descongestivo nasal', 3, 'Oximetazolina', 'Frasco 15ml', 25.00, 14.00, 0, 1),
(38, 'GRI011', 'Pastillas Strepsils', 'Para dolor de garganta', 3, 'Amilmetacresol', 'Caja x 24 pastillas', 22.00, 12.50, 0, 1),
(39, 'GRI012', 'Jarabe Sinecod', 'Antitusivo', 3, 'Butamirato', 'Frasco 100ml', 42.00, 23.00, 0, 1);

-- DIGESTIVOS (Categoría 4) - 12 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(40, 'DIG001', 'Omeprazol 20mg', 'Protector gástrico', 4, 'Omeprazol', 'Caja x 14 cápsulas', 32.00, 18.00, 0, 1),
(41, 'DIG002', 'Ranitidina 150mg', 'Antiácido', 4, 'Ranitidina', 'Caja x 20 tabletas', 28.00, 16.00, 0, 1),
(42, 'DIG003', 'Sal de Andrews', 'Antiácido efervescente', 4, 'Bicarbonato', 'Frasco 150g', 18.00, 10.50, 0, 1),
(43, 'DIG004', 'Pepto Bismol', 'Para diarrea y malestar', 4, 'Subsalicilato de bismuto', 'Frasco 240ml', 35.00, 19.50, 0, 1),
(44, 'DIG005', 'Loperamida 2mg', 'Antidiarreico', 4, 'Loperamida', 'Caja x 6 cápsulas', 22.00, 12.50, 0, 1),
(45, 'DIG006', 'Sales de Rehidratación', 'Suero oral', 4, 'Electrolitos', 'Sobre x 4', 8.50, 5.00, 0, 1),
(46, 'DIG007', 'Esomeprazol 40mg', 'Protector gástrico potente', 4, 'Esomeprazol', 'Caja x 14 cápsulas', 48.00, 27.00, 0, 1),
(47, 'DIG008', 'Probióticos Enterogermina', 'Flora intestinal', 4, 'Lactobacilos', 'Caja x 10 frascos', 55.00, 31.00, 0, 1),
(48, 'DIG009', 'Butilhioscina 10mg', 'Antiespasmódico', 4, 'Butilhioscina', 'Caja x 20 tabletas', 25.00, 14.50, 0, 1),
(49, 'DIG010', 'Pancreatina', 'Enzimas digestivas', 4, 'Pancreatina', 'Caja x 30 tabletas', 42.00, 24.00, 0, 1),
(50, 'DIG011', 'Metoclopramida 10mg', 'Antiemético', 4, 'Metoclopramida', 'Caja x 20 tabletas', 18.00, 10.50, 0, 1),
(51, 'DIG012', 'Almax Masticable', 'Antiácido', 4, 'Almagato', 'Caja x 30 tabletas', 28.00, 16.00, 0, 1);

-- VITAMINAS (Categoría 5) - 15 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(52, 'VIT001', 'Vitamina C 1000mg', 'Refuerzo inmunológico', 5, 'Ácido Ascórbico', 'Caja x 30 tabletas', 28.00, 16.00, 0, 1),
(53, 'VIT002', 'Complejo B Forte', 'Vitaminas del grupo B', 5, 'Complejo B', 'Caja x 30 tabletas', 25.00, 14.50, 0, 1),
(54, 'VIT003', 'Vitamina D3 2000UI', 'Salud ósea', 5, 'Colecalciferol', 'Caja x 30 cápsulas', 32.00, 18.50, 0, 1),
(55, 'VIT004', 'Multivitamínico Centrum', 'Completo A-Z', 5, 'Multivitamínico', 'Frasco x 60 tabletas', 85.00, 48.00, 0, 1),
(56, 'VIT005', 'Zinc 50mg', 'Refuerzo inmune', 5, 'Sulfato de Zinc', 'Caja x 30 tabletas', 22.00, 13.00, 0, 1),
(57, 'VIT006', 'Calcio+Vitamina D', 'Salud ósea', 5, 'Calcio', 'Caja x 60 tabletas', 38.00, 22.00, 0, 1),
(58, 'VIT007', 'Hierro 300mg', 'Para anemia', 5, 'Sulfato ferroso', 'Caja x 30 tabletas', 25.00, 14.50, 0, 1),
(59, 'VIT008', 'Ácido Fólico 5mg', 'Para embarazo', 5, 'Ácido Fólico', 'Caja x 30 tabletas', 15.00, 9.00, 0, 1),
(60, 'VIT009', 'Omega 3 1000mg', 'Salud cardiovascular', 5, 'Omega 3', 'Frasco x 60 cápsulas', 65.00, 37.00, 0, 1),
(61, 'VIT010', 'Vitamina E 400UI', 'Antioxidante', 5, 'Tocoferol', 'Caja x 30 cápsulas', 35.00, 20.00, 0, 1),
(62, 'VIT011', 'Multivitamínico Infantil', 'Para niños', 5, 'Multivitamínico', 'Frasco 120ml', 42.00, 24.00, 0, 1),
(63, 'VIT012', 'Magnesio 500mg', 'Para calambres', 5, 'Magnesio', 'Caja x 30 tabletas', 28.00, 16.50, 0, 1),
(64, 'VIT013', 'Biotina 5000mcg', 'Cabello y uñas', 5, 'Biotina', 'Caja x 60 cápsulas', 48.00, 27.50, 0, 1),
(65, 'VIT014', 'Vitamina B12 1000mcg', 'Energía y sistema nervioso', 5, 'Cianocobalamina', 'Caja x 30 tabletas', 32.00, 18.50, 0, 1),
(66, 'VIT015', 'Colágeno Hidrolizado', 'Piel y articulaciones', 5, 'Colágeno', 'Frasco 300g', 95.00, 54.00, 0, 1);

-- CUIDADO PERSONAL (Categoría 6) - 15 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(67, 'PER001', 'Shampoo Head & Shoulders', 'Anticaspa', 6, 'Piritionato de zinc', 'Frasco 400ml', 38.00, 22.00, 0, 1),
(68, 'PER002', 'Jabón Dove', 'Hidratante', 6, 'Humectantes', 'Barra 90g', 12.00, 7.50, 0, 1),
(69, 'PER003', 'Desodorante Rexona', 'Antitranspirante', 6, 'Sales de aluminio', 'Roll-on 50ml', 18.00, 11.00, 0, 1),
(70, 'PER004', 'Pasta Dental Colgate Total', 'Triple acción', 6, 'Flúor', 'Tubo 150g', 15.00, 9.50, 0, 1),
(71, 'PER005', 'Enjuague Bucal Listerine', 'Protección total', 6, 'Mentol', 'Frasco 500ml', 32.00, 19.00, 0, 1),
(72, 'PER006', 'Crema Dental Sensodyne', 'Dientes sensibles', 6, 'Nitrato de potasio', 'Tubo 100g', 28.00, 17.00, 0, 1),
(73, 'PER007', 'Gel de Baño Nivea', 'Hidratante', 6, 'Humectantes', 'Frasco 500ml', 35.00, 21.00, 0, 1),
(74, 'PER008', 'Desodorante Axe', 'Fragancia duradera', 6, 'Sales de aluminio', 'Spray 150ml', 25.00, 15.50, 0, 1),
(75, 'PER009', 'Shampoo Pantene', 'Restauración', 6, 'Pro-vitamina B5', 'Frasco 400ml', 42.00, 25.00, 0, 1),
(76, 'PER010', 'Jabón Líquido Palmolive', 'Antibacterial', 6, 'Triclosan', 'Frasco 300ml', 22.00, 13.50, 0, 1),
(77, 'PER011', 'Talco para Pies Mexsana', 'Antihongos', 6, 'Óxido de zinc', 'Frasco 90g', 18.00, 11.00, 0, 1),
(78, 'PER012', 'Crema de Manos Neutrogena', 'Hidratación profunda', 6, 'Glicerina', 'Tubo 75ml', 35.00, 21.00, 0, 1),
(79, 'PER013', 'Papel Higiénico Elite', 'Triple hoja', 6, 'Celulosa', 'Paquete x 4 rollos', 15.00, 9.50, 0, 1),
(80, 'PER014', 'Toallas Femeninas Kotex', 'Con alas', 6, 'Algodón', 'Paquete x 10', 18.00, 11.50, 0, 1),
(81, 'PER015', 'Preservativos Durex', 'Protección', 6, 'Látex', 'Caja x 3', 22.00, 13.50, 0, 1);

-- CUIDADO INFANTIL (Categoría 7) - 12 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(82, 'INF001', 'Pañales Pampers RN', 'Recién nacido', 7, 'Algodón', 'Paquete x 20', 45.00, 27.00, 0, 1),
(83, 'INF002', 'Pañales Huggies M', 'Talla mediana', 7, 'Algodón', 'Paquete x 30', 58.00, 35.00, 0, 1),
(84, 'INF003', 'Leche NAN 1', 'Fórmula infantil 0-6 meses', 7, 'Proteínas', 'Lata 800g', 125.00, 75.00, 0, 1),
(85, 'INF004', 'Leche Similac 2', 'Fórmula 6-12 meses', 7, 'Proteínas', 'Lata 850g', 135.00, 82.00, 0, 1),
(86, 'INF005', 'Toallitas Húmedas Pampers', 'Sin alcohol', 7, 'Aloe vera', 'Paquete x 80', 28.00, 17.00, 0, 1),
(87, 'INF006', 'Talco Johnsons Baby', 'Para bebé', 7, 'Almidón', 'Frasco 200g', 22.00, 13.50, 0, 1),
(88, 'INF007', 'Shampoo Johnsons Baby', 'Sin lágrimas', 7, 'Suave', 'Frasco 400ml', 32.00, 19.50, 0, 1),
(89, 'INF008', 'Crema Antipañalitis Desitin', 'Protección', 7, 'Óxido de zinc', 'Tubo 113g', 42.00, 25.50, 0, 1),
(90, 'INF009', 'Termómetro Digital', 'Para bebé', 7, 'Digital', 'Unidad', 35.00, 21.00, 0, 1),
(91, 'INF010', 'Papilla Nestum Arroz', 'Desde 6 meses', 7, 'Cereal', 'Caja 250g', 28.00, 17.00, 0, 1),
(92, 'INF011', 'Biberón Avent', '260ml anticólicos', 7, 'Plástico', 'Unidad', 55.00, 33.00, 0, 1),
(93, 'INF012', 'Chupón Nuk', 'Ortodóntico', 7, 'Silicona', 'Unidad', 18.00, 11.00, 0, 1);

-- PRIMEROS AUXILIOS (Categoría 8) - 12 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(94, 'AUX001', 'Alcohol 70°', 'Antiséptico', 8, 'Alcohol etílico', 'Frasco 500ml', 15.00, 9.00, 0, 1),
(95, 'AUX002', 'Agua Oxigenada', 'Desinfectante', 8, 'Peróxido de hidrógeno', 'Frasco 500ml', 12.00, 7.50, 0, 1),
(96, 'AUX003', 'Curitas Band-Aid', 'Adhesivas', 8, 'Algodón', 'Caja x 20', 8.50, 5.50, 0, 1),
(97, 'AUX004', 'Gasas Estériles', '10x10cm', 8, 'Algodón', 'Sobre x 5', 6.00, 3.50, 0, 1),
(98, 'AUX005', 'Venda Elástica', '10cm x 5m', 8, 'Tejido elástico', 'Rollo', 12.00, 7.50, 0, 1),
(99, 'AUX006', 'Termómetro Digital', 'Oral/Axilar', 8, 'Digital', 'Unidad', 38.00, 23.00, 0, 1),
(100, 'AUX007', 'Esparadrapo Micropore', 'Hipoalergénico', 8, 'Adhesivo', 'Rollo 2.5cm', 8.00, 5.00, 0, 1),
(101, 'AUX008', 'Algodón 100g', 'Estéril', 8, 'Algodón', 'Bolsa', 10.00, 6.50, 0, 1),
(102, 'AUX009', 'Tijera Quirúrgica', 'Punta roma', 8, 'Acero inoxidable', 'Unidad', 25.00, 15.50, 0, 1),
(103, 'AUX010', 'Guantes Descartables', 'Talla M', 8, 'Látex', 'Caja x 50', 35.00, 21.50, 0, 1),
(104, 'AUX011', 'Yodopovidona 10%', 'Antiséptico', 8, 'Yodo', 'Frasco 120ml', 18.00, 11.00, 0, 1),
(105, 'AUX012', 'Suero Fisiológico', '0.9%', 8, 'Cloruro de sodio', 'Frasco 500ml', 8.00, 5.00, 0, 1);

-- DERMATOLÓGICOS (Categoría 9) - 12 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(106, 'DER001', 'Protector Solar FPS 50', 'Muy alta protección', 9, 'Filtros UV', 'Frasco 120ml', 75.00, 45.00, 0, 1),
(107, 'DER002', 'Crema Hidratante Nivea', 'Piel seca', 9, 'Glicerina', 'Lata 200ml', 38.00, 23.00, 0, 1),
(108, 'DER003', 'Clotrimazol Crema 1%', 'Antimicótico', 9, 'Clotrimazol', 'Tubo 20g', 25.00, 15.00, 0, 1),
(109, 'DER004', 'Betametasona Crema', 'Antiinflamatorio', 9, 'Betametasona', 'Tubo 30g', 32.00, 19.50, 1, 1),
(110, 'DER005', 'Cicatricure Gel', 'Cicatrización', 9, 'Centella asiática', 'Tubo 30g', 55.00, 33.00, 0, 1),
(111, 'DER006', 'Crema para Acné Benzac', 'Peróxido de benzoilo', 9, 'Peróxido benzoilo', 'Tubo 60g', 48.00, 29.00, 0, 1),
(112, 'DER007', 'Vaselina Pura', 'Hidratante', 9, 'Petrolato', 'Pote 100g', 15.00, 9.50, 0, 1),
(113, 'DER008', 'Loción Corporal Dove', 'Nutrición profunda', 9, 'Humectantes', 'Frasco 400ml', 42.00, 25.50, 0, 1),
(114, 'DER009', 'Ketoconazol Shampoo', 'Anticaspa medicado', 9, 'Ketoconazol', 'Frasco 120ml', 38.00, 23.00, 0, 1),
(115, 'DER010', 'Crema de Manos Neutrogena', 'Concentrada', 9, 'Glicerina', 'Tubo 56g', 32.00, 19.50, 0, 1),
(116, 'DER011', 'Ácido Salicílico', 'Para verrugas', 9, 'Ácido salicílico', 'Frasco 10ml', 22.00, 13.50, 0, 1),
(117, 'DER012', 'Vitamina E Crema', 'Antioxidante', 9, 'Tocoferol', 'Tubo 50g', 28.00, 17.00, 0, 1);

-- CARDIOVASCULARES (Categoría 10) - 12 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(118, 'CAR001', 'Enalapril 10mg', 'Antihipertensivo', 10, 'Enalapril', 'Caja x 30 tabletas', 28.00, 16.50, 1, 1),
(119, 'CAR002', 'Losartán 50mg', 'Presión arterial', 10, 'Losartán', 'Caja x 30 tabletas', 35.00, 21.00, 1, 1),
(120, 'CAR003', 'Atorvastatina 20mg', 'Colesterol', 10, 'Atorvastatina', 'Caja x 30 tabletas', 48.00, 29.00, 1, 1),
(121, 'CAR004', 'Metformina 850mg', 'Diabetes tipo 2', 10, 'Metformina', 'Caja x 60 tabletas', 32.00, 19.50, 1, 1),
(122, 'CAR005', 'Aspirina Protect 100mg', 'Cardioprotector', 10, 'ASA', 'Caja x 30 tabletas', 38.00, 23.00, 1, 1),
(123, 'CAR006', 'Amlodipino 5mg', 'Antihipertensivo', 10, 'Amlodipino', 'Caja x 30 tabletas', 25.00, 15.00, 1, 1),
(124, 'CAR007', 'Carvedilol 6.25mg', 'Betabloqueador', 10, 'Carvedilol', 'Caja x 30 tabletas', 42.00, 25.50, 1, 1),
(125, 'CAR008', 'Glibenclamida 5mg', 'Diabetes', 10, 'Glibenclamida', 'Caja x 30 tabletas', 18.00, 11.00, 1, 1),
(126, 'CAR009', 'Simvastatina 20mg', 'Colesterol', 10, 'Simvastatina', 'Caja x 30 tabletas', 32.00, 19.50, 1, 1),
(127, 'CAR010', 'Hidroclorotiazida 25mg', 'Diurético', 10, 'Hidroclorotiazida', 'Caja x 30 tabletas', 22.00, 13.50, 1, 1),
(128, 'CAR011', 'Bisoprolol 5mg', 'Betabloqueador', 10, 'Bisoprolol', 'Caja x 30 tabletas', 38.00, 23.00, 1, 1),
(129, 'CAR012', 'Clopidogrel 75mg', 'Antiagregante', 10, 'Clopidogrel', 'Caja x 30 tabletas', 85.00, 51.00, 1, 1);

-- ANTIHISTAMÍNICOS (Categoría 11) - 10 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(130, 'HIS001', 'Loratadina 10mg', 'Antialérgico', 11, 'Loratadina', 'Caja x 10 tabletas', 18.00, 11.00, 0, 1),
(131, 'HIS002', 'Cetirizina 10mg', 'Antihistamínico', 11, 'Cetirizina', 'Caja x 10 tabletas', 22.00, 13.50, 0, 1),
(132, 'HIS003', 'Clorfeniramina 4mg', 'Antialérgico clásico', 11, 'Clorfeniramina', 'Caja x 20 tabletas', 15.00, 9.50, 0, 1),
(133, 'HIS004', 'Allegra 120mg', 'Antialérgico moderno', 11, 'Fexofenadina', 'Caja x 10 tabletas', 45.00, 27.00, 0, 1),
(134, 'HIS005', 'Ebastel 10mg', 'Antihistamínico potente', 11, 'Ebastina', 'Caja x 10 tabletas', 38.00, 23.00, 0, 1),
(135, 'HIS006', 'Desloratadina 5mg', 'Antialérgico de 3ra generación', 11, 'Desloratadina', 'Caja x 10 tabletas', 42.00, 25.50, 0, 1),
(136, 'HIS007', 'Difenhidramina 50mg', 'Antihistamínico sedante', 11, 'Difenhidramina', 'Caja x 20 cápsulas', 25.00, 15.50, 0, 1),
(137, 'HIS008', 'Montelukast 10mg', 'Asma y alergias', 11, 'Montelukast', 'Caja x 30 tabletas', 65.00, 39.00, 1, 1),
(138, 'HIS009', 'Budesonida Spray Nasal', 'Rinitis alérgica', 11, 'Budesonida', 'Frasco 120 dosis', 85.00, 51.00, 1, 1),
(139, 'HIS010', 'Ketotifeno Jarabe', 'Antialérgico pediátrico', 11, 'Ketotifeno', 'Frasco 120ml', 32.00, 19.50, 0, 1);

-- RESPIRATORIOS (Categoría 12) - 11 productos
INSERT INTO Productos (ID_Producto, Codigo_Producto, Nombre, Descripcion, ID_Categoria, Principio_Activo, Presentacion, Precio_Venta, Precio_Costo, Requiere_Receta, Activo) VALUES
(140, 'RES001', 'Salbutamol Inhalador', 'Broncodilatador', 12, 'Salbutamol', 'Inhalador 200 dosis', 95.00, 57.00, 1, 1),
(141, 'RES002', 'Budesonida Inhalador', 'Corticoide inhalado', 12, 'Budesonida', 'Inhalador 200 dosis', 135.00, 81.00, 1, 1),
(142, 'RES003', 'Ambroxol Jarabe', 'Mucolítico', 12, 'Ambroxol', 'Frasco 120ml', 28.00, 17.00, 0, 1),
(143, 'RES004', 'Carbocisteína Jarabe', 'Expectorante', 12, 'Carbocisteína', 'Frasco 120ml', 32.00, 19.50, 0, 1),
(144, 'RES005', 'Bromhexina Jarabe', 'Expectorante', 12, 'Bromhexina', 'Frasco 120ml', 25.00, 15.50, 0, 1),
(145, 'RES006', 'Ipratropio Spray', 'Broncodilatador', 12, 'Ipratropio', 'Inhalador', 75.00, 45.00, 1, 1),
(146, 'RES007', 'Beclometasona Inhalador', 'Antiinflamatorio', 12, 'Beclometasona', 'Inhalador 200 dosis', 85.00, 51.00, 1, 1),
(147, 'RES008', 'Teofilina 300mg', 'Broncodilatador oral', 12, 'Teofilina', 'Caja x 30 tabletas', 38.00, 23.00, 1, 1),
(148, 'RES009', 'N-Acetilcisteína 600mg', 'Mucolítico potente', 12, 'N-Acetilcisteína', 'Caja x 20 sobres', 55.00, 33.00, 0, 1),
(149, 'RES010', 'Guaifenesina Jarabe', 'Expectorante', 12, 'Guaifenesina', 'Frasco 120ml', 28.00, 17.00, 0, 1),
(150, 'RES011', 'Spacer para Inhalador', 'Cámara espaciadora', 12, 'Plástico', 'Unidad', 65.00, 39.00, 0, 1);

SET IDENTITY_INSERT Productos OFF;
PRINT '✅ Productos insertados: 150';

-- =============================================
-- 5. ALMACENES (Uno por sucursal)
-- =============================================
SET IDENTITY_INSERT Almacenes ON;
INSERT INTO Almacenes (ID_Almacen, ID_Sucursal, Nombre_Almacen, Capacidad_Maxima, Responsable, Activo) VALUES
(1, 1, 'Almacén Central Montero', 50000, 'Lic. Roberto Vargas', 1),
(2, 2, 'Almacén Norte Montero', 30000, 'Lic. Patricia Suárez', 1);
SET IDENTITY_INSERT Almacenes OFF;
PRINT '✅ Almacenes insertados: 2';

-- =============================================
-- 6. EMPLEADOS (20 empleados - 10 por sucursal)
-- =============================================
SET IDENTITY_INSERT Empleados ON;
INSERT INTO Empleados (ID_Empleado, Numero_Documento, Nombre, Cargo, ID_Sucursal, Telefono, Salario, Fecha_Contratacion, Turno, Activo) VALUES
-- Sucursal Centro (10 empleados)
(1, '5234567-1SC', 'Dr. Carlos Méndez Rojas', 'Farmacéutico', 1, '+591 72345671', 8500.00, '2020-04-01', 'Mañana', 1),
(2, '6234568-1SC', 'Lic. María López Paz', 'Farmacéutico', 1, '+591 72345672', 8000.00, '2020-06-15', 'Tarde', 1),
(3, '7234569-1SC', 'Juan Pérez García', 'Vendedor', 1, '+591 72345673', 4500.00, '2021-01-10', 'Mañana', 1),
(4, '8234570-1SC', 'Ana Martínez Silva', 'Vendedor', 1, '+591 72345674', 4500.00, '2021-03-20', 'Tarde', 1),
(5, '9234571-1SC', 'Pedro Rodríguez Vargas', 'Vendedor', 1, '+591 72345675', 4800.00, '2020-08-05', 'Noche', 1),
(6, '1234572-1SC', 'Laura Gómez Fernández', 'Vendedor', 1, '+591 72345676', 4500.00, '2022-01-15', 'Mañana', 1),
(7, '2234573-1SC', 'José Torres Mamani', 'Auxiliar', 1, '+591 72345677', 3500.00, '2021-05-10', 'Rotativo', 1),
(8, '3234574-1SC', 'Carmen Castro Quispe', 'Auxiliar', 1, '+591 72345678', 3500.00, '2022-02-20', 'Rotativo', 1),
(9, '4234575-1SC', 'Lic. Roberto Vargas Cruz', 'Gerente', 1, '+591 72345679', 12000.00, '2020-03-15', 'Mañana', 1),
(10, '5234576-1SC', 'Miguel Flores Chávez', 'Vendedor', 1, '+591 72345680', 4500.00, '2022-06-01', 'Tarde', 1),

-- Sucursal Norte (10 empleados)
(11, '6234577-1SC', 'Dra. Patricia Suárez Luna', 'Farmacéutico', 2, '+591 72345681', 8200.00, '2021-08-22', 'Mañana', 1),
(12, '7234578-1SC', 'Lic. Jorge Silva Ramos', 'Farmacéutico', 2, '+591 72345682', 7800.00, '2021-09-10', 'Tarde', 1),
(13, '8234579-1SC', 'Rosa Sánchez Medina', 'Vendedor', 2, '+591 72345683', 4500.00, '2021-10-05', 'Mañana', 1),
(14, '9234580-1SC', 'Diego Morales Ortiz', 'Vendedor', 2, '+591 72345684', 4500.00, '2021-11-15', 'Tarde', 1),
(15, '1234581-1SC', 'Elena Ruiz Herrera', 'Vendedor', 2, '+591 72345685', 4800.00, '2022-01-10', 'Noche', 1),
(16, '2234582-1SC', 'Fernando Castro Vega', 'Vendedor', 2, '+591 72345686', 4500.00, '2022-03-20', 'Mañana', 1),
(17, '3234583-1SC', 'Sofía Ramos Díaz', 'Auxiliar', 2, '+591 72345687', 3500.00, '2022-04-15', 'Rotativo', 1),
(18, '4234584-1SC', 'Andrés Chávez Pinto', 'Auxiliar', 2, '+591 72345688', 3500.00, '2022-05-10', 'Rotativo', 1),
(19, '5234585-1SC', 'Lic. Lucía Flores Mamani', 'Gerente', 2, '+591 72345689', 11000.00, '2021-08-22', 'Mañana', 1),
(20, '6234586-1SC', 'Javier Ríos Bustamante', 'Vendedor', 2, '+591 72345690', 4500.00, '2022-07-01', 'Tarde', 1);

SET IDENTITY_INSERT Empleados OFF;
PRINT '✅ Empleados insertados: 20';

-- =============================================
-- 7. GENERAR CLIENTES (3000 clientes)
-- =============================================
PRINT '⏳ Generando 3000 clientes...';

DECLARE @ClienteID INT = 1;
DECLARE @NombresBolivianos TABLE (Nombre NVARCHAR(50));
DECLARE @ApellidosBolivianos TABLE (Apellido NVARCHAR(50));

INSERT INTO @NombresBolivianos VALUES 
('Juan'),('María'),('Carlos'),('Ana'),('Pedro'),('Rosa'),('José'),('Carmen'),('Luis'),('Elena'),
('Miguel'),('Laura'),('Jorge'),('Patricia'),('Roberto'),('Isabel'),('Fernando'),('Sofía'),('Diego'),('Lucía'),
('Andrés'),('Gabriela'),('Ricardo'),('Valentina'),('Sergio'),('Carolina'),('Raúl'),('Natalia'),('Óscar'),('Adriana'),
('Héctor'),('Daniela'),('Mauricio'),('Verónica'),('Gustavo'),('Alejandra'),('Martín'),('Claudia'),('Fabián'),('Lorena'),
('Rodrigo'),('Mariana'),('Nicolás'),('Fernanda'),('Esteban'),('Victoria'),('Ramiro'),('Sandra'),('Álvaro'),('Paola');

INSERT INTO @ApellidosBolivianos VALUES
('Pérez'),('López'),('García'),('Martínez'),('Rodríguez'),('González'),('Fernández'),('Sánchez'),('Díaz'),('Torres'),
('Vargas'),('Ramos'),('Cruz'),('Flores'),('Chávez'),('Castro'),('Rojas'),('Morales'),('Silva'),('Ortiz'),
('Quispe'),('Mamani'),('Condori'),('Apaza'),('Pinto'),('Vega'),('Luna'),('Medina'),('Suárez'),('Herrera'),
('Mendoza'),('Gutiérrez'),('Paz'),('Ríos'),('Aguilar'),('Bustamante'),('Velasco'),('Arce'),('Durán'),('Molina');

SET IDENTITY_INSERT Clientes ON;

WHILE @ClienteID <= 3000
BEGIN
    INSERT INTO Clientes (
        ID_Cliente, 
        Numero_Documento, 
        Tipo_Documento,
        Nombre, 
        Email, 
        Telefono, 
        Fecha_Nacimiento, 
        Sexo, 
        Direccion,
        Ciudad,
        Fecha_Registro, 
        Fidelizado, 
        Historial_Alergias,
        Activo
    )
    SELECT 
        @ClienteID,
        CONCAT(CAST((1000000 + @ClienteID) AS VARCHAR), '-', CAST((ABS(CHECKSUM(NEWID())) % 10) AS VARCHAR), 'SC'),
        CASE WHEN @ClienteID % 10 = 0 THEN 'NIT' ELSE 'CI' END,
        CONCAT(
            (SELECT TOP 1 Nombre FROM @NombresBolivianos ORDER BY NEWID()),
            ' ',
            (SELECT TOP 1 Apellido FROM @ApellidosBolivianos ORDER BY NEWID()),
            ' ',
            (SELECT TOP 1 Apellido FROM @ApellidosBolivianos ORDER BY NEWID())
        ),
        CONCAT('cliente', @ClienteID, '@email.com'),
        CONCAT('+591 7', 2000000 + @ClienteID),
        DATEADD(YEAR, -(18 + (ABS(CHECKSUM(NEWID())) % 60)), '2005-01-01'),
        CASE WHEN @ClienteID % 2 = 0 THEN 'M' ELSE 'F' END,
        CONCAT('Calle ', (ABS(CHECKSUM(NEWID())) % 50 + 1), ' #', (ABS(CHECKSUM(NEWID())) % 500 + 1)),
        'Montero',
        DATEADD(DAY, -(ABS(CHECKSUM(NEWID())) % 1095), '2022-01-01'), -- Registrados durante 3 años
        CASE WHEN @ClienteID % 10 = 0 THEN 1 ELSE 0 END, -- 10% clientes fidelizados
        CASE WHEN @ClienteID % 20 = 0 THEN 'Penicilina' 
             WHEN @ClienteID % 25 = 0 THEN 'Aspirina'
             ELSE NULL END,
        1;
    
    SET @ClienteID = @ClienteID + 1;
END;

SET IDENTITY_INSERT Clientes OFF;
PRINT '✅ Clientes insertados: 3000';

-- =============================================
-- 8. GENERAR PRODUCTO_ALMACEN (Stock inicial)
-- =============================================
PRINT '⏳ Generando stock inicial en almacenes...';

DECLARE @ProdID INT = 1;
DECLARE @AlmacenID INT;
DECLARE @StockInicial INT;

SET IDENTITY_INSERT Producto_Almacen ON;
DECLARE @IDProdAlm INT = 1;

-- Poblar stock para ambos almacenes
WHILE @ProdID <= 150
BEGIN
    SET @AlmacenID = 1;
    WHILE @AlmacenID <= 2
    BEGIN
        -- Stock inicial variable según producto
        SET @StockInicial = CASE 
            -- Productos de alta rotación (Analgésicos, Antigripales)
            WHEN @ProdID <= 39 THEN (ABS(CHECKSUM(NEWID())) % 200 + 100)
            -- Productos de rotación media
            WHEN @ProdID <= 100 THEN (ABS(CHECKSUM(NEWID())) % 100 + 50)
            -- Productos de baja rotación
            ELSE (ABS(CHECKSUM(NEWID())) % 50 + 20)
        END;
        
        -- Ajustar stock para sucursal Norte (70% del Centro)
        IF @AlmacenID = 2
            SET @StockInicial = CAST(@StockInicial * 0.7 AS INT);
        
        INSERT INTO Producto_Almacen (
            ID_Producto_Almacen,
            ID_Producto, 
            ID_Almacen, 
            Stock_Actual, 
            Stock_Minimo, 
            Stock_Maximo,
            Ubicacion_Fisica,
            Lote,
            Fecha_Vencimiento,
            Fecha_Ultima_Actualizacion
        )
        VALUES (
            @IDProdAlm,
            @ProdID,
            @AlmacenID,
            @StockInicial,
            CASE WHEN @ProdID <= 39 THEN 30 ELSE 15 END,
            CASE WHEN @ProdID <= 39 THEN 300 ELSE 150 END,
            CONCAT('Estante-', ((@ProdID - 1) / 10 + 1), '-', CHAR(65 + ((@ProdID - 1) % 10))),
            CONCAT('LOTE-', YEAR(GETDATE()), '-', RIGHT('000' + CAST(@ProdID AS VARCHAR), 3)),
            DATEADD(MONTH, (ABS(CHECKSUM(NEWID())) % 24 + 12), GETDATE()),
            GETDATE()
        );
        
        SET @IDProdAlm = @IDProdAlm + 1;
        SET @AlmacenID = @AlmacenID + 1;
    END;
    SET @ProdID = @ProdID + 1;
END;

SET IDENTITY_INSERT Producto_Almacen OFF;
PRINT '✅ Producto_Almacen insertados: 300 (150 productos x 2 almacenes)';

-- =============================================
-- 9. GENERAR COMPRAS A PROVEEDORES (300 compras en 3 años)
-- =============================================
-- PRIMERO: Poblar tabla Compras

PRINT '⏳ Generando 300 compras a proveedores (2022-2024)...';

DECLARE @CompraID INT = 1;
DECLARE @FechaCompra DATETIME;
DECLARE @ProveedorID INT;
DECLARE @AlmID INT;
DECLARE @EmpID INT;
DECLARE @DetalleCompraID INT = 1;
DECLARE @NumProductosCompra INT;
DECLARE @ProductoIDCompra INT;

WHILE @CompraID <= 300
BEGIN
    -- Fecha aleatoria entre 2022-2024
    SET @FechaCompra = DATEADD(DAY, (ABS(CHECKSUM(NEWID())) % 1095), '2022-01-01');
    
    -- Proveedor y almacén aleatorios
    SET @ProveedorID = (ABS(CHECKSUM(NEWID())) % 10) + 1;
    SET @AlmID = (ABS(CHECKSUM(NEWID())) % 2) + 1;
    
    -- Empleado del almacén correspondiente
    SET @EmpID = CASE WHEN @AlmID = 1 THEN 9 ELSE 19 END; -- Gerentes
    
    -- ✅ Activar IDENTITY_INSERT solo para Compras
    SET IDENTITY_INSERT Compras ON;
    
    INSERT INTO Compras (
        ID_Compra,
        Numero_Compra,
        Fecha_Compra,
        ID_Proveedor,
        ID_Almacen,
        ID_Empleado,
        Subtotal,
        Impuesto,
        Total,
        Estado,
        Fecha_Entrega_Esperada,
        Fecha_Entrega_Real,
        Observaciones
    )
    VALUES (
        @CompraID,
        CONCAT('COMP-', YEAR(@FechaCompra), '-', RIGHT('0000' + CAST(@CompraID AS VARCHAR), 4)),
        @FechaCompra,
        @ProveedorID,
        @AlmID,
        @EmpID,
        0,
        0,
        0,
        'Recibida',
        DATEADD(DAY, 7, @FechaCompra),
        DATEADD(DAY, (ABS(CHECKSUM(NEWID())) % 10 + 3), @FechaCompra),
        'Compra regular'
    );
    
    -- ✅ Desactivar para Compras antes de usar Detalle_Compras
    SET IDENTITY_INSERT Compras OFF;
    
    -- Generar 3-8 productos por compra
    SET @NumProductosCompra = (ABS(CHECKSUM(NEWID())) % 6) + 3;
    DECLARE @ContadorProd INT = 0;
    
    WHILE @ContadorProd < @NumProductosCompra
    BEGIN
        SET @ProductoIDCompra = (ABS(CHECKSUM(NEWID())) % 150) + 1;
        
        -- Evitar duplicados en la misma compra
        IF NOT EXISTS (
            SELECT 1 FROM Detalle_Compras 
            WHERE ID_Compra = @CompraID AND ID_Producto = @ProductoIDCompra
        )
        BEGIN
            DECLARE @CantCompra INT = (ABS(CHECKSUM(NEWID())) % 100 + 20);
            DECLARE @PrecioCostoUnit DECIMAL(10,2);
            
            SELECT @PrecioCostoUnit = Precio_Costo FROM Productos WHERE ID_Producto = @ProductoIDCompra;
            
            -- ✅ Activar IDENTITY_INSERT solo para Detalle_Compras
            SET IDENTITY_INSERT Detalle_Compras ON;
            
            INSERT INTO Detalle_Compras (
                ID_Detalle_Compra,
                ID_Compra,
                ID_Producto,
                Cantidad_Pedida,
                Cantidad_Recibida,
                Precio_Costo_Unitario,
                Subtotal,
                Lote,
                Fecha_Vencimiento
            )
            VALUES (
                @DetalleCompraID,
                @CompraID,
                @ProductoIDCompra,
                @CantCompra,
                @CantCompra,
                @PrecioCostoUnit,
                @CantCompra * @PrecioCostoUnit,
                CONCAT('LOTE-', YEAR(@FechaCompra), '-', RIGHT('000' + CAST(@ProductoIDCompra AS VARCHAR), 3)),
                DATEADD(MONTH, (ABS(CHECKSUM(NEWID())) % 24 + 12), @FechaCompra)
            );
            
            -- ✅ Desactivar después de cada inserción
            SET IDENTITY_INSERT Detalle_Compras OFF;
            
            SET @DetalleCompraID = @DetalleCompraID + 1;
            SET @ContadorProd = @ContadorProd + 1;
        END;
    END;
    
    SET @CompraID = @CompraID + 1;
    
    -- Progreso cada 50 compras
    IF @CompraID % 50 = 0
        PRINT CONCAT('  Compras generadas: ', @CompraID, '/300');
END;

PRINT '✅ Compras insertadas: 300 con detalles';
GO

-- =============================================
-- 10. GENERAR VENTAS (200,000 ventas en 3 años)
-- =============================================
PRINT '⏳ Generando 200,000 ventas con patrón estacional (2022-2024)...';

SET IDENTITY_INSERT Ventas ON;
SET IDENTITY_INSERT Detalle_Ventas OFF; -- Se generará automáticamente

DECLARE @VentaID INT = 1;
DECLARE @FechaVenta DATETIME;
DECLARE @SucursalID INT;
DECLARE @ClienteID_Venta INT;
DECLARE @EmpleadoID_Venta INT;
DECLARE @NumProductosVenta INT;
DECLARE @Mes INT;
DECLARE @FactorEstacional FLOAT;

-- Deshabilitar triggers temporalmente para mejor performance
---ALTER TABLE Detalle_Ventas DISABLE TRIGGER TRG_ActualizarStock_Venta;
---ALTER TABLE Detalle_Ventas DISABLE TRIGGER TRG_CalcularTotal_Venta;

WHILE @VentaID <= 200000
BEGIN
    -- Fecha aleatoria entre 2022-2024
    SET @FechaVenta = DATEADD(MINUTE, 
        (ABS(CHECKSUM(NEWID())) % 1576800), -- Minutos en 3 años
        '2022-01-01 08:00:00'
    );
    
    -- Solo horario comercial (8:00 - 20:00)
    IF DATEPART(HOUR, @FechaVenta) < 8
        SET @FechaVenta = DATEADD(HOUR, 8 - DATEPART(HOUR, @FechaVenta), @FechaVenta);
    IF DATEPART(HOUR, @FechaVenta) > 20
        SET @FechaVenta = DATEADD(HOUR, 20 - DATEPART(HOUR, @FechaVenta), @FechaVenta);
    
    SET @Mes = MONTH(@FechaVenta);
    
    -- Factor estacional (CLAVE PARA TU ANÁLISIS)
    -- Mayo-Agosto (Invierno - temporada gripe): ALTA demanda
    -- Diciembre-Febrero (Verano): Demanda media-alta
    -- Resto: Demanda normal
    SET @FactorEstacional = CASE 
        WHEN @Mes IN (5, 6, 7, 8) THEN 1.4  -- Invierno (+40%)
        WHEN @Mes IN (12, 1, 2) THEN 1.2    -- Verano (+20%)
        WHEN @Mes IN (9, 10, 11) THEN 1.15  -- Primavera (+15% alergias)
        ELSE 1.0                             -- Normal
    END;
    
    -- Decidir si generar venta según factor estacional
    IF (ABS(CHECKSUM(NEWID())) % 100) < (@FactorEstacional * 70)
    BEGIN
        -- Distribución 60-40 entre sucursales (Centro más ventas)
        SET @SucursalID = CASE WHEN (ABS(CHECKSUM(NEWID())) % 10) < 6 THEN 1 ELSE 2 END;
        
        -- 70% con cliente registrado, 30% sin cliente
        SET @ClienteID_Venta = CASE 
            WHEN (ABS(CHECKSUM(NEWID())) % 10) < 7 
            THEN (ABS(CHECKSUM(NEWID())) % 3000) + 1 
            ELSE NULL 
        END;
        
        -- Empleado de la sucursal correspondiente
        SET @EmpleadoID_Venta = CASE 
            WHEN @SucursalID = 1 THEN (ABS(CHECKSUM(NEWID())) % 7) + 3  -- IDs 3-9 (vendedores Centro)
            ELSE (ABS(CHECKSUM(NEWID())) % 7) + 13                       -- IDs 13-19 (vendedores Norte)
        END;
        
        INSERT INTO Ventas (
            ID_Venta,
            Numero_Venta,
            Fecha_Venta,
            ID_Cliente,
            ID_Sucursal,
            ID_Empleado,
            Subtotal,
            Descuento,
            Total,
            Tipo_Pago,
            Estado,
            Observaciones
        )
        VALUES (
            @VentaID,
            CONCAT('V-', YEAR(@FechaVenta), '-', RIGHT('000000' + CAST(@VentaID AS VARCHAR), 6)),
            @FechaVenta,
            @ClienteID_Venta,
            @SucursalID,
            @EmpleadoID_Venta,
            0, -- Se calculará después
            CASE WHEN (ABS(CHECKSUM(NEWID())) % 10) < 2 THEN (ABS(CHECKSUM(NEWID())) % 10 + 5) ELSE 0 END,
            0,
            CASE 
                WHEN (ABS(CHECKSUM(NEWID())) % 10) < 5 THEN 'Efectivo'
                WHEN (ABS(CHECKSUM(NEWID())) % 10) < 8 THEN 'Tarjeta'
                WHEN (ABS(CHECKSUM(NEWID())) % 10) < 9 THEN 'QR'
                ELSE 'Transferencia'
            END,
            'Completada',
            NULL
        );
        
        -- Generar detalle de venta (1-4 productos por venta)
        SET @NumProductosVenta = (ABS(CHECKSUM(NEWID())) % 4) + 1;
        DECLARE @ContProdVenta INT = 0;
        
        WHILE @ContProdVenta < @NumProductosVenta
        BEGIN
            DECLARE @ProductoID_Venta INT;
            DECLARE @CategoriaID_Sel INT;
            
            -- Seleccionar productos según estacionalidad
            IF @Mes IN (5, 6, 7, 8) -- Invierno: más Antigripales, Antibióticos, Respiratorios
            BEGIN
                DECLARE @RandCat INT = (ABS(CHECKSUM(NEWID())) % 10);
                SET @CategoriaID_Sel = CASE 
                    WHEN @RandCat < 4 THEN 3  -- 40% Antigripales
                    WHEN @RandCat < 6 THEN 2  -- 20% Antibióticos
                    WHEN @RandCat < 7 THEN 12 -- 10% Respiratorios
                    WHEN @RandCat < 8 THEN 5  -- 10% Vitaminas
                    ELSE 1                     -- 20% Analgésicos
                END;
            END
            ELSE IF @Mes IN (12, 1, 2) -- Verano: más Digestivos, Dermatológicos
            BEGIN
                SET @RandCat = (ABS(CHECKSUM(NEWID())) % 10);
                SET @CategoriaID_Sel = CASE 
                    WHEN @RandCat < 3 THEN 4  -- 30% Digestivos
                    WHEN @RandCat < 5 THEN 9  -- 20% Dermatológicos
                    WHEN @RandCat < 7 THEN 1  -- 20% Analgésicos
                    ELSE 6                     -- 30% Cuidado Personal
                END;
            END
            ELSE IF @Mes IN (9, 10, 11) -- Primavera: más Antihistamínicos
            BEGIN
                SET @RandCat = (ABS(CHECKSUM(NEWID())) % 10);
                SET @CategoriaID_Sel = CASE 
                    WHEN @RandCat < 3 THEN 11 -- 30% Antihistamínicos
                    WHEN @RandCat < 5 THEN 1  -- 20% Analgésicos
                    ELSE 5                     -- 50% Otras categorías
                END;
            END
            ELSE -- Resto del año: distribución normal
            BEGIN
                SET @CategoriaID_Sel = (ABS(CHECKSUM(NEWID())) % 12) + 1;
            END;
            
            -- Seleccionar producto de la categoría
            SELECT TOP 1 @ProductoID_Venta = ID_Producto 
            FROM Productos 
            WHERE ID_Categoria = @CategoriaID_Sel AND Activo = 1
            ORDER BY NEWID();
            
            -- Verificar que no esté duplicado en esta venta
            IF NOT EXISTS (
                SELECT 1 FROM Detalle_Ventas 
                WHERE ID_Venta = @VentaID AND ID_Producto = @ProductoID_Venta
            )
            BEGIN
                DECLARE @CantVenta INT = (ABS(CHECKSUM(NEWID())) % 3) + 1; -- 1-3 unidades
                DECLARE @PrecioVentaUnit DECIMAL(10,2);
                DECLARE @ProdAlmID INT;
                
                SELECT @PrecioVentaUnit = Precio_Venta FROM Productos WHERE ID_Producto = @ProductoID_Venta;
                
                -- Obtener ID_Producto_Almacen correspondiente
                SELECT TOP 1 @ProdAlmID = ID_Producto_Almacen 
                FROM Producto_Almacen 
                WHERE ID_Producto = @ProductoID_Venta 
                  AND ID_Almacen = @SucursalID
                  AND Stock_Actual > 0;
                
                IF @ProdAlmID IS NOT NULL
                BEGIN
                    INSERT INTO Detalle_Ventas (
                        ID_Venta,
                        ID_Producto,
                        ID_Producto_Almacen,
                        Cantidad,
                        Precio_Unitario,
                        Descuento_Producto,
                        Subtotal
                    )
                    VALUES (
                        @VentaID,
                        @ProductoID_Venta,
                        @ProdAlmID,
                        @CantVenta,
                        @PrecioVentaUnit,
                        0,
                        @CantVenta * @PrecioVentaUnit
                    );
                END;
                
                SET @ContProdVenta = @ContProdVenta + 1;
            END;
        END;
        
        -- Actualizar totales de la venta manualmente (triggers deshabilitados)
        DECLARE @SubtotalCalc DECIMAL(12,2);
        DECLARE @DescuentoVenta DECIMAL(10,2);
        
        SELECT @SubtotalCalc = SUM(Subtotal) FROM Detalle_Ventas WHERE ID_Venta = @VentaID;
        SELECT @DescuentoVenta = Descuento FROM Ventas WHERE ID_Venta = @VentaID;
        
        UPDATE Ventas 
        SET Subtotal = @SubtotalCalc,
            Total = @SubtotalCalc - @DescuentoVenta
        WHERE ID_Venta = @VentaID;
    END;
    
    SET @VentaID = @VentaID + 1;
    
    -- Progreso cada 10,000 ventas
    IF @VentaID % 10000 = 0
        PRINT CONCAT('  Ventas generadas: ', @VentaID, '/200000 (', CAST((@VentaID * 100.0 / 200000) AS DECIMAL(5,2)), '%)');
END;

SET IDENTITY_INSERT Ventas OFF;
PRINT '✅ Ventas generadas: 200,000 con detalle y patrón estacional';  

-- =============================================
-- RESUMEN FINAL
-- =============================================

SELECT 'Sucursales' AS Tabla, COUNT(*) AS Registros FROM Sucursales
UNION ALL SELECT 'Categorías', COUNT(*) FROM Categorias
UNION ALL SELECT 'Proveedores', COUNT(*) FROM Proveedores
UNION ALL SELECT 'Productos', COUNT(*) FROM Productos
UNION ALL SELECT 'Almacenes', COUNT(*) FROM Almacenes
UNION ALL SELECT 'Producto_Almacen', COUNT(*) FROM Producto_Almacen
UNION ALL SELECT 'Empleados', COUNT(*) FROM Empleados
UNION ALL SELECT 'Clientes', COUNT(*) FROM Clientes
UNION ALL SELECT 'Compras', COUNT(*) FROM Compras
UNION ALL SELECT 'Detalle_Compras', COUNT(*) FROM Detalle_Compras
UNION ALL SELECT 'Ventas', COUNT(*) FROM Ventas
UNION ALL SELECT 'Detalle_Ventas', COUNT(*) FROM Detalle_Ventas
ORDER BY Tabla;

BACKUP DATABASE FarmacorpOLTP
TO DISK = 'C:\Temp\FarmacorpOLTP_Full.bak'
WITH 
    FORMAT,
    NAME = 'FarmacorpOLTP-Full Database Backup',
    DESCRIPTION = 'Backup completo de FarmacorpOLTP',
    COMPRESSION,
    STATS = 10;



























































