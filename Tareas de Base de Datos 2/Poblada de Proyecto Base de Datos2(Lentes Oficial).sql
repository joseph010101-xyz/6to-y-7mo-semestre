-- =============================================
-- SCRIPT DE POBLACIÓN - ProyectoTiendaOpticaOficial
-- =============================================
-- Autor: Sistema Automatizado de Población
-- Fecha: 2024
-- Descripción: Script completo para poblar la base de datos de óptica con datos realistas
-- 
-- PARÁMETROS POR DEFECTO:
-- @StartDate = '2022-01-01'
-- @EndDate = '2025-01-01'
-- Personas = 500 (15 empleados)
-- Ventas = 15,000
-- Compras = 1,000
-- Productos = 40
-- 
-- Para modificar cantidades, ajustar los parámetros en SP_Ejecutar_Poblado_Total
-- =============================================

USE ProyectoTiendaOpticaOficial
GO

-- =============================================
-- FUNCIONES AUXILIARES
-- =============================================

-- Función para generar números aleatorios entre dos valores
CREATE OR ALTER FUNCTION fn_RandomBetween(@Min INT, @Max INT, @Random FLOAT)
RETURNS INT
AS
BEGIN
    RETURN FLOOR(@Random * (@Max - @Min + 1)) + @Min
END
GO

-- Función para generar fechas aleatorias
CREATE OR ALTER FUNCTION fn_RandomDate(@StartDate DATE, @EndDate DATE, @Random FLOAT)
RETURNS DATE
AS
BEGIN
    DECLARE @Days INT = DATEDIFF(DAY, @StartDate, @EndDate)
    RETURN DATEADD(DAY, FLOOR(@Random * @Days), @StartDate)
END												--25/11/2025
GO

-- =============================================
-- PROCEDIMIENTO: SP_Poblar_Catalogos
-- Pobla las tablas básicas sin dependencias
-- =============================================
CREATE OR ALTER PROCEDURE SP_Poblar_Catalogos
    @StartDate DATE = '2022-01-01',
    @EndDate DATE = '2025-01-01',
    @CantidadPersonas INT = 500,
    @CantidadProveedores INT = 10,
    @CantidadAlmacenes INT = 3
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        BEGIN TRANSACTION
        
        -- 1. POBLAR CARGO (exactamente 5 registros)
        PRINT 'Poblando tabla Cargo...'
        IF NOT EXISTS (SELECT 1 FROM Cargo WHERE nombre = 'Administrador')
            INSERT INTO Cargo (nombre) VALUES ('Administrador')
        IF NOT EXISTS (SELECT 1 FROM Cargo WHERE nombre = 'Optometrista')
            INSERT INTO Cargo (nombre) VALUES ('Optometrista')
        IF NOT EXISTS (SELECT 1 FROM Cargo WHERE nombre = 'Vendedor')
            INSERT INTO Cargo (nombre) VALUES ('Vendedor')
        IF NOT EXISTS (SELECT 1 FROM Cargo WHERE nombre = 'Cajero')
            INSERT INTO Cargo (nombre) VALUES ('Cajero')
        IF NOT EXISTS (SELECT 1 FROM Cargo WHERE nombre = 'Auxiliar de Almacén')
            INSERT INTO Cargo (nombre) VALUES ('Auxiliar de Almacén')
        
        -- 2. POBLAR CATEGORIA (3 categorías principales)
        PRINT 'Poblando tabla Categoria...'
        IF NOT EXISTS (SELECT 1 FROM Categoria WHERE nombre = 'Lentes de Sol')
            INSERT INTO Categoria (nombre) VALUES ('Lentes de Sol')
        IF NOT EXISTS (SELECT 1 FROM Categoria WHERE nombre = 'Lentes Graduados')
            INSERT INTO Categoria (nombre) VALUES ('Lentes Graduados')
        IF NOT EXISTS (SELECT 1 FROM Categoria WHERE nombre = 'Lentes de Contacto')
            INSERT INTO Categoria (nombre) VALUES ('Lentes de Contacto')
        
        -- 3. POBLAR MARCA (20 marcas de óptica)
        PRINT 'Poblando tabla Marca...'
        DECLARE @Marcas TABLE (nombre VARCHAR(100))
        INSERT INTO @Marcas VALUES 
            ('Ray-Ban'), ('Oakley'), ('Prada'), ('Gucci'), ('Versace'),
            ('Tom Ford'), ('Burberry'), ('Dolce & Gabbana'), ('Armani'), ('Dior'),
            ('Carrera'), ('Police'), ('Vogue'), ('Ralph Lauren'), ('Michael Kors'),
            ('Calvin Klein'), ('Lacoste'), ('Hugo Boss'), ('Polaroid'), ('Arnette')
        
        INSERT INTO Marca (nombre)
        SELECT m.nombre FROM @Marcas m
        WHERE NOT EXISTS (SELECT 1 FROM Marca WHERE nombre = m.nombre)
        
        -- 4. POBLAR ALMACEN
        PRINT 'Poblando tabla Almacen...'
        IF NOT EXISTS (SELECT 1 FROM Almacen WHERE ubicacion = 'Almacén Principal - Centro')
            INSERT INTO Almacen (ubicacion, capacidad) VALUES ('Almacén Principal - Centro', 5000)
        IF NOT EXISTS (SELECT 1 FROM Almacen WHERE ubicacion = 'Almacén Sucursal Norte')
            INSERT INTO Almacen (ubicacion, capacidad) VALUES ('Almacén Sucursal Norte', 3000)
        IF NOT EXISTS (SELECT 1 FROM Almacen WHERE ubicacion = 'Almacén Sucursal Sur')
            INSERT INTO Almacen (ubicacion, capacidad) VALUES ('Almacén Sucursal Sur', 2000)
        
        -- 5. POBLAR PERSONA
        PRINT 'Poblando tabla Persona...'
        DECLARE @i INT = 1
        DECLARE @CurrentPersonas INT = (SELECT COUNT(*) FROM Persona)
        DECLARE @PersonasToInsert INT = @CantidadPersonas - @CurrentPersonas
        select * from Persona
        -- Arrays de nombres y apellidos
        DECLARE @Nombres TABLE (nombre VARCHAR(100))
        INSERT INTO @Nombres VALUES 
            ('Carlos'), ('María'), ('Juan'), ('Ana'), ('Luis'), ('Laura'), ('Pedro'), ('Sofia'),
            ('Diego'), ('Valentina'), ('José'), ('Isabella'), ('Miguel'), ('Camila'), ('Roberto'),
            ('Andrea'), ('Fernando'), ('Daniela'), ('Alejandro'), ('Paula'), ('Ricardo'), ('Natalia'),
            ('Eduardo'), ('Gabriela'), ('Jorge'), ('Lucía'), ('Alberto'), ('Victoria'), ('Manuel'), ('Elena')
        --30
        DECLARE @Apellidos TABLE (apellido VARCHAR(100))
        INSERT INTO @Apellidos VALUES 
            ('García'), ('Rodríguez'), ('López'), ('Martínez'), ('González'), ('Pérez'), ('Sánchez'),
            ('Ramírez'), ('Torres'), ('Flores'), ('Rivera'), ('Vargas'), ('Morales'), ('Rojas'),
            ('Mendoza'), ('Silva'), ('Herrera'), ('Castro'), ('Gutiérrez'), ('Jiménez')
        ---20
        WHILE @i <= @PersonasToInsert
        BEGIN
            DECLARE @NombreRandom VARCHAR(100) = (SELECT TOP 1 nombre FROM @Nombres ORDER BY NEWID())
            DECLARE @PaternoRandom VARCHAR(100) = (SELECT TOP 1 apellido FROM @Apellidos ORDER BY NEWID())
            DECLARE @MaternoRandom VARCHAR(100) = (SELECT TOP 1 apellido FROM @Apellidos ORDER BY NEWID())
            
            INSERT INTO Persona (nombre, paterno, materno)
            VALUES (@NombreRandom, @PaternoRandom, 
                    CASE WHEN @i % 5 = 0 THEN NULL ELSE @MaternoRandom END)
            
            SET @i = @i + 1
        END
        
        -- 6. POBLAR PROVEEDOR JURIDICO
        PRINT 'Poblando tabla ProveedorJuridico...'
        DECLARE @j INT = 1
        DECLARE @CurrentProveedores INT = (SELECT COUNT(*) FROM ProveedorJuridico)
        DECLARE @ProveedoresToInsert INT = @CantidadProveedores - @CurrentProveedores
        select * from ProveedorJuridico
        WHILE @j <= @ProveedoresToInsert
        BEGIN												
            DECLARE @NIT VARCHAR(20) = CONCAT('10', RIGHT('00000000' + CAST(@j + 1000 AS VARCHAR), 8))
            IF NOT EXISTS (SELECT 1 FROM ProveedorJuridico WHERE nit = @NIT)
            BEGIN
                INSERT INTO ProveedorJuridico (razon_social, nit)
                VALUES (
                    CASE @j
                        WHEN 1 THEN 'Importadora Óptica Internacional S.A.'
                        WHEN 2 THEN 'Distribuidora de Lentes del Sur S.R.L.'
                        WHEN 3 THEN 'Visión Global Ltda.'
                        WHEN 4 THEN 'Óptica Mayorista Central S.A.'
                        WHEN 5 THEN 'Lentes y Monturas Premium S.R.L.'
                        WHEN 6 THEN 'Distribuidora Oftálmica Nacional S.A.'
                        WHEN 7 THEN 'Import Vision S.A.'
                        WHEN 8 THEN 'Comercializadora de Óptica Moderna Ltda.'
                        WHEN 9 THEN 'Proveedor de Lentes Express S.R.L.'
                        ELSE CONCAT('Proveedor Óptico ', @j, ' S.A.')
                    END,
                    @NIT
                )
            END
            SET @j = @j + 1
        END
        
        COMMIT TRANSACTION
        PRINT 'Catálogos poblados exitosamente.'
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO
-- =============================================
-- PROCEDIMIENTO: SP_Poblar_ModelosYProductos
-- =============================================
CREATE OR ALTER PROCEDURE SP_Poblar_ModelosYProductos
    @CantidadModelos INT = 40,
    @CantidadProductos INT = 40
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        BEGIN TRANSACTION
        
        -- 1. POBLAR MODELOS
        PRINT 'Poblando tabla Modelo...'
        DECLARE @MarcaId INT, @ModeloCount INT = 1
        DECLARE marca_cursor CURSOR FOR SELECT id_marca FROM Marca
        
        OPEN marca_cursor
        FETCH NEXT FROM marca_cursor INTO @MarcaId
        select * from Modelo
        WHILE @@FETCH_STATUS = 0 AND @ModeloCount <= @CantidadModelos
        BEGIN
            -- 2 modelos por marca
            IF NOT EXISTS (SELECT 1 FROM Modelo WHERE id_marca = @MarcaId AND nombre = CONCAT('Classic-', @MarcaId))
                INSERT INTO Modelo (nombre, id_marca) VALUES (CONCAT('Classic-', @MarcaId), @MarcaId)
            
            IF NOT EXISTS (SELECT 1 FROM Modelo WHERE id_marca = @MarcaId AND nombre = CONCAT('Sport-', @MarcaId))
                INSERT INTO Modelo (nombre, id_marca) VALUES (CONCAT('Sport-', @MarcaId), @MarcaId)
            
            SET @ModeloCount = @ModeloCount + 2
            FETCH NEXT FROM marca_cursor INTO @MarcaId
        END
        
        CLOSE marca_cursor
        DEALLOCATE marca_cursor
        
        -- 2. POBLAR CLIENTES
        PRINT 'Poblando tabla Cliente...'
        DECLARE @PersonaId INT
        DECLARE @ClienteCount INT = 0
        DECLARE @MaxClientes INT = 450  -- De 500 personas, 450 serán clientes
        
        DECLARE persona_cursor CURSOR FOR 
            SELECT id_persona FROM Persona 
            WHERE id_persona NOT IN (SELECT id_cliente FROM Cliente)
            ORDER BY id_persona
        
        OPEN persona_cursor
        FETCH NEXT FROM persona_cursor INTO @PersonaId
        
        WHILE @@FETCH_STATUS = 0 AND @ClienteCount < @MaxClientes
        BEGIN
            INSERT INTO Cliente (id_cliente, direccion, telefono)
            VALUES (@PersonaId, 
                    CONCAT('Calle ', ABS(CHECKSUM(NEWID())) % 100, ' #', ABS(CHECKSUM(NEWID())) % 999),
                    CONCAT('7', RIGHT('0000000' + CAST(ABS(CHECKSUM(NEWID())) % 9999999 AS VARCHAR), 7)))
				select * from Cliente
            SET @ClienteCount = @ClienteCount + 1
            FETCH NEXT FROM persona_cursor INTO @PersonaId
        END
        
        CLOSE persona_cursor
        DEALLOCATE persona_cursor
        
        -- 3. POBLAR EMPLEADOS
        PRINT 'Poblando tabla Empleado...'
        DECLARE @CargoId INT
        DECLARE @EmpleadoCount INT = 0
        
        -- Seleccionar las últimas 15 personas que no son clientes
        DECLARE empleado_cursor CURSOR FOR 
            SELECT TOP 15 id_persona FROM Persona 
            WHERE id_persona NOT IN (SELECT id_cliente FROM Cliente)
            AND id_persona NOT IN (SELECT id_empleado FROM Empleado)
            ORDER BY id_persona DESC
        
        OPEN empleado_cursor
        FETCH NEXT FROM empleado_cursor INTO @PersonaId
        
        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Asignar cargo según distribución
            SET @CargoId = CASE 
                WHEN @EmpleadoCount < 2 THEN 1  -- 2 Administradores
                WHEN @EmpleadoCount < 4 THEN 2  -- 2 Optometristas
                WHEN @EmpleadoCount < 9 THEN 3  -- 5 Vendedores
                WHEN @EmpleadoCount < 12 THEN 4 -- 3 Cajeros
                ELSE 5                           -- 3 Auxiliares de Almacén
            END
            DECLARE @Salario DECIMAL(10,2) = CASE @CargoId
                WHEN 1 THEN 5000 + (ABS(CHECKSUM(NEWID())) % 2000)  -- Admin: 5000-7000
                WHEN 2 THEN 4000 + (ABS(CHECKSUM(NEWID())) % 1500)  -- Optometrista: 4000-5500
                WHEN 3 THEN 2500 + (ABS(CHECKSUM(NEWID())) % 1000)  -- Vendedor: 2500-3500
                WHEN 4 THEN 2200 + (ABS(CHECKSUM(NEWID())) % 800)   -- Cajero: 2200-3000
                ELSE 2000 + (ABS(CHECKSUM(NEWID())) % 500)          -- Auxiliar: 2000-2500
            END
			select * from sys.tables
            select * from INFORMATION_SCHEMA
            DECLARE @FechaIngreso DATE = DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 1095, '2022-01-01')
            
            INSERT INTO Empleado (id_empleado, salario, fecha_ingreso, estado, id_cargo)
            VALUES (@PersonaId, @Salario, @FechaIngreso, 1, @CargoId)
            
            SET @EmpleadoCount = @EmpleadoCount + 1
            FETCH NEXT FROM empleado_cursor INTO @PersonaId
        END
        
        CLOSE empleado_cursor
        DEALLOCATE empleado_cursor
        
        -- 4. POBLAR PRODUCTOS
        PRINT 'Poblando tabla ProductoLente...'
        DECLARE @ProductCount INT = 1
        DECLARE @CategoriaId INT, @MarcaIdProd INT, @ModeloId INT
        
        WHILE @ProductCount <= @CantidadProductos
        BEGIN
            -- Seleccionar categoria aleatoria
            SET @CategoriaId = (SELECT TOP 1 id_categoria FROM Categoria ORDER BY NEWID())
            
            -- Seleccionar marca y modelo aleatorios (que coincidan)
            SELECT TOP 1 @MarcaIdProd = m.id_marca, @ModeloId = m.id_modelo 
            FROM Modelo m ORDER BY NEWID()
            
            DECLARE @PrecioCompra DECIMAL(10,2) = 50 + (ABS(CHECKSUM(NEWID())) % 450)  -- 50-500
            
            INSERT INTO ProductoLente (nombre, descripcion, precio_compra, id_categoria, id_marca, id_modelo)
            VALUES (
                CONCAT('Producto-', @ProductCount),
                CONCAT('Lente de alta calidad, modelo ', @ProductCount),
                @PrecioCompra,
                @CategoriaId,
                @MarcaIdProd,
                @ModeloId
            )
            
            SET @ProductCount = @ProductCount + 1
        END
        
        COMMIT TRANSACTION
        PRINT 'Modelos y Productos poblados exitosamente.'
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO

-- =============================================
-- PROCEDIMIENTO: SP_Poblar_ProductoAlmacen_Y_Precios
-- =============================================
CREATE OR ALTER PROCEDURE SP_Poblar_ProductoAlmacen_Y_Precios
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        BEGIN TRANSACTION
        
        PRINT 'Poblando tabla ProductoAlmacen con stock inicial...'
        
        -- Para cada producto y almacén, crear registro con stock inicial
        DECLARE @ProductoId INT, @AlmacenId INT
        
        DECLARE producto_cursor CURSOR FOR SELECT id_producto FROM ProductoLente
        OPEN producto_cursor
        FETCH NEXT FROM producto_cursor INTO @ProductoId
        
        WHILE @@FETCH_STATUS = 0
        BEGIN
            DECLARE almacen_cursor CURSOR FOR SELECT id_almacen FROM Almacen
            OPEN almacen_cursor
            FETCH NEXT FROM almacen_cursor INTO @AlmacenId
            
            WHILE @@FETCH_STATUS = 0
            BEGIN
                IF NOT EXISTS (SELECT 1 FROM ProductoAlmacen WHERE id_producto = @ProductoId AND id_almacen = @AlmacenId)
                BEGIN
                    -- Stock inicial aleatorio entre 50 y 200
                    DECLARE @StockInicial INT = 50 + ABS(CHECKSUM(NEWID())) % 151
                    
                    INSERT INTO ProductoAlmacen (id_producto, id_almacen, stock)
                    VALUES (@ProductoId, @AlmacenId, @StockInicial)
                END
                
                FETCH NEXT FROM almacen_cursor INTO @AlmacenId
            END
            
            CLOSE almacen_cursor
            DEALLOCATE almacen_cursor
            
            FETCH NEXT FROM producto_cursor INTO @ProductoId
        END
        
        CLOSE producto_cursor
        DEALLOCATE producto_cursor
        
        PRINT 'Poblando tabla Precios...'
        
        -- Crear precios históricos para cada producto
        DECLARE precio_cursor CURSOR FOR SELECT id_producto, precio_compra FROM ProductoLente
        DECLARE @PrecioCompraBase DECIMAL(10,2)
        
        OPEN precio_cursor
        FETCH NEXT FROM precio_cursor INTO @ProductoId, @PrecioCompraBase
        
        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Crear 3 registros de precio por producto (histórico)
            DECLARE @k INT = 0
            WHILE @k < 3
            BEGIN
                DECLARE @FechaPrecio DATE = DATEADD(MONTH, @k * 12, '2022-01-01')
                DECLARE @PrecioVenta DECIMAL(10,2) = @PrecioCompraBase * (1.3 + (0.1 * @k))  -- Margen 30% + incremento
                
                INSERT INTO Precios (fecha, precio, id_producto)
                VALUES (@FechaPrecio, @PrecioVenta, @ProductoId)
                
                SET @k = @k + 1
            END
            
            FETCH NEXT FROM precio_cursor INTO @ProductoId, @PrecioCompraBase
        END
        
        CLOSE precio_cursor
        DEALLOCATE precio_cursor
        
        COMMIT TRANSACTION
        PRINT 'ProductoAlmacen y Precios poblados exitosamente.'
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO

-- =============================================
-- PROCEDIMIENTO: SP_Generar_NotaCompra
-- =============================================
CREATE OR ALTER PROCEDURE SP_Generar_NotaCompra
    @Cantidad INT = 1000,
    @StartDate DATE = '2022-01-01',
    @EndDate DATE = '2025-01-01'
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        DECLARE @i INT = 1
        DECLARE @BatchSize INT = 100
        DECLARE @CurrentBatch INT = 0
        
        PRINT 'Generando NotaCompra y DetalleCompra...'
        
        WHILE @i <= @Cantidad
        BEGIN
            IF @CurrentBatch = 0
                BEGIN TRANSACTION
            
            -- Seleccionar empleado y proveedor aleatorios
            DECLARE @EmpleadoId INT = (SELECT TOP 1 id_empleado FROM Empleado ORDER BY NEWID())
            DECLARE @ProveedorId INT = (SELECT TOP 1 id_proveedor FROM ProveedorJuridico ORDER BY NEWID())
            
            -- Fecha aleatoria
            DECLARE @FechaCompra DATE = DATEADD(DAY, ABS(CHECKSUM(NEWID())) % DATEDIFF(DAY, @StartDate, @EndDate), @StartDate)
            
            -- Insertar NotaCompra con monto temporal
            INSERT INTO NotaCompra (fecha_compra, monto, id_empleado, id_proveedor)
            VALUES (@FechaCompra, 0, @EmpleadoId, @ProveedorId)
            
            DECLARE @CompraId INT = SCOPE_IDENTITY()
            DECLARE @MontoTotal DECIMAL(12,2) = 0
            
            -- Generar entre 3 y 5 detalles por compra
            DECLARE @NumDetalles INT = 3 + ABS(CHECKSUM(NEWID())) % 3
            DECLARE @j INT = 1
            
            WHILE @j <= @NumDetalles
            BEGIN
                -- Seleccionar producto y almacén aleatorio
                DECLARE @ProductoId INT = (SELECT TOP 1 id_producto FROM ProductoLente ORDER BY NEWID())
                DECLARE @AlmacenId INT = (SELECT TOP 1 id_almacen FROM Almacen ORDER BY NEWID())
                
                -- Verificar que existe la combinación
                IF EXISTS (SELECT 1 FROM ProductoAlmacen WHERE id_producto = @ProductoId AND id_almacen = @AlmacenId)
                BEGIN
                    DECLARE @Cantidad_Item INT = 10 + ABS(CHECKSUM(NEWID())) % 41  -- 10-50 unidades
                    DECLARE @PrecioCompra DECIMAL(12,2) = (SELECT precio_compra FROM ProductoLente WHERE id_producto = @ProductoId)
                    
                    -- Insertar detalle
                    IF NOT EXISTS (SELECT 1 FROM DetalleCompra WHERE id_compra = @CompraId AND id_producto = @ProductoId AND id_almacen = @AlmacenId)
                    BEGIN
                        INSERT INTO DetalleCompra (cantidad, precio_compra, id_compra, id_producto, id_almacen)
                        VALUES (@Cantidad_Item, @PrecioCompra, @CompraId, @ProductoId, @AlmacenId)
                        
                        -- Actualizar stock
                        UPDATE ProductoAlmacen 
                        SET stock = stock + @Cantidad_Item
                        WHERE id_producto = @ProductoId AND id_almacen = @AlmacenId
                        
                        SET @MontoTotal = @MontoTotal + (@Cantidad_Item * @PrecioCompra)
                    END
                END
                
                SET @j = @j + 1
            END
            
            -- Actualizar monto total de la compra
            UPDATE NotaCompra SET monto = @MontoTotal WHERE id_compra = @CompraId
            
            SET @CurrentBatch = @CurrentBatch + 1
            
            -- Commit por lotes
            IF @CurrentBatch >= @BatchSize
            BEGIN
                COMMIT TRANSACTION
                SET @CurrentBatch = 0
                PRINT CONCAT('Procesadas ', @i, ' de ', @Cantidad, ' compras...')
            END
            
            SET @i = @i + 1
        END
        
        -- Commit final si queda alguna transacción abierta
        IF @CurrentBatch > 0
            COMMIT TRANSACTION
        
        PRINT 'NotaCompra generadas exitosamente.'
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO

-- =============================================
-- PROCEDIMIENTO: SP_Generar_NotaIngreso
-- =============================================
CREATE OR ALTER PROCEDURE SP_Generar_NotaIngreso
    @Cantidad INT = 1000,
    @StartDate DATE = '2022-01-01',
    @EndDate DATE = '2025-01-01'
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        DECLARE @i INT = 1
        DECLARE @BatchSize INT = 100
        DECLARE @CurrentBatch INT = 0
        
        PRINT 'Generando NotaIngreso y DetalleIngreso...'
        
        WHILE @i <= @Cantidad
        BEGIN
            IF @CurrentBatch = 0
                BEGIN TRANSACTION
            
            DECLARE @EmpleadoId INT = (SELECT TOP 1 id_empleado FROM Empleado 
                                      WHERE id_cargo IN (1, 5) ORDER BY NEWID())  -- Admin o Auxiliar
            
            DECLARE @FechaIngreso DATE = DATEADD(DAY, ABS(CHECKSUM(NEWID())) % DATEDIFF(DAY, @StartDate, @EndDate), @StartDate)
            
            INSERT INTO notaIngreso (fecha, glosa, estado, id_empleado)
            VALUES (@FechaIngreso, 
                    CONCAT('Ingreso de mercadería - Lote ', @i),
                    1,  -- Estado: Procesado
                    @EmpleadoId)
            
            DECLARE @IngresoId INT = SCOPE_IDENTITY()
            
            -- Generar entre 3 y 5 detalles
            DECLARE @NumDetalles INT = 3 + ABS(CHECKSUM(NEWID())) % 3
            DECLARE @j INT = 1
            
            WHILE @j <= @NumDetalles
            BEGIN
                DECLARE @ProductoId INT = (SELECT TOP 1 id_producto FROM ProductoLente ORDER BY NEWID())
                DECLARE @AlmacenId INT = (SELECT TOP 1 id_almacen FROM Almacen ORDER BY NEWID())
                DECLARE @CantidadIngreso INT = 20 + ABS(CHECKSUM(NEWID())) % 81  -- 20-100 unidades
                
                IF NOT EXISTS (SELECT 1 FROM DetalleIngreso 
                              WHERE id_nota_ingreso = @IngresoId 
                              AND id_producto = @ProductoId 
                              AND id_almacen = @AlmacenId)
                BEGIN
                    INSERT INTO DetalleIngreso (cantidad, id_nota_ingreso, id_producto, id_almacen)
                    VALUES (@CantidadIngreso, @IngresoId, @ProductoId, @AlmacenId)
                    
                    -- Actualizar stock si existe la combinación
                    IF EXISTS (SELECT 1 FROM ProductoAlmacen WHERE id_producto = @ProductoId AND id_almacen = @AlmacenId)
                    BEGIN
                        UPDATE ProductoAlmacen 
                        SET stock = stock + @CantidadIngreso
                        WHERE id_producto = @ProductoId AND id_almacen = @AlmacenId
                    END
                    ELSE
                    BEGIN
                        INSERT INTO ProductoAlmacen (id_producto, id_almacen, stock)
                        VALUES (@ProductoId, @AlmacenId, @CantidadIngreso)
                    END
                END
                
                SET @j = @j + 1
            END
            
            SET @CurrentBatch = @CurrentBatch + 1
            
            IF @CurrentBatch >= @BatchSize
            BEGIN
                COMMIT TRANSACTION
                SET @CurrentBatch = 0
                PRINT CONCAT('Procesados ', @i, ' de ', @Cantidad, ' ingresos...')
            END
            
            SET @i = @i + 1
        END
        
        IF @CurrentBatch > 0
            COMMIT TRANSACTION
        
        PRINT 'NotaIngreso generadas exitosamente.'
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO

-- =============================================
-- PROCEDIMIENTO: SP_Generar_NotaEgreso
-- =============================================
CREATE OR ALTER PROCEDURE SP_Generar_NotaEgreso
    @Cantidad INT = 500,
    @StartDate DATE = '2022-01-01',
    @EndDate DATE = '2025-01-01'
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        DECLARE @i INT = 1
        
        PRINT 'Generando NotaEgreso y DetalleEgreso...'
        
        BEGIN TRANSACTION
        
        WHILE @i <= @Cantidad
        BEGIN
            DECLARE @EmpleadoId INT = (SELECT TOP 1 id_empleado FROM Empleado 
                                      WHERE id_cargo IN (1, 5) ORDER BY NEWID())
            
            DECLARE @FechaEgreso DATE = DATEADD(DAY, ABS(CHECKSUM(NEWID())) % DATEDIFF(DAY, @StartDate, @EndDate), @StartDate)
            
            INSERT INTO notaEgreso (fecha, glosa, estado, id_empleado)
            VALUES (@FechaEgreso, 
                    CASE ABS(CHECKSUM(NEWID())) % 3
                        WHEN 0 THEN 'Egreso por daño de producto'
                        WHEN 1 THEN 'Egreso por devolución al proveedor'
                        ELSE 'Egreso por ajuste de inventario'
                    END,
                    1,
                    @EmpleadoId)
            
            DECLARE @EgresoId INT = SCOPE_IDENTITY()
            
            -- Generar 1-3 detalles
            DECLARE @NumDetalles INT = 1 + ABS(CHECKSUM(NEWID())) % 3
            DECLARE @j INT = 1
            
            WHILE @j <= @NumDetalles
            BEGIN
                -- Seleccionar producto con stock disponible
                DECLARE @ProductoId INT, @AlmacenId INT, @StockDisponible INT
                
                SELECT TOP 1 
                    @ProductoId = pa.id_producto, 
                    @AlmacenId = pa.id_almacen, 
                    @StockDisponible = pa.stock
                FROM ProductoAlmacen pa
                WHERE pa.stock > 10  -- Solo productos con stock suficiente
                ORDER BY NEWID()
                
                IF @StockDisponible IS NOT NULL AND @StockDisponible > 0
                BEGIN
                    DECLARE @CantidadEgreso INT = 1 + ABS(CHECKSUM(NEWID())) % CASE 
                        WHEN @StockDisponible > 20 THEN 20 
                        ELSE @StockDisponible - 1 
                    END
                    
                    IF NOT EXISTS (SELECT 1 FROM DetalleEgreso 
                                  WHERE id_nota_egreso = @EgresoId 
                                  AND id_producto = @ProductoId 
                                  AND id_almacen = @AlmacenId)
                    BEGIN
                        INSERT INTO DetalleEgreso (cantidad, id_nota_egreso, id_producto, id_almacen)
                        VALUES (@CantidadEgreso, @EgresoId, @ProductoId, @AlmacenId)
                        
                        -- Actualizar stock
                        UPDATE ProductoAlmacen 
                        SET stock = stock - @CantidadEgreso
                        WHERE id_producto = @ProductoId AND id_almacen = @AlmacenId
                    END
                END
                
                SET @j = @j + 1
            END
            
            IF @i % 100 = 0
                PRINT CONCAT('Procesados ', @i, ' de ', @Cantidad, ' egresos...')
            
            SET @i = @i + 1
        END
        
        COMMIT TRANSACTION
        PRINT 'NotaEgreso generadas exitosamente.'
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO

-- =============================================
-- PROCEDIMIENTO: SP_Generar_Traspasos
-- =============================================
CREATE OR ALTER PROCEDURE SP_Generar_Traspasos
    @Cantidad INT = 500,
    @StartDate DATE = '2022-01-01',
    @EndDate DATE = '2025-01-01'
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        DECLARE @i INT = 1
        
        PRINT 'Generando Traspasos y DetalleTraspasos...'
        
        BEGIN TRANSACTION
        
        WHILE @i <= @Cantidad
        BEGIN
            -- Seleccionar almacenes origen y destino diferentes
            DECLARE @AlmacenOrigen INT, @AlmacenDestino INT
            
            SELECT TOP 1 @AlmacenOrigen = id_almacen FROM Almacen ORDER BY NEWID()
            SELECT TOP 1 @AlmacenDestino = id_almacen FROM Almacen 
            WHERE id_almacen != @AlmacenOrigen ORDER BY NEWID()
            
            DECLARE @FechaTraspaso DATE = DATEADD(DAY, ABS(CHECKSUM(NEWID())) % DATEDIFF(DAY, @StartDate, @EndDate), @StartDate)
            
            INSERT INTO Traspaso (fecha, id_origen, id_destino)
            VALUES (@FechaTraspaso, @AlmacenOrigen, @AlmacenDestino)
            
            DECLARE @TraspasoId INT = SCOPE_IDENTITY()
            
            -- Generar 1-3 detalles
            DECLARE @NumDetalles INT = 1 + ABS(CHECKSUM(NEWID())) % 3
            DECLARE @j INT = 1
            
            WHILE @j <= @NumDetalles
            BEGIN
                -- Seleccionar producto con stock en almacén origen
                DECLARE @ProductoId INT, @StockOrigen INT
                
                SELECT TOP 1 
                    @ProductoId = id_producto, 
                    @StockOrigen = stock
                FROM ProductoAlmacen
                WHERE id_almacen = @AlmacenOrigen 
                AND stock > 10
                ORDER BY NEWID()
                
                IF @StockOrigen IS NOT NULL AND @StockOrigen > 0
                BEGIN
                    DECLARE @CantidadTraspaso INT = 1 + ABS(CHECKSUM(NEWID())) % CASE 
                        WHEN @StockOrigen > 30 THEN 30 
                        ELSE @StockOrigen - 1 
                    END
                    
                    IF NOT EXISTS (SELECT 1 FROM DetalleTraspaso 
                                  WHERE nro_traspaso = @TraspasoId 
                                  AND id_producto = @ProductoId 
                                  AND id_almacen = @AlmacenOrigen)
                    BEGIN
                        INSERT INTO DetalleTraspaso (cantidad, nro_traspaso, id_producto, id_almacen)
                        VALUES (@CantidadTraspaso, @TraspasoId, @ProductoId, @AlmacenOrigen)
                        
                        -- Actualizar stocks
                        UPDATE ProductoAlmacen 
                        SET stock = stock - @CantidadTraspaso
                        WHERE id_producto = @ProductoId AND id_almacen = @AlmacenOrigen
                        
                        -- Verificar si existe en destino
                        IF EXISTS (SELECT 1 FROM ProductoAlmacen WHERE id_producto = @ProductoId AND id_almacen = @AlmacenDestino)
                        BEGIN
                            UPDATE ProductoAlmacen 
                            SET stock = stock + @CantidadTraspaso
                            WHERE id_producto = @ProductoId AND id_almacen = @AlmacenDestino
                        END
                        ELSE
                        BEGIN
                            INSERT INTO ProductoAlmacen (id_producto, id_almacen, stock)
                            VALUES (@ProductoId, @AlmacenDestino, @CantidadTraspaso)
                        END
                    END
                END
                
                SET @j = @j + 1
            END
            
            IF @i % 100 = 0
                PRINT CONCAT('Procesados ', @i, ' de ', @Cantidad, ' traspasos...')
            
            SET @i = @i + 1
        END
        
        COMMIT TRANSACTION
        PRINT 'Traspasos generados exitosamente.'
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO

-- =============================================
-- PROCEDIMIENTO: SP_Generar_NotaVenta
-- =============================================
CREATE OR ALTER PROCEDURE SP_Generar_NotaVenta
    @Cantidad INT = 15000,
    @StartDate DATE = '2022-01-01',
    @EndDate DATE = '2025-01-01',
    @GenerarComprasSiNoHayStock BIT = 0
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        DECLARE @i INT = 1
        DECLARE @BatchSize INT = 500
        DECLARE @CurrentBatch INT = 0
        DECLARE @VentasOmitidas INT = 0
        
        PRINT 'Generando NotaVenta y DetalleVenta...'
        PRINT 'Esto puede tardar varios minutos para 15,000 ventas...'
        
        WHILE @i <= @Cantidad
        BEGIN
            IF @CurrentBatch = 0
                BEGIN TRANSACTION
            
            -- Seleccionar cliente y empleado vendedor/cajero
            DECLARE @ClienteId INT = (SELECT TOP 1 id_cliente FROM Cliente ORDER BY NEWID())
            DECLARE @EmpleadoId INT = (SELECT TOP 1 id_empleado FROM Empleado 
                                      WHERE id_cargo IN (3, 4) ORDER BY NEWID())  -- Vendedor o Cajero
            
            -- Generar fecha con ligera estacionalidad (más ventas en diciembre)
            DECLARE @FechaVenta DATE
            DECLARE @Mes INT = ABS(CHECKSUM(NEWID())) % 12 + 1
            IF @Mes = 12  -- Diciembre tiene más probabilidad
                SET @FechaVenta = DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 30, CONCAT(YEAR(@StartDate) + ABS(CHECKSUM(NEWID())) % 3, '-12-01'))
            ELSE
                SET @FechaVenta = DATEADD(DAY, ABS(CHECKSUM(NEWID())) % DATEDIFF(DAY, @StartDate, @EndDate), @StartDate)
            
            -- Insertar NotaVenta con monto temporal
            INSERT INTO NotaVenta (fecha, monto, id_cliente, id_empleado)
            VALUES (@FechaVenta, 0, @ClienteId, @EmpleadoId)
            
            DECLARE @VentaId INT = SCOPE_IDENTITY()
            DECLARE @MontoTotalVenta DECIMAL(12,2) = 0
            DECLARE @VentaValida BIT = 0
            
            -- Generar entre 1 y 4 detalles por venta (promedio 1.5)
            DECLARE @NumDetalles INT = CASE 
                WHEN ABS(CHECKSUM(NEWID())) % 100 < 60 THEN 1  -- 60% una línea
                WHEN ABS(CHECKSUM(NEWID())) % 100 < 85 THEN 2  -- 25% dos líneas
                WHEN ABS(CHECKSUM(NEWID())) % 100 < 95 THEN 3  -- 10% tres líneas
                ELSE 4                                           -- 5% cuatro líneas
            END
            
            DECLARE @j INT = 1
            DECLARE @ProductosUsados TABLE (id_producto INT, id_almacen INT)
            DELETE FROM @ProductosUsados
            
            WHILE @j <= @NumDetalles
            BEGIN
                -- Seleccionar producto con stock disponible
                DECLARE @ProductoId INT, @AlmacenId INT, @StockDisponible INT
                
                SELECT TOP 1 
                    @ProductoId = pa.id_producto, 
                    @AlmacenId = pa.id_almacen, 
                    @StockDisponible = pa.stock
                FROM ProductoAlmacen pa
                WHERE pa.stock > 0
                AND NOT EXISTS (SELECT 1 FROM @ProductosUsados pu 
                               WHERE pu.id_producto = pa.id_producto 
                               AND pu.id_almacen = pa.id_almacen)
                ORDER BY NEWID()
                
                IF @StockDisponible IS NOT NULL AND @StockDisponible > 0
                BEGIN
                    -- Cantidad vendida (generalmente 1-3 unidades)
                    DECLARE @CantidadVenta INT = CASE 
                        WHEN ABS(CHECKSUM(NEWID())) % 100 < 70 THEN 1  -- 70% vende 1
                        WHEN ABS(CHECKSUM(NEWID())) % 100 < 90 THEN 2  -- 20% vende 2
                        ELSE 3                                           -- 10% vende 3
                    END
                    
                    -- Ajustar cantidad si no hay suficiente stock
                    IF @CantidadVenta > @StockDisponible
                        SET @CantidadVenta = @StockDisponible
                    
                    -- Obtener precio de venta actual
                    DECLARE @PrecioVenta DECIMAL(12,2) = (
                        SELECT TOP 1 precio 
                        FROM Precios 
                        WHERE id_producto = @ProductoId 
                        AND fecha <= @FechaVenta
                        ORDER BY fecha DESC
                    )
                    
                    -- Si no hay precio, calcular con margen del 30%
                    IF @PrecioVenta IS NULL
                    BEGIN
                        DECLARE @PrecioCompra DECIMAL(12,2) = (SELECT precio_compra FROM ProductoLente WHERE id_producto = @ProductoId)
                        SET @PrecioVenta = @PrecioCompra * 1.3
                    END
                    
                    INSERT INTO DetalleVenta (cantidad, precio_venta, id_venta, id_producto, id_almacen)
                    VALUES (@CantidadVenta, @PrecioVenta, @VentaId, @ProductoId, @AlmacenId)
                    
                    -- Actualizar stock
                    UPDATE ProductoAlmacen 
                    SET stock = stock - @CantidadVenta
                    WHERE id_producto = @ProductoId AND id_almacen = @AlmacenId
                    
                    SET @MontoTotalVenta = @MontoTotalVenta + (@CantidadVenta * @PrecioVenta)
                    SET @VentaValida = 1
                    
                    INSERT INTO @ProductosUsados VALUES (@ProductoId, @AlmacenId)
                END
                ELSE IF @GenerarComprasSiNoHayStock = 1
                BEGIN
                    -- Opción para generar compra automática si no hay stock
                    PRINT 'Stock insuficiente, generando compra automática...'
                    -- Aquí podrías llamar a un SP para generar una compra
                END
                
                SET @j = @j + 1
            END
            
            IF @VentaValida = 1
            BEGIN
                -- Actualizar monto total de la venta
                UPDATE NotaVenta SET monto = @MontoTotalVenta WHERE id_venta = @VentaId
            END
            ELSE
            BEGIN
                -- Si no se pudo generar ningún detalle, eliminar la venta
                DELETE FROM NotaVenta WHERE id_venta = @VentaId
                SET @VentasOmitidas = @VentasOmitidas + 1
            END
            
            SET @CurrentBatch = @CurrentBatch + 1
            
            -- Commit por lotes
            IF @CurrentBatch >= @BatchSize
            BEGIN
                COMMIT TRANSACTION
                SET @CurrentBatch = 0
                PRINT CONCAT('Procesadas ', @i - @VentasOmitidas, ' ventas válidas de ', @i, ' intentadas...')
            END
            
            SET @i = @i + 1
        END
        
        -- Commit final
        IF @CurrentBatch > 0
            COMMIT TRANSACTION
        
        PRINT CONCAT('NotaVenta generadas exitosamente. Total válidas: ', @Cantidad - @VentasOmitidas, ' de ', @Cantidad)
        IF @VentasOmitidas > 0
            PRINT CONCAT('Ventas omitidas por falta de stock: ', @VentasOmitidas)
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO

-- =============================================
-- PROCEDIMIENTO: SP_Ejecutar_Poblado_Total
-- =============================================
CREATE OR ALTER PROCEDURE SP_Ejecutar_Poblado_Total
    @StartDate DATE = '2022-01-01',
    @EndDate DATE = '2025-01-01',
    @CantidadPersonas INT = 500,
    @CantidadProveedores INT = 10,
    @CantidadAlmacenes INT = 3,
    @CantidadModelos INT = 40,
    @CantidadProductos INT = 40,
    @CantidadCompras INT = 1000,
    @CantidadIngresos INT = 1000,
    @CantidadEgresos INT = 500,
    @CantidadTraspasos INT = 500,
    @CantidadVentas INT = 15000,
    @LimpiarDatosExistentes BIT = 0
AS
BEGIN
    SET NOCOUNT ON
    
    PRINT '=================================================='
    PRINT 'INICIANDO POBLACIÓN COMPLETA DE BASE DE DATOS'
    PRINT '=================================================='
    PRINT ''
    
    -- Opcional: Limpiar datos existentes (comentado por defecto)
    IF @LimpiarDatosExistentes = 1
    BEGIN
        PRINT 'LIMPIANDO DATOS EXISTENTES...'
        -- DELETE FROM DetalleVenta
        -- DELETE FROM NotaVenta
        -- DELETE FROM DetalleTraspaso
        -- DELETE FROM Traspaso
        -- DELETE FROM DetalleEgreso
        -- DELETE FROM notaEgreso
        -- DELETE FROM DetalleIngreso
        -- DELETE FROM notaIngreso
        -- DELETE FROM DetalleCompra
        -- DELETE FROM NotaCompra
        -- DELETE FROM Precios
        -- DELETE FROM ProductoAlmacen
        -- DELETE FROM ProductoLente
        -- DELETE FROM Empleado
        -- DELETE FROM Cliente
        -- DELETE FROM Modelo
        -- DELETE FROM ProveedorJuridico
        -- DELETE FROM Almacen
        -- DELETE FROM Marca
        -- DELETE FROM Categoria
        -- DELETE FROM Persona
        -- DELETE FROM Cargo
        PRINT 'Limpieza completada.'
    END
    
    BEGIN TRY
        -- 1. Poblar catálogos base
        PRINT ''
        PRINT '1. POBLANDO CATÁLOGOS BASE...'
        EXEC SP_Poblar_Catalogos 
            @StartDate = @StartDate, 
            @EndDate = @EndDate, 
            @CantidadPersonas = @CantidadPersonas,
            @CantidadProveedores = @CantidadProveedores,
            @CantidadAlmacenes = @CantidadAlmacenes
        
        -- 2. Poblar modelos y productos
        PRINT ''
        PRINT '2. POBLANDO MODELOS Y PRODUCTOS...'
        EXEC SP_Poblar_ModelosYProductos 
            @CantidadModelos = @CantidadModelos,
            @CantidadProductos = @CantidadProductos
        
        -- 3. Poblar inventario inicial y precios
        PRINT ''
        PRINT '3. POBLANDO INVENTARIO Y PRECIOS...'
        EXEC SP_Poblar_ProductoAlmacen_Y_Precios
        
        -- 4. Generar compras
        PRINT ''
        PRINT '4. GENERANDO COMPRAS...'
        EXEC SP_Generar_NotaCompra 
            @Cantidad = @CantidadCompras,
            @StartDate = @StartDate,
            @EndDate = @EndDate
        
        -- 5. Generar ingresos
        PRINT ''
        PRINT '5. GENERANDO INGRESOS...'
        EXEC SP_Generar_NotaIngreso 
            @Cantidad = @CantidadIngresos,
            @StartDate = @StartDate,
            @EndDate = @EndDate
        
        -- 6. Generar egresos
        PRINT ''
        PRINT '6. GENERANDO EGRESOS...'
        EXEC SP_Generar_NotaEgreso 
            @Cantidad = @CantidadEgresos,
            @StartDate = @StartDate,
            @EndDate = @EndDate
        
        -- 7. Generar traspasos
        PRINT ''
        PRINT '7. GENERANDO TRASPASOS...'
        EXEC SP_Generar_Traspasos 
            @Cantidad = @CantidadTraspasos,
            @StartDate = @StartDate,
            @EndDate = @EndDate
        
        -- 8. Generar ventas (último para usar todo el stock disponible)
        PRINT ''
        PRINT '8. GENERANDO VENTAS (puede tardar varios minutos)...'
        EXEC SP_Generar_NotaVenta 
            @Cantidad = @CantidadVentas,
            @StartDate = @StartDate,
            @EndDate = @EndDate,
            @GenerarComprasSiNoHayStock = 0
        
        PRINT ''
        PRINT '=================================================='
        PRINT 'POBLACIÓN COMPLETADA EXITOSAMENTE'
        PRINT '=================================================='
        
        -- Mostrar resumen
        PRINT ''
        PRINT 'RESUMEN DE DATOS INSERTADOS:'
        PRINT '-----------------------------'
        PRINT CONCAT('Personas: ', (SELECT COUNT(*) FROM Persona))
        PRINT CONCAT('Clientes: ', (SELECT COUNT(*) FROM Cliente))
        PRINT CONCAT('Empleados: ', (SELECT COUNT(*) FROM Empleado))
        PRINT CONCAT('Productos: ', (SELECT COUNT(*) FROM ProductoLente))
        PRINT CONCAT('Compras: ', (SELECT COUNT(*) FROM NotaCompra))
        PRINT CONCAT('Ventas: ', (SELECT COUNT(*) FROM NotaVenta))
        PRINT CONCAT('Ingresos: ', (SELECT COUNT(*) FROM notaIngreso))
        PRINT CONCAT('Egresos: ', (SELECT COUNT(*) FROM notaEgreso))
        PRINT CONCAT('Traspasos: ', (SELECT COUNT(*) FROM Traspaso))
        PRINT ''
        PRINT 'Stock actual por almacén:'
        SELECT a.ubicacion, SUM(pa.stock) as StockTotal
        FROM ProductoAlmacen pa
        INNER JOIN Almacen a ON pa.id_almacen = a.id_almacen
        GROUP BY a.ubicacion
        
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        PRINT ''
        PRINT 'ERROR EN LA POBLACIÓN:'
        PRINT @ErrorMessage
        
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO
select * from DetalleVenta
-- =============================================
-- BLOQUE DE EJECUCIÓN
-- =============================================
-- Descomente las siguientes líneas para ejecutar el poblado completo


USE ProyectoTiendaOpticaOficial
GO

-- Ejecutar con parámetros por defecto
EXEC SP_Ejecutar_Poblado_Total

-- O ejecutar con parámetros personalizados:
EXEC SP_Ejecutar_Poblado_Total 
    @StartDate = '2022-01-01',
    @EndDate = '2025-01-01',
    @CantidadPersonas = 500,
    @CantidadProveedores = 10,
    @CantidadAlmacenes = 3,
    @CantidadModelos = 40,
    @CantidadProductos = 40,
    @CantidadCompras = 1000,
    @CantidadIngresos = 1000,
    @CantidadEgresos = 500,
    @CantidadTraspasos = 500,
    @CantidadVentas = 15000,
    @LimpiarDatosExistentes = 0

select * from notaEgreso
EXEC SP_Ejecutar_Poblado_Total
GO

USE ProyectoTiendaOpticaOficial
GO

-- RESUMEN DE DATOS ACTUALES
PRINT 'RESUMEN DE DATOS EN LA BASE DE DATOS:'
PRINT '======================================'
PRINT ''

SELECT 'Personas' as Tabla, COUNT(*) as Total FROM Persona
UNION ALL
SELECT 'Clientes', COUNT(*) FROM Cliente
UNION ALL
SELECT 'Empleados', COUNT(*) FROM Empleado
UNION ALL
SELECT 'Productos', COUNT(*) FROM ProductoLente
UNION ALL
SELECT 'Compras', COUNT(*) FROM NotaCompra
UNION ALL
SELECT 'Ventas', COUNT(*) FROM NotaVenta
UNION ALL
SELECT 'Ingresos', COUNT(*) FROM notaIngreso
UNION ALL
SELECT 'Egresos', COUNT(*) FROM notaEgreso
UNION ALL
SELECT 'Traspasos', COUNT(*) FROM Traspaso

PRINT ''
PRINT 'Stock actual por almacén:'

SELECT 
    a.ubicacion as Almacén, 
    SUM(pa.stock) as StockTotal
FROM ProductoAlmacen pa
INNER JOIN Almacen a ON pa.id_almacen = a.id_almacen
GROUP BY a.ubicacion

-- Ver detalles de cada tabla
PRINT ''
PRINT 'MUESTRAS DE DATOS:'
PRINT '==================='

SELECT TOP 10 * FROM Persona
SELECT TOP 10 * FROM Cliente
SELECT TOP 10 * FROM Empleado
SELECT TOP 10 * FROM NotaVenta
SELECT TOP 10 * FROM notaEgreso





-- =============================================
-- PROCEDIMIENTO: SP_Ejecutar_Poblado_Total (CORREGIDO)
-- =============================================
CREATE OR ALTER PROCEDURE SP_Ejecutar_Poblado_Total
    @StartDate DATE = '2022-01-01',
    @EndDate DATE = '2025-01-01',
    @CantidadPersonas INT = 500,
    @CantidadProveedores INT = 10,
    @CantidadAlmacenes INT = 3,
    @CantidadModelos INT = 40,
    @CantidadProductos INT = 40,
    @CantidadCompras INT = 1000,
    @CantidadIngresos INT = 1000,
    @CantidadEgresos INT = 500,
    @CantidadTraspasos INT = 500,
    @CantidadVentas INT = 15000,
    @LimpiarDatosExistentes BIT = 0
AS
BEGIN
    SET NOCOUNT ON
    
    PRINT '=================================================='
    PRINT 'INICIANDO POBLACIÓN COMPLETA DE BASE DE DATOS'
    PRINT '=================================================='
    PRINT ''
    
    -- Opcional: Limpiar datos existentes
    IF @LimpiarDatosExistentes = 1
    BEGIN
        PRINT 'LIMPIANDO DATOS EXISTENTES...'
        DELETE FROM DetalleVenta
        DELETE FROM NotaVenta
        DELETE FROM DetalleTraspaso
        DELETE FROM Traspaso
        DELETE FROM DetalleEgreso
        DELETE FROM notaEgreso
        DELETE FROM DetalleIngreso
        DELETE FROM notaIngreso
        DELETE FROM DetalleCompra
        DELETE FROM NotaCompra
        DELETE FROM Precios
        DELETE FROM ProductoAlmacen
        DELETE FROM ProductoLente
        DELETE FROM Empleado
        DELETE FROM Cliente
        DELETE FROM Modelo
        DELETE FROM ProveedorJuridico
        DELETE FROM Almacen
        DELETE FROM Marca
        DELETE FROM Categoria
        DELETE FROM Persona
        DELETE FROM Cargo
        PRINT 'Limpieza completada.'
    END
    
    BEGIN TRY
        -- 1. Poblar catálogos base
        PRINT ''
        PRINT '1. POBLANDO CATÁLOGOS BASE...'
        EXEC SP_Poblar_Catalogos 
            @StartDate = @StartDate, 
            @EndDate = @EndDate, 
            @CantidadPersonas = @CantidadPersonas,
            @CantidadProveedores = @CantidadProveedores,
            @CantidadAlmacenes = @CantidadAlmacenes
        
        -- 2. Poblar modelos y productos
        PRINT ''
        PRINT '2. POBLANDO MODELOS Y PRODUCTOS...'
        EXEC SP_Poblar_ModelosYProductos 
            @CantidadModelos = @CantidadModelos,
            @CantidadProductos = @CantidadProductos
        
        -- 3. Poblar inventario inicial y precios
        PRINT ''
        PRINT '3. POBLANDO INVENTARIO Y PRECIOS...'
        EXEC SP_Poblar_ProductoAlmacen_Y_Precios
        
        -- 4. Generar compras
        PRINT ''
        PRINT '4. GENERANDO COMPRAS...'
        EXEC SP_Generar_NotaCompra 
            @Cantidad = @CantidadCompras,
            @StartDate = @StartDate,
            @EndDate = @EndDate
        
        -- 5. Generar ingresos
        PRINT ''
        PRINT '5. GENERANDO INGRESOS...'
        EXEC SP_Generar_NotaIngreso 
            @Cantidad = @CantidadIngresos,
            @StartDate = @StartDate,
            @EndDate = @EndDate
        
        -- 6. Generar egresos
        PRINT ''
        PRINT '6. GENERANDO EGRESOS...'
        EXEC SP_Generar_NotaEgreso 
            @Cantidad = @CantidadEgresos,
            @StartDate = @StartDate,
            @EndDate = @EndDate
        
        -- 7. Generar traspasos
        PRINT ''
        PRINT '7. GENERANDO TRASPASOS...'
        EXEC SP_Generar_Traspasos 
            @Cantidad = @CantidadTraspasos,
            @StartDate = @StartDate,
            @EndDate = @EndDate
        
        -- 8. Generar ventas (último para usar todo el stock disponible)
        PRINT ''
        PRINT '8. GENERANDO VENTAS (puede tardar varios minutos)...'
        EXEC SP_Generar_NotaVenta 
            @Cantidad = @CantidadVentas,
            @StartDate = @StartDate,
            @EndDate = @EndDate,
            @GenerarComprasSiNoHayStock = 0
        
        PRINT ''
        PRINT '=================================================='
        PRINT 'POBLACIÓN COMPLETADA EXITOSAMENTE'
        PRINT '=================================================='
        
        -- VARIABLES PARA EL RESUMEN
        DECLARE @TotalPersonas INT = (SELECT COUNT(*) FROM Persona)
        DECLARE @TotalClientes INT = (SELECT COUNT(*) FROM Cliente)
        DECLARE @TotalEmpleados INT = (SELECT COUNT(*) FROM Empleado)
        DECLARE @TotalProductos INT = (SELECT COUNT(*) FROM ProductoLente)
        DECLARE @TotalCompras INT = (SELECT COUNT(*) FROM NotaCompra)
        DECLARE @TotalVentas INT = (SELECT COUNT(*) FROM NotaVenta)
        DECLARE @TotalIngresos INT = (SELECT COUNT(*) FROM notaIngreso)
        DECLARE @TotalEgresos INT = (SELECT COUNT(*) FROM notaEgreso)
        DECLARE @TotalTraspasos INT = (SELECT COUNT(*) FROM Traspaso)
        
        -- Mostrar resumen
        PRINT ''
        PRINT 'RESUMEN DE DATOS INSERTADOS:'
        PRINT '-----------------------------'
        PRINT CONCAT('Personas: ', @TotalPersonas)
        PRINT CONCAT('Clientes: ', @TotalClientes)
        PRINT CONCAT('Empleados: ', @TotalEmpleados)
        PRINT CONCAT('Productos: ', @TotalProductos)
        PRINT CONCAT('Compras: ', @TotalCompras)
        PRINT CONCAT('Ventas: ', @TotalVentas)
        PRINT CONCAT('Ingresos: ', @TotalIngresos)
        PRINT CONCAT('Egresos: ', @TotalEgresos)
        PRINT CONCAT('Traspasos: ', @TotalTraspasos)
        PRINT ''
        PRINT 'Stock actual por almacén:'
        
        -- Mostrar stock por almacén
        SELECT 
            a.ubicacion, 
            SUM(pa.stock) as StockTotal
        FROM ProductoAlmacen pa
        INNER JOIN Almacen a ON pa.id_almacen = a.id_almacen
        GROUP BY a.ubicacion
        
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        PRINT ''
        PRINT 'ERROR EN LA POBLACIÓN:'
        PRINT @ErrorMessage
        
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO

select * from Cliente
-- =============================================
-- GUÍA DE USO
-- =============================================
-- 1. Abra SQL Server Management Studio (SSMS)
-- 2. Conéctese a su servidor SQL Server
-- 3. Asegúrese de que la base de datos ProyectoTiendaOpticaOficial existe
-- 4. Ejecute este script completo (F5)
-- 5. Para poblar los datos, descomente y ejecute el bloque EXEC SP_Ejecutar_Poblado_Total
-- 6. Los parámetros son ajustables según sus necesidades
-- 7. El proceso completo tardará aproximadamente 5-10 minutos para 15,000 ventas
-- 8. Revise el resumen al final para verificar los datos insertados
-- =============================================


USE ProyectoTiendaOpticaOficial
GO

-- =============================================
-- VERSIÓN SIMPLE Y RÁPIDA
-- =============================================

SELECT 'Cargo' as Tabla, COUNT(*) as Total FROM Cargo
UNION ALL SELECT 'Persona', COUNT(*) FROM Persona
UNION ALL SELECT 'Categoria', COUNT(*) FROM Categoria
UNION ALL SELECT 'Marca', COUNT(*) FROM Marca
UNION ALL SELECT 'Modelo', COUNT(*) FROM Modelo
UNION ALL SELECT 'Almacen', COUNT(*) FROM Almacen
UNION ALL SELECT 'ProveedorJuridico', COUNT(*) FROM ProveedorJuridico
UNION ALL SELECT 'Cliente', COUNT(*) FROM Cliente
UNION ALL SELECT 'Empleado', COUNT(*) FROM Empleado
UNION ALL SELECT 'ProductoLente', COUNT(*) FROM ProductoLente
UNION ALL SELECT 'ProductoAlmacen', COUNT(*) FROM ProductoAlmacen
UNION ALL SELECT 'Precios', COUNT(*) FROM Precios
UNION ALL SELECT 'NotaCompra', COUNT(*) FROM NotaCompra
UNION ALL SELECT 'DetalleCompra', COUNT(*) FROM DetalleCompra
UNION ALL SELECT 'NotaVenta', COUNT(*) FROM NotaVenta
UNION ALL SELECT 'DetalleVenta', COUNT(*) FROM DetalleVenta
UNION ALL SELECT 'notaIngreso', COUNT(*) FROM notaIngreso
UNION ALL SELECT 'DetalleIngreso', COUNT(*) FROM DetalleIngreso
UNION ALL SELECT 'notaEgreso', COUNT(*) FROM notaEgreso
UNION ALL SELECT 'DetalleEgreso', COUNT(*) FROM DetalleEgreso
UNION ALL SELECT 'Traspaso', COUNT(*) FROM Traspaso
UNION ALL SELECT 'DetalleTraspaso', COUNT(*) FROM DetalleTraspaso
ORDER BY Total DESC
GO
select * from Cargo

select * from ProductoLente
-- Insertamos algunos datos de ejemplo para que sea útil
INSERT INTO PublicoObjetivo (nombre) VALUES ('Hombre'), ('Mujer'), ('Niño'), ('Unisex'),('Niña');

ALTER TABLE ProductoLente
ADD id_publico INT;

ALTER TABLE ProductoLente
ADD CONSTRAINT FK_Producto_PublicoObjetivo -- Nombre de la regla
FOREIGN KEY (id_publico)                    -- Columna en Producto
REFERENCES PublicoObjetivo(id_publico);     -- Columna en la otra tabla

Select * from Categoria
select * From Marca
select * from ProductoLente
select * from PublicoObjetivo




USE ProyectoTiendaOpticaOficial
GO

-- =============================================
-- ACTUALIZACIÓN MASIVA DE PRODUCTOS CON DATOS REALISTAS
-- =============================================

BEGIN TRANSACTION

-- =============================================
-- CATEGORÍA 1: LENTES DE SOL (17 productos)
-- =============================================

-- Producto 1: Ray-Ban Aviator (Categoría: Sol, Marca: 9=Armani)
UPDATE ProductoLente SET 
    nombre = 'Armani Exchange Aviator AX4091S',
    descripcion = 'Lentes aviador clasicos con lentes polarizadas, montura metálica ligera, protección UV400',
    material_montura = 'Metal (Acero inoxidable)',
    material_lente = 'Policarbonato polarizado',
    id_publico = 4  -- Unisex
WHERE id_producto = 1;

-- Producto 3: Ray-Ban Wayfarer (Categoría: Sol, Marca: 12=Police)
UPDATE ProductoLente SET 
    nombre = 'Police Urban Style SPL919',
    descripcion = 'Lentes cuadrados estilo urbano, lentes con protección UV, montura acetato resistente, diseño moderno',
    material_montura = 'Acetato italiano',
    material_lente = 'CR-39 con filtro UV',
    id_publico = 1  -- Hombre
WHERE id_producto = 3

-- Producto 4: Oakley Sport (Categoría: Sol, Marca: 10=Dior)
UPDATE ProductoLente SET 
    nombre = 'Dior Stellaire S1U Oversized',
    descripcion = 'Lentes oversized glamurosos, montura metálica dorada, lentes degradadas, estilo femenino elegante',
    material_montura = 'Metal dorado',
    material_lente = 'Cristal degradado',
    id_publico = 2  -- Mujer
WHERE id_producto = 4

-- Producto 8: Dolce & Gabbana Fashion (Categoría: Sol, Marca: 8=Dolce & Gabbana)
UPDATE ProductoLente SET 
    nombre = 'Dolce & Gabbana DG4348 Cat-Eye',
    descripcion = 'Lentes estilo ojo de gato con cristales decorativos, montura acetato con diseño floral',
    material_montura = 'Acetato premium',
    material_lente = 'Policarbonato UV400',
    id_publico = 2  -- Mujer
WHERE id_producto = 8

-- Producto 9: Arnette Sporty (Categoría: Sol, Marca: 20=Arnette)
UPDATE ProductoLente SET 
    nombre = 'Arnette Fastball AN4202 Deportivo',
    descripcion = 'Lentes deportivos con diseño, montura ultraligera y flexible, ideal para actividades al aire libre',
    material_montura = 'TR90 (Grilamid)',
    material_lente = 'Policarbonato resistente',
    id_publico = 1  -- Hombre
WHERE id_producto = 9

-- Producto 10: Tom Ford Luxury (Categoría: Sol, Marca: 6=Tom Ford)
UPDATE ProductoLente SET 
    nombre = 'Tom Ford Henry TF248 Clásico',
    descripcion = 'Lentes de lujo con distintivo T metálico en varillas, montura acetato grueso, polarizadas premium',
    material_montura = 'Acetato italiano grueso',
    material_lente = 'Cristal polarizado',
    id_publico = 4  -- Unisex
WHERE id_producto = 10

-- Producto 11: Tom Ford (Categoría: Sol, Marca: 6=Tom Ford)
UPDATE ProductoLente SET 
    nombre = 'Tom Ford Marko TF144 Aviator',
    descripcion = 'moderno con doble puente, lentes espejadas azules, montura metal premium, estilo contemporáneo',
    material_montura = 'Titanio pulido',
    material_lente = 'Cristal espejado',
    id_publico = 1  -- Hombre
WHERE id_producto = 11

-- Producto 14: Calvin Klein Minimal (Categoría: Sol, Marca: 16=Calvin Klein)
UPDATE ProductoLente SET 
    nombre = 'Calvin Klein CK18506S Minimalista',
    descripcion = 'Diseño minimalista rectangular, montura delgada, lentes con protección UV, estilo urbano unisex',
    material_montura = 'Aluminio anodizado',
    material_lente = 'CR-39 antirreflejo',
    id_publico = 4  -- Unisex
WHERE id_producto = 14

-- Producto 16: Police Urban (Categoría: Sol, Marca: 12=Police)
UPDATE ProductoLente SET 
    nombre = 'Police Momentum SPL967 Urban',
    descripcion = 'Lentes deportivos urbanos, montura semi-aro, lentes espejadas, ideal para estilo juvenil',
    material_montura = 'Metal y nylon',
    material_lente = 'Policarbonato espejado',
    id_publico = 1  -- Hombre
WHERE id_producto = 16

-- Producto 17: Polaroid Value (Categoría: Sol, Marca: 19=Polaroid)
UPDATE ProductoLente SET 
    nombre = 'Polaroid PLD2053 Polarizado Sport',
    descripcion = 'Lentes deportivos con tecnología polarizada, montura flexible, excelente relación calidad-precio',
    material_montura = 'TR90 flexible',
    material_lente = 'TAC polarizado',
    id_publico = 1  -- Hombre
WHERE id_producto = 17

-- Producto 25: Lacoste Sport (Categoría: Sol, Marca: 17=Lacoste)
UPDATE ProductoLente SET 
    nombre = 'Lacoste L933S Deportivo Elegante',
    descripcion = 'Lentes deportivo-elegantes, montura ligera, diseño francés sofisticado, protección UV completa',
    material_montura = 'Acetato deportivo',
    material_lente = 'Policarbonato UV400',
    id_publico = 1  -- Hombre
WHERE id_producto = 25

-- Producto 26: Hugo Boss Executive (Categoría: Sol, Marca: 18=Hugo Boss)
UPDATE ProductoLente SET 
    nombre = 'Hugo Boss BOSS1150S Ejecutivo',
    descripcion = 'Lentes ejecutivos con diseño sofisticado alemán, montura rectangular, ideal para profesionales',
    material_montura = 'Acero inoxidable',
    material_lente = 'CR-39 polarizado',
    id_publico = 1  -- Hombre
WHERE id_producto = 26

-- Producto 29: Oakley Prizm (Categoría: Sol, Marca: 2=Oakley)
UPDATE ProductoLente SET 
    nombre = 'Oakley Holbrook OO9102 Prizm',
    descripcion = 'Tecnología Prizm para mejor contraste de colores,Matter resistente, diseño icónico cuadrado',
    material_montura = 'O Matter™ (Policarbonato)',
    material_lente = 'Plutonite® Prizm',
    id_publico = 1  -- Hombre
WHERE id_producto = 29

-- Producto 30: Ralph Lauren Preppy (Categoría: Sol, Marca: 14=Ralph Lauren)
UPDATE ProductoLente SET 
    nombre = 'Ralph Lauren RL8164 Preppy Style',
    descripcion = 'Estilo americano clásico, montura tortoise elegante, lentes degradadas marrones, diseño atemporal',
    material_montura = 'Acetato tortoise',
    material_lente = 'Cristal degradado',
    id_publico = 4  -- Unisex
WHERE id_producto = 30

-- Producto 32: Ralph Lauren Classic (Categoría: Sol, Marca: 19=Polaroid)
UPDATE ProductoLente SET 
    nombre = 'Polaroid PLD4097S Mujer Fashion',
    descripcion = 'Lentes femeninos con diseño mariposa,detalles florales, lentes polarizadas, protección UV',
    material_montura = 'Acetato con detalles',
    material_lente = 'TAC polarizado',
    id_publico = 2  -- Mujer
WHERE id_producto = 32

-- Producto 33: Hugo Boss Sport (Categoría: Sol, Marca: 14=Ralph Lauren)
UPDATE ProductoLente SET 
    nombre = 'Ralph Lauren RL7059 Sport Chic',
    descripcion = 'Combinación deportiva y elegante, montura envolvente, ideal para golf y actividades outdoor premium',
    material_montura = 'Metal flexible',
    material_lente = 'Policarbonato premium',
    id_publico = 1  -- Hombre
WHERE id_producto = 33

-- Producto 34: Arnette Youth (Categoría: Sol, Marca: 20=Arnette)
UPDATE ProductoLente SET 
    nombre = 'Arnette Slickster AN4185 Juvenil',
    descripcion = 'Diseño juvenil, montura económica resistente, lentes con protección solar, ideal para adolescentes',
    material_montura = 'Plástico reforzado',
    material_lente = 'Acrílico UV',
    id_publico = 1  -- Hombre
WHERE id_producto = 34

-- =============================================
-- CATEGORÍA 2: LENTES GRADUADOS (12 productos)
-- =============================================

-- Producto 5: Tom Ford Optical (Categoría: Graduados, Marca: 6=Tom Ford)
UPDATE ProductoLente SET 
    nombre = 'Tom Ford FT5424 Óptico Premium',
    descripcion = 'Montura óptica cuadrada de lujo, acetato italiano , apta para lentes progresivos y bifocales',
    material_montura = 'Acetato italiano premium',
    material_lente = 'CR-39 monofocal',
    id_publico = 1  -- Hombre
WHERE id_producto = 5

-- Producto 6: Arnette Frame (Categoría: Graduados, Marca: 20=Arnette)
UPDATE ProductoLente SET 
    nombre = 'Arnette AN7181 Montura Deportiva',
    descripcion = 'Montura deportiva flexible para graduación, material irrompible, diseño ergonómico para uso diario',
    material_montura = 'TR90 flexible',
    material_lente = 'Policarbonato graduable',
    id_publico = 1  -- Hombre
WHERE id_producto = 6

-- Producto 7: Dolce & Gabbana Optical (Categoría: Graduados, Marca: 8=Dolce & Gabbana)
UPDATE ProductoLente SET 
    nombre = 'Dolce & Gabbana DG3305 Óptico',
    descripcion = 'Montura óptica femenina con , acetato con diseño barroco, elegante para uso cotidiano',
    material_montura = 'Acetato decorado',
    material_lente = 'Alto índice 1.67',
    id_publico = 2  -- Mujer
WHERE id_producto = 7

-- Producto 15: Burberry Classic (Categoría: Graduados, Marca: 7=Burberry)
UPDATE ProductoLente SET 
    nombre = 'Burberry BE2297 Check Pattern',
    descripcion = 'Montura con icónico patrón check en varillas, británico elegante, apta para lentes progresivos',
    material_montura = 'Acetato con patrón',
    material_lente = 'CR-39 antirreflejo',
    id_publico = 2  -- Mujer
WHERE id_producto = 15

-- Producto 18: Lacoste Sport Optical (Categoría: Graduados, Marca: 9=Armani)
UPDATE ProductoLente SET 
    nombre = 'Armani Exchange AX3070 Moderno',
    descripcion = 'Montura rectangular moderna, diseño urbano sofisticado, material ligero, ideal para uso profesional',
    material_montura = 'Acetato moderno',
    material_lente = 'Trivex ultraligero',
    id_publico = 1  -- Hombre
WHERE id_producto = 18

-- Producto 19: Calvin Klein Optical (Categoría: Graduados, Marca: 16=Calvin Klein)
UPDATE ProductoLente SET 
    nombre = 'Calvin Klein CK19527 Minimalista',
    descripcion = 'Diseño minimalista escandinavo, montura semi-aro delgada, perfecta para profesionales modernos',
    material_montura = 'Titanio ligero',
    material_lente = 'Alto índice 1.74',
    id_publico = 4  -- Unisex
WHERE id_producto = 19

-- Producto 20: Tom Ford Reading (Categoría: Graduados, Marca: 6=Tom Ford)
UPDATE ProductoLente SET 
    nombre = 'Tom Ford FT5661-B Blue Block',
    descripcion = 'Montura con filtro luz azul integrado, protección para pantallas, diseño ejecutivo, acetato premium',
    material_montura = 'Acetato grueso',
    material_lente = 'CR-39 blue light filter',
    id_publico = 4  -- Unisex
WHERE id_producto = 20

-- Producto 22: Ralph Lauren Preppy Optical (Categoría: Graduados, Marca: 14=Ralph Lauren)
UPDATE ProductoLente SET 
    nombre = 'Ralph Lauren RL6195 Clásico',
    descripcion = 'Montura preppy clásica americana, diseño atemporal oval, ideal para graduaciones medias a altas',
    material_montura = 'Acetato tortoise',
    material_lente = 'CR-39 estándar',
    id_publico = 4  -- Unisex
WHERE id_producto = 22

-- Producto 24: Arnette Value (Categoría: Graduados, Marca: 20=Arnette)
UPDATE ProductoLente SET 
    nombre = 'Arnette AN7190 Económico',
    descripcion = 'Montura económica resistente, diseño juvenil casual, buena relación calidad-precio para uso diario',
    material_montura = 'Plástico inyectado',
    material_lente = 'Acrílico óptico',
    id_publico = 1  -- Hombre
WHERE id_producto = 24

-- Producto 27: Ralph Lauren Vintage (Categoría: Graduados, Marca: 14=Ralph Lauren)
UPDATE ProductoLente SET 
    nombre = 'Ralph Lauren Polo PH2083 Vintage',
    descripcion = 'Diseño vintage redondo, montura metálica clásica, ideal para estilo intelectual, unisex atemporal',
    material_montura = 'Metal vintage',
    material_lente = 'Cristal mineral',
    id_publico = 4  -- Unisex
WHERE id_producto = 27

-- Producto 28: Police Frame (Categoría: Graduados, Marca: 12=Police)
UPDATE ProductoLente SET 
    nombre = 'Police VPL959 Urban Frame',
    descripcion = 'Montura urbana rectangular, diseño masculino robusto, ideal para graduaciones deportivas',
    material_montura = 'Metal y acetato',
    material_lente = 'Policarbonato resistente',
    id_publico = 1  -- Hombre
WHERE id_producto = 28

-- Producto 35: Michael Kors Fashion (Categoría: Graduados, Marca: 15=Michael Kors)
UPDATE ProductoLente SET 
    nombre = 'Michael Kors MK4058 Adrianna IV',
    descripcion = 'Montura femenina con logo MK en varillas, diseño cat-eye , acetato premium con detalles dorados',
    material_montura = 'Acetato con metal',
    material_lente = 'CR-39 antirreflejo',
    id_publico = 2  -- Mujer
WHERE id_producto = 35

-- =============================================
-- CATEGORÍA 3: LENTES DE CONTACTO (6 productos)
-- =============================================

-- Producto 2: Acuvue Monthly (Categoría: Contacto, Marca: 3=Prada)
UPDATE ProductoLente SET 
    nombre = 'Lentes de Contacto Mensuales Premium',
    descripcion = 'Lentes blandos hidrogel silicona de reemplazo mensual, alta permeabilidad , confort 30 días',
    material_montura = NULL,  -- No aplica para lentes de contacto
    material_lente = 'Hidrogel silicona',
    id_publico = 4  -- Unisex
WHERE id_producto = 2

-- Producto 12: Dailies (Categoría: Contacto, Marca: 6=Tom Ford)
UPDATE ProductoLente SET 
    nombre = 'Lentes de Contacto Diarios Desechables',
    descripcion = 'Lentes desechables de un solo uso, ultracómodos e higiénicos, ideales para uso ocasional ',
    material_montura = NULL,
    material_lente = 'Hidrogel convencional',
    id_publico = 4  -- Unisex
WHERE id_producto = 12

-- Producto 13: Toric Contact (Categoría: Contacto, Marca: 3=Prada)
UPDATE ProductoLente SET 
    nombre = 'Lentes de Contacto Tóricos para Astigmatismo',
    descripcion = 'Lentes especiales para corrección de astigmatismo, diseño estabilizado, uso mensual, máximo confort',
    material_montura = NULL,
    material_lente = 'Hidrogel silicona tórico',
    id_publico = 4  -- Unisex
WHERE id_producto = 13

-- Producto 21: Color Contact (Categoría: Contacto, Marca: 3=Prada)
UPDATE ProductoLente SET 
    nombre = 'Lentes de Contacto de Color Natural',
    descripcion = 'Lentes cosméticos con tinte natural, disponibles con o sin graduación, realzan color de ojos',
    material_montura = NULL,
    material_lente = 'Hidrogel con pigmento',
    id_publico = 2  -- Mujer
WHERE id_producto = 21

-- Producto 23: Multifocal Contact (Categoría: Contacto, Marca: 12=Police)
UPDATE ProductoLente SET 
    nombre = 'Lentes de Contacto Progresivos Multifocales',
    descripcion = 'Lentes para  con visión progresiva, diseño avanzado para visión nítida a todas las distancias',
    material_montura = NULL,
    material_lente = 'Hidrogel silicona multifocal',
    id_publico = 4  -- Unisex
WHERE id_producto = 23

-- Producto 31: Extended Wear (Categoría: Contacto, Marca: 16=Calvin Klein)
UPDATE ProductoLente SET 
    nombre = 'Lentes de Contacto Uso Extendido 30 Días',
    descripcion = 'Lentes de uso continuo día y noche hasta 30 días, alta transmisibilidad de oxígeno',
    material_montura = NULL,
    material_lente = 'Hidrogel silicona avanzado',
    id_publico = 4  -- Unisex
WHERE id_producto = 31


UPDATE ProductoLente SET 
    nombre = 'Dior SoStellaire 1 Aviator Premium',
    descripcion = 'Lentes aviador de lujo con lentes espejadas rosas, montura metálica, diseño fashion femenino',
    material_montura = 'Metal dorado premium',
    material_lente = 'Cristal espejado rosa',
    id_publico = 2  -- Mujer
WHERE id_producto = 36

-- Producto 37: Categoría: Sol (1), Marca: Ray-Ban (1), Modelo: 1
UPDATE ProductoLente SET 
    nombre = 'Ray-Ban Erika RB4171 Clásico Redondo',
    descripcion = 'Diseño redondo femenino con montura oversize, caucho en varillas para mayor confort, estilo casual',
    material_montura = 'Nylon y caucho',
    material_lente = 'Cristal degradado G-15',
    id_publico = 2  -- Mujer
WHERE id_producto = 37

-- Producto 38: Categoría: Contacto (3), Marca: Polaroid (19), Modelo: 37
UPDATE ProductoLente SET 
    nombre = 'Lentes de Contacto Esféricos Económicos',
    descripcion = 'Lentes de contacto blandos para miopía o hipermetropía, uso mensual, excelente precio',
    material_montura = NULL,  -- No aplica para lentes de contacto
    material_lente = 'Hidrogel convencional',
    id_publico = 4  -- Unisex
WHERE id_producto = 38

-- Producto 39: Categoría: Sol (1), Marca: Carrera (11), Modelo: 22
UPDATE ProductoLente SET 
    nombre = 'Carrera Flagtop CA1001/S Sport',
    descripcion = 'deportivos con diseño plano superior, montura inyectada flexible, ideal para deportes acuáticos',
    material_montura = 'Poliamida deportiva',
    material_lente = 'Policarbonato espejado',
    id_publico = 4  -- Unisex
WHERE id_producto = 39

-- Producto 40: Categoría: Sol (1), Marca: Ray-Ban (1), Modelo: 2
UPDATE ProductoLente SET 
    nombre = 'Ray-Ban Justin RB4165 Cuadrado Juvenil',
    descripcion = 'Versión moderna del Wayfarer, montura cuadrada grande, diseño juvenil contemporáneo unisex',
    material_montura = 'Acetato reforzado',
    material_lente = 'Policarbonato polarizado',
    id_publico = 4  -- Unisex
WHERE id_producto = 40

 
UPDATE Empleado SET fecha_ingreso = '2021-10-15' WHERE id_empleado = 499  -- Administrador 1 (Gerente General)
UPDATE Empleado SET fecha_ingreso = '2021-10-22' WHERE id_empleado = 500  -- Administrador 2 (Sub-gerente)
-- OPTOMETRISTAS (Cargo 2) - Profesionales clave contratados en apertura
-- id_empleado: 497, 498
UPDATE Empleado SET fecha_ingreso = '2021-11-01' WHERE id_empleado = 497  -- Optometrista 1 (Senior)
UPDATE Empleado SET fecha_ingreso = '2021-11-15' WHERE id_empleado = 498  -- Optometrista 2
-- VENDEDORES (Cargo 3) - Equipo de ventas formado antes de apertura
-- id_empleado: 490, 491, 492, 493, 494, 495, 496
UPDATE Empleado SET fecha_ingreso = '2021-09-20' WHERE id_empleado = 492  -- Vendedor 1 (Supervisor ventas)
UPDATE Empleado SET fecha_ingreso = '2021-10-05' WHERE id_empleado = 493  -- Vendedor 2
UPDATE Empleado SET fecha_ingreso = '2021-10-18' WHERE id_empleado = 494  -- Vendedor 3
UPDATE Empleado SET fecha_ingreso = '2021-11-08' WHERE id_empleado = 495  -- Vendedor 4
UPDATE Empleado SET fecha_ingreso = '2021-11-22' WHERE id_empleado = 496  -- Vendedor 5
UPDATE Empleado SET fecha_ingreso = '2021-12-01' WHERE id_empleado = 490  -- Vendedor 6
UPDATE Empleado SET fecha_ingreso = '2021-12-13' WHERE id_empleado = 491  -- Vendedor 7 (Trainee)
-- CAJEROS (Cargo 4) - Personal de caja contratado en fase final de apertura
-- id_empleado: 488, 489
UPDATE Empleado SET fecha_ingreso = '2021-11-10' WHERE id_empleado = 488  -- Cajero 1
UPDATE Empleado SET fecha_ingreso = '2021-12-06' WHERE id_empleado = 489  -- Cajero 2
-- AUXILIARES DE ALMACÉN (Cargo 5) - Personal operativo últimas contrataciones
-- id_empleado: 486, 487
UPDATE Empleado SET fecha_ingreso = '2021-11-25' WHERE id_empleado = 486  -- Auxiliar 1
UPDATE Empleado SET fecha_ingreso = '2021-12-15' WHERE id_empleado = 487  -- Auxiliar 2



-- ===============================================================
-- ACTUALIZACIÓN MASIVA DE DIRECCIONES (CORREGIDO)
-- ===============================================================

UPDATE Cliente
SET direccion = CASE ABS(CHECKSUM(NEWID())) % 5
    -- Opción 0: Zona Norte (Mantenemos CONCAT porque unimos texto con números)
    WHEN 0 THEN CONCAT('Zona Norte - Barrio Villa Busch, Calle ', ABS(CHECKSUM(NEWID())) % 10 + 1, ', Montero, Santa Cruz')
    
    -- Opción 1: Zona Sur (Mantenemos CONCAT)
    WHEN 1 THEN CONCAT('Zona Sur - Barrio Guabirá, Av. Principal #', ABS(CHECKSUM(NEWID())) % 500, ', Montero, Santa Cruz')
    
    -- Opción 2: Centro (CORREGIDO: Quitamos el CONCAT innecesario)
    WHEN 2 THEN 'Zona Central - Plaza Principal Acera Norte, Montero, Santa Cruz'
    
    -- Opción 3: Mercados (CORREGIDO: Quitamos el CONCAT innecesario)
    WHEN 3 THEN 'Zona Mercado Nuevo - Av. Circunvalación, Montero, Santa Cruz'
    
    -- Opción 4: Otros Barrios (Mantenemos CONCAT)
    ELSE CONCAT('Barrio La Floresta, Calle Cochabamba #', ABS(CHECKSUM(NEWID())) % 200, ', Montero, Santa Cruz')
END
WHERE id_cliente BETWEEN 1 AND 450;

-- Verificación rápida
SELECT TOP 10 id_cliente, direccion FROM Cliente WHERE id_cliente BETWEEN 1 AND 450;