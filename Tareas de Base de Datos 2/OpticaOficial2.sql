-- =============================================
-- PROCEDIMIENTOS ALMACENADOS PARA POBLAR
-- ProyectoTiendaOpticaOficial - VERSION 3 CORREGIDA
-- =============================================

USE ProyectoTiendaOpticaOficial;
GO

-- =============================================
-- 1. SP_POBLAR_CATALOGOS (Sin cambios - funciona bien)
-- =============================================
CREATE OR ALTER PROCEDURE sp_PoblarCatalogos
AS
BEGIN
    SET NOCOUNT ON;
    
    PRINT '=== INICIANDO POBLACION DE CATALOGOS ===';
    
    -- CARGOS (5 cargos específicos)
    IF NOT EXISTS (SELECT 1 FROM Cargo)
    BEGIN
        INSERT INTO Cargo (nombre) VALUES 
            ('Administrador'),
            ('Optometrista'),
            ('Vendedor'),
            ('Cajero'),
            ('Auxiliar de Almacen');
        PRINT 'Cargos insertados: 5';
    END
    ELSE
        PRINT 'Cargos ya existentes, omitiendo...';
    
    -- PÚBLICO OBJETIVO
    IF NOT EXISTS (SELECT 1 FROM PublicoObjetivo)
    BEGIN
        INSERT INTO PublicoObjetivo (nombre) VALUES 
            ('Hombre'),
            ('Mujer'),
            ('Nino'),
            ('Nina'),
            ('Unisex');
        PRINT 'Publicos objetivo insertados: 5';
    END
    ELSE
        PRINT 'Publicos objetivo ya existentes, omitiendo...';
    
    -- CATEGORÍAS DE PRODUCTOS
    IF NOT EXISTS (SELECT 1 FROM Categoria)
    BEGIN
        INSERT INTO Categoria (nombre) VALUES 
            ('Lentes de Sol'),
            ('Lentes Oftalmicos'),
            ('Lentes de Contacto'),
            ('Lentes Deportivos'),
            ('Lentes de Lectura'),
            ('Lentes Fotocromaticos'),
            ('Lentes para Computadora');
        PRINT 'Categorias insertadas: 7';
    END
    ELSE
        PRINT 'Categorias ya existentes, omitiendo...';
    
    -- MARCAS
    IF NOT EXISTS (SELECT 1 FROM Marca)
    BEGIN
        INSERT INTO Marca (nombre) VALUES 
            ('Ray-Ban'),
            ('Oakley'),
            ('Carrera'),
            ('Gucci'),
            ('Dolce & Gabbana'),
            ('Prada'),
            ('Versace'),
            ('Armani'),
            ('Tommy Hilfiger'),
            ('Calvin Klein'),
            ('Michael Kors'),
            ('Vogue Eyewear'),
            ('Persol'),
            ('Maui Jim'),
            ('Costa Del Mar');
        PRINT 'Marcas insertadas: 15';
    END
    ELSE
        PRINT 'Marcas ya existentes, omitiendo...';
    
    -- MODELOS POR MARCA
    IF NOT EXISTS (SELECT 1 FROM Modelo)
    BEGIN
        -- Ray-Ban (id_marca = 1)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('Aviator Classic', 1), ('Wayfarer', 1), ('Clubmaster', 1), ('Round Metal', 1), ('Justin', 1);
        
        -- Oakley (id_marca = 2)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('Holbrook', 2), ('Frogskins', 2), ('Sutro', 2), ('Radar EV', 2), ('Flight Jacket', 2);
        
        -- Carrera (id_marca = 3)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('Champion', 3), ('Grand Prix', 3), ('Speedway', 3), ('Safari', 3);
        
        -- Gucci (id_marca = 4)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('GG0061S', 4), ('GG0396S', 4), ('GG0435S', 4), ('GG0516S', 4);
        
        -- Dolce & Gabbana (id_marca = 5)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('DG4268', 5), ('DG6113', 5), ('DG4348', 5), ('DG2220', 5);
        
        -- Prada (id_marca = 6)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('PR 17WS', 6), ('PR 14YS', 6), ('PR 01OS', 6), ('Linea Rossa', 6);
        
        -- Versace (id_marca = 7)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('VE4361', 7), ('VE2150Q', 7), ('VE4359', 7), ('Medusa Charm', 7);
        
        -- Armani (id_marca = 8)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('EA4033', 8), ('EA2079', 8), ('AR6048', 8), ('AR8028', 8);
        
        -- Tommy Hilfiger (id_marca = 9)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('TH 1556', 9), ('TH 1718', 9), ('TH 1673', 9);
        
        -- Calvin Klein (id_marca = 10)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('CK19538', 10), ('CK20305', 10), ('CK19503', 10);
        
        -- Michael Kors (id_marca = 11)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('MK2045', 11), ('MK1010', 11), ('MK2079U', 11);
        
        -- Vogue Eyewear (id_marca = 12)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('VO5270S', 12), ('VO4166S', 12), ('VO5239S', 12);
        
        -- Persol (id_marca = 13)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('PO0649', 13), ('PO3092V', 13), ('PO3019S', 13);
        
        -- Maui Jim (id_marca = 14)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('Peahi', 14), ('Breakwall', 14), ('Banyans', 14);
        
        -- Costa Del Mar (id_marca = 15)
        INSERT INTO Modelo (nombre, id_marca) VALUES 
            ('Blackfin', 15), ('Fantail', 15), ('Tuna Alley', 15);
        
        PRINT 'Modelos insertados: multiples por marca';
    END
    ELSE
        PRINT 'Modelos ya existentes, omitiendo...';
    
    -- ALMACENES
    IF NOT EXISTS (SELECT 1 FROM Almacen)
    BEGIN
        INSERT INTO Almacen (ubicacion, capacidad) VALUES 
            ('Almacen Central - Planta Baja', 5000),
            ('Almacen Sucursal Norte', 2000),
            ('Almacen Sucursal Sur', 2000),
            ('Bodega de Reserva', 3000);
        PRINT 'Almacenes insertados: 4';
    END
    ELSE
        PRINT 'Almacenes ya existentes, omitiendo...';
    
    -- PROVEEDORES JURÍDICOS
    IF NOT EXISTS (SELECT 1 FROM ProveedorJuridico)
    BEGIN
        INSERT INTO ProveedorJuridico (razon_social, nit) VALUES 
            ('Luxottica Bolivia S.R.L.', '1023456789'),
            ('Opticas Importadora del Sur S.A.', '2034567890'),
            ('Distribuidora Visual Andina', '3045678901'),
            ('Global Eyewear Import S.R.L.', '4056789012'),
            ('Lentes Premium Bolivia', '5067890123'),
            ('MegaVision Importaciones', '6078901234'),
            ('Optica Mayorista Central', '7089012345');
        PRINT 'Proveedores insertados: 7';
    END
    ELSE
        PRINT 'Proveedores ya existentes, omitiendo...';
    
    PRINT '=== CATALOGOS POBLADOS EXITOSAMENTE ===';
END;
GO

-- =============================================
-- 2. SP_POBLAR_PERSONAL (Corregido)
-- =============================================
CREATE OR ALTER PROCEDURE sp_PoblarPersonal
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @totalEmpleados INT;
    SELECT @totalEmpleados = COUNT(*) FROM Empleado;
    
    IF @totalEmpleados > 0
    BEGIN
        PRINT 'Personal ya existe. Total actual: ' + CAST(@totalEmpleados AS VARCHAR(10));
        PRINT 'No se insertaran duplicados.';
        RETURN;
    END
    
    PRINT '=== INSERTANDO PERSONAL (15 EMPLEADOS) ===';
    
    -- Tabla temporal con datos de empleados
    DECLARE @Personal TABLE (
        nombre VARCHAR(100),
        paterno VARCHAR(100),
        materno VARCHAR(100),
        cargo VARCHAR(100),
        salario DECIMAL(10,2),
        fecha_ingreso DATE,
        edad INT,
        nivel_educativo INT
    );
    
    -- 1 Administrador
    INSERT INTO @Personal VALUES 
        ('Carlos Eduardo', 'Mendoza', 'Vargas', 'Administrador', 12000.00, '2021-06-15', 42, 4);
    
    -- 2 Optometristas
    INSERT INTO @Personal VALUES 
        ('Maria Fernanda', 'Gutierrez', 'Rojas', 'Optometrista', 9500.00, '2021-08-01', 35, 4),
        ('Roberto', 'Salazar', 'Pena', 'Optometrista', 9200.00, '2022-01-10', 38, 4);
    
    -- 8 Vendedores
    INSERT INTO @Personal VALUES 
        ('Ana Lucia', 'Torrez', 'Mamani', 'Vendedor', 4500.00, '2021-09-01', 28, 3),
        ('Jose Miguel', 'Flores', 'Condori', 'Vendedor', 4500.00, '2021-10-15', 26, 3),
        ('Patricia', 'Quispe', 'Choque', 'Vendedor', 4200.00, '2022-02-01', 24, 3),
        ('Luis Fernando', 'Calle', 'Huanca', 'Vendedor', 4200.00, '2022-03-15', 27, 2),
        ('Sandra', 'Mamani', 'Cruz', 'Vendedor', 4000.00, '2022-06-01', 23, 3),
        ('Diego Armando', 'Vargas', 'Lima', 'Vendedor', 4000.00, '2022-08-01', 25, 2),
        ('Carmen Rosa', 'Pinto', 'Aguilar', 'Vendedor', 3800.00, '2023-01-15', 22, 2),
        ('Marcos', 'Rivero', 'Santos', 'Vendedor', 3800.00, '2023-03-01', 24, 2);
    
    -- 2 Cajeros
    INSERT INTO @Personal VALUES 
        ('Elena', 'Castro', 'Velez', 'Cajero', 3500.00, '2021-11-01', 29, 2),
        ('Juan Carlos', 'Montano', 'Quiroga', 'Cajero', 3500.00, '2022-04-01', 31, 2);
    
    -- 2 Auxiliares de Almacén
    INSERT INTO @Personal VALUES 
        ('Pedro', 'Apaza', 'Ticona', 'Auxiliar de Almacen', 3000.00, '2022-01-15', 33, 2),
        ('Mario', 'Chura', 'Colque', 'Auxiliar de Almacen', 3000.00, '2022-05-01', 30, 1);
    
    -- Variables para el cursor
    DECLARE @nombre VARCHAR(100), @paterno VARCHAR(100), @materno VARCHAR(100);
    DECLARE @cargo VARCHAR(100), @salario DECIMAL(10,2), @fecha_ingreso DATE;
    DECLARE @edad INT, @nivel_educativo INT;
    DECLARE @id_persona INT, @id_cargo INT;
    
    DECLARE cur CURSOR FOR 
        SELECT nombre, paterno, materno, cargo, salario, fecha_ingreso, edad, nivel_educativo 
        FROM @Personal;
    
    OPEN cur;
    FETCH NEXT FROM cur INTO @nombre, @paterno, @materno, @cargo, @salario, @fecha_ingreso, @edad, @nivel_educativo;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Insertar en Persona
        INSERT INTO Persona (nombre, paterno, materno)
        VALUES (@nombre, @paterno, @materno);
        
        SET @id_persona = SCOPE_IDENTITY();
        
        -- Obtener id_cargo
        SELECT @id_cargo = id_cargo FROM Cargo WHERE nombre = @cargo;
        
        -- Insertar en Empleado
        INSERT INTO Empleado (id_empleado, salario, fecha_ingreso, estado, id_cargo, edad, nivel_educativo)
        VALUES (@id_persona, @salario, @fecha_ingreso, 1, @id_cargo, @edad, @nivel_educativo);
        
        PRINT 'Empleado insertado: ' + @nombre + ' ' + @paterno + ' - ' + @cargo;
        
        FETCH NEXT FROM cur INTO @nombre, @paterno, @materno, @cargo, @salario, @fecha_ingreso, @edad, @nivel_educativo;
    END
    
    CLOSE cur;
    DEALLOCATE cur;
    
    PRINT '=== PERSONAL INSERTADO: 15 EMPLEADOS ===';
END;
GO

-- =============================================
-- 3. SP_POBLAR_CLIENTES (CORREGIDO)
-- =============================================
CREATE OR ALTER PROCEDURE sp_PoblarClientes
    @Cantidad INT = 500
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @clientesActuales INT;
    DECLARE @clientesAInsertar INT;
    
    SELECT @clientesActuales = COUNT(*) FROM Cliente;
    SET @clientesAInsertar = @Cantidad - @clientesActuales;
    
    IF @clientesAInsertar <= 0
    BEGIN
        PRINT 'Ya existen ' + CAST(@clientesActuales AS VARCHAR(10)) + ' clientes. Meta alcanzada.';
        RETURN;
    END
    
    PRINT '=== INSERTANDO ' + CAST(@clientesAInsertar AS VARCHAR(10)) + ' CLIENTES ===';
    
    -- Tablas de nombres bolivianos
    DECLARE @Nombres TABLE (id INT IDENTITY(1,1), nombre VARCHAR(100));
    DECLARE @Paterno TABLE (id INT IDENTITY(1,1), apellido VARCHAR(100));
    DECLARE @Materno TABLE (id INT IDENTITY(1,1), apellido VARCHAR(100));
    DECLARE @Calles TABLE (id INT IDENTITY(1,1), calle VARCHAR(200));
    
    INSERT INTO @Nombres (nombre) VALUES 
        ('Juan'), ('Carlos'), ('Miguel'), ('Jose'), ('Luis'),
        ('Pedro'), ('Diego'), ('Mario'), ('Roberto'), ('Fernando'),
        ('Maria'), ('Ana'), ('Carmen'), ('Rosa'), ('Patricia'),
        ('Sandra'), ('Elena'), ('Lucia'), ('Gabriela'), ('Andrea'),
        ('Jorge'), ('Ricardo'), ('Sergio'), ('Pablo'), ('Eduardo'),
        ('Claudia'), ('Silvia'), ('Monica'), ('Laura'), ('Veronica'),
        ('Alvaro'), ('Gonzalo'), ('Ramiro'), ('Oscar'), ('Hugo'),
        ('Daniela'), ('Carla'), ('Paola'), ('Natalia'), ('Alejandra'),
        ('Marcelo'), ('Javier'), ('Raul'), ('Mauricio'), ('Adrian'),
        ('Valeria'), ('Camila'), ('Jimena'), ('Fernanda'), ('Isabella');
    
    INSERT INTO @Paterno (apellido) VALUES 
        ('Mamani'), ('Quispe'), ('Condori'), ('Choque'), ('Huanca'),
        ('Flores'), ('Mendoza'), ('Vargas'), ('Gutierrez'), ('Rojas'),
        ('Torrez'), ('Cruz'), ('Lima'), ('Pinto'), ('Aguilar'),
        ('Apaza'), ('Ticona'), ('Colque'), ('Chura'), ('Yujra'),
        ('Salazar'), ('Pena'), ('Calle'), ('Rivero'), ('Santos'),
        ('Castro'), ('Montano'), ('Quiroga'), ('Velez'), ('Morales'),
        ('Garcia'), ('Lopez'), ('Martinez'), ('Rodriguez'), ('Fernandez'),
        ('Paz'), ('Suarez'), ('Ramos'), ('Delgado'), ('Ortiz');
    
    INSERT INTO @Materno (apellido) VALUES 
        ('Chambi'), ('Yana'), ('Copa'), ('Nina'), ('Layme'),
        ('Sirpa'), ('Catari'), ('Marca'), ('Callisaya'), ('Paredes'),
        ('Soto'), ('Vega'), ('Herrera'), ('Nunez'), ('Jimenez'),
        ('Romero'), ('Alvarez'), ('Torres'), ('Ruiz'), ('Diaz'),
        ('Moreno'), ('Munoz'), ('Alvarado'), ('Castro'), ('Rios'),
        ('Ibanez'), ('Medina'), ('Guerrero'), ('Escobar'), ('Benitez'),
        ('Cortez'), ('Pacheco'), ('Velasco'), ('Arce'), ('Camacho');
    
    INSERT INTO @Calles (calle) VALUES 
        ('Av. Monsenor Rivero #'), ('Av. San Martin #'), ('Av. Cristo Redentor #'),
        ('Calle Junin #'), ('Calle Sucre #'), ('Av. Irala #'),
        ('Av. Busch #'), ('Av. Canoto #'), ('Calle Libertad #'),
        ('Av. Banzer #'), ('Av. Alemana #'), ('Av. Santos Dumont #'),
        ('Calle Florida #'), ('Calle 24 de Septiembre #'), ('Av. Roca y Coronado #'),
        ('Calle Velasco #'), ('Av. Pirai #'), ('Calle Beni #'),
        ('Av. 2do Anillo #'), ('Av. 3er Anillo #'), ('Av. 4to Anillo #'),
        ('Calle Ballivian #'), ('Calle Rene Moreno #'), ('Av. Uruguay #');
    
    DECLARE @i INT;
    DECLARE @maxNombres INT;
    DECLARE @maxPaterno INT;
    DECLARE @maxMaterno INT;
    DECLARE @maxCalles INT;
    DECLARE @nombre VARCHAR(100);
    DECLARE @pat VARCHAR(100);
    DECLARE @mat VARCHAR(100);
    DECLARE @direccion VARCHAR(200);
    DECLARE @telefono VARCHAR(20);
    DECLARE @id_persona INT;
    DECLARE @randNum INT;
    
    SELECT @maxNombres = COUNT(*) FROM @Nombres;
    SELECT @maxPaterno = COUNT(*) FROM @Paterno;
    SELECT @maxMaterno = COUNT(*) FROM @Materno;
    SELECT @maxCalles = COUNT(*) FROM @Calles;
    
    SET @i = 0;
    
    WHILE @i < @clientesAInsertar
    BEGIN
        -- Seleccionar nombres aleatorios
        SET @randNum = (ABS(CHECKSUM(NEWID())) % @maxNombres) + 1;
        SELECT @nombre = nombre FROM @Nombres WHERE id = @randNum;
        
        SET @randNum = (ABS(CHECKSUM(NEWID())) % @maxPaterno) + 1;
        SELECT @pat = apellido FROM @Paterno WHERE id = @randNum;
        
        SET @randNum = (ABS(CHECKSUM(NEWID())) % @maxMaterno) + 1;
        SELECT @mat = apellido FROM @Materno WHERE id = @randNum;
        
        -- Generar dirección
        SET @randNum = (ABS(CHECKSUM(NEWID())) % @maxCalles) + 1;
        SELECT @direccion = calle FROM @Calles WHERE id = @randNum;
        SET @direccion = @direccion + CAST((ABS(CHECKSUM(NEWID())) % 2000) + 100 AS VARCHAR(10));
        
        -- Generar teléfono boliviano
        SET @telefono = '7' + CAST((ABS(CHECKSUM(NEWID())) % 9) + 1 AS VARCHAR(1)) + 
                        RIGHT('0000000' + CAST(ABS(CHECKSUM(NEWID())) % 10000000 AS VARCHAR(7)), 7);
        
        -- Insertar Persona
        INSERT INTO Persona (nombre, paterno, materno)
        VALUES (@nombre, @pat, @mat);
        
        SET @id_persona = SCOPE_IDENTITY();
        
        -- Insertar Cliente
        INSERT INTO Cliente (id_cliente, direccion, telefono)
        VALUES (@id_persona, @direccion, @telefono);
        
        SET @i = @i + 1;
        
        IF @i % 100 = 0
            PRINT 'Clientes insertados: ' + CAST(@i AS VARCHAR(10));
    END
    
    DECLARE @totalClientesFinal INT;
    SELECT @totalClientesFinal = COUNT(*) FROM Cliente;
    
    PRINT '=== CLIENTES INSERTADOS: ' + CAST(@clientesAInsertar AS VARCHAR(10)) + ' ===';
    PRINT 'Total de clientes en BD: ' + CAST(@totalClientesFinal AS VARCHAR(10));
END;
GO

-- =============================================
-- 4. SP_POBLAR_PRODUCTOS (CORREGIDO - CON id_publico)
-- =============================================
CREATE OR ALTER PROCEDURE sp_PoblarProductos
    @Cantidad INT = 200
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @productosActuales INT;
    DECLARE @productosAInsertar INT;
    
    SELECT @productosActuales = COUNT(*) FROM ProductoLente;
    SET @productosAInsertar = @Cantidad - @productosActuales;
    
    IF @productosAInsertar <= 0
    BEGIN
        PRINT 'Ya existen ' + CAST(@productosActuales AS VARCHAR(10)) + ' productos. Meta alcanzada.';
        RETURN;
    END
    
    PRINT '=== GENERANDO ' + CAST(@productosAInsertar AS VARCHAR(10)) + ' PRODUCTOS ===';
    
    -- Tablas temporales para materiales y colores
    DECLARE @Materiales TABLE (id INT IDENTITY(1,1), material VARCHAR(70));
    INSERT INTO @Materiales VALUES 
        ('Acetato'), ('Metal'), ('Titanio'), ('Ultem'), 
        ('TR90'), ('Acero Inoxidable'), ('Aluminio'), ('Fibra de Carbono');
    
    DECLARE @MaterialesLente TABLE (id INT IDENTITY(1,1), material VARCHAR(70));
    INSERT INTO @MaterialesLente VALUES 
        ('Policarbonato'), ('CR-39'), ('Cristal Mineral'), 
        ('Trivex'), ('Alto Indice 1.67'), ('Alto Indice 1.74');
    
    DECLARE @Colores TABLE (id INT IDENTITY(1,1), color VARCHAR(50));
    INSERT INTO @Colores VALUES 
        ('Negro Mate'), ('Negro Brillante'), ('Carey'), ('Azul'), 
        ('Rojo'), ('Dorado'), ('Plateado'), ('Marron'), 
        ('Verde'), ('Transparente'), ('Rosa'), ('Blanco');
    
    -- Variables declaradas FUERA del loop
    DECLARE @maxCategorias INT;
    DECLARE @maxPublicos INT;
    DECLARE @maxMateriales INT;
    DECLARE @maxMatLente INT;
    DECLARE @maxColores INT;
    DECLARE @id_marca INT;
    DECLARE @id_modelo INT;
    DECLARE @nombreMarca VARCHAR(100);
    DECLARE @nombreModelo VARCHAR(100);
    DECLARE @i INT;
    DECLARE @id_categoria INT;
    DECLARE @id_publico INT;
    DECLARE @matMontura VARCHAR(70);
    DECLARE @matLente VARCHAR(70);
    DECLARE @color VARCHAR(50);
    DECLARE @nombreProducto VARCHAR(50);
    DECLARE @descripcion VARCHAR(100);
    DECLARE @precioCompra DECIMAL(10,2);
    DECLARE @id_producto INT;
    DECLARE @randNum INT;
    
    SELECT @maxCategorias = COUNT(*) FROM Categoria;
    SELECT @maxPublicos = COUNT(*) FROM PublicoObjetivo;
    SELECT @maxMateriales = COUNT(*) FROM @Materiales;
    SELECT @maxMatLente = COUNT(*) FROM @MaterialesLente;
    SELECT @maxColores = COUNT(*) FROM @Colores;
    
    SET @i = 0;
    
    -- Cursor sobre combinaciones Marca-Modelo
    DECLARE curModelos CURSOR FOR 
        SELECT m.id_marca, m.id_modelo, ma.nombre, m.nombre
        FROM Modelo m
        INNER JOIN Marca ma ON m.id_marca = ma.id_marca
        ORDER BY NEWID();
    
    OPEN curModelos;
    FETCH NEXT FROM curModelos INTO @id_marca, @id_modelo, @nombreMarca, @nombreModelo;
    
    WHILE @@FETCH_STATUS = 0 AND @i < @productosAInsertar
    BEGIN
        -- Valores aleatorios (usando SET, no DECLARE)
        SET @randNum = (ABS(CHECKSUM(NEWID())) % @maxCategorias) + 1;
        SET @id_categoria = @randNum;
        
        -- Asignar id_publico aleatorio
        SET @id_publico = (ABS(CHECKSUM(NEWID())) % @maxPublicos) + 1;
        
        SET @randNum = (ABS(CHECKSUM(NEWID())) % @maxMateriales) + 1;
        SELECT @matMontura = material FROM @Materiales WHERE id = @randNum;
        
        SET @randNum = (ABS(CHECKSUM(NEWID())) % @maxMatLente) + 1;
        SELECT @matLente = material FROM @MaterialesLente WHERE id = @randNum;
        
        SET @randNum = (ABS(CHECKSUM(NEWID())) % @maxColores) + 1;
        SELECT @color = color FROM @Colores WHERE id = @randNum;
        
        -- Generar nombre del producto
        SET @nombreProducto = LEFT(@nombreMarca + ' ' + @nombreModelo, 50);
        SET @descripcion = LEFT(@matMontura + ' - ' + @color + ' - Lente ' + @matLente, 100);
        
        -- Precio de compra aleatorio entre 150 y 1500 Bs
        SET @precioCompra = CAST((ABS(CHECKSUM(NEWID())) % 1350) + 150 AS DECIMAL(10,2));
        
        -- Insertar producto CON id_publico
        INSERT INTO ProductoLente (nombre, descripcion, precio_compra, id_categoria, id_marca, id_modelo, material_montura, material_lente, id_publico)
        VALUES (@nombreProducto, @descripcion, @precioCompra, @id_categoria, @id_marca, @id_modelo, @matMontura, @matLente, @id_publico);
        
        SET @id_producto = SCOPE_IDENTITY();
        
        -- Insertar precio inicial
        INSERT INTO Precios (fecha, precio, id_producto)
        VALUES ('2022-01-01', @precioCompra * 1.6, @id_producto);
        
        SET @i = @i + 1;
        
        IF @i % 50 = 0
            PRINT 'Productos generados: ' + CAST(@i AS VARCHAR(10));
        
        FETCH NEXT FROM curModelos INTO @id_marca, @id_modelo, @nombreMarca, @nombreModelo;
        
        -- Si se acabaron los modelos, reiniciar el cursor
        IF @@FETCH_STATUS <> 0 AND @i < @productosAInsertar
        BEGIN
            CLOSE curModelos;
            OPEN curModelos;
            FETCH NEXT FROM curModelos INTO @id_marca, @id_modelo, @nombreMarca, @nombreModelo;
        END
    END
    
    CLOSE curModelos;
    DEALLOCATE curModelos;
    
    PRINT '=== PRODUCTOS GENERADOS: ' + CAST(@i AS VARCHAR(10)) + ' ===';
END;
GO

-- =============================================
-- 5. SP_SIMULAR_ABASTECIMIENTO_INICIAL (CORREGIDO)
-- Sin cursor anidado - usa tabla temporal
-- =============================================
CREATE OR ALTER PROCEDURE sp_SimularAbastecimientoInicial
    @StockPorProducto INT = 100
AS
BEGIN
    SET NOCOUNT ON;
    
    PRINT '=== INICIANDO ABASTECIMIENTO INICIAL ===';
    
    -- Verificar que existan productos
    IF NOT EXISTS (SELECT 1 FROM ProductoLente)
    BEGIN
        RAISERROR('Error: No existen productos. Ejecute sp_PoblarProductos primero.', 16, 1);
        RETURN;
    END
    
    -- Verificar que existan empleados con cargo de Almacén o Admin
    DECLARE @id_empleado_almacen INT;
    SELECT TOP 1 @id_empleado_almacen = e.id_empleado 
    FROM Empleado e
    INNER JOIN Cargo c ON e.id_cargo = c.id_cargo
    WHERE c.nombre IN ('Auxiliar de Almacen', 'Administrador')
    ORDER BY e.id_empleado;
    
    IF @id_empleado_almacen IS NULL
    BEGIN
        RAISERROR('Error: No existe personal de almacen. Ejecute sp_PoblarPersonal primero.', 16, 1);
        RETURN;
    END
    
    -- Verificar si ya existe stock
    IF EXISTS (SELECT 1 FROM ProductoAlmacen WHERE stock > 0)
    BEGIN
        DECLARE @stockActual BIGINT;
        SELECT @stockActual = SUM(stock) FROM ProductoAlmacen;
        
        PRINT 'Ya existe stock en ProductoAlmacen.';
        PRINT 'Stock actual total: ' + CAST(@stockActual AS VARCHAR(20));
        PRINT 'Para reiniciar, ejecute: DELETE FROM ProductoAlmacen;';
        RETURN;
    END
    
    -- Variables
    DECLARE @id_proveedor INT;
    DECLARE @id_compra INT;
    DECLARE @fechaInicio DATE;
    DECLARE @proveedorNum INT;
    DECLARE @id_nota_ingreso INT;
    DECLARE @totalProductos INT;
    DECLARE @contadorProductos INT;
    DECLARE @stockTotal BIGINT;
    DECLARE @productosInventario INT;
    
    SET @fechaInicio = '2021-12-15';
    SET @proveedorNum = 0;
    SET @contadorProductos = 0;
    
    SELECT @totalProductos = COUNT(*) FROM ProductoLente;
    
    -- Crear Notas de Compra por proveedor
    DECLARE curProveedores CURSOR FOR SELECT id_proveedor FROM ProveedorJuridico;
    OPEN curProveedores;
    FETCH NEXT FROM curProveedores INTO @id_proveedor;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @proveedorNum = @proveedorNum + 1;
        
        INSERT INTO NotaCompra (fecha_compra, monto, id_empleado, id_proveedor)
        VALUES (DATEADD(DAY, @proveedorNum, @fechaInicio), 0, @id_empleado_almacen, @id_proveedor);
        
        SET @id_compra = SCOPE_IDENTITY();
        PRINT 'Nota de Compra creada: #' + CAST(@id_compra AS VARCHAR(10));
        
        FETCH NEXT FROM curProveedores INTO @id_proveedor;
    END
    
    CLOSE curProveedores;
    DEALLOCATE curProveedores;
    
    -- Crear Nota de Ingreso principal
    INSERT INTO notaIngreso (fecha, glosa, estado, id_empleado)
    VALUES ('2021-12-20', 'Ingreso inicial de inventario para apertura de operaciones 2022', 1, @id_empleado_almacen);
    
    SET @id_nota_ingreso = SCOPE_IDENTITY();
    PRINT 'Nota de Ingreso creada: #' + CAST(@id_nota_ingreso AS VARCHAR(10));
    
    -- SOLUCIÓN: Usar INSERT masivo con CROSS JOIN en lugar de cursores anidados
    -- Esto es mucho más eficiente y evita el error del cursor anidado
    
    PRINT 'Insertando stock en almacenes...';
    
    -- Insertar en ProductoAlmacen para TODOS los productos en TODOS los almacenes
    INSERT INTO ProductoAlmacen (id_producto, id_almacen, stock)
    SELECT 
        p.id_producto,
        a.id_almacen,
        CASE 
            WHEN a.id_almacen = 1 THEN @StockPorProducto  -- Almacén central: stock completo
            ELSE @StockPorProducto / 2                    -- Sucursales: mitad
        END AS stock
    FROM ProductoLente p
    CROSS JOIN Almacen a;
    
    PRINT 'ProductoAlmacen poblado con ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' registros';
    
    -- Insertar en DetalleIngreso
    INSERT INTO DetalleIngreso (cantidad, id_nota_ingreso, id_producto, id_almacen)
    SELECT 
        pa.stock,
        @id_nota_ingreso,
        pa.id_producto,
        pa.id_almacen
    FROM ProductoAlmacen pa;
    
    PRINT 'DetalleIngreso poblado con ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' registros';
    
    -- Actualizar montos de Notas de Compra
    DECLARE @montoTotal DECIMAL(12,2);
    SELECT @montoTotal = ISNULL(SUM(pa.stock * pl.precio_compra), 0)
    FROM ProductoAlmacen pa
    INNER JOIN ProductoLente pl ON pa.id_producto = pl.id_producto;
    
    DECLARE @cantidadProveedores INT;
    SELECT @cantidadProveedores = COUNT(*) FROM ProveedorJuridico;
    
    UPDATE NotaCompra
    SET monto = @montoTotal / @cantidadProveedores;
    
    -- Mostrar resumen
    SELECT @stockTotal = SUM(stock) FROM ProductoAlmacen;
    SELECT @productosInventario = COUNT(DISTINCT id_producto) FROM ProductoAlmacen;
    
    PRINT '=== ABASTECIMIENTO COMPLETADO ===';
    PRINT 'Stock total en sistema: ' + CAST(@stockTotal AS VARCHAR(20));
    PRINT 'Productos en inventario: ' + CAST(@productosInventario AS VARCHAR(10));
END;
GO

-- =============================================
-- 6. SP_GENERAR_VENTAS_CRONOLOGICAS (CORREGIDO)
-- Todas las variables declaradas al inicio
-- =============================================
CREATE OR ALTER PROCEDURE sp_GenerarVentasCronologicas
    @MetaVentas INT = 15000,
    @FechaInicio DATE = '2022-01-01',
    @FechaFin DATE = '2024-12-31'
AS
BEGIN
    SET NOCOUNT ON;
    
    PRINT '=== INICIANDO GENERACION DE VENTAS CRONOLOGICAS ===';
    PRINT 'Meta: ' + CAST(@MetaVentas AS VARCHAR(10)) + ' ventas';
    PRINT 'Periodo: ' + CAST(@FechaInicio AS VARCHAR(10)) + ' a ' + CAST(@FechaFin AS VARCHAR(10));
    
    -- Validaciones previas
    IF NOT EXISTS (SELECT 1 FROM Cliente)
    BEGIN
        RAISERROR('Error: No existen clientes. Ejecute sp_PoblarClientes primero.', 16, 1);
        RETURN;
    END
    
    IF NOT EXISTS (SELECT 1 FROM ProductoAlmacen WHERE stock > 0)
    BEGIN
        RAISERROR('Error: No hay stock disponible. Ejecute sp_SimularAbastecimientoInicial primero.', 16, 1);
        RETURN;
    END
    
    -- TODAS las variables declaradas al inicio
    DECLARE @ultimaFechaVenta DATE;
    DECLARE @ventasExistentes INT;
    DECLARE @ventasAGenerar INT;
    DECLARE @diasDisponibles INT;
    DECLARE @ventasPromedioPorDia INT;
    DECLARE @totalVendedores INT;
    DECLARE @totalClientes INT;
    DECLARE @fechaActual DATE;
    DECLARE @ventasGeneradas INT;
    DECLARE @ventasDelDia INT;
    DECLARE @ventaNum INT;
    DECLARE @id_cliente INT;
    DECLARE @id_empleado INT;
    DECLARE @id_venta INT;
    DECLARE @montoVenta DECIMAL(12,2);
    DECLARE @id_producto INT;
    DECLARE @id_almacen INT;
    DECLARE @stockDisponible INT;
    DECLARE @precioVenta DECIMAL(10,2);
    DECLARE @cantidadVenta INT;
    DECLARE @itemsEnVenta INT;
    DECLARE @itemNum INT;
    DECLARE @totalVentasFinal INT;
    DECLARE @minIdVenta INT;
    DECLARE @maxIdVenta INT;
    DECLARE @minFechaVenta DATE;
    DECLARE @maxFechaVenta DATE;
    
    -- Tablas temporales
    DECLARE @Vendedores TABLE (id_empleado INT);
    DECLARE @Clientes TABLE (id_cliente INT);
    DECLARE @ProductosConStock TABLE (id_producto INT, id_almacen INT, stock INT, precio DECIMAL(10,2));
    
    -- Detectar última fecha de venta para continuar
    SELECT @ultimaFechaVenta = MAX(fecha) FROM NotaVenta;
    
    IF @ultimaFechaVenta IS NOT NULL
    BEGIN
        SET @FechaInicio = DATEADD(DAY, 1, @ultimaFechaVenta);
        PRINT 'Continuando desde: ' + CAST(@FechaInicio AS VARCHAR(10));
    END
    
    -- Contar ventas existentes
    SELECT @ventasExistentes = COUNT(*) FROM NotaVenta;
    SET @ventasAGenerar = @MetaVentas - @ventasExistentes;
    
    IF @ventasAGenerar <= 0
    BEGIN
        PRINT 'Meta de ventas ya alcanzada. Ventas actuales: ' + CAST(@ventasExistentes AS VARCHAR(10));
        RETURN;
    END
    
    PRINT 'Ventas existentes: ' + CAST(@ventasExistentes AS VARCHAR(10));
    PRINT 'Ventas a generar: ' + CAST(@ventasAGenerar AS VARCHAR(10));
    
    -- Calcular días disponibles y ventas por día
    SET @diasDisponibles = DATEDIFF(DAY, @FechaInicio, @FechaFin) + 1;
    SET @ventasPromedioPorDia = CEILING(CAST(@ventasAGenerar AS FLOAT) / @diasDisponibles);
    
    PRINT 'Dias disponibles: ' + CAST(@diasDisponibles AS VARCHAR(10));
    PRINT 'Ventas promedio por dia: ' + CAST(@ventasPromedioPorDia AS VARCHAR(10));
    
    -- Obtener empleados vendedores y cajeros
    INSERT INTO @Vendedores
    SELECT e.id_empleado
    FROM Empleado e
    INNER JOIN Cargo c ON e.id_cargo = c.id_cargo
    WHERE c.nombre IN ('Vendedor', 'Cajero', 'Administrador');
    
    SELECT @totalVendedores = COUNT(*) FROM @Vendedores;
    
    IF @totalVendedores = 0
    BEGIN
        RAISERROR('Error: No hay vendedores disponibles.', 16, 1);
        RETURN;
    END
    
    -- Obtener clientes
    INSERT INTO @Clientes SELECT id_cliente FROM Cliente;
    SELECT @totalClientes = COUNT(*) FROM @Clientes;
    
    -- Inicializar variables de control
    SET @fechaActual = @FechaInicio;
    SET @ventasGeneradas = 0;
    
    -- Bucle principal: día por día
    WHILE @fechaActual <= @FechaFin AND @ventasGeneradas < @ventasAGenerar
    BEGIN
        -- Determinar ventas del día (variación aleatoria)
        IF DATEPART(WEEKDAY, @fechaActual) IN (1, 7)
            SET @ventasDelDia = @ventasPromedioPorDia + (ABS(CHECKSUM(NEWID())) % 5);
        ELSE
            SET @ventasDelDia = @ventasPromedioPorDia - 2 + (ABS(CHECKSUM(NEWID())) % 5);
        
        IF @ventasDelDia < 1 SET @ventasDelDia = 1;
        
        IF @ventasGeneradas + @ventasDelDia > @ventasAGenerar
            SET @ventasDelDia = @ventasAGenerar - @ventasGeneradas;
        
        -- Refrescar lista de productos con stock
        DELETE FROM @ProductosConStock;
        INSERT INTO @ProductosConStock
        SELECT pa.id_producto, pa.id_almacen, pa.stock,
               ISNULL((SELECT TOP 1 precio FROM Precios WHERE id_producto = pa.id_producto ORDER BY fecha DESC), pl.precio_compra * 1.6)
        FROM ProductoAlmacen pa
        INNER JOIN ProductoLente pl ON pa.id_producto = pl.id_producto
        WHERE pa.stock > 0;
        
        -- Generar ventas del día
        SET @ventaNum = 0;
        
        WHILE @ventaNum < @ventasDelDia
        BEGIN
            -- Verificar que hay productos con stock
            IF NOT EXISTS (SELECT 1 FROM @ProductosConStock WHERE stock > 0)
            BEGIN
                PRINT 'ADVERTENCIA: Sin stock disponible en fecha ' + CAST(@fechaActual AS VARCHAR(10));
                BREAK;
            END
            
            -- Seleccionar cliente aleatorio
            SELECT TOP 1 @id_cliente = id_cliente FROM @Clientes ORDER BY NEWID();
            
            -- Seleccionar vendedor aleatorio
            SELECT TOP 1 @id_empleado = id_empleado FROM @Vendedores ORDER BY NEWID();
            
            -- Crear Nota de Venta
            INSERT INTO NotaVenta (fecha, monto, id_cliente, id_empleado)
            VALUES (@fechaActual, 0, @id_cliente, @id_empleado);
            
            SET @id_venta = SCOPE_IDENTITY();
            SET @montoVenta = 0;
            
            -- Determinar cantidad de items (1-4 productos por venta)
            SET @itemsEnVenta = (ABS(CHECKSUM(NEWID())) % 4) + 1;
            SET @itemNum = 0;  -- IMPORTANTE: Inicializar aquí, no con DECLARE
            
            WHILE @itemNum < @itemsEnVenta
            BEGIN
                -- Seleccionar producto con stock
                SELECT TOP 1 
                    @id_producto = id_producto,
                    @id_almacen = id_almacen,
                    @stockDisponible = stock,
                    @precioVenta = precio
                FROM @ProductosConStock
                WHERE stock > 0
                ORDER BY NEWID();
                
                IF @id_producto IS NULL BREAK;
                
                -- Cantidad a vender (1-3, sin exceder stock)
                SET @cantidadVenta = (ABS(CHECKSUM(NEWID())) % 3) + 1;
                IF @cantidadVenta > @stockDisponible
                    SET @cantidadVenta = @stockDisponible;
                
                -- Insertar detalle de venta
                IF NOT EXISTS (SELECT 1 FROM DetalleVenta WHERE id_venta = @id_venta AND id_producto = @id_producto AND id_almacen = @id_almacen)
                BEGIN
                    INSERT INTO DetalleVenta (cantidad, precio_venta, id_venta, id_producto, id_almacen)
                    VALUES (@cantidadVenta, @precioVenta, @id_venta, @id_producto, @id_almacen);
                    
                    SET @montoVenta = @montoVenta + (@cantidadVenta * @precioVenta);
                    
                    -- Actualizar stock en tabla real
                    UPDATE ProductoAlmacen
                    SET stock = stock - @cantidadVenta
                    WHERE id_producto = @id_producto AND id_almacen = @id_almacen;
                    
                    -- Actualizar tabla temporal
                    UPDATE @ProductosConStock
                    SET stock = stock - @cantidadVenta
                    WHERE id_producto = @id_producto AND id_almacen = @id_almacen;
                END
                
                SET @itemNum = @itemNum + 1;
            END
            
            -- Actualizar monto de la venta
            UPDATE NotaVenta
            SET monto = @montoVenta
            WHERE id_venta = @id_venta;
            
            SET @ventaNum = @ventaNum + 1;
            SET @ventasGeneradas = @ventasGeneradas + 1;
        END
        
        -- Mostrar progreso mensual
        IF DAY(@fechaActual) = 1
            PRINT 'Procesando: ' + CONVERT(VARCHAR(7), @fechaActual, 120) + ' | Ventas acumuladas: ' + CAST(@ventasGeneradas AS VARCHAR(10));
        
        -- Siguiente día
        SET @fechaActual = DATEADD(DAY, 1, @fechaActual);
    END
    
    -- Resumen final
    SELECT @totalVentasFinal = COUNT(*) FROM NotaVenta;
    SELECT @minIdVenta = MIN(id_venta), @maxIdVenta = MAX(id_venta) FROM NotaVenta;
    SELECT @minFechaVenta = MIN(fecha), @maxFechaVenta = MAX(fecha) FROM NotaVenta;
    
    PRINT '';
    PRINT '=== GENERACION COMPLETADA ===';
    PRINT 'Ventas generadas en esta ejecucion: ' + CAST(@ventasGeneradas AS VARCHAR(10));
    PRINT 'Total ventas en BD: ' + CAST(@totalVentasFinal AS VARCHAR(10));
    PRINT 'Rango de IDs: ' + CAST(ISNULL(@minIdVenta, 0) AS VARCHAR(10)) + ' - ' + CAST(ISNULL(@maxIdVenta, 0) AS VARCHAR(10));
    PRINT 'Rango de fechas: ' + CAST(@minFechaVenta AS VARCHAR(10)) + ' - ' + CAST(@maxFechaVenta AS VARCHAR(10));
END;
GO

-- =============================================
-- 7. SP_REABASTECIMIENTO_PERIODICO
-- =============================================
CREATE OR ALTER PROCEDURE sp_ReabastecimientoPeriodico
    @FechaReabastecimiento DATE = NULL,
    @StockMinimo INT = 20,
    @CantidadReabastecimiento INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @FechaReabastecimiento IS NULL
        SET @FechaReabastecimiento = GETDATE();
    
    PRINT '=== INICIANDO REABASTECIMIENTO PERIODICO ===';
    PRINT 'Fecha: ' + CAST(@FechaReabastecimiento AS VARCHAR(10));
    PRINT 'Stock minimo: ' + CAST(@StockMinimo AS VARCHAR(10));
    
    -- Productos que necesitan reabastecimiento
    DECLARE @ProductosBajoStock TABLE (
        id_producto INT,
        id_almacen INT,
        stock_actual INT,
        cantidad_requerida INT
    );
    
    INSERT INTO @ProductosBajoStock
    SELECT id_producto, id_almacen, stock, 
           @CantidadReabastecimiento - stock AS cantidad_requerida
    FROM ProductoAlmacen
    WHERE stock < @StockMinimo;
    
    DECLARE @productosAReabastecer INT;
    SELECT @productosAReabastecer = COUNT(*) FROM @ProductosBajoStock;
    
    IF @productosAReabastecer = 0
    BEGIN
        PRINT 'No hay productos con stock bajo.';
        RETURN;
    END
    
    PRINT 'Productos a reabastecer: ' + CAST(@productosAReabastecer AS VARCHAR(10));
    
    -- Obtener empleado de almacén
    DECLARE @id_empleado INT;
    SELECT TOP 1 @id_empleado = e.id_empleado
    FROM Empleado e
    INNER JOIN Cargo c ON e.id_cargo = c.id_cargo
    WHERE c.nombre IN ('Auxiliar de Almacen', 'Administrador');
    
    -- Obtener proveedor aleatorio
    DECLARE @id_proveedor INT;
    SELECT TOP 1 @id_proveedor = id_proveedor FROM ProveedorJuridico ORDER BY NEWID();
    
    -- Variables
    DECLARE @montoTotal DECIMAL(12,2);
    DECLARE @id_compra INT;
    DECLARE @id_nota_ingreso INT;
    DECLARE @id_producto INT;
    DECLARE @id_almacen INT;
    DECLARE @cantidad INT;
    DECLARE @precio_compra DECIMAL(10,2);
    
    SET @montoTotal = 0;
    
    -- Crear Nota de Compra
    INSERT INTO NotaCompra (fecha_compra, monto, id_empleado, id_proveedor)
    VALUES (@FechaReabastecimiento, 0, @id_empleado, @id_proveedor);
    
    SET @id_compra = SCOPE_IDENTITY();
    
    -- Crear Nota de Ingreso
    INSERT INTO notaIngreso (fecha, glosa, estado, id_empleado)
    VALUES (@FechaReabastecimiento, 'Reabastecimiento programado - Stock bajo', 1, @id_empleado);
    
    SET @id_nota_ingreso = SCOPE_IDENTITY();
    
    -- Procesar cada producto
    DECLARE curProductos CURSOR FOR 
        SELECT id_producto, id_almacen, cantidad_requerida FROM @ProductosBajoStock;
    
    OPEN curProductos;
    FETCH NEXT FROM curProductos INTO @id_producto, @id_almacen, @cantidad;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @precio_compra = precio_compra FROM ProductoLente WHERE id_producto = @id_producto;
        
        INSERT INTO DetalleCompra (cantidad, precio_compra, id_compra, id_producto, id_almacen)
        VALUES (@cantidad, @precio_compra, @id_compra, @id_producto, @id_almacen);
        
        INSERT INTO DetalleIngreso (cantidad, id_nota_ingreso, id_producto, id_almacen)
        VALUES (@cantidad, @id_nota_ingreso, @id_producto, @id_almacen);
        
        UPDATE ProductoAlmacen
        SET stock = stock + @cantidad
        WHERE id_producto = @id_producto AND id_almacen = @id_almacen;
        
        SET @montoTotal = @montoTotal + (@cantidad * @precio_compra);
        
        FETCH NEXT FROM curProductos INTO @id_producto, @id_almacen, @cantidad;
    END
    
    CLOSE curProductos;
    DEALLOCATE curProductos;
    
    UPDATE NotaCompra SET monto = @montoTotal WHERE id_compra = @id_compra;
    
    PRINT '=== REABASTECIMIENTO COMPLETADO ===';
    PRINT 'Nota de Compra: #' + CAST(@id_compra AS VARCHAR(10));
    PRINT 'Monto total: Bs. ' + CAST(@montoTotal AS VARCHAR(20));
END;
GO

-- =============================================
-- 8. SP_VERIFICAR_INTEGRIDAD
-- =============================================
CREATE OR ALTER PROCEDURE sp_VerificarIntegridad
AS
BEGIN
    SET NOCOUNT ON;
    
    PRINT '=== VERIFICACION DE INTEGRIDAD DE DATOS ===';
    PRINT '';
    
    -- 1. Verificar coherencia ID-Fecha en ventas
    PRINT '1. COHERENCIA ID-FECHA EN VENTAS:';
    
    DECLARE @incoherencias INT;
    
    SELECT @incoherencias = COUNT(*)
    FROM (
        SELECT v1.id_venta
        FROM NotaVenta v1
        INNER JOIN NotaVenta v2 ON v1.id_venta < v2.id_venta AND v1.fecha > v2.fecha
    ) AS problemas;
    
    IF @incoherencias = 0
        PRINT '   OK: Todos los IDs son coherentes con las fechas';
    ELSE
        PRINT '   ERROR: ' + CAST(@incoherencias AS VARCHAR(10)) + ' incoherencias encontradas';
    
    -- 2. Resumen de ventas
    PRINT '';
    PRINT '2. RESUMEN DE VENTAS POR ANO:';
    
    SELECT 
        YEAR(fecha) AS Anio,
        COUNT(*) AS TotalVentas,
        SUM(monto) AS MontoTotal,
        AVG(monto) AS PromedioVenta
    FROM NotaVenta
    GROUP BY YEAR(fecha)
    ORDER BY Anio;
    
    -- 3. Clientes
    PRINT '';
    PRINT '3. CLIENTES:';
    
    DECLARE @totalClientes INT;
    DECLARE @clientesConCompras INT;
    
    SELECT @totalClientes = COUNT(*) FROM Cliente;
    SELECT @clientesConCompras = COUNT(DISTINCT id_cliente) FROM NotaVenta;
    
    PRINT '   Total clientes: ' + CAST(@totalClientes AS VARCHAR(10));
    PRINT '   Clientes con compras: ' + CAST(@clientesConCompras AS VARCHAR(10));
    
    -- 4. Stock
    PRINT '';
    PRINT '4. INVENTARIO:';
    
    DECLARE @stockTotal BIGINT;
    DECLARE @productosSinStock INT;
    
    SELECT @stockTotal = ISNULL(SUM(stock), 0) FROM ProductoAlmacen;
    SELECT @productosSinStock = COUNT(*) FROM ProductoAlmacen WHERE stock = 0;
    
    PRINT '   Stock total: ' + CAST(@stockTotal AS VARCHAR(20));
    PRINT '   Productos sin stock: ' + CAST(@productosSinStock AS VARCHAR(10));
    
    -- 5. Empleados
    PRINT '';
    PRINT '5. EMPLEADOS POR CARGO:';
    
    SELECT c.nombre AS Cargo, COUNT(*) AS Cantidad
    FROM Empleado e
    INNER JOIN Cargo c ON e.id_cargo = c.id_cargo
    GROUP BY c.nombre;
    
    PRINT '';
    PRINT '=== FIN DE VERIFICACION ===';
END;
GO

-- =============================================
-- SCRIPT DE EJECUCIÓN COMPLETA
-- =============================================

-- Ejecutar en este orden:

EXEC sp_PoblarCatalogos;
EXEC sp_PoblarPersonal;
EXEC sp_PoblarClientes @Cantidad = 500;
EXEC sp_PoblarProductos @Cantidad = 200;
EXEC sp_SimularAbastecimientoInicial @StockPorProducto = 100;
EXEC sp_GenerarVentasCronologicas @MetaVentas = 15000;
EXEC sp_VerificarIntegridad;

-- Si se agota el stock:
EXEC sp_ReabastecimientoPeriodico @StockMinimo = 20, @CantidadReabastecimiento = 100;

--no hay nada en nota egreso
SELECT 'Cargo' AS Tabla, COUNT(*) AS Total FROM Cargo
UNION ALL
SELECT 'PublicoObjetivo', COUNT(*) FROM PublicoObjetivo
UNION ALL
SELECT 'Persona', COUNT(*) FROM Persona
UNION ALL
SELECT 'Categoria', COUNT(*) FROM Categoria
UNION ALL
SELECT 'Marca', COUNT(*) FROM Marca
UNION ALL
SELECT 'Almacen', COUNT(*) FROM Almacen
UNION ALL
SELECT 'ProveedorJuridico', COUNT(*) FROM ProveedorJuridico
UNION ALL
SELECT 'Modelo', COUNT(*) FROM Modelo
UNION ALL
SELECT 'Cliente', COUNT(*) FROM Cliente
UNION ALL
SELECT 'Empleado', COUNT(*) FROM Empleado
UNION ALL
SELECT 'ProductoLente', COUNT(*) FROM ProductoLente
UNION ALL
SELECT 'ProductoAlmacen', COUNT(*) FROM ProductoAlmacen
UNION ALL
SELECT 'Precios', COUNT(*) FROM Precios
UNION ALL
SELECT 'NotaCompra', COUNT(*) FROM NotaCompra
UNION ALL
SELECT 'NotaVenta', COUNT(*) FROM NotaVenta
UNION ALL
SELECT 'DetalleCompra', COUNT(*) FROM DetalleCompra
UNION ALL
SELECT 'DetalleVenta', COUNT(*) FROM DetalleVenta
UNION ALL
SELECT 'NotaIngreso', COUNT(*) FROM NotaIngreso
UNION ALL
SELECT 'NotaEgreso', COUNT(*) FROM NotaEgreso
UNION ALL
SELECT 'DetalleIngreso', COUNT(*) FROM DetalleIngreso
UNION ALL
SELECT 'DetalleEgreso', COUNT(*) FROM DetalleEgreso
UNION ALL
SELECT 'Traspaso', COUNT(*) FROM Traspaso
UNION ALL
SELECT 'DetalleTraspaso', COUNT(*) FROM DetalleTraspaso;


CREATE PROCEDURE sp_RegistrarVenta
    @id_cliente INT,
    @id_empleado INT,
    @monto DECIMAL(12,2),
    @id_producto INT,
    @id_almacen INT,
    @cantidad INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @stock INT;

    SELECT @stock = stock 
    FROM ProductoAlmacen 
    WHERE id_producto = @id_producto AND id_almacen = @id_almacen;

    IF @stock < @cantidad
    BEGIN
        RAISERROR('Stock insuficiente para realizar la venta.', 16, 1);
        RETURN;
    END

    INSERT INTO NotaVenta(fecha, monto, id_cliente, id_empleado)
    VALUES (GETDATE(), @monto, @id_cliente, @id_empleado);

    DECLARE @id_venta INT = SCOPE_IDENTITY();

    INSERT INTO DetalleVenta(cantidad, precio_venta, id_venta, id_producto, id_almacen)
    VALUES (@cantidad, @monto, @id_venta, @id_producto, @id_almacen);

    UPDATE ProductoAlmacen
    SET stock = stock - @cantidad
    WHERE id_producto = @id_producto AND id_almacen = @id_almacen;
END;
GO










CREATE PROCEDURE sp_RegistrarCompra
    @id_empleado INT,
    @id_proveedor INT,
    @monto DECIMAL(12,2),
    @id_producto INT,
    @id_almacen INT,
    @cantidad INT,
    @precio DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO NotaCompra(fecha_compra, monto, id_empleado, id_proveedor)
    VALUES (GETDATE(), @monto, @id_empleado, @id_proveedor);

    DECLARE @id_compra INT = SCOPE_IDENTITY();

    INSERT INTO DetalleCompra(cantidad, precio_compra, id_compra, id_producto, id_almacen)
    VALUES (@cantidad, @precio, @id_compra, @id_producto, @id_almacen);

    UPDATE ProductoAlmacen
    SET stock = stock + @cantidad
    WHERE id_producto = @id_producto AND id_almacen = @id_almacen;
END;
GO






CREATE TRIGGER trg_AutoTraspaso_StockCero
ON ProductoAlmacen
AFTER UPDATE
AS
BEGIN
    DECLARE @id_producto INT, @id_almacen INT, @nuevoStock INT;

    SELECT @id_producto = inserted.id_producto,
           @id_almacen = inserted.id_almacen,
           @nuevoStock = inserted.stock
    FROM inserted;

    IF @nuevoStock > 0 RETURN;

    DECLARE @almacen_origen INT, @cantidad INT;

    SELECT TOP 1 
        @almacen_origen = id_almacen,
        @cantidad = stock
    FROM ProductoAlmacen
    WHERE id_producto = @id_producto AND stock > 0 AND id_almacen <> @id_almacen;

    IF @almacen_origen IS NULL RETURN;

    INSERT INTO Traspaso(fecha, id_origen, id_destino)
    VALUES (GETDATE(), @almacen_origen, @id_almacen);

    DECLARE @nro INT = SCOPE_IDENTITY();

    INSERT INTO DetalleTraspaso(cantidad, nro_traspaso, id_producto, id_almacen)
    VALUES (@cantidad, @nro, @id_producto, @id_almacen);

    UPDATE ProductoAlmacen
    SET stock = stock - @cantidad
    WHERE id_producto = @id_producto AND id_almacen = @almacen_origen;

    UPDATE ProductoAlmacen
    SET stock = stock + @cantidad
    WHERE id_producto = @id_producto AND id_almacen = @id_almacen;
END;
GO










CREATE PROCEDURE sp_RegistrarIngreso
    @glosa VARCHAR(500),
    @estado INT,
    @id_empleado INT,
    @id_producto INT,
    @id_almacen INT,
    @cantidad INT
AS
BEGIN
    INSERT INTO NotaIngreso(fecha, glosa, estado, id_empleado)
    VALUES (GETDATE(), @glosa, @estado, @id_empleado);

    DECLARE @id_ingreso INT = SCOPE_IDENTITY();

    INSERT INTO DetalleIngreso(cantidad, id_nota_ingreso, id_producto, id_almacen)
    VALUES (@cantidad, @id_ingreso, @id_producto, @id_almacen);

    UPDATE ProductoAlmacen
    SET stock = stock + @cantidad
    WHERE id_producto = @id_producto AND id_almacen = @id_almacen;
END;
GO












CREATE TRIGGER trg_ValidarPrecioVenta
ON DetalleVenta
after INSERT
AS
BEGIN
    DECLARE @id_producto INT;

    SELECT @id_producto = id_producto FROM inserted;

    IF NOT EXISTS (
        SELECT 1 FROM Precios WHERE id_producto = @id_producto
    )
    BEGIN
        RAISERROR('El producto no cuenta con un precio registrado.', 16, 1);
        ROLLBACK;
    END
END;
GO







CREATE PROCEDURE sp_MoverStockManual
    @id_producto INT,
    @origen INT,
    @destino INT,
    @cantidad INT
AS
BEGIN
    DECLARE @stock INT;

    SELECT @stock = stock FROM ProductoAlmacen WHERE id_producto = @id_producto AND id_almacen = @origen;

    IF @stock < @cantidad
    BEGIN
        RAISERROR('Stock insuficiente en el almacén de origen.', 16, 1);
        RETURN;
    END

    UPDATE ProductoAlmacen
    SET stock = stock - @cantidad
    WHERE id_producto = @id_producto AND id_almacen = @origen;

    UPDATE ProductoAlmacen
    SET stock = stock + @cantidad
    WHERE id_producto = @id_producto AND id_almacen = @destino;
END;
GO











CREATE TABLE LogStock (
    id_log INT IDENTITY(1,1) PRIMARY KEY,
    fecha DATETIME NOT NULL,
    id_producto INT NOT NULL,
    id_almacen INT NOT NULL,
    stock_anterior INT NOT NULL,
    stock_nuevo INT NOT NULL
);
GO

CREATE TRIGGER trg_LogStock
ON ProductoAlmacen
AFTER UPDATE
AS
BEGIN
    DECLARE @p INT, @a INT, @old INT, @new INT;

    SELECT @p = inserted.id_producto,
           @a = inserted.id_almacen,
           @new = inserted.stock,
           @old = deleted.stock
    FROM inserted, deleted;

    INSERT INTO LogStock(fecha, id_producto, id_almacen, stock_anterior, stock_nuevo)
    VALUES (GETDATE(), @p, @a, @old, @new);
END;
GO