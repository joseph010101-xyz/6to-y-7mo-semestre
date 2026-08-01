-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS, TRIGGERS Y REPORTES
-- Base de Datos Aseguradora de Hogares
-- =====================================================

-- =====================================================
-- PARTE 1: FUNCIONES Y TRIGGERS BÁSICOS
-- =====================================================

-- -------------------------------------------------------
-- 1. TRIGGER: Generar número de póliza automáticamente
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION generar_numero_poliza()
RETURNS TRIGGER AS $$
BEGIN
    NEW.numeroPoliza := 'POL-' || TO_CHAR(CURRENT_DATE, 'YYYY') || '-' || LPAD(NEW.id::TEXT, 6, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_generar_numero_poliza
BEFORE INSERT ON Poliza
FOR EACH ROW
WHEN (NEW.numeroPoliza IS NULL)
EXECUTE FUNCTION generar_numero_poliza();

-- -------------------------------------------------------
-- 2. TRIGGER: Generar número de siniestro automáticamente
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION generar_numero_siniestro()
RETURNS TRIGGER AS $$
BEGIN
    NEW.numeroSiniestro := 'SIN-' || TO_CHAR(CURRENT_DATE, 'YYYY') || '-' || LPAD(NEW.id::TEXT, 6, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_generar_numero_siniestro
BEFORE INSERT ON Siniestro
FOR EACH ROW
WHEN (NEW.numeroSiniestro IS NULL)
EXECUTE FUNCTION generar_numero_siniestro();

-- -------------------------------------------------------
-- 3. TRIGGER: Generar número de pago automáticamente
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION generar_numero_pago()
RETURNS TRIGGER AS $$
BEGIN
    NEW.numeroPago := 'PAG-' || TO_CHAR(CURRENT_DATE, 'YYYYMMDD') || '-' || LPAD(NEW.id::TEXT, 6, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_generar_numero_pago
BEFORE INSERT ON Pago
FOR EACH ROW
WHEN (NEW.numeroPago IS NULL)
EXECUTE FUNCTION generar_numero_pago();

-- -------------------------------------------------------
-- 4. TRIGGER: Actualizar estado de póliza al vencer
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION actualizar_estado_poliza_vencida()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.fechaFin < CURRENT_DATE AND NEW.estado = 'ACTIVA' THEN
        NEW.estado := 'VENCIDA';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_actualizar_estado_poliza
BEFORE UPDATE ON Poliza
FOR EACH ROW
EXECUTE FUNCTION actualizar_estado_poliza_vencida();

-- -------------------------------------------------------
-- 5. TRIGGER: Auditoría automática en cambios críticos
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION registrar_auditoria_poliza()
RETURNS TRIGGER AS $$
DECLARE
    v_usuario_id INTEGER;
BEGIN
    -- Obtener el usuario del sistema (puede venir de la sesión)
    SELECT id INTO v_usuario_id FROM Usuario WHERE username = 'SYSTEM' LIMIT 1;
    
    IF TG_OP = 'INSERT' THEN
        INSERT INTO Auditoria (usuarioId, accion, tabla, registroId, descripcion)
        VALUES (v_usuario_id, 'CREATE', 'Poliza', NEW.id, 'Nueva póliza creada: ' || NEW.numeroPoliza);
    ELSIF TG_OP = 'UPDATE' AND OLD.estado != NEW.estado THEN
        INSERT INTO Auditoria (usuarioId, accion, tabla, registroId, descripcion)
        VALUES (v_usuario_id, 'UPDATE', 'Poliza', NEW.id, 'Estado cambiado de ' || OLD.estado || ' a ' || NEW.estado);
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO Auditoria (usuarioId, accion, tabla, registroId, descripcion)
        VALUES (v_usuario_id, 'DELETE', 'Poliza', OLD.id, 'Póliza eliminada: ' || OLD.numeroPoliza);
    END IF;
    
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auditoria_poliza
AFTER INSERT OR UPDATE OR DELETE ON Poliza
FOR EACH ROW
EXECUTE FUNCTION registrar_auditoria_poliza();

-- -------------------------------------------------------
-- 6. TRIGGER: Auditoría en siniestros
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION registrar_auditoria_siniestro()
RETURNS TRIGGER AS $$
DECLARE
    v_usuario_id INTEGER;
BEGIN
    SELECT id INTO v_usuario_id FROM Usuario WHERE username = 'SYSTEM' LIMIT 1;
    
    IF TG_OP = 'INSERT' THEN
        INSERT INTO Auditoria (usuarioId, accion, tabla, registroId, descripcion)
        VALUES (v_usuario_id, 'CREATE', 'Siniestro', NEW.id, 'Nuevo siniestro reportado: ' || NEW.numeroSiniestro);
    ELSIF TG_OP = 'UPDATE' AND OLD.estado != NEW.estado THEN
        INSERT INTO Auditoria (usuarioId, accion, tabla, registroId, descripcion)
        VALUES (v_usuario_id, 'UPDATE', 'Siniestro', NEW.id, 'Estado de siniestro cambiado a: ' || NEW.estado);
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auditoria_siniestro
AFTER INSERT OR UPDATE ON Siniestro
FOR EACH ROW
EXECUTE FUNCTION registrar_auditoria_siniestro();

-- =====================================================
-- PARTE 2: PROCEDIMIENTOS ALMACENADOS
-- =====================================================

-- -------------------------------------------------------
-- 7. PROCEDURE: Crear nueva póliza con validaciones
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION sp_crear_poliza(
    p_clienteId INTEGER,
    p_inmuebleId INTEGER,
    p_agenteId INTEGER,
    p_planId INTEGER,
    p_fechaInicio DATE,
    p_meses INTEGER,
    p_frecuenciaPago enum_poliza_frecuencia
)
RETURNS TABLE(
    polizaId INTEGER,
    numeroPoliza VARCHAR,
    primaCalculada NUMERIC,
    mensaje TEXT
) AS $$
DECLARE
    v_poliza_id INTEGER;
    v_numero_poliza VARCHAR;
    v_prima NUMERIC;
    v_deducible NUMERIC;
    v_fecha_fin DATE;
    v_plan_precio NUMERIC;
BEGIN
    -- Validar que el cliente existe y está activo
    IF NOT EXISTS (SELECT 1 FROM Cliente WHERE id = p_clienteId AND activo = TRUE) THEN
        RAISE EXCEPTION 'Cliente no existe o está inactivo';
    END IF;
    
    -- Validar que el inmueble pertenece al cliente
    IF NOT EXISTS (SELECT 1 FROM Inmueble WHERE id = p_inmuebleId AND clienteId = p_clienteId AND activo = TRUE) THEN
        RAISE EXCEPTION 'Inmueble no pertenece al cliente o está inactivo';
    END IF;
    
    -- Obtener precio del plan
    SELECT precioBase INTO v_plan_precio FROM PlanSeguro WHERE id = p_planId AND activo = TRUE;
    IF v_plan_precio IS NULL THEN
        RAISE EXCEPTION 'Plan de seguro no existe o está inactivo';
    END IF;
    
    -- Calcular fechas y montos
    v_fecha_fin := p_fechaInicio + (p_meses || ' months')::INTERVAL;
    v_deducible := v_plan_precio * 0.1; -- 10% del precio base
    
    -- Calcular prima según frecuencia
    CASE p_frecuenciaPago
        WHEN 'MENSUAL' THEN v_prima := v_plan_precio;
        WHEN 'TRIMESTRAL' THEN v_prima := v_plan_precio * 3 * 0.95; -- 5% descuento
        WHEN 'SEMESTRAL' THEN v_prima := v_plan_precio * 6 * 0.90; -- 10% descuento
        WHEN 'ANUAL' THEN v_prima := v_plan_precio * 12 * 0.85; -- 15% descuento
    END CASE;
    
    -- Crear la póliza
    INSERT INTO Poliza (
        clienteId, inmuebleId, agenteId, planId,
        fechaInicio, fechaFin, prima, deducible,
        frecuenciaPago, estado
    ) VALUES (
        p_clienteId, p_inmuebleId, p_agenteId, p_planId,
        p_fechaInicio, v_fecha_fin, v_prima, v_deducible,
        p_frecuenciaPago, 'ACTIVA'
    ) RETURNING id, numeroPoliza INTO v_poliza_id, v_numero_poliza;
    
    -- Retornar resultado
    RETURN QUERY SELECT v_poliza_id, v_numero_poliza, v_prima, 'Póliza creada exitosamente'::TEXT;
END;
$$ LANGUAGE plpgsql;

-- -------------------------------------------------------
-- 8. PROCEDURE: Procesar pago de prima
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION sp_procesar_pago(
    p_polizaId INTEGER,
    p_monto NUMERIC,
    p_metodoPago enum_pago_metodo,
    p_pasarelaId VARCHAR DEFAULT NULL,
    p_numeroTransaccion VARCHAR DEFAULT NULL
)
RETURNS TABLE(
    pagoId INTEGER,
    numeroPago VARCHAR,
    estado enum_pago_estado,
    mensaje TEXT
) AS $$
DECLARE
    v_pago_id INTEGER;
    v_numero_pago VARCHAR;
    v_poliza_activa BOOLEAN;
BEGIN
    -- Validar que la póliza existe y está activa
    SELECT (estado = 'ACTIVA') INTO v_poliza_activa 
    FROM Poliza WHERE id = p_polizaId;
    
    IF NOT v_poliza_activa THEN
        RAISE EXCEPTION 'La póliza no existe o no está activa';
    END IF;
    
    -- Crear el pago
    INSERT INTO Pago (
        polizaId, monto, metodoPago, estado,
        pasarelaId, numeroTransaccion, concepto
    ) VALUES (
        p_polizaId, p_monto, p_metodoPago, 'COMPLETADO',
        p_pasarelaId, p_numeroTransaccion, 'Pago de prima'
    ) RETURNING id, numeroPago INTO v_pago_id, v_numero_pago;
    
    -- Retornar resultado
    RETURN QUERY SELECT v_pago_id, v_numero_pago, 'COMPLETADO'::enum_pago_estado, 'Pago procesado exitosamente'::TEXT;
END;
$$ LANGUAGE plpgsql;

-- -------------------------------------------------------
-- 9. PROCEDURE: Reportar siniestro
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION sp_reportar_siniestro(
    p_polizaId INTEGER,
    p_tipoSiniestroId INTEGER,
    p_fechaOcurrencia TIMESTAMP,
    p_descripcion TEXT,
    p_montoEstimado NUMERIC
)
RETURNS TABLE(
    siniestroId INTEGER,
    numeroSiniestro VARCHAR,
    estado enum_siniestro_estado,
    mensaje TEXT
) AS $$
DECLARE
    v_siniestro_id INTEGER;
    v_numero_siniestro VARCHAR;
    v_poliza_activa BOOLEAN;
BEGIN
    -- Validar que la póliza está activa
    SELECT (estado = 'ACTIVA') INTO v_poliza_activa 
    FROM Poliza WHERE id = p_polizaId;
    
    IF NOT v_poliza_activa THEN
        RAISE EXCEPTION 'La póliza no está activa';
    END IF;
    
    -- Crear el siniestro
    INSERT INTO Siniestro (
        polizaId, tipoSiniestroId, fechaOcurrencia,
        descripcion, montoEstimado, estado
    ) VALUES (
        p_polizaId, p_tipoSiniestroId, p_fechaOcurrencia,
        p_descripcion, p_montoEstimado, 'REPORTADO'
    ) RETURNING id, numeroSiniestro INTO v_siniestro_id, v_numero_siniestro;
    
    -- Retornar resultado
    RETURN QUERY SELECT v_siniestro_id, v_numero_siniestro, 'REPORTADO'::enum_siniestro_estado, 'Siniestro reportado exitosamente'::TEXT;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- PARTE 3: VISTAS PARA REPORTES DEL DASHBOARD
-- =====================================================

-- -------------------------------------------------------
-- REPORTE 1: Resumen General del Negocio (KPIs)
-- -------------------------------------------------------
CREATE OR REPLACE VIEW vw_kpis_generales AS
SELECT
    -- Pólizas
    COUNT(DISTINCT CASE WHEN pol.estado = 'ACTIVA' THEN pol.id END) AS polizas_activas,
    COUNT(DISTINCT pol.id) AS total_polizas,
    
    -- Clientes
    COUNT(DISTINCT CASE WHEN cli.activo = TRUE THEN cli.id END) AS clientes_activos,
    
    -- Ingresos del mes actual
    COALESCE(SUM(CASE 
        WHEN pag.estado = 'COMPLETADO' 
        AND DATE_TRUNC('month', pag.fechaPago) = DATE_TRUNC('month', CURRENT_DATE)
        THEN pag.monto 
    END), 0) AS ingresos_mes_actual,
    
    -- Ingresos totales
    COALESCE(SUM(CASE WHEN pag.estado = 'COMPLETADO' THEN pag.monto END), 0) AS ingresos_totales,
    
    -- Siniestros
    COUNT(DISTINCT CASE WHEN sin.estado IN ('REPORTADO', 'EN_REVISION') THEN sin.id END) AS siniestros_pendientes,
    COUNT(DISTINCT sin.id) AS total_siniestros,
    
    -- Monto en siniestros
    COALESCE(SUM(CASE WHEN sin.estado = 'APROBADO' THEN sin.montoAprobado END), 0) AS monto_siniestros_aprobados
FROM Poliza pol
LEFT JOIN Cliente cli ON pol.clienteId = cli.id
LEFT JOIN Pago pag ON pol.id = pag.polizaId
LEFT JOIN Siniestro sin ON pol.id = sin.polizaId;

-- -------------------------------------------------------
-- REPORTE 2: Ingresos Mensuales (últimos 12 meses)
-- -------------------------------------------------------
CREATE OR REPLACE VIEW vw_ingresos_mensuales AS
SELECT
    TO_CHAR(fecha_mes, 'YYYY-MM') AS mes,
    TO_CHAR(fecha_mes, 'Month YYYY') AS mes_nombre,
    EXTRACT(YEAR FROM fecha_mes) AS anio,
    EXTRACT(MONTH FROM fecha_mes) AS mes_num,
    COALESCE(SUM(pag.monto), 0) AS ingresos_totales,
    COUNT(pag.id) AS cantidad_pagos,
    COALESCE(AVG(pag.monto), 0) AS ticket_promedio
FROM generate_series(
    DATE_TRUNC('month', CURRENT_DATE - INTERVAL '11 months'),
    DATE_TRUNC('month', CURRENT_DATE),
    '1 month'::INTERVAL
) AS fecha_mes
LEFT JOIN Pago pag ON DATE_TRUNC('month', pag.fechaPago) = fecha_mes
    AND pag.estado = 'COMPLETADO'
GROUP BY fecha_mes
ORDER BY fecha_mes DESC;

-- -------------------------------------------------------
-- REPORTE 3: Top 5 Planes Más Vendidos
-- -------------------------------------------------------
CREATE OR REPLACE VIEW vw_top_planes_vendidos AS
SELECT
    ps.id,
    ps.nombre AS plan_nombre,
    COUNT(pol.id) AS cantidad_polizas,
    COALESCE(SUM(pag.monto), 0) AS ingresos_generados,
    ps.precioBase AS precio_base,
    ROUND(COUNT(pol.id) * 100.0 / NULLIF(SUM(COUNT(pol.id)) OVER (), 0), 2) AS porcentaje_participacion
FROM PlanSeguro ps
LEFT JOIN Poliza pol ON ps.id = pol.planId AND pol.estado = 'ACTIVA'
LEFT JOIN Pago pag ON pol.id = pag.polizaId AND pag.estado = 'COMPLETADO'
GROUP BY ps.id, ps.nombre, ps.precioBase
ORDER BY cantidad_polizas DESC
LIMIT 5;

-- -------------------------------------------------------
-- REPORTE 4: Siniestros por Tipo
-- -------------------------------------------------------
CREATE OR REPLACE VIEW vw_siniestros_por_tipo AS
SELECT
    ts.nombre AS tipo_siniestro,
    COUNT(sin.id) AS cantidad_total,
    COUNT(CASE WHEN sin.estado = 'REPORTADO' THEN 1 END) AS reportados,
    COUNT(CASE WHEN sin.estado = 'EN_REVISION' THEN 1 END) AS en_revision,
    COUNT(CASE WHEN sin.estado = 'APROBADO' THEN 1 END) AS aprobados,
    COUNT(CASE WHEN sin.estado = 'RECHAZADO' THEN 1 END) AS rechazados,
    COALESCE(SUM(sin.montoEstimado), 0) AS monto_estimado_total,
    COALESCE(SUM(sin.montoAprobado), 0) AS monto_aprobado_total,
    ROUND(COUNT(CASE WHEN sin.estado = 'APROBADO' THEN 1 END) * 100.0 / 
          NULLIF(COUNT(sin.id), 0), 2) AS tasa_aprobacion
FROM TipoSiniestro ts
LEFT JOIN Siniestro sin ON ts.id = sin.tipoSiniestroId
WHERE ts.activo = TRUE
GROUP BY ts.id, ts.nombre
ORDER BY cantidad_total DESC;

-- -------------------------------------------------------
-- REPORTE 5: Rendimiento de Agentes
-- -------------------------------------------------------
CREATE OR REPLACE VIEW vw_rendimiento_agentes AS
SELECT
    ag.id,
    ag.codigo,
    ag.nombre || ' ' || ag.apellido AS nombre_completo,
    COUNT(pol.id) AS polizas_vendidas,
    COUNT(CASE WHEN pol.estado = 'ACTIVA' THEN 1 END) AS polizas_activas,
    COALESCE(SUM(pag.monto), 0) AS ingresos_generados,
    COALESCE(SUM(pag.monto) * ag.comision / 100, 0) AS comisiones_ganadas,
    ROUND(AVG(CASE WHEN pol.estado = 'ACTIVA' THEN pol.prima END), 2) AS prima_promedio
FROM Agente ag
LEFT JOIN Poliza pol ON ag.id = pol.agenteId
LEFT JOIN Pago pag ON pol.id = pag.polizaId AND pag.estado = 'COMPLETADO'
WHERE ag.activo = TRUE
GROUP BY ag.id, ag.codigo, ag.nombre, ag.apellido, ag.comision
ORDER BY polizas_vendidas DESC;

-- -------------------------------------------------------
-- REPORTE 6: Pólizas Próximas a Vencer (30 días)
-- -------------------------------------------------------
CREATE OR REPLACE VIEW vw_polizas_por_vencer AS
SELECT
    pol.id,
    pol.numeroPoliza,
    cli.nombre || ' ' || cli.apellido AS cliente_nombre,
    cli.email AS cliente_email,
    cli.telefono AS cliente_telefono,
    ps.nombre AS plan_nombre,
    pol.fechaFin,
    pol.fechaFin - CURRENT_DATE AS dias_restantes,
    pol.prima,
    pol.renovacionAutomatica,
    ag.nombre || ' ' || ag.apellido AS agente_nombre
FROM Poliza pol
INNER JOIN Cliente cli ON pol.clienteId = cli.id
INNER JOIN PlanSeguro ps ON pol.planId = ps.id
INNER JOIN Agente ag ON pol.agenteId = ag.id
WHERE pol.estado = 'ACTIVA'
    AND pol.fechaFin BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '30 days'
ORDER BY pol.fechaFin ASC;

-- -------------------------------------------------------
-- REPORTE 7: Estado de Pagos Pendientes
-- -------------------------------------------------------
CREATE OR REPLACE VIEW vw_pagos_pendientes AS
SELECT
    pag.id,
    pag.numeroPago,
    pol.numeroPoliza,
    cli.nombre || ' ' || cli.apellido AS cliente_nombre,
    cli.email AS cliente_email,
    pag.monto,
    pag.fechaVencimiento,
    CASE 
        WHEN pag.fechaVencimiento < CURRENT_DATE THEN 'VENCIDO'
        WHEN pag.fechaVencimiento = CURRENT_DATE THEN 'VENCE HOY'
        ELSE 'PENDIENTE'
    END AS urgencia,
    pag.fechaVencimiento - CURRENT_DATE AS dias_para_vencimiento,
    pag.intentosPago,
    pag.metodoPago
FROM Pago pag
INNER JOIN Poliza pol ON pag.polizaId = pol.id
INNER JOIN Cliente cli ON pol.clienteId = cli.id
WHERE pag.estado = 'PENDIENTE'
ORDER BY pag.fechaVencimiento ASC;

-- -------------------------------------------------------
-- REPORTE 8: Distribución de Inmuebles por Tipo
-- -------------------------------------------------------
CREATE OR REPLACE VIEW vw_inmuebles_por_tipo AS
SELECT
    tipoInmueble AS tipo,
    COUNT(*) AS cantidad,
    ROUND(AVG(valorComercial), 2) AS valor_promedio,
    SUM(valorComercial) AS valor_total,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS porcentaje
FROM Inmueble
WHERE activo = TRUE
GROUP BY tipoInmueble
ORDER BY cantidad DESC;

-- -------------------------------------------------------
-- REPORTE 9: Resumen de Actividad Reciente (últimos 30 días)
-- -------------------------------------------------------
CREATE OR REPLACE VIEW vw_actividad_reciente AS
SELECT
    'POLIZA' AS tipo_actividad,
    'Nueva póliza: ' || pol.numeroPoliza AS descripcion,
    cli.nombre || ' ' || cli.apellido AS cliente,
    pol.fechaCreacion AS fecha,
    pol.prima AS monto
FROM Poliza pol
INNER JOIN Cliente cli ON pol.clienteId = cli.id
WHERE pol.fechaCreacion >= CURRENT_DATE - INTERVAL '30 days'

UNION ALL

SELECT
    'PAGO' AS tipo_actividad,
    'Pago recibido: ' || pag.numeroPago AS descripcion,
    cli.nombre || ' ' || cli.apellido AS cliente,
    pag.fechaPago AS fecha,
    pag.monto
FROM Pago pag
INNER JOIN Poliza pol ON pag.polizaId = pol.id
INNER JOIN Cliente cli ON pol.clienteId = cli.id
WHERE pag.fechaPago >= CURRENT_DATE - INTERVAL '30 days'
    AND pag.estado = 'COMPLETADO'

UNION ALL

SELECT
    'SINIESTRO' AS tipo_actividad,
    'Siniestro reportado: ' || sin.numeroSiniestro AS descripcion,
    cli.nombre || ' ' || cli.apellido AS cliente,
    sin.fechaReporte AS fecha,
    sin.montoEstimado AS monto
FROM Siniestro sin
INNER JOIN Poliza pol ON sin.polizaId = pol.id
INNER JOIN Cliente cli ON pol.clienteId = cli.id
WHERE sin.fechaReporte >= CURRENT_DATE - INTERVAL '30 days'

ORDER BY fecha DESC
LIMIT 50;

-- =====================================================
-- PARTE 4: CONSULTAS DE EJEMPLO PARA EL DASHBOARD
-- =====================================================

-- Consulta 1: Obtener KPIs principales
-- SELECT * FROM vw_kpis_generales;

-- Consulta 2: Gráfico de ingresos mensuales
-- SELECT mes_nombre, ingresos_totales FROM vw_ingresos_mensuales ORDER BY anio, mes_num;

-- Consulta 3: Top planes más vendidos (gráfico de pastel)
-- SELECT plan_nombre, cantidad_polizas, porcentaje_participacion FROM vw_top_planes_vendidos;

-- Consulta 4: Distribución de siniestros (gráfico de barras)
-- SELECT tipo_siniestro, cantidad_total, tasa_aprobacion FROM vw_siniestros_por_tipo;

-- Consulta 5: Ranking de agentes
-- SELECT nombre_completo, polizas_vendidas, ingresos_generados, comisiones_ganadas FROM vw_rendimiento_agentes LIMIT 10;

-- Consulta 6: Alertas de pólizas por vencer
-- SELECT * FROM vw_polizas_por_vencer;

-- Consulta 7: Pagos pendientes urgentes
-- SELECT * FROM vw_pagos_pendientes WHERE urgencia IN ('VENCIDO', 'VENCE HOY');

-- Consulta 8: Actividad reciente del sistema
-- SELECT * FROM vw_actividad_reciente LIMIT 20;

-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================