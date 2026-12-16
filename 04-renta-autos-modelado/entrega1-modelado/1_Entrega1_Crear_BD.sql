/* =====================================================================
   TECNOLÓGICO DE ESTUDIOS SUPERIORES DE ECATEPEC
   FUNDAMENTOS DE BASES DE DATOS - Proyecto Unidades 5 y 6
   Base de datos: RentaAutos (empresa de renta de automóviles)
   ENTREGA 1 - Construcción de la base de datos
   Crea la base de datos y las 6 tablas del modelo relacional.
   Motor: Microsoft SQL Server (probado en SQL Server 2025 Express)
   ===================================================================== */

IF DB_ID('RentaAutos') IS NULL
    CREATE DATABASE RentaAutos;
GO

USE RentaAutos;
GO

-- Si las tablas ya existen se eliminan (primero las que tienen llaves foráneas)
-- para que el script pueda ejecutarse las veces que sea necesario.
DROP TABLE IF EXISTS RESERVACION_AUTO;
DROP TABLE IF EXISTS RESERVACION;
DROP TABLE IF EXISTS AUTO;
DROP TABLE IF EXISTS AGENCIA;
DROP TABLE IF EXISTS GARAGE;
DROP TABLE IF EXISTS CLIENTE;
GO

-- CLIENTE: el aval es otro cliente (relación recursiva AVALA)
CREATE TABLE CLIENTE (
    rfc        VARCHAR(13)  NOT NULL,
    nombre     VARCHAR(50)  NOT NULL,
    apellido   VARCHAR(50)  NOT NULL,
    direccion  VARCHAR(150) NOT NULL,
    telefono   VARCHAR(15)  NOT NULL,
    rfc_aval   VARCHAR(13)  NULL,
    CONSTRAINT pk_cliente      PRIMARY KEY (rfc),
    CONSTRAINT fk_cliente_aval FOREIGN KEY (rfc_aval) REFERENCES CLIENTE (rfc),
    CONSTRAINT ck_cliente_aval CHECK (rfc_aval <> rfc)
);

-- GARAGE: lugar donde se guarda cada auto
CREATE TABLE GARAGE (
    id_garage  INT          NOT NULL,
    nombre     VARCHAR(60)  NOT NULL,
    CONSTRAINT pk_garage PRIMARY KEY (id_garage),
    CONSTRAINT uq_garage_nombre UNIQUE (nombre)
);

-- AGENCIA: cada agencia cuenta con un garage (relación 1:1 CUENTA CON)
CREATE TABLE AGENCIA (
    id_agencia INT          NOT NULL,
    nombre     VARCHAR(60)  NOT NULL,
    id_garage  INT          NOT NULL,
    CONSTRAINT pk_agencia        PRIMARY KEY (id_agencia),
    CONSTRAINT uq_agencia_nombre UNIQUE (nombre),
    CONSTRAINT uq_agencia_garage UNIQUE (id_garage),
    CONSTRAINT fk_agencia_garage FOREIGN KEY (id_garage) REFERENCES GARAGE (id_garage)
);

-- AUTO: cada auto tiene asignado un garage fijo (relación N:1 ASIGNADO A)
CREATE TABLE AUTO (
    placas     VARCHAR(10)  NOT NULL,
    marca      VARCHAR(30)  NOT NULL,
    modelo     VARCHAR(30)  NOT NULL,
    color      VARCHAR(20)  NOT NULL,
    id_garage  INT          NOT NULL,
    CONSTRAINT pk_auto        PRIMARY KEY (placas),
    CONSTRAINT fk_auto_garage FOREIGN KEY (id_garage) REFERENCES GARAGE (id_garage)
);

-- RESERVACION: la realiza un único cliente en una agencia
CREATE TABLE RESERVACION (
    id_reservacion INT           NOT NULL,
    fecha_inicio   DATE          NOT NULL,
    fecha_fin      DATE          NOT NULL,
    precio_total   DECIMAL(10,2) NOT NULL,
    entregado      BIT           NOT NULL DEFAULT 0,
    rfc_cliente    VARCHAR(13)   NOT NULL,
    id_agencia     INT           NOT NULL,
    CONSTRAINT pk_reservacion PRIMARY KEY (id_reservacion),
    CONSTRAINT fk_res_cliente FOREIGN KEY (rfc_cliente) REFERENCES CLIENTE (rfc),
    CONSTRAINT fk_res_agencia FOREIGN KEY (id_agencia)  REFERENCES AGENCIA (id_agencia),
    CONSTRAINT ck_res_fechas  CHECK (fecha_fin >= fecha_inicio)
);

-- RESERVACION_AUTO: resuelve la relación N:M INCLUYE entre RESERVACION y AUTO
CREATE TABLE RESERVACION_AUTO (
    id_reservacion  INT           NOT NULL,
    placas          VARCHAR(10)   NOT NULL,
    precio_alquiler DECIMAL(10,2) NOT NULL,
    litros_gasolina DECIMAL(5,2)  NOT NULL,
    CONSTRAINT pk_res_auto       PRIMARY KEY (id_reservacion, placas),
    CONSTRAINT fk_ra_reservacion FOREIGN KEY (id_reservacion) REFERENCES RESERVACION (id_reservacion),
    CONSTRAINT fk_ra_auto        FOREIGN KEY (placas)         REFERENCES AUTO (placas)
);
GO

-- Comprobación: tablas creadas
SELECT name AS tabla FROM sys.tables ORDER BY name;
GO
