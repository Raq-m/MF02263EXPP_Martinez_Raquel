-- EJERCICIO 1


-- 1.2 CREACIÓN DEL SCHEMA


CREATE SCHEMA IF NOT EXISTS hospital;

SET search_path TO hospital;


-- 1.3 DEFINICIÓN DE DOMAIN


CREATE DOMAIN hospital.dominio_dni AS VARCHAR(9)
CHECK (VALUE ~ '^[0-9XYZ][0-9]{7}[A-Z]$');

CREATE DOMAIN hospital.dominio_telefono AS VARCHAR(15)
CHECK (VALUE ~ '^[0-9+ ]{9,15}$');

CREATE DOMAIN hospital.dominio_sexo AS CHAR(1)
CHECK (VALUE IN ('M', 'F', 'O'));

CREATE DOMAIN hospital.dominio_estado_cita AS VARCHAR(20)
CHECK (VALUE IN (
'PENDIENTE',
'CONFIRMADA',
'CANCELADA',
'ATENDIDA'
));

CREATE DOMAIN hospital.dominio_estado_ingreso AS VARCHAR(20)
CHECK (VALUE IN (
'ACTIVO',
'ALTA',
'CANCELADO'
));


-- 1.1 CREACIÓN DE TABLAS Y RELACIONES

-- ESPECIALIDAD

CREATE TABLE hospital.especialidad (
id_especialidad INTEGER GENERATED ALWAYS AS IDENTITY,
nombre VARCHAR(100) NOT NULL,

```
CONSTRAINT pk_especialidad
    PRIMARY KEY (id_especialidad),

CONSTRAINT uq_especialidad_nombre
    UNIQUE (nombre)
```

);

-- PLANTA

CREATE TABLE hospital.planta (
id_planta INTEGER GENERATED ALWAYS AS IDENTITY,
nombre VARCHAR(100) NOT NULL,

```
CONSTRAINT pk_planta
    PRIMARY KEY (id_planta),

CONSTRAINT uq_planta_nombre
    UNIQUE (nombre)
```

);

-- HABITACIÓN

CREATE TABLE hospital.habitacion (
id_habitacion INTEGER GENERATED ALWAYS AS IDENTITY,
numero VARCHAR(10) NOT NULL,
id_planta INTEGER NOT NULL,

```
CONSTRAINT pk_habitacion
    PRIMARY KEY (id_habitacion),

CONSTRAINT fk_habitacion_planta
    FOREIGN KEY (id_planta)
    REFERENCES hospital.planta(id_planta)
    ON DELETE RESTRICT,

CONSTRAINT uq_habitacion_planta_numero
    UNIQUE (id_planta, numero)
```

);

-- PACIENTE

CREATE TABLE hospital.paciente (
id_paciente INTEGER GENERATED ALWAYS AS IDENTITY,
dni hospital.dominio_dni NOT NULL,
nombre VARCHAR(50) NOT NULL,
apellidos VARCHAR(100) NOT NULL,
fecha_nacimiento DATE NOT NULL,
sexo hospital.dominio_sexo NOT NULL,
telefono hospital.dominio_telefono,
email VARCHAR(100),
direccion VARCHAR(200),

```
CONSTRAINT pk_paciente
    PRIMARY KEY (id_paciente),

CONSTRAINT uq_paciente_dni
    UNIQUE (dni),

CONSTRAINT uq_paciente_email
    UNIQUE (email),

CONSTRAINT ck_paciente_fecha_nacimiento
    CHECK (fecha_nacimiento <= CURRENT_DATE)
```

);

-- PROFESIONAL SANITARIO

CREATE TABLE hospital.profesional_sanitario (
id_profesional INTEGER GENERATED ALWAYS AS IDENTITY,
dni hospital.dominio_dni NOT NULL,
nombre VARCHAR(50) NOT NULL,
apellidos VARCHAR(100) NOT NULL,
id_especialidad INTEGER NOT NULL,
telefono hospital.dominio_telefono,
email VARCHAR(100),
activo BOOLEAN NOT NULL DEFAULT TRUE,

```
CONSTRAINT pk_profesional_sanitario
    PRIMARY KEY (id_profesional),

CONSTRAINT fk_profesional_especialidad
    FOREIGN KEY (id_especialidad)
    REFERENCES hospital.especialidad(id_especialidad)
    ON DELETE RESTRICT,

CONSTRAINT uq_profesional_dni
    UNIQUE (dni),

CONSTRAINT uq_profesional_email
    UNIQUE (email)
```

);

-- CITA

CREATE TABLE hospital.cita (
id_cita INTEGER GENERATED ALWAYS AS IDENTITY,
id_paciente INTEGER NOT NULL,
id_profesional INTEGER NOT NULL,
fecha_hora TIMESTAMP NOT NULL,
motivo VARCHAR(255) NOT NULL,
estado hospital.dominio_estado_cita
NOT NULL DEFAULT 'PENDIENTE',

```
CONSTRAINT pk_cita
    PRIMARY KEY (id_cita),

CONSTRAINT fk_cita_paciente
    FOREIGN KEY (id_paciente)
    REFERENCES hospital.paciente(id_paciente)
    ON DELETE RESTRICT,

CONSTRAINT fk_cita_profesional
    FOREIGN KEY (id_profesional)
    REFERENCES hospital.profesional_sanitario(id_profesional)
    ON DELETE RESTRICT
```

);

-- HISTORIAL CLÍNICO

CREATE TABLE hospital.historial_clinico (
id_historial INTEGER GENERATED ALWAYS AS IDENTITY,
id_paciente INTEGER NOT NULL,
fecha_actualizacion TIMESTAMP NOT NULL
DEFAULT CURRENT_TIMESTAMP,
alergias TEXT,
antecedentes TEXT,
enfermedades_cronicas TEXT,
observaciones TEXT,

```
CONSTRAINT pk_historial_clinico
    PRIMARY KEY (id_historial),

CONSTRAINT uq_historial_paciente
    UNIQUE (id_paciente),

CONSTRAINT fk_historial_paciente
    FOREIGN KEY (id_paciente)
    REFERENCES hospital.paciente(id_paciente)
    ON DELETE CASCADE
```

);

-- INGRESO

CREATE TABLE hospital.ingreso (
id_ingreso INTEGER GENERATED ALWAYS AS IDENTITY,
id_paciente INTEGER NOT NULL,
id_habitacion INTEGER NOT NULL,
fecha_ingreso TIMESTAMP NOT NULL,
fecha_alta TIMESTAMP,
motivo VARCHAR(255) NOT NULL,
estado hospital.dominio_estado_ingreso
NOT NULL DEFAULT 'ACTIVO',

```
CONSTRAINT pk_ingreso
    PRIMARY KEY (id_ingreso),

CONSTRAINT fk_ingreso_paciente
    FOREIGN KEY (id_paciente)
    REFERENCES hospital.paciente(id_paciente)
    ON DELETE RESTRICT,

CONSTRAINT fk_ingreso_habitacion
    FOREIGN KEY (id_habitacion)
    REFERENCES hospital.habitacion(id_habitacion)
    ON DELETE RESTRICT,

CONSTRAINT ck_ingreso_fechas
    CHECK (
        fecha_alta IS NULL
        OR fecha_alta >= fecha_ingreso
    )
```

);


-- 1.5 ÍNDICES

CREATE INDEX idx_cita_paciente
ON hospital.cita(id_paciente);

CREATE INDEX idx_cita_profesional
ON hospital.cita(id_profesional);

CREATE INDEX idx_cita_fecha
ON hospital.cita(fecha_hora);

CREATE INDEX idx_ingreso_paciente
ON hospital.ingreso(id_paciente);

CREATE INDEX idx_ingreso_habitacion
ON hospital.ingreso(id_habitacion);

CREATE INDEX idx_ingreso_estado
ON hospital.ingreso(estado);


-- 1.6 VISTA PARA EL DEPARTAMENTO DE ENFERMERÍA


CREATE VIEW hospital.vw_pacientes_ingresados AS
SELECT
i.id_ingreso,
p.id_paciente,
p.dni,
p.nombre,
p.apellidos,
i.fecha_ingreso,
pl.nombre AS planta,
h.numero AS habitacion,
i.motivo,
i.estado
FROM hospital.ingreso AS i
INNER JOIN hospital.paciente AS p
ON i.id_paciente = p.id_paciente
INNER JOIN hospital.habitacion AS h
ON i.id_habitacion = h.id_habitacion
INNER JOIN hospital.planta AS pl
ON h.id_planta = pl.id_planta
WHERE i.estado = 'ACTIVO';


-- 1.8 MODIFICACIONES MEDIANTE ALTER TABLE


-- Primera modificación

ALTER TABLE hospital.paciente
ADD COLUMN fecha_alta_registro DATE
DEFAULT CURRENT_DATE;

-- Segunda modificación

ALTER TABLE hospital.ingreso
ADD COLUMN observaciones TEXT;

ALTER TABLE hospital.paciente
ADD COLUMN ciudad VARCHAR(100);

ALTER TABLE hospital.cita
ADD COLUMN duracion_minutos INTEGER
CHECK (duracion_minutos > 0);

ALTER TABLE hospital.cita
ADD COLUMN diagnostico TEXT;

-- EJERCICIO 2

--2.2.1

SELECT
    p.id_paciente,
    p.nombre,
    p.apellidos,
    p.ciudad,
    p.fecha_alta_registro
FROM hospital.paciente AS p
WHERE p.fecha_alta_registro >= CURRENT_DATE - INTERVAL '1 year'
  AND p.ciudad = 'Madrid';

  -- 2.2.2
  SELECT
    c.id_cita,
    p.nombre,
    p.apellidos,
    p.ciudad,
    c.fecha_hora,
    c.duracion_minutos,
    c.motivo
FROM hospital.cita AS c
INNER JOIN hospital.paciente AS p
    ON c.id_paciente = p.id_paciente
WHERE p.ciudad = 'Barcelona'
   OR c.duracion_minutos > 60;

--2.2.3

SELECT
    ps.id_profesional,
    ps.nombre,
    ps.apellidos
FROM hospital.profesional_sanitario AS ps
LEFT JOIN hospital.cita AS c
    ON ps.id_profesional = c.id_profesional
WHERE c.id_cita IS NULL;

--2.2.4

SELECT
    p.nombre || ' ' || p.apellidos AS paciente,
    c.fecha_hora AS fecha_cita,
    ps.nombre || ' ' || ps.apellidos AS profesional_sanitario,
    e.nombre AS especialidad,
    c.diagnostico
FROM hospital.cita AS c
INNER JOIN hospital.paciente AS p
    ON c.id_paciente = p.id_paciente
INNER JOIN hospital.profesional_sanitario AS ps
    ON c.id_profesional = ps.id_profesional
INNER JOIN hospital.especialidad AS e
    ON ps.id_especialidad = e.id_especialidad
WHERE c.estado = 'ATENDIDA';

--2.2.5

SELECT
    p.id_paciente,
    p.nombre,
    p.apellidos,
    p.ciudad,
    c.id_cita,
    c.fecha_hora
FROM hospital.paciente AS p
LEFT JOIN hospital.cita AS c
    ON p.id_paciente = c.id_paciente
ORDER BY
    p.apellidos,
    p.nombre;

--2.2.6
WITH citas_por_profesional AS (
    SELECT
        ps.id_profesional,
        ps.nombre,
        ps.apellidos,
        COUNT(c.id_cita) AS total_citas
    FROM hospital.profesional_sanitario AS ps
    LEFT JOIN hospital.cita AS c
        ON ps.id_profesional = c.id_profesional
       AND c.estado = 'ATENDIDA'
    GROUP BY
        ps.id_profesional,
        ps.nombre,
        ps.apellidos
)
SELECT
    cpp.id_profesional,
    cpp.nombre,
    cpp.apellidos,
    cpp.total_citas
FROM citas_por_profesional AS cpp
WHERE cpp.total_citas > (
    SELECT AVG(cpp2.total_citas)
    FROM citas_por_profesional AS cpp2
)
ORDER BY cpp.total_citas DESC;

-- 3.1 ç
UPDATE hospital.cita
SET duracion_minutos = duracion_minutos * 1.10
WHERE duracion_minutos < 20;

-- 3.2 El enunciado indica actualizar a "COMPLETADA", pero en la bd existe como 'Atendida'

UPDATE hospital.cita
SET estado = 'ATENDIDA'
WHERE fecha_hora < CURRENT_TIMESTAMP - INTERVAL '30 days'
AND estado <> 'CANCELADA';

-- 3.3 
ALTER TABLE hospital.paciente
ADD COLUMN prioridad VARCHAR(20) DEFAULT 'Normal';


UPDATE hospital.paciente AS p
SET prioridad = 'Alta'
WHERE p.id_paciente IN (
SELECT c.id_paciente
FROM hospital.cita AS c
WHERE c.estado = 'PENDIENTE'
GROUP BY c.id_paciente
HAVING COUNT(c.id_cita) > 5
);

--3.4 
UPDATE hospital.paciente AS p
SET ciudad = 'Sin actividad'
WHERE NOT EXISTS (
SELECT 1
FROM hospital.cita AS c
WHERE c.id_paciente = p.id_paciente
);


-- APARTADO B 
-- 3.5
DELETE FROM hospital.historial_clinico AS hc
WHERE NOT EXISTS (
SELECT 1
FROM hospital.paciente AS p
WHERE p.id_paciente = hc.id_paciente
)
AND NOT EXISTS (
SELECT 1
FROM hospital.cita AS c
WHERE c.id_paciente = hc.id_paciente
)
AND hc.fecha_actualizacion < CURRENT_TIMESTAMP - INTERVAL '5 years';

-- 3.6
DELETE FROM hospital.cita AS c
WHERE c.estado = 'CANCELADA'
AND NOT EXISTS (
SELECT 1
FROM hospital.historial_clinico AS hc
WHERE hc.id_paciente = c.id_paciente
);

-- 3.7
DELETE FROM hospital.paciente AS p
WHERE NOT EXISTS (
SELECT 1
FROM hospital.cita AS c
WHERE c.id_paciente = p.id_paciente
)
AND p.fecha_alta_registro < CURRENT_DATE - INTERVAL '2 years';

-- 3.8
BEGIN;


COMMIT;

-- EJERCICIO 4
-- 4.1 y 4.2

CREATE OR REPLACE FUNCTION hospital.determinar_prioridad(
    p_id_paciente INTEGER
)
RETURNS VARCHAR(10)
LANGUAGE plpgsql
AS $$
DECLARE
    v_citas_pendientes INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_citas_pendientes
    FROM hospital.cita
    WHERE id_paciente = p_id_paciente
      AND estado = 'PENDIENTE';

    IF v_citas_pendientes > 10 THEN
        RETURN 'Alta';
    ELSIF v_citas_pendientes BETWEEN 5 AND 10 THEN
        RETURN 'Media';
    ELSE
        RETURN 'Baja';
    END IF;
END;
$$;


-- 4.3 
SELECT hospital.determinar_prioridad(1);

-- 4.6
CREATE OR REPLACE FUNCTION hospital.actualizar_camas_disponibles()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE hospital.habitacion
    SET camas_disponibles = camas_disponibles - 1
    WHERE id_habitacion = NEW.id_habitacion
      AND camas_disponibles > 0;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No hay camas disponibles en la habitación %',
            NEW.id_habitacion;
    END IF;

    RETURN NEW;
END;
$$;


CREATE TRIGGER actualizar_camas_disponibles
AFTER INSERT ON hospital.ingreso
FOR EACH ROW
EXECUTE FUNCTION hospital.actualizar_camas_disponibles();