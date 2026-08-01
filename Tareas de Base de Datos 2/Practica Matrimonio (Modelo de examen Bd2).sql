create database Matrimonio
use Matrimonio

CREATE TABLE Persona (
    ci INT PRIMARY KEY,
    nombre VARCHAR(50),
    paterno VARCHAR(50),
    materno VARCHAR(50),
    fecha_nac DATE,
    sexo CHAR(1),  -- 'M' o 'F'
    padre INT NULL,
    madre INT NULL,
    FOREIGN KEY (padre) REFERENCES Persona(ci),
    FOREIGN KEY (madre) REFERENCES Persona(ci)
);
CREATE TABLE Matrimonio (
    id_mat INT PRIMARY KEY,
    persona1 INT, -- CI del esposo/esposa 1
    persona2 INT, -- CI del esposo/esposa 2
    fecha DATE,
    FOREIGN KEY (persona1) REFERENCES Persona(ci),
    FOREIGN KEY (persona2) REFERENCES Persona(ci)
);

---trigger 1
CREATE TRIGGER trg_UnicoMatrimonio
ON Matrimonio
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        WHERE EXISTS (
            SELECT 1 FROM Matrimonio
            WHERE persona1 IN (i.persona1, i.persona2)
               OR persona2 IN (i.persona1, i.persona2)
        )
    )
    BEGIN
        RAISERROR('Una de las personas ya está casada. No se puede registrar el matrimonio.', 16, 1);
        RETURN;
    END

    -- Si pasa la validación, insertar normalmente
    INSERT INTO Matrimonio (id_mat, persona1, persona2, fecha)
    SELECT id_mat, persona1, persona2, fecha FROM inserted;
END;

---procedimiento almacenado
CREATE PROCEDURE sp_MostrarParejasPorFecha
    @fecha DATE
AS
BEGIN
    SELECT 
        p1.ci AS CI1,
        p1.nombre + ' ' + p1.paterno AS Persona1,
        p2.ci AS CI2,
        p2.nombre + ' ' + p2.paterno AS Persona2
    FROM Matrimonio m
    JOIN Persona p1 ON m.persona1 = p1.ci
    JOIN Persona p2 ON m.persona2 = p2.ci
    WHERE m.fecha = @fecha;
END;

---datos de prueba o la poblada de la base de datos para un matrimonio
INSERT INTO Persona VALUES (1, 'Juan', 'Pérez', 'López', '1990-01-01', 'M', NULL, NULL);
INSERT INTO Persona VALUES (2, 'Ana', 'Ramírez', 'Gómez', '1992-02-15', 'F', NULL, NULL);
INSERT INTO Persona VALUES (3, 'Carlos', 'Gutiérrez', 'Vega', '1988-08-20', 'M', NULL, NULL);
INSERT INTO Matrimonio VALUES (1, 1, 2, '2023-10-10'); -- ✅ OK
INSERT INTO Matrimonio VALUES (2, 1, 3, '2024-05-01'); -- ❌ Disparador lo impide

EXEC sp_MostrarParejasPorFecha '2023-10-10';

