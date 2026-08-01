
create database PracticaRecursiva
use PracticaRecursiva


---4.-Dada la tabla 
create table empleado(
	id_emp int primary key,
	nombre varchar(50) not null,
	sueldo float not null,
	fechaIngreso date not null,
	cantSubordinados int not null,
	id_jefe int ,
	foreign key (id_jefe) references empleado(id_emp)
);

--hacer una consulta que muestre los nombres y sueldo de los empleados subordinados que ganan mas que su jefe
select e.nombre,e.sueldo from empleado e, empleado j
where e.id_jefe=j.id_emp and 
e.sueldo>j.sueldo;
 
select * from empleado
-- Limpieza previa (opcional)
DELETE FROM empleado;

-- Inserción de empleados (estructura jerárquica)
INSERT INTO empleado (id_emp, nombre, sueldo, fechaIngreso, cantSubordinados, id_jefe)
VALUES
-- Nivel 1 (Alta Gerencia)
(1, 'Carlos Mendoza', 12000, '2015-01-15', 3, NULL),
(2, 'Laura Gómez', 11500, '2016-03-20', 4, NULL),
-- Nivel 2 (Gerentes intermedios, dependen de Carlos o Laura)
(3, 'José Ramírez', 8500, '2017-05-10', 3, 1),
(4, 'Patricia Salazar', 8700, '2018-02-18', 2, 1),
(5, 'Andrés López', 8300, '2017-11-05', 2, 2),
(6, 'María Rojas', 8200, '2019-06-12', 3, 2),
-- Nivel 3 (Supervisores, dependen de gerentes)
(7, 'Diego Torres', 6000, '2020-04-03', 2, 3),
(8, 'Ana Fernández', 5900, '2020-07-22', 2, 3),
(9, 'Ricardo Pinto', 6100, '2020-10-11', 1, 4),
(10, 'Fernanda Ruiz', 5800, '2021-01-25', 1, 5),
(11, 'Esteban Morales', 5700, '2021-02-10', 2, 6),
-- Nivel 4 (Empleados base, dependen de supervisores)
(12, 'Lucía Vargas', 4200, '2021-06-15', 0, 7),
(13, 'Daniel Castro', 4000, '2022-03-04', 0, 7),
(14, 'Paola Aguilar', 4100, '2022-04-09', 0, 8),
(15, 'Jorge Silva', 4150, '2022-05-20', 0, 8),
(16, 'Mónica Flores', 4300, '2022-06-10', 0, 9),
(17, 'Sergio Cabrera', 3900, '2022-08-30', 0, 10),
(18, 'Valeria Díaz', 3950, '2023-01-11', 0, 11),
(19, 'Hugo Paredes', 3850, '2023-03-18', 0, 11),
(20, 'Natalia Vargas', 4000, '2023-06-25', 0, 6);

INSERT INTO empleado (id_emp, nombre, sueldo, fechaIngreso, cantSubordinados, id_jefe)
VALUES
-- Nuevos supervisores y empleados (niveles 3 y 4)
(21, 'Camila Ortega', 13600, '2023-07-10', 1, 3),   -- gana más que su jefe José (12500)
(22, 'Mateo Herrera', 13200, '2023-07-22', 0, 4),   -- gana más que Patricia (8700)
(23, 'Lorena Díaz', 12700, '2023-08-04', 0, 5),     -- gana más que Andrés (11800)
(24, 'Julio Gutiérrez', 13300, '2023-08-18', 0, 6), -- gana más que María (12000)
(25, 'Marcos Salinas', 8700, '2023-09-01', 0, 7),   -- gana igual o menos (control)
(26, 'Rebeca Vargas', 14500, '2023-09-10', 0, 8),   -- gana más que Ana (13000)
(27, 'Fabián Ríos', 12100, '2023-09-24', 0, 9),     -- gana más que Ricardo (8800)
(28, 'Carla Fernández', 12800, '2023-10-01', 0, 10), -- gana más que Fernanda (12500)
(29, 'Rodrigo Morales', 12900, '2023-10-05', 0, 11), -- gana más que Esteban (12200)
(30, 'Tatiana Pérez', 14000, '2023-10-06', 0, 3);    -- gana más que José (12500)

--quieres mostrar los subordinados de los subordinados de Ana Fernández
--en sub consulta
SELECT *
FROM empleado
WHERE id_jefe IN (
    SELECT id_emp
    FROM empleado
    WHERE id_jefe = (
        SELECT id_emp
        FROM empleado
        WHERE nombre = 'Ana Fernández'
    )
);
--otro tipo de consulta casi similar a la de arriba
SELECT e3.*
FROM empleado e1, empleado e2, empleado e3
WHERE e1.nombre = 'Ana Fernández'
  AND e2.id_jefe = e1.id_emp     -- subordinados directos de Ana
  AND e3.id_jefe = e2.id_emp;    -- subordinados de esos subordinados