create database Practico1BD2
use Practico1BD2
create table Departamento(
	id_dpto int primary key,
	nombre_dpto varchar(50)
);

create table Empresa(
	id_empresa int primary key,
	razon_social varchar(50),
	telefono varchar(20),
	direccion varchar(50)
);

create table Servicio(
	id_servicio int primary key,
	tipo_servicio varchar(50),
	foreign key (id_servicio) references Empresa(id_empresa)
);

create table Comercial(
	id_comercial int primary key,
	tipo_producto varchar(50),
	foreign key (id_comercial) references Empresa(id_empresa)
);

create table Persona(
	id_persona int primary key,
	nombres varchar(50),
	paterno varchar(50),
	materno varchar(50)
);

create table Trabajador(
	sueldo decimal(10,2),
	cargo varchar(60),
	id_dpto int,
	id_persona int,
	id_empresa int,
	id_supervisor_empresa int,
	id_supervisor_persona int,
	primary key (id_persona,id_empresa),
	foreign key (id_supervisor_empresa,id_supervisor_persona) references Trabajador(id_persona,id_empresa),
	foreign key (id_empresa) references Empresa(id_empresa),
	foreign key (id_persona) references Persona(id_persona),
	foreign key (id_dpto) references Departamento(id_dpto)
); 
GO
-- ========================
-- POBLAR DEPARTAMENTO
-- ========================
INSERT INTO Departamento (id_dpto, nombre_dpto) VALUES
(1, 'Recursos Humanos'),
(2, 'Contabilidad'),
(3, 'Ventas'),
(4, 'Marketing'),
(5, 'Logística'),
(6, 'Producción'),
(7, 'TI'),
(8, 'Calidad'),
(9, 'Legal'),
(10, 'Compras');
-- ========================
-- POBLAR EMPRESA
-- ========================
INSERT INTO Empresa (id_empresa, razon_social, telefono, direccion) VALUES
(1, 'TecnoSoft SRL', '70100001', 'Av. Central 101'),
(2, 'LogiTrans SA', '70100002', 'Calle Norte 202'),
(3, 'AgroBolivia Ltda', '70100003', 'Av. Sur 303'),
(4, 'ElectroMarket', '70100004', 'Av. Este 404'),
(5, 'ConstruBol SRL', '70100005', 'Calle Oeste 505'),
(6, 'SaludPlus SA', '70100006', 'Av. Central 606'),
(7, 'EcoTrans Ltda', '70100007', 'Calle Norte 707'),
(8, 'MegaStore SRL', '70100008', 'Av. Sur 808'),
(9, 'HotelAndes SA', '70100009', 'Av. Este 909'),
(10, 'MineraPotosí', '70100010', 'Calle Oeste 1001');
INSERT INTO Empresa (id_empresa, razon_social, telefono, direccion)
VALUES (11, 'Entel', '70100011', 'Av. Telecom 111');
INSERT INTO Departamento (id_dpto, nombre_dpto)
VALUES (11, 'Marketing');
-- Agregar trabajador en Marketing de Entel
INSERT INTO Persona (id_persona, nombres, paterno, materno)
VALUES (11, 'Carlos', 'Mendez', 'Rojas');
INSERT INTO Trabajador (sueldo, cargo, id_dpto, id_persona, id_empresa,
                        id_supervisor_empresa, id_supervisor_persona)
VALUES (2800.00, 'Analista Marketing', 11, 11, 11, NULL, NULL);
-- ========================
-- POBLAR SERVICIO (subtipo de Empresa)
-- ========================
INSERT INTO Servicio (id_servicio, tipo_servicio) VALUES
(1, 'Desarrollo de Software'),
(2, 'Transporte'),
(3, 'Agroindustria'),
(5, 'Construcción'),
(6, 'Servicios Médicos'),
(7, 'Transporte Ecológico'),
(9, 'Turismo Hotelero'),
(10, 'Minería'),
(4, 'Instalación Eléctrica'),
(8, 'Servicio de Retail');
-- ========================
-- POBLAR COMERCIAL (subtipo de Empresa)
-- ========================
INSERT INTO Comercial (id_comercial, tipo_producto) VALUES
(1, 'Software ERP'),
(2, 'Transporte de Carga'),
(3, 'Productos Agrícolas'),
(4, 'Electrodomésticos'),
(5, 'Materiales de Construcción'),
(6, 'Medicamentos'),
(7, 'Vehículos Ecológicos'),
(8, 'Electrónica'),
(9, 'Servicios Hoteleros'),
(10, 'Minerales');
-- ========================
-- POBLAR PERSONA
-- ========================
INSERT INTO Persona (id_persona, nombres, paterno, materno) VALUES
(1, 'Juan', 'Perez', 'Lopez'),
(2, 'Maria', 'Gomez', 'Quispe'),
(3, 'Carlos', 'Rodriguez', 'Flores'),
(4, 'Ana', 'Fernandez', 'Mendoza'),
(5, 'Luis', 'Ramos', 'Gutierrez'),
(6, 'Sofia', 'Torrez', 'Martinez'),
(7, 'Miguel', 'Vargas', 'Paredes'),
(8, 'Lucia', 'Castro', 'Salazar'),
(9, 'Pedro', 'Mamani', 'Choque'),
(10, 'Elena', 'Suarez', 'Calle');

-- Subordinado que gana más que su jefe
INSERT INTO Persona (id_persona, nombres, paterno, materno)
VALUES (12, 'Laura', 'Cortes', 'Vega');

INSERT INTO Trabajador (sueldo, cargo, id_dpto, id_persona, id_empresa,
                        id_supervisor_empresa, id_supervisor_persona)
VALUES (5000.00, 'Especialista Senior', 1, 12, 1, 1, 1);
-- (nota: algunos trabajadores tendrán supervisor, otros no)
INSERT INTO Trabajador (sueldo, cargo, id_dpto, id_persona, id_empresa, id_supervisor_empresa, id_supervisor_persona)
VALUES (2800.00, 'Vendedor', 3, 3, 1, 1, 1);

-- Supervisor principal
INSERT INTO Trabajador (sueldo, cargo, id_dpto, id_persona, id_empresa, id_supervisor_empresa, id_supervisor_persona)
VALUES (4000.00, 'Gerente Operativo', 5, 4, 2, NULL, NULL);
-- ========================
-- EMPRESA 3 (SaludPlus SA)
-- ========================
-- Supervisor principal
INSERT INTO Trabajador (sueldo, cargo, id_dpto, id_persona, id_empresa, id_supervisor_empresa, id_supervisor_persona)
VALUES (3700.00, 'Director Médico', 6, 7, 6, NULL, NULL);

-- ========================
-- EMPRESA 4 (HotelAndes SA)
-- ========================
-- Supervisor principal
INSERT INTO Trabajador (sueldo, cargo, id_dpto, id_persona, id_empresa, id_supervisor_empresa, id_supervisor_persona)
VALUES (3500.00, 'Administrador Hotel', 9, 9, 9, NULL, NULL);
-- Subordinado
INSERT INTO Trabajador (sueldo, cargo, id_dpto, id_persona, id_empresa, id_supervisor_empresa, id_supervisor_persona)
VALUES (2300.00, 'Recepcionista', 9, 10, 9, 9, 9);
-- Supervisor (no tiene jefe)
INSERT INTO Trabajador (sueldo, cargo, id_dpto, id_persona, id_empresa, id_supervisor_empresa, id_supervisor_persona)
VALUES (4500.00, 'Gerente General', 1, 1, 1, NULL, NULL);
select * from Trabajador
-- Trabajador supervisado por el anterior
INSERT INTO Trabajador (sueldo, cargo, id_dpto, id_persona, id_empresa, id_supervisor_empresa, id_supervisor_persona)
VALUES (2800.00, 'Analista', 1, 2, 1, 1, 1);

---1.primer consulta
SELECT p.nombres, p.paterno, t.cargo
FROM Trabajador t
JOIN Persona p ON t.id_persona = p.id_persona
JOIN Empresa e ON t.id_empresa = e.id_empresa
JOIN Departamento d ON t.id_dpto = d.id_dpto
WHERE e.razon_social = 'Entel'
  AND d.nombre_dpto = 'Marketing';

-----2.-segunda consulta
DECLARE @id_persona INT = 1;  -- Cambia el valor según la persona

SELECT p.nombres, p.paterno, SUM(t.sueldo) AS sueldo_total
FROM Trabajador t
JOIN Persona p ON t.id_persona = p.id_persona
WHERE p.id_persona = @id_persona
GROUP BY p.nombres, p.paterno;

-----3.-tercer consulta
DECLARE @apellido_paterno VARCHAR(50) = 'Perez'; -- Cambia el valor
SELECT p.nombres, p.paterno, t.sueldo, t.cargo, e.razon_social, d.nombre_dpto
FROM Trabajador t
JOIN Persona p ON t.id_persona = p.id_persona
JOIN Empresa e ON t.id_empresa = e.id_empresa
JOIN Departamento d ON t.id_dpto = d.id_dpto
WHERE p.paterno = @apellido_paterno;

-----4.-cuarta consulta
SELECT p.nombres, p.paterno, t.cargo
FROM Trabajador t
JOIN Persona p ON t.id_persona = p.id_persona
JOIN Trabajador ts ON t.id_supervisor_persona = ts.id_persona
                  AND t.id_supervisor_empresa = ts.id_empresa
WHERE t.sueldo > ts.sueldo;