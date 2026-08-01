-- CREAR BASE DE DATOS PARA EL DATA WAREHOUSE
CREATE DATABASE FarmacorpDW;

USE FarmacorpDW;

select COUNT(*) as Fact_Compras from Fact_Compras
select COUNT(*) as Fact_Ventas from Fact_Ventas
select COUNT(*) as Fact_Inventario_Diario from Fact_Inventario_Diario
select COUNT(*) as Dim_Tiempo from Dim_Tiempo
select COUNT(*) as Dim_Producto from Dim_Producto
select COUNT(*) as Dim_Cliente from Dim_Cliente
select COUNT(*) as Dim_Empleado from Dim_Empleado
select COUNT(*) as Dim_Sucursal from Dim_Sucursal
select COUNT(*) as Dim_Proveedor from Dim_Proveedor
select COUNT(*) as Dim_Categoria from Dim_Categoria


select * from Dim_Cliente

select * from Fact_Compras
select * from Fact_Ventas
select * from Fact_Inventario_Diario


-- =============================================
-- DIMENSIONES
-- =============================================

-- DIMENSIÓN TIEMPO (Granularidad: Día)
CREATE TABLE Dim_Tiempo (
    ID_Tiempo INT PRIMARY KEY,
    Fecha DATE,
    Anio INT,
    Trimestre INT,
    Mes INT,
    Mes_Nombre NVARCHAR(20),
    Semana_Anio INT,
    Dia_Mes INT,
    Dia_Semana INT,
    Dia_Nombre NVARCHAR(20),
    Es_Fin_Semana BIT,
    Es_Feriado BIT,
    Temporada NVARCHAR(20) -- Verano, Invierno, etc.
);

-- DIMENSIÓN PRODUCTO
CREATE TABLE Dim_Producto (
    ID_Producto_DW INT PRIMARY KEY IDENTITY(1,1),
    ID_Producto_OLTP INT,
    Codigo_Producto NVARCHAR(50),
    Nombre_Producto NVARCHAR(100),
    Descripcion NVARCHAR(200),
    Categoria NVARCHAR(50),
    Principio_Activo NVARCHAR(100),
    Presentacion NVARCHAR(50),
    Requiere_Receta BIT,
    Precio_Venta_Actual DECIMAL(10,2),
    Precio_Costo_Actual DECIMAL(10,2),
    Margen_Actual DECIMAL(5,2),
    Estado NVARCHAR(20),
    Fecha_Inicio DATE,
    Fecha_Fin DATE,
    Es_Actual BIT
);

-- DIMENSIÓN CLIENTE
CREATE TABLE Dim_Cliente (
    ID_Cliente_DW INT PRIMARY KEY IDENTITY(1,1),
    ID_Cliente_OLTP INT,
    Numero_Documento NVARCHAR(20),
    Nombre_Cliente NVARCHAR(100),
    Tipo_Documento NVARCHAR(20),
    Sexo CHAR(1),
    Grupo_Edad NVARCHAR(20), -- Niño, Joven, Adulto, Adulto Mayor
    Ciudad NVARCHAR(50),
    Es_Fidelizado BIT,
    Categoria_Cliente NVARCHAR(20), -- Nuevo, Regular, VIP
    Fecha_Registro DATE,
    Estado NVARCHAR(20),
    Es_Actual BIT
);

-- DIMENSIÓN EMPLEADO
CREATE TABLE Dim_Empleado (
    ID_Empleado_DW INT PRIMARY KEY IDENTITY(1,1),
    ID_Empleado_OLTP INT,
    Numero_Documento NVARCHAR(20),
    Nombre_Empleado NVARCHAR(100),
    Cargo NVARCHAR(50),
    Turno NVARCHAR(20),
    Antiguedad_Categoria NVARCHAR(20), -- Nuevo, Junior, Senior
    ID_Sucursal INT,
    Estado NVARCHAR(20),
    Fecha_Inicio DATE,
    Fecha_Fin DATE,
    Es_Actual BIT
);

-- DIMENSIÓN SUCURSAL
CREATE TABLE Dim_Sucursal (
    ID_Sucursal_DW INT PRIMARY KEY IDENTITY(1,1),
    ID_Sucursal_OLTP INT,
    Nombre_Sucursal NVARCHAR(100),
    Direccion NVARCHAR(200),
    Zona NVARCHAR(50),
    Tamaño NVARCHAR(20),
    Telefono NVARCHAR(20),
    Fecha_Apertura DATE,
    Estado NVARCHAR(20),
    Es_Actual BIT
);

-- DIMENSIÓN PROVEEDOR
CREATE TABLE Dim_Proveedor (
    ID_Proveedor_DW INT PRIMARY KEY IDENTITY(1,1),
    ID_Proveedor_OLTP INT,
    Nombre_Proveedor NVARCHAR(100),
    Ciudad NVARCHAR(50),
    Especialidad NVARCHAR(50),
    Categoria_Proveedor NVARCHAR(20), -- Local, Nacional, Internacional
    Estado NVARCHAR(20),
    Es_Actual BIT
);

-- DIMENSIÓN CATEGORIA
CREATE TABLE Dim_Categoria (
    ID_Categoria_DW INT PRIMARY KEY IDENTITY(1,1),
    ID_Categoria_OLTP INT,
    Nombre_Categoria NVARCHAR(50),
    Descripcion NVARCHAR(200),
    Grupo_Categoria NVARCHAR(50) -- Medicamentos, Cuidado Personal, etc.
);

-- =============================================
-- TABLAS DE HECHOS
-- =============================================

-- FACT TABLE: VENTAS
CREATE TABLE Fact_Ventas (
    ID_Fact_Venta INT PRIMARY KEY IDENTITY(1,1),
    ID_Tiempo INT FOREIGN KEY REFERENCES Dim_Tiempo(ID_Tiempo),
    ID_Producto_DW INT FOREIGN KEY REFERENCES Dim_Producto(ID_Producto_DW),
    ID_Cliente_DW INT FOREIGN KEY REFERENCES Dim_Cliente(ID_Cliente_DW),
    ID_Empleado_DW INT FOREIGN KEY REFERENCES Dim_Empleado(ID_Empleado_DW),
    ID_Sucursal_DW INT FOREIGN KEY REFERENCES Dim_Sucursal(ID_Sucursal_DW),
    ID_Categoria_DW INT FOREIGN KEY REFERENCES Dim_Categoria(ID_Categoria_DW),
    
    -- Métricas
    Cantidad_Vendida INT,
    Precio_Unitario DECIMAL(10,2),
    Precio_Costo DECIMAL(10,2),
    Subtotal_Venta DECIMAL(12,2),
    Descuento_Aplicado DECIMAL(10,2),
    Total_Venta DECIMAL(12,2),
    Margen_Bruto DECIMAL(12,2),
    Porcentaje_Margen DECIMAL(5,2),
    
    -- Descriptivos
    Tipo_Pago NVARCHAR(20),
    Con_Receta BIT,
    Hora_Venta INT, -- 0-23
    Turno_Venta NVARCHAR(20)
);

-- FACT TABLE: COMPRAS
CREATE TABLE Fact_Compras (
    ID_Fact_Compra INT PRIMARY KEY IDENTITY(1,1),
    ID_Tiempo INT FOREIGN KEY REFERENCES Dim_Tiempo(ID_Tiempo),
    ID_Producto_DW INT FOREIGN KEY REFERENCES Dim_Producto(ID_Producto_DW),
    ID_Proveedor_DW INT FOREIGN KEY REFERENCES Dim_Proveedor(ID_Proveedor_DW),
    ID_Sucursal_DW INT FOREIGN KEY REFERENCES Dim_Sucursal(ID_Sucursal_DW),
    ID_Categoria_DW INT FOREIGN KEY REFERENCES Dim_Categoria(ID_Categoria_DW),
    
    -- Métricas
    Cantidad_Comprada INT,
    Precio_Costo_Unitario DECIMAL(10,2),
    Total_Compra DECIMAL(12,2),
    Dias_Entrega INT,
    
    -- Descriptivos
    Estado_Compra NVARCHAR(20),
    Cumplimiento_Tiempo BIT
);

-- FACT TABLE: INVENTARIO DIARIO (Snapshot)
CREATE TABLE Fact_Inventario_Diario (
    ID_Fact_Inventario INT PRIMARY KEY IDENTITY(1,1),
    ID_Tiempo INT FOREIGN KEY REFERENCES Dim_Tiempo(ID_Tiempo),
    ID_Producto_DW INT FOREIGN KEY REFERENCES Dim_Producto(ID_Producto_DW),
    ID_Sucursal_DW INT FOREIGN KEY REFERENCES Dim_Sucursal(ID_Sucursal_DW),
    ID_Categoria_DW INT FOREIGN KEY REFERENCES Dim_Categoria(ID_Categoria_DW),
    
    -- Métricas
    Stock_Inicial INT,
    Stock_Final INT,
    Stock_Minimo INT,
    Stock_Maximo INT,
    Unidades_Vendidas INT,
    Unidades_Compradas INT,
    Valor_Inventario DECIMAL(12,2),
    Dias_Inventario INT, -- Días que alcanza el stock
    
    -- Indicadores
    Estado_Stock NVARCHAR(20), -- Crítico, Bajo, Normal, Alto
    Productos_Proximos_Vencer INT,
    Productos_Vencidos INT
);

-- Tabla de control ETL
CREATE TABLE ETL_Control (
    ID_Control INT PRIMARY KEY IDENTITY(1,1),
    Tabla_Destino NVARCHAR(50),
    Fecha_Ultima_Carga DATETIME,
    Registros_Cargados INT,
    Estado NVARCHAR(20),
    Mensaje_Error NVARCHAR(500)
);


-------------------------ETL----------------------

-- =============================================
-- STORED PROCEDURES PARA ETL
-- =============================================

-- 1. CARGAR DIMENSIÓN TIEMPO (Ejecutar una sola vez)
CREATE PROCEDURE SP_Cargar_Dim_Tiempo
    @FechaInicio DATE = '2022-01-01',
    @FechaFin DATE = '2025-12-31'
AS
BEGIN
    DECLARE @FechaActual DATE = @FechaInicio;
    
    WHILE @FechaActual <= @FechaFin
    BEGIN
        INSERT INTO Dim_Tiempo (
            ID_Tiempo, Fecha, Anio, Trimestre, Mes, Mes_Nombre,
            Semana_Anio, Dia_Mes, Dia_Semana, Dia_Nombre,
            Es_Fin_Semana, Es_Feriado, Temporada
        )
        VALUES (
            CAST(FORMAT(@FechaActual, 'yyyyMMdd') AS INT),
            @FechaActual,
            YEAR(@FechaActual),
            DATEPART(QUARTER, @FechaActual),
            MONTH(@FechaActual),
            DATENAME(MONTH, @FechaActual),
            DATEPART(WEEK, @FechaActual),
            DAY(@FechaActual),
            DATEPART(WEEKDAY, @FechaActual),
            DATENAME(WEEKDAY, @FechaActual),
            CASE WHEN DATEPART(WEEKDAY, @FechaActual) IN (1,7) THEN 1 ELSE 0 END,
            0, -- Agregar lógica de feriados bolivianos
            CASE 
                WHEN MONTH(@FechaActual) IN (12,1,2) THEN 'Verano'
                WHEN MONTH(@FechaActual) IN (3,4,5) THEN 'Otoño'
                WHEN MONTH(@FechaActual) IN (6,7,8) THEN 'Invierno'
                ELSE 'Primavera'
            END
        );
        
        SET @FechaActual = DATEADD(DAY, 1, @FechaActual);
    END
END;
GO

-- 2. ETL PARA DIMENSIÓN PRODUCTO (SCD Tipo 2)
CREATE PROCEDURE SP_ETL_Dim_Producto
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Actualizar productos existentes que han cambiado
    UPDATE dp
    SET dp.Es_Actual = 0,
        dp.Fecha_Fin = GETDATE()
    FROM FarmacorpDW.dbo.Dim_Producto dp
    INNER JOIN FarmacorpOLTP.dbo.Productos p ON dp.ID_Producto_OLTP = p.ID_Producto
    INNER JOIN FarmacorpOLTP.dbo.Categorias c ON p.ID_Categoria = c.ID_Categoria
    WHERE dp.Es_Actual = 1
    AND (
        dp.Precio_Venta_Actual != p.Precio_Venta OR
        dp.Precio_Costo_Actual != p.Precio_Costo OR
        dp.Estado != CASE WHEN p.Activo = 1 THEN 'Activo' ELSE 'Inactivo' END
    );
    
    -- Insertar nuevos registros (productos nuevos o versiones actualizadas)
    INSERT INTO FarmacorpDW.dbo.Dim_Producto (
        ID_Producto_OLTP, Codigo_Producto, Nombre_Producto, Descripcion,
        Categoria, Principio_Activo, Presentacion, Requiere_Receta,
        Precio_Venta_Actual, Precio_Costo_Actual, Margen_Actual,
        Estado, Fecha_Inicio, Fecha_Fin, Es_Actual
    )
    SELECT 
        p.ID_Producto,
        p.Codigo_Producto,
        p.Nombre,
        p.Descripcion,
        c.Nombre,
        p.Principio_Activo,
        p.Presentacion,
        p.Requiere_Receta,
        p.Precio_Venta,
        p.Precio_Costo,
        CASE 
            WHEN p.Precio_Venta > 0 
            THEN ((p.Precio_Venta - p.Precio_Costo) / p.Precio_Venta) * 100
            ELSE 0 
        END,
        CASE WHEN p.Activo = 1 THEN 'Activo' ELSE 'Inactivo' END,
        GETDATE(),
        NULL,
        1
    FROM FarmacorpOLTP.dbo.Productos p
    INNER JOIN FarmacorpOLTP.dbo.Categorias c ON p.ID_Categoria = c.ID_Categoria
    WHERE NOT EXISTS (
        SELECT 1 FROM FarmacorpDW.dbo.Dim_Producto dp 
        WHERE dp.ID_Producto_OLTP = p.ID_Producto AND dp.Es_Actual = 1
    );
END;
GO

-- 3. ETL PARA FACT VENTAS (Carga Incremental)
CREATE PROCEDURE SP_ETL_Fact_Ventas
    @FechaCargaDesde DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Si no se especifica fecha, cargar desde la última carga
    IF @FechaCargaDesde IS NULL
    BEGIN
        SELECT @FechaCargaDesde = ISNULL(MAX(Fecha_Ultima_Carga), '2022-01-01')
        FROM ETL_Control
        WHERE Tabla_Destino = 'Fact_Ventas';
    END
    
    -- Insertar datos de ventas
    INSERT INTO FarmacorpDW.dbo.Fact_Ventas (
        ID_Tiempo, ID_Producto_DW, ID_Cliente_DW, ID_Empleado_DW,
        ID_Sucursal_DW, ID_Categoria_DW, Cantidad_Vendida,
        Precio_Unitario, Precio_Costo, Subtotal_Venta,
        Descuento_Aplicado, Total_Venta, Margen_Bruto,
        Porcentaje_Margen, Tipo_Pago, Con_Receta,
        Hora_Venta, Turno_Venta
    )
    SELECT 
        CAST(FORMAT(v.Fecha_Venta, 'yyyyMMdd') AS INT) as ID_Tiempo,
        dp.ID_Producto_DW,
        ISNULL(dc.ID_Cliente_DW, -1), -- Cliente genérico si es NULL
        de.ID_Empleado_DW,
        ds.ID_Sucursal_DW,
        dcat.ID_Categoria_DW,
        dv.Cantidad,
        dv.Precio_Unitario,
        p.Precio_Costo,
        dv.Subtotal,
        dv.Descuento_Producto,
        dv.Subtotal - dv.Descuento_Producto,
        (dv.Precio_Unitario - p.Precio_Costo) * dv.Cantidad,
        CASE 
            WHEN dv.Precio_Unitario > 0 
            THEN ((dv.Precio_Unitario - p.Precio_Costo) / dv.Precio_Unitario) * 100
            ELSE 0 
        END,
        v.Tipo_Pago,
        p.Requiere_Receta,
        DATEPART(HOUR, v.Fecha_Venta),
        CASE 
            WHEN DATEPART(HOUR, v.Fecha_Venta) BETWEEN 6 AND 13 THEN 'Mañana'
            WHEN DATEPART(HOUR, v.Fecha_Venta) BETWEEN 14 AND 20 THEN 'Tarde'
            ELSE 'Noche'
        END
    FROM FarmacorpOLTP.dbo.Ventas v
    INNER JOIN FarmacorpOLTP.dbo.Detalle_Ventas dv ON v.ID_Venta = dv.ID_Venta
    INNER JOIN FarmacorpOLTP.dbo.Productos p ON dv.ID_Producto = p.ID_Producto
    INNER JOIN FarmacorpOLTP.dbo.Categorias cat ON p.ID_Categoria = cat.ID_Categoria
    INNER JOIN FarmacorpDW.dbo.Dim_Producto dp ON p.ID_Producto = dp.ID_Producto_OLTP AND dp.Es_Actual = 1
    LEFT JOIN FarmacorpDW.dbo.Dim_Cliente dc ON v.ID_Cliente = dc.ID_Cliente_OLTP AND dc.Es_Actual = 1
    INNER JOIN FarmacorpDW.dbo.Dim_Empleado de ON v.ID_Empleado = de.ID_Empleado_OLTP AND de.Es_Actual = 1
    INNER JOIN FarmacorpDW.dbo.Dim_Sucursal ds ON v.ID_Sucursal = ds.ID_Sucursal_OLTP AND ds.Es_Actual = 1
    INNER JOIN FarmacorpDW.dbo.Dim_Categoria dcat ON cat.ID_Categoria = dcat.ID_Categoria_OLTP
    WHERE v.Fecha_Venta > @FechaCargaDesde
    AND v.Estado = 'Completada';
    
    -- Registrar control ETL
    INSERT INTO ETL_Control (Tabla_Destino, Fecha_Ultima_Carga, Registros_Cargados, Estado)
    VALUES ('Fact_Ventas', GETDATE(), @@ROWCOUNT, 'Exitoso');
END;
GO

-- 4. PROCEDIMIENTO MAESTRO ETL
CREATE PROCEDURE SP_ETL_Maestro
AS
BEGIN
    BEGIN TRY
        -- Cargar dimensiones
        EXEC SP_ETL_Dim_Producto;
        EXEC SP_ETL_Dim_Cliente;
        EXEC SP_ETL_Dim_Empleado;
        EXEC SP_ETL_Dim_Sucursal;
        EXEC SP_ETL_Dim_Proveedor;
        EXEC SP_ETL_Dim_Categoria;
        
        -- Cargar hechos
        EXEC SP_ETL_Fact_Ventas;
        EXEC SP_ETL_Fact_Compras;
        EXEC SP_ETL_Fact_Inventario;
        
        PRINT 'ETL completado exitosamente';
    END TRY
    BEGIN CATCH
        PRINT 'Error en ETL: ' + ERROR_MESSAGE();
        
        INSERT INTO ETL_Control (Tabla_Destino, Fecha_Ultima_Carga, Estado, Mensaje_Error)
        VALUES ('ERROR_GENERAL', GETDATE(), 'Error', ERROR_MESSAGE());
    END CATCH
END;

-------------------------------------------------------

USE FarmacorpDW;
GO

-- ============================================= 
-- 1. SP para Dim_Cliente
-- =============================================
CREATE PROCEDURE SP_ETL_Dim_Cliente
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Insertar clientes nuevos o actualizados
    INSERT INTO FarmacorpDW.dbo.Dim_Cliente (
        ID_Cliente_OLTP, Numero_Documento, Nombre_Cliente, Tipo_Documento,
        Sexo, Grupo_Edad, Ciudad, Es_Fidelizado, Categoria_Cliente,
        Fecha_Registro, Estado, Es_Actual
    )
    SELECT 
        c.ID_Cliente,
        c.Numero_Documento,
        c.Nombre,
        c.Tipo_Documento,
        c.Sexo,
        CASE 
            WHEN c.Fecha_Nacimiento IS NULL THEN 'No Especificado'
            WHEN DATEDIFF(YEAR, c.Fecha_Nacimiento, GETDATE()) < 18 THEN 'Menor'
            WHEN DATEDIFF(YEAR, c.Fecha_Nacimiento, GETDATE()) < 30 THEN 'Joven'
            WHEN DATEDIFF(YEAR, c.Fecha_Nacimiento, GETDATE()) < 60 THEN 'Adulto'
            ELSE 'Adulto Mayor'
        END as Grupo_Edad,
        c.Ciudad,
        c.Fidelizado,
        CASE 
            WHEN c.Fidelizado = 1 THEN 'VIP'
            WHEN c.Fecha_Registro > DATEADD(MONTH, -3, GETDATE()) THEN 'Nuevo'
            ELSE 'Regular'
        END as Categoria_Cliente,
        c.Fecha_Registro,
        CASE WHEN c.Activo = 1 THEN 'Activo' ELSE 'Inactivo' END,
        1
    FROM FarmacorpOLTP.dbo.Clientes c
    WHERE NOT EXISTS (
        SELECT 1 FROM FarmacorpDW.dbo.Dim_Cliente dc 
        WHERE dc.ID_Cliente_OLTP = c.ID_Cliente
    );
    
    PRINT 'Dim_Cliente cargada: ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' registros';
END;
GO

-- ============================================= 
-- 2. SP para Dim_Empleado
-- =============================================
CREATE PROCEDURE SP_ETL_Dim_Empleado
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO FarmacorpDW.dbo.Dim_Empleado (
        ID_Empleado_OLTP, Numero_Documento, Nombre_Empleado, Cargo,
        Turno, Antiguedad_Categoria, ID_Sucursal, Estado,
        Fecha_Inicio, Es_Actual
    )
    SELECT 
        e.ID_Empleado,
        e.Numero_Documento,
        e.Nombre,
        e.Cargo,
        e.Turno,
        CASE 
            WHEN e.Fecha_Contratacion IS NULL THEN 'No Especificado'
            WHEN DATEDIFF(YEAR, e.Fecha_Contratacion, GETDATE()) < 1 THEN 'Nuevo'
            WHEN DATEDIFF(YEAR, e.Fecha_Contratacion, GETDATE()) < 3 THEN 'Junior'
            ELSE 'Senior'
        END as Antiguedad,
        e.ID_Sucursal,
        CASE WHEN e.Activo = 1 THEN 'Activo' ELSE 'Inactivo' END,
        GETDATE(),
        1
    FROM FarmacorpOLTP.dbo.Empleados e
    WHERE NOT EXISTS (
        SELECT 1 FROM FarmacorpDW.dbo.Dim_Empleado de 
        WHERE de.ID_Empleado_OLTP = e.ID_Empleado
    );
    
    PRINT 'Dim_Empleado cargada: ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' registros';
END;
GO

-- ============================================= 
-- 3. SP para Dim_Sucursal
-- =============================================
CREATE PROCEDURE SP_ETL_Dim_Sucursal
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO FarmacorpDW.dbo.Dim_Sucursal (
        ID_Sucursal_OLTP, Nombre_Sucursal, Direccion, Zona,
        Tamaño, Telefono, Fecha_Apertura, Estado, Es_Actual
    )
    SELECT 
        s.ID_Sucursal,
        s.Nombre,
        s.Direccion,
        s.Zona,
        s.Tamaño,
        s.Telefono,
        s.Fecha_Apertura,
        CASE WHEN s.Activa = 1 THEN 'Activa' ELSE 'Inactiva' END,
        1
    FROM FarmacorpOLTP.dbo.Sucursales s
    WHERE NOT EXISTS (
        SELECT 1 FROM FarmacorpDW.dbo.Dim_Sucursal ds 
        WHERE ds.ID_Sucursal_OLTP = s.ID_Sucursal
    );
    
    PRINT 'Dim_Sucursal cargada: ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' registros';
END;
GO

-- ============================================= 
-- 4. SP para Dim_Proveedor
-- =============================================
CREATE PROCEDURE SP_ETL_Dim_Proveedor
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO FarmacorpDW.dbo.Dim_Proveedor (
        ID_Proveedor_OLTP, Nombre_Proveedor, Ciudad, Especialidad,
        Categoria_Proveedor, Estado, Es_Actual
    )
    SELECT 
        p.ID_Proveedor,
        p.Nombre,
        p.Ciudad,
        p.Especialidad,
        CASE 
            WHEN p.Ciudad IN ('Montero', 'Santa Cruz') THEN 'Local'
            WHEN p.Ciudad IN ('La Paz', 'Cochabamba', 'Tarija', 'Sucre', 'Oruro', 'Potosí', 'Trinidad', 'Cobija') THEN 'Nacional'
            ELSE 'Internacional'
        END,
        CASE WHEN p.Activo = 1 THEN 'Activo' ELSE 'Inactivo' END,
        1
    FROM FarmacorpOLTP.dbo.Proveedores p
    WHERE NOT EXISTS (
        SELECT 1 FROM FarmacorpDW.dbo.Dim_Proveedor dp 
        WHERE dp.ID_Proveedor_OLTP = p.ID_Proveedor
    );
    
    PRINT 'Dim_Proveedor cargada: ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' registros';
END;
GO

-- ============================================= 
-- 5. SP para Dim_Categoria
-- =============================================
CREATE PROCEDURE SP_ETL_Dim_Categoria
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO FarmacorpDW.dbo.Dim_Categoria (
        ID_Categoria_OLTP, Nombre_Categoria, Descripcion, Grupo_Categoria
    )
    SELECT 
        c.ID_Categoria,
        c.Nombre,
        c.Descripcion,
        CASE 
            WHEN c.Nombre LIKE '%Medicamento%' OR c.Nombre LIKE '%Antibio%' OR c.Nombre LIKE '%Analg%' THEN 'Medicamentos'
            WHEN c.Nombre LIKE '%Vitamin%' OR c.Nombre LIKE '%Suplement%' THEN 'Vitaminas y Suplementos'
            WHEN c.Nombre LIKE '%Cuidado%' OR c.Nombre LIKE '%Higiene%' OR c.Nombre LIKE '%Cosmét%' THEN 'Cuidado Personal'
            WHEN c.Nombre LIKE '%Beb%' OR c.Nombre LIKE '%Infant%' THEN 'Bebés'
            ELSE 'Otros'
        END
    FROM FarmacorpOLTP.dbo.Categorias c
    WHERE NOT EXISTS (
        SELECT 1 FROM FarmacorpDW.dbo.Dim_Categoria dc 
        WHERE dc.ID_Categoria_OLTP = c.ID_Categoria
    );
    
    PRINT 'Dim_Categoria cargada: ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' registros';
END;
GO

------------------------------------------------------------------------------------------

-- ============================================= 
-- 1. ACTUALIZAR SP para Fact_Compras (COMPLETO)
-- =============================================
ALTER PROCEDURE SP_ETL_Fact_Compras
    @FechaCargaDesde DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Si no se especifica fecha, cargar desde la última carga o desde el inicio
    IF @FechaCargaDesde IS NULL
    BEGIN
        SELECT @FechaCargaDesde = ISNULL(MAX(Fecha_Ultima_Carga), '2021-12-31')
        FROM ETL_Control
        WHERE Tabla_Destino = 'Fact_Compras';
    END
    
    -- Primero verificar si hay compras
    DECLARE @TotalCompras INT;
    SELECT @TotalCompras = COUNT(*) 
    FROM FarmacorpOLTP.dbo.Compras 
    WHERE Fecha_Compra > @FechaCargaDesde;
    
    PRINT 'Procesando ' + CAST(@TotalCompras AS VARCHAR) + ' compras...';
    
    -- Insertar datos de compras
    INSERT INTO FarmacorpDW.dbo.Fact_Compras (
        ID_Tiempo, 
        ID_Producto_DW, 
        ID_Proveedor_DW, 
        ID_Sucursal_DW, 
        ID_Categoria_DW, 
        Cantidad_Comprada, 
        Precio_Costo_Unitario, 
        Total_Compra, 
        Dias_Entrega,
        Estado_Compra,
        Cumplimiento_Tiempo
    )
    SELECT 
        CAST(FORMAT(c.Fecha_Compra, 'yyyyMMdd') AS INT) as ID_Tiempo,
        dp.ID_Producto_DW,
        dprov.ID_Proveedor_DW,
        ds.ID_Sucursal_DW,
        dcat.ID_Categoria_DW,
        ISNULL(dc.Cantidad_Recibida, dc.Cantidad_Pedida) as Cantidad_Comprada,
        dc.Precio_Costo_Unitario,
        dc.Subtotal as Total_Compra,
        CASE 
            WHEN c.Fecha_Entrega_Real IS NOT NULL 
            THEN DATEDIFF(DAY, c.Fecha_Compra, c.Fecha_Entrega_Real)
            ELSE DATEDIFF(DAY, c.Fecha_Compra, ISNULL(c.Fecha_Entrega_Esperada, GETDATE()))
        END as Dias_Entrega,
        c.Estado,
        CASE 
            WHEN c.Fecha_Entrega_Real IS NOT NULL AND c.Fecha_Entrega_Esperada IS NOT NULL
            THEN CASE WHEN c.Fecha_Entrega_Real <= c.Fecha_Entrega_Esperada THEN 1 ELSE 0 END
            ELSE NULL
        END as Cumplimiento_Tiempo
    FROM FarmacorpOLTP.dbo.Compras c
    INNER JOIN FarmacorpOLTP.dbo.Detalle_Compras dc ON c.ID_Compra = dc.ID_Compra
    INNER JOIN FarmacorpOLTP.dbo.Productos p ON dc.ID_Producto = p.ID_Producto
    INNER JOIN FarmacorpOLTP.dbo.Almacenes a ON c.ID_Almacen = a.ID_Almacen
    -- Joins con dimensiones del DW
    INNER JOIN FarmacorpDW.dbo.Dim_Producto dp 
        ON p.ID_Producto = dp.ID_Producto_OLTP AND dp.Es_Actual = 1
    INNER JOIN FarmacorpDW.dbo.Dim_Proveedor dprov 
        ON c.ID_Proveedor = dprov.ID_Proveedor_OLTP AND dprov.Es_Actual = 1
    INNER JOIN FarmacorpDW.dbo.Dim_Sucursal ds 
        ON a.ID_Sucursal = ds.ID_Sucursal_OLTP AND ds.Es_Actual = 1
    INNER JOIN FarmacorpDW.dbo.Dim_Categoria dcat 
        ON p.ID_Categoria = dcat.ID_Categoria_OLTP
    WHERE c.Fecha_Compra > @FechaCargaDesde
    AND c.Estado IN ('Recibida', 'Completada', 'Parcial'); -- Solo compras procesadas
    
    -- Registrar control ETL
    INSERT INTO ETL_Control (Tabla_Destino, Fecha_Ultima_Carga, Registros_Cargados, Estado)
    VALUES ('Fact_Compras', GETDATE(), @@ROWCOUNT, 'Exitoso');
    
    PRINT 'Fact_Compras cargada: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' registros';
END;
GO

-------------------------------------------------------------------------------

GO

-- ============================================= 
-- 2. ACTUALIZAR SP para Fact_Inventario (SNAPSHOT DIARIO)
-- =============================================
ALTER PROCEDURE SP_ETL_Fact_Inventario
    @FechaSnapshot DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Si no se especifica fecha, usar fecha actual
    IF @FechaSnapshot IS NULL
        SET @FechaSnapshot = CAST(GETDATE() AS DATE);
    
    DECLARE @ID_Tiempo INT = CAST(FORMAT(@FechaSnapshot, 'yyyyMMdd') AS INT);
    
    -- Verificar si ya existe snapshot para esta fecha
    IF EXISTS (SELECT 1 FROM Fact_Inventario_Diario WHERE ID_Tiempo = @ID_Tiempo)
    BEGIN
        PRINT 'Ya existe snapshot de inventario para la fecha ' + CAST(@FechaSnapshot AS VARCHAR);
        RETURN;
    END
    
    -- Insertar snapshot del inventario actual
    INSERT INTO FarmacorpDW.dbo.Fact_Inventario_Diario (
        ID_Tiempo,
        ID_Producto_DW,
        ID_Sucursal_DW,
        ID_Categoria_DW,
        Stock_Inicial,
        Stock_Final,
        Stock_Minimo,
        Stock_Maximo,
        Unidades_Vendidas,
        Unidades_Compradas,
        Valor_Inventario,
        Dias_Inventario,
        Estado_Stock,
        Productos_Proximos_Vencer,
        Productos_Vencidos
    )
    SELECT 
        @ID_Tiempo,
        dp.ID_Producto_DW,
        ds.ID_Sucursal_DW,
        dcat.ID_Categoria_DW,
        pa.Stock_Actual as Stock_Inicial,
        pa.Stock_Actual as Stock_Final, -- Al final del día
        pa.Stock_Minimo,
        pa.Stock_Maximo,
        -- Unidades vendidas hoy (si las hay)
        ISNULL((
            SELECT SUM(dv.Cantidad)
            FROM FarmacorpOLTP.dbo.Ventas v
            INNER JOIN FarmacorpOLTP.dbo.Detalle_Ventas dv ON v.ID_Venta = dv.ID_Venta
            WHERE dv.ID_Producto = p.ID_Producto
            AND CAST(v.Fecha_Venta AS DATE) = @FechaSnapshot
            AND v.ID_Sucursal = a.ID_Sucursal
        ), 0) as Unidades_Vendidas,
        -- Unidades compradas hoy (si las hay)
        ISNULL((
            SELECT SUM(dc.Cantidad_Recibida)
            FROM FarmacorpOLTP.dbo.Compras c
            INNER JOIN FarmacorpOLTP.dbo.Detalle_Compras dc ON c.ID_Compra = dc.ID_Compra
            WHERE dc.ID_Producto = p.ID_Producto
            AND CAST(c.Fecha_Compra AS DATE) = @FechaSnapshot
            AND c.ID_Almacen = a.ID_Almacen
        ), 0) as Unidades_Compradas,
        pa.Stock_Actual * p.Precio_Costo as Valor_Inventario,
        -- Días que alcanza el inventario (basado en venta promedio últimos 30 días)
        CASE 
            WHEN (
                SELECT AVG(CAST(dv.Cantidad AS FLOAT))
                FROM FarmacorpOLTP.dbo.Ventas v
                INNER JOIN FarmacorpOLTP.dbo.Detalle_Ventas dv ON v.ID_Venta = dv.ID_Venta
                WHERE dv.ID_Producto = p.ID_Producto
                AND v.Fecha_Venta >= DATEADD(DAY, -30, @FechaSnapshot)
                AND v.ID_Sucursal = a.ID_Sucursal
            ) > 0
            THEN CAST(pa.Stock_Actual / NULLIF((
                SELECT AVG(CAST(dv.Cantidad AS FLOAT))
                FROM FarmacorpOLTP.dbo.Ventas v
                INNER JOIN FarmacorpOLTP.dbo.Detalle_Ventas dv ON v.ID_Venta = dv.ID_Venta
                WHERE dv.ID_Producto = p.ID_Producto
                AND v.Fecha_Venta >= DATEADD(DAY, -30, @FechaSnapshot)
                AND v.ID_Sucursal = a.ID_Sucursal
            ), 0) AS INT)
            ELSE 999 -- Stock sin rotación
        END as Dias_Inventario,
        -- Estado del stock
        CASE 
            WHEN pa.Stock_Actual = 0 THEN 'Sin Stock'
            WHEN pa.Stock_Actual <= pa.Stock_Minimo THEN 'Crítico'
            WHEN pa.Stock_Actual <= (pa.Stock_Minimo * 1.5) THEN 'Bajo'
            WHEN pa.Stock_Actual >= pa.Stock_Maximo THEN 'Exceso'
            ELSE 'Normal'
        END as Estado_Stock,
        -- Productos próximos a vencer (30 días)
        CASE 
            WHEN pa.Fecha_Vencimiento IS NOT NULL 
                AND pa.Fecha_Vencimiento BETWEEN @FechaSnapshot AND DATEADD(DAY, 30, @FechaSnapshot)
            THEN pa.Stock_Actual
            ELSE 0
        END as Productos_Proximos_Vencer,
        -- Productos vencidos
        CASE 
            WHEN pa.Fecha_Vencimiento IS NOT NULL 
                AND pa.Fecha_Vencimiento < @FechaSnapshot
            THEN pa.Stock_Actual
            ELSE 0
        END as Productos_Vencidos
    FROM FarmacorpOLTP.dbo.Producto_Almacen pa
    INNER JOIN FarmacorpOLTP.dbo.Productos p ON pa.ID_Producto = p.ID_Producto
    INNER JOIN FarmacorpOLTP.dbo.Almacenes a ON pa.ID_Almacen = a.ID_Almacen
    INNER JOIN FarmacorpOLTP.dbo.Categorias cat ON p.ID_Categoria = cat.ID_Categoria
    -- Joins con dimensiones del DW
    INNER JOIN FarmacorpDW.dbo.Dim_Producto dp 
        ON p.ID_Producto = dp.ID_Producto_OLTP AND dp.Es_Actual = 1
    INNER JOIN FarmacorpDW.dbo.Dim_Sucursal ds 
        ON a.ID_Sucursal = ds.ID_Sucursal_OLTP AND ds.Es_Actual = 1
    INNER JOIN FarmacorpDW.dbo.Dim_Categoria dcat 
        ON cat.ID_Categoria = dcat.ID_Categoria_OLTP
    WHERE pa.Stock_Actual > 0 OR pa.Stock_Minimo > 0; -- Solo productos activos
    
    -- Registrar control ETL
    INSERT INTO ETL_Control (Tabla_Destino, Fecha_Ultima_Carga, Registros_Cargados, Estado)
    VALUES ('Fact_Inventario_Diario', GETDATE(), @@ROWCOUNT, 'Exitoso');
    
    PRINT 'Fact_Inventario_Diario snapshot creado: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' registros para fecha ' + CAST(@FechaSnapshot AS VARCHAR);
END;
GO

-- ============================================= 
-- 3. CARGAR INVENTARIO HISTÓRICO (Últimos 30 días)
-- =============================================
CREATE PROCEDURE SP_ETL_Cargar_Inventario_Historico
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @FechaInicio DATE = DATEADD(DAY, -30, GETDATE());
    DECLARE @FechaActual DATE = @FechaInicio;
    
    PRINT 'Generando snapshots históricos de inventario...';
    
    WHILE @FechaActual <= GETDATE()
    BEGIN
        EXEC SP_ETL_Fact_Inventario @FechaSnapshot = @FechaActual;
        SET @FechaActual = DATEADD(DAY, 1, @FechaActual);
    END
    
    PRINT 'Snapshots históricos completados';
END;
GO
---------------------------------------------------------------------------------

-- 1. Cargar las compras históricas
EXEC SP_ETL_Fact_Compras @FechaCargaDesde = '2021-12-31';
GO

-- 2. Cargar snapshot de inventario actual
EXEC SP_ETL_Fact_Inventario;
GO

-- 3. Opcional: Cargar últimos 30 días de inventario
-- EXEC SP_ETL_Cargar_Inventario_Historico;
-- GO

-- 4. Verificar las cargas
SELECT 'Fact_Ventas' as Tabla, COUNT(*) as Registros FROM Fact_Ventas
UNION ALL
SELECT 'Fact_Compras', COUNT(*) FROM Fact_Compras
UNION ALL
SELECT 'Fact_Inventario_Diario', COUNT(*) FROM Fact_Inventario_Diario;

---------------------------------------------------------------------------

-- 1. Primero cargar la dimensión tiempo (solo la primera vez)
EXEC SP_Cargar_Dim_Tiempo @FechaInicio = '2022-01-01', @FechaFin = '2025-12-31';
GO

-- 2. Ahora sí ejecutar el ETL Maestro
EXEC SP_ETL_Maestro;
GO

-- 3. Verificar que se cargaron datos
SELECT 'Dim_Tiempo' as Tabla, COUNT(*) as Registros FROM Dim_Tiempo
UNION ALL
SELECT 'Dim_Producto', COUNT(*) FROM Dim_Producto
UNION ALL
SELECT 'Dim_Cliente', COUNT(*) FROM Dim_Cliente
UNION ALL
SELECT 'Dim_Empleado', COUNT(*) FROM Dim_Empleado
UNION ALL
SELECT 'Dim_Sucursal', COUNT(*) FROM Dim_Sucursal
UNION ALL
SELECT 'Dim_Proveedor', COUNT(*) FROM Dim_Proveedor
UNION ALL
SELECT 'Dim_Categoria', COUNT(*) FROM Dim_Categoria
UNION ALL
SELECT 'Fact_Ventas', COUNT(*) FROM Fact_Ventas;


USE FarmacorpDW;
GO

SELECT * FROM ETL_Control







--------------------------------------------------------------------
-- 1. Insertar Cliente Genérico/Desconocido
SET IDENTITY_INSERT Dim_Cliente ON;

INSERT INTO Dim_Cliente (
    ID_Cliente_DW, ID_Cliente_OLTP, Numero_Documento, 
    Nombre_Cliente, Tipo_Documento, Sexo, Grupo_Edad, 
    Ciudad, Es_Fidelizado, Categoria_Cliente, 
    Fecha_Registro, Estado, Es_Actual
)
VALUES (
    -1, -1, 'SIN-DOC', 
    'CLIENTE GENÉRICO', 'CI', 'O', 'No Especificado', 
    'Montero', 0, 'Nuevo', 
    '2022-01-01', 'Activo', 1
);

SET IDENTITY_INSERT Dim_Cliente OFF;
GO

-- 2. Por si acaso, también crear registros genéricos para otras dimensiones
SET IDENTITY_INSERT Dim_Empleado ON;
INSERT INTO Dim_Empleado (
    ID_Empleado_DW, ID_Empleado_OLTP, Numero_Documento, 
    Nombre_Empleado, Cargo, Turno, Antiguedad_Categoria, 
    ID_Sucursal, Estado, Fecha_Inicio, Es_Actual
)
SELECT -1, -1, 'SIN-DOC', 'EMPLEADO NO ESPECIFICADO', 
    'Vendedor', 'Rotativo', 'No Especificado', 
    1, 'Activo', '2022-01-01', 1
WHERE NOT EXISTS (SELECT 1 FROM Dim_Empleado WHERE ID_Empleado_DW = -1);
SET IDENTITY_INSERT Dim_Empleado OFF;
GO

-- 3. Verificar que se insertaron
SELECT * FROM Dim_Cliente WHERE ID_Cliente_DW = -1;
SELECT * FROM Dim_Empleado WHERE ID_Empleado_DW = -1;
GO

-- 4. AHORA SÍ, cargar las ventas
EXEC SP_ETL_Fact_Ventas @FechaCargaDesde = '2021-12-31';
GO

-- 5. Verificar
SELECT COUNT(*) as Total_Ventas_Cargadas FROM Fact_Ventas;