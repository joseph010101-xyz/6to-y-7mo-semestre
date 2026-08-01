-- =====================================================
-- BASE DE DATOS ASEGURADORA DE HOGARES - POSTGRESQL
-- Versión Limpia y Optimizada para Primera Carga
-- =====================================================

-- =====================================================
-- 1. TIPOS ENUM
-- =====================================================

CREATE TYPE enum_usuario_rol AS ENUM ('CLIENTE', 'AGENTE', 'ADMIN', 'AJUSTADOR');
CREATE TYPE enum_inmueble_tipo AS ENUM ('CASA', 'DEPARTAMENTO', 'LOCAL', 'OFICINA');
CREATE TYPE enum_cobertura_tipo AS ENUM ('BASICA', 'ADICIONAL', 'PREMIUM');
CREATE TYPE enum_poliza_frecuencia AS ENUM ('MENSUAL', 'TRIMESTRAL', 'SEMESTRAL', 'ANUAL');
CREATE TYPE enum_poliza_estado AS ENUM ('ACTIVA', 'VENCIDA', 'CANCELADA');
CREATE TYPE enum_pago_metodo AS ENUM ('TARJETA', 'TRANSFERENCIA', 'EFECTIVO');
CREATE TYPE enum_pago_estado AS ENUM ('PENDIENTE', 'COMPLETADO', 'FALLIDO', 'REEMBOLSADO');
CREATE TYPE enum_siniestro_estado AS ENUM ('REPORTADO', 'EN_REVISION', 'APROBADO', 'RECHAZADO', 'CERRADO');
CREATE TYPE enum_reclamacion_estado AS ENUM ('PENDIENTE', 'EN_REVISION', 'APROBADA', 'RECHAZADA');
CREATE TYPE enum_pago_siniestro_metodo AS ENUM ('TRANSFERENCIA', 'CHEQUE', 'EFECTIVO');
CREATE TYPE enum_pago_siniestro_estado AS ENUM ('PENDIENTE', 'PAGADO', 'RECHAZADO');

-- =====================================================
-- 2. CATÁLOGOS
-- =====================================================

CREATE TABLE TipoSiniestro (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE,
    fechaCreacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 3. USUARIOS Y ROLES
-- =====================================================

CREATE TABLE Usuario (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    passwordHash VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    rol enum_usuario_rol NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    fechaCreacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ultimoAcceso TIMESTAMP
);

CREATE TABLE Agente (
    id SERIAL PRIMARY KEY,
    usuarioId INTEGER,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    comision NUMERIC(5,2) DEFAULT 10.00,
    activo BOOLEAN DEFAULT TRUE,
    fechaIngreso DATE,
    
    CONSTRAINT fk_agente_usuario FOREIGN KEY (usuarioId) 
        REFERENCES Usuario(id) ON DELETE SET NULL
);

-- =====================================================
-- 4. CLIENTES E INMUEBLES
-- =====================================================

CREATE TABLE Cliente (
    id SERIAL PRIMARY KEY,
    usuarioId INTEGER,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    dni VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    direccion VARCHAR(255),
    fechaNacimiento DATE,
    activo BOOLEAN DEFAULT TRUE,
    fechaRegistro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_cliente_usuario FOREIGN KEY (usuarioId) 
        REFERENCES Usuario(id) ON DELETE SET NULL
);

CREATE TABLE Inmueble (
    id SERIAL PRIMARY KEY,
    clienteId INTEGER NOT NULL,
    direccion VARCHAR(255) NOT NULL,
    tipoInmueble enum_inmueble_tipo NOT NULL,
    metrosCuadrados NUMERIC(10,2),
    anoConstru INTEGER,
    valorComercial NUMERIC(12,2) NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    fechaRegistro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_inmueble_cliente FOREIGN KEY (clienteId) 
        REFERENCES Cliente(id) ON DELETE RESTRICT,
    CONSTRAINT chk_inmueble_valor CHECK (valorComercial > 0),
    CONSTRAINT chk_inmueble_metros CHECK (metrosCuadrados IS NULL OR metrosCuadrados > 0),
    CONSTRAINT chk_inmueble_ano CHECK (anoConstru IS NULL OR (anoConstru >= 1800 AND anoConstru <= EXTRACT(YEAR FROM CURRENT_DATE)))
);

-- =====================================================
-- 5. PLANES Y COBERTURAS
-- =====================================================

CREATE TABLE PlanSeguro (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    precioBase NUMERIC(10,2) NOT NULL,
    limiteCobertura NUMERIC(12,2) NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    fechaCreacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_plan_precio CHECK (precioBase > 0),
    CONSTRAINT chk_plan_limite CHECK (limiteCobertura > 0)
);

CREATE TABLE Cobertura (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    montoMaximo NUMERIC(12,2),
    tipo enum_cobertura_tipo NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    
    CONSTRAINT chk_cobertura_monto CHECK (montoMaximo IS NULL OR montoMaximo > 0)
);

CREATE TABLE PlanCobertura (
    id SERIAL PRIMARY KEY,
    planSeguroId INTEGER NOT NULL,
    coberturaId INTEGER NOT NULL,
    incluida BOOLEAN DEFAULT TRUE,
    
    CONSTRAINT fk_plancobertura_plan FOREIGN KEY (planSeguroId) 
        REFERENCES PlanSeguro(id) ON DELETE CASCADE,
    CONSTRAINT fk_plancobertura_cobertura FOREIGN KEY (coberturaId) 
        REFERENCES Cobertura(id) ON DELETE CASCADE,
    CONSTRAINT uq_plan_cobertura UNIQUE (planSeguroId, coberturaId)
);

-- =====================================================
-- 6. PÓLIZAS
-- =====================================================

CREATE TABLE Poliza (
    id SERIAL PRIMARY KEY,
    numeroPoliza VARCHAR(50) NOT NULL UNIQUE,
    clienteId INTEGER NOT NULL,
    inmuebleId INTEGER NOT NULL,
    agenteId INTEGER NOT NULL,
    planId INTEGER NOT NULL,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NOT NULL,
    prima NUMERIC(10,2) NOT NULL,
    deducible NUMERIC(10,2) NOT NULL,
    frecuenciaPago enum_poliza_frecuencia DEFAULT 'MENSUAL',
    renovacionAutomatica BOOLEAN DEFAULT FALSE,
    estado enum_poliza_estado DEFAULT 'ACTIVA',
    fechaCreacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_poliza_cliente FOREIGN KEY (clienteId) 
        REFERENCES Cliente(id) ON DELETE RESTRICT,
    CONSTRAINT fk_poliza_inmueble FOREIGN KEY (inmuebleId) 
        REFERENCES Inmueble(id) ON DELETE RESTRICT,
    CONSTRAINT fk_poliza_agente FOREIGN KEY (agenteId) 
        REFERENCES Agente(id) ON DELETE RESTRICT,
    CONSTRAINT fk_poliza_plan FOREIGN KEY (planId) 
        REFERENCES PlanSeguro(id) ON DELETE RESTRICT,
    CONSTRAINT chk_poliza_fechas CHECK (fechaFin > fechaInicio),
    CONSTRAINT chk_poliza_montos CHECK (prima > 0 AND deducible >= 0)
);

-- =====================================================
-- 7. PAGOS
-- =====================================================

CREATE TABLE Pago (
    id SERIAL PRIMARY KEY,
    numeroPago VARCHAR(50) NOT NULL UNIQUE,
    polizaId INTEGER NOT NULL,
    monto NUMERIC(10,2) NOT NULL,
    moneda VARCHAR(3) DEFAULT 'USD',
    fechaPago TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fechaVencimiento DATE,
    metodoPago enum_pago_metodo NOT NULL,
    estado enum_pago_estado DEFAULT 'PENDIENTE',
    concepto VARCHAR(255),
    pasarelaId VARCHAR(255),
    pasarelaNombre VARCHAR(50),
    numeroTransaccion VARCHAR(100),
    intentosPago INTEGER DEFAULT 1,
    
    CONSTRAINT fk_pago_poliza FOREIGN KEY (polizaId) 
        REFERENCES Poliza(id) ON DELETE RESTRICT,
    CONSTRAINT chk_pago_monto CHECK (monto > 0),
    CONSTRAINT chk_pago_intentos CHECK (intentosPago > 0)
);

-- =====================================================
-- 8. SINIESTROS Y RECLAMACIONES
-- =====================================================

CREATE TABLE Siniestro (
    id SERIAL PRIMARY KEY,
    numeroSiniestro VARCHAR(50) NOT NULL UNIQUE,
    polizaId INTEGER NOT NULL,
    tipoSiniestroId INTEGER NOT NULL,
    ajustadorId INTEGER,
    fechaOcurrencia TIMESTAMP NOT NULL,
    fechaReporte TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    descripcion TEXT NOT NULL,
    montoEstimado NUMERIC(12,2),
    montoAprobado NUMERIC(12,2),
    estado enum_siniestro_estado DEFAULT 'REPORTADO',
    fechaCierre DATE,
    motivoRechazo TEXT,
    
    CONSTRAINT fk_siniestro_poliza FOREIGN KEY (polizaId) 
        REFERENCES Poliza(id) ON DELETE RESTRICT,
    CONSTRAINT fk_siniestro_tipo FOREIGN KEY (tipoSiniestroId) 
        REFERENCES TipoSiniestro(id) ON DELETE RESTRICT,
    CONSTRAINT fk_siniestro_ajustador FOREIGN KEY (ajustadorId) 
        REFERENCES Usuario(id) ON DELETE SET NULL,
    CONSTRAINT chk_siniestro_monto_estimado CHECK (montoEstimado IS NULL OR montoEstimado >= 0),
    CONSTRAINT chk_siniestro_monto_aprobado CHECK (montoAprobado IS NULL OR montoAprobado >= 0)
);

CREATE TABLE Reclamacion (
    id SERIAL PRIMARY KEY,
    numeroReclamacion VARCHAR(50) NOT NULL UNIQUE,
    siniestroId INTEGER NOT NULL,
    fechaReclamacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    montoReclamado NUMERIC(12,2) NOT NULL,
    montoAprobado NUMERIC(12,2),
    estado enum_reclamacion_estado DEFAULT 'PENDIENTE',
    fechaResolucion DATE,
    motivoRechazo TEXT,
    observaciones TEXT,
    
    CONSTRAINT fk_reclamacion_siniestro FOREIGN KEY (siniestroId) 
        REFERENCES Siniestro(id) ON DELETE RESTRICT,
    CONSTRAINT chk_reclamacion_monto CHECK (montoReclamado > 0),
    CONSTRAINT chk_reclamacion_aprobado CHECK (montoAprobado IS NULL OR montoAprobado >= 0)
);

CREATE TABLE PagoSiniestro (
    id SERIAL PRIMARY KEY,
    siniestroId INTEGER NOT NULL,
    reclamacionId INTEGER,
    numeroPago VARCHAR(50) NOT NULL UNIQUE,
    monto NUMERIC(12,2) NOT NULL,
    metodoPago enum_pago_siniestro_metodo NOT NULL,
    beneficiarioNombre VARCHAR(200) NOT NULL,
    fechaPago DATE NOT NULL,
    numeroReferencia VARCHAR(100),
    estado enum_pago_siniestro_estado DEFAULT 'PENDIENTE',
    
    CONSTRAINT fk_pagosiniestro_siniestro FOREIGN KEY (siniestroId) 
        REFERENCES Siniestro(id) ON DELETE RESTRICT,
    CONSTRAINT fk_pagosiniestro_reclamacion FOREIGN KEY (reclamacionId) 
        REFERENCES Reclamacion(id) ON DELETE SET NULL,
    CONSTRAINT chk_pagosiniestro_monto CHECK (monto > 0)
);

-- =====================================================
-- 9. DOCUMENTOS
-- =====================================================

CREATE TABLE Documento (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    tamanoBytes BIGINT,
    url TEXT NOT NULL,
    categoria VARCHAR(50),
    descripcion TEXT,
    fechaCarga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    polizaId INTEGER,
    siniestroId INTEGER,
    reclamacionId INTEGER,
    clienteId INTEGER,
    inmuebleId INTEGER,
    
    CONSTRAINT fk_documento_poliza FOREIGN KEY (polizaId) 
        REFERENCES Poliza(id) ON DELETE CASCADE,
    CONSTRAINT fk_documento_siniestro FOREIGN KEY (siniestroId) 
        REFERENCES Siniestro(id) ON DELETE CASCADE,
    CONSTRAINT fk_documento_reclamacion FOREIGN KEY (reclamacionId) 
        REFERENCES Reclamacion(id) ON DELETE CASCADE,
    CONSTRAINT fk_documento_cliente FOREIGN KEY (clienteId) 
        REFERENCES Cliente(id) ON DELETE CASCADE,
    CONSTRAINT fk_documento_inmueble FOREIGN KEY (inmuebleId) 
        REFERENCES Inmueble(id) ON DELETE CASCADE,
    CONSTRAINT chk_documento_una_entidad CHECK (
        (CASE WHEN polizaId IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN siniestroId IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN reclamacionId IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN clienteId IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN inmuebleId IS NOT NULL THEN 1 ELSE 0 END) = 1
    )
);

-- =====================================================
-- 10. AUDITORÍA
-- =====================================================

CREATE TABLE Auditoria (
    id BIGSERIAL PRIMARY KEY,
    usuarioId INTEGER NOT NULL,
    accion VARCHAR(50) NOT NULL,
    tabla VARCHAR(50) NOT NULL,
    registroId INTEGER NOT NULL,
    descripcion TEXT,
    ipAddress VARCHAR(45),
    fechaAccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_auditoria_usuario FOREIGN KEY (usuarioId) 
        REFERENCES Usuario(id) ON DELETE RESTRICT
);

-- =====================================================
-- 11. ÍNDICES
-- =====================================================

-- Usuario
CREATE INDEX idx_usuario_email ON Usuario(email);
CREATE INDEX idx_usuario_rol_activo ON Usuario(rol, activo);

-- Agente
CREATE INDEX idx_agente_activo ON Agente(activo);
CREATE INDEX idx_agente_usuario ON Agente(usuarioId);

-- Cliente
CREATE INDEX idx_cliente_dni ON Cliente(dni);
CREATE INDEX idx_cliente_email ON Cliente(email);
CREATE INDEX idx_cliente_activo ON Cliente(activo);
CREATE INDEX idx_cliente_usuario ON Cliente(usuarioId);

-- Inmueble
CREATE INDEX idx_inmueble_cliente ON Inmueble(clienteId);
CREATE INDEX idx_inmueble_tipo ON Inmueble(tipoInmueble);

-- PlanCobertura
CREATE INDEX idx_plancobertura_plan ON PlanCobertura(planSeguroId);
CREATE INDEX idx_plancobertura_cobertura ON PlanCobertura(coberturaId);

-- Poliza
CREATE INDEX idx_poliza_cliente_estado ON Poliza(clienteId, estado);
CREATE INDEX idx_poliza_inmueble ON Poliza(inmuebleId);
CREATE INDEX idx_poliza_agente ON Poliza(agenteId);
CREATE INDEX idx_poliza_estado_fechas ON Poliza(estado, fechaFin);

-- Pago
CREATE INDEX idx_pago_poliza ON Pago(polizaId);
CREATE INDEX idx_pago_estado_fecha ON Pago(estado, fechaPago);

-- Siniestro
CREATE INDEX idx_siniestro_poliza ON Siniestro(polizaId);
CREATE INDEX idx_siniestro_tipo ON Siniestro(tipoSiniestroId);
CREATE INDEX idx_siniestro_ajustador_estado ON Siniestro(ajustadorId, estado);

-- Reclamacion
CREATE INDEX idx_reclamacion_siniestro ON Reclamacion(siniestroId);
CREATE INDEX idx_reclamacion_estado ON Reclamacion(estado);

-- PagoSiniestro
CREATE INDEX idx_pagosiniestro_siniestro ON PagoSiniestro(siniestroId);
CREATE INDEX idx_pagosiniestro_reclamacion ON PagoSiniestro(reclamacionId);

-- Documento
CREATE INDEX idx_documento_poliza ON Documento(polizaId);
CREATE INDEX idx_documento_siniestro ON Documento(siniestroId);
CREATE INDEX idx_documento_reclamacion ON Documento(reclamacionId);
CREATE INDEX idx_documento_cliente ON Documento(clienteId);
CREATE INDEX idx_documento_inmueble ON Documento(inmuebleId);

-- Auditoria
CREATE INDEX idx_auditoria_usuario_fecha ON Auditoria(usuarioId, fechaAccion);
CREATE INDEX idx_auditoria_tabla_registro ON Auditoria(tabla, registroId);

-- =====================================================
-- 12. DATOS INICIALES
-- =====================================================

-- Tipos de siniestro
INSERT INTO TipoSiniestro (codigo, nombre, descripcion) VALUES
('INC', 'Incendio', 'Daños causados por fuego'),
('INUN', 'Inundación', 'Daños causados por agua'),
('ROBO', 'Robo', 'Robo o hurto de bienes'),
('TERR', 'Terremoto', 'Daños causados por movimientos sísmicos'),
('VAND', 'Vandalismo', 'Daños intencionales por terceros'),
('EXPL', 'Explosión', 'Daños causados por explosión');

-- Usuario del sistema
INSERT INTO Usuario (username, passwordHash, email, rol, activo) VALUES
('SYSTEM', '$2b$12$dummyhashforSystemUser1234567890', 'system@aseguradora.com', 'ADMIN', TRUE);

-- Planes de seguro
INSERT INTO PlanSeguro (nombre, descripcion, precioBase, limiteCobertura) VALUES
('Plan Básico', 'Cobertura básica para el hogar', 500.00, 50000.00),
('Plan Estándar', 'Cobertura completa para el hogar', 800.00, 100000.00),
('Plan Premium', 'Cobertura amplia con beneficios adicionales', 1200.00, 200000.00);

-- Coberturas
INSERT INTO Cobertura (nombre, descripcion, montoMaximo, tipo) VALUES
('Incendio', 'Daños por incendio', 50000.00, 'BASICA'),
('Robo', 'Robo de bienes', 20000.00, 'BASICA'),
('Terremoto', 'Daños por terremoto', 100000.00, 'ADICIONAL'),
('Inundación', 'Daños por inundación', 80000.00, 'ADICIONAL'),
('Responsabilidad Civil', 'Daños a terceros', 30000.00, 'PREMIUM');

-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================
select * from Cobertura