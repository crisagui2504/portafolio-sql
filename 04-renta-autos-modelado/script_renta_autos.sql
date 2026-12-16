-- Práctica 1 - Modelado y Transformación
-- Esquema relacional: empresa de renta de automóviles
-- Probado en SQL Server 2025 Express Edition (instancia localhost\SQLEXPRESS)

IF DB_ID('RentaAutos') IS NULL
    CREATE DATABASE RentaAutos;
GO

USE RentaAutos;
GO

CREATE TABLE CLIENTE (
    rfc        VARCHAR(13)  NOT NULL,
    nombre     VARCHAR(50)  NOT NULL,
    apellido   VARCHAR(50)  NOT NULL,
    direccion  VARCHAR(150) NOT NULL,
    telefono   VARCHAR(15)  NOT NULL,
    rfc_aval   VARCHAR(13)  NULL,
    CONSTRAINT pk_cliente PRIMARY KEY (rfc),
    CONSTRAINT fk_cliente_aval FOREIGN KEY (rfc_aval) REFERENCES CLIENTE (rfc)
);

CREATE TABLE AGENCIA (
    id_agencia INT          NOT NULL,
    nombre     VARCHAR(60)  NOT NULL,
    direccion  VARCHAR(150) NOT NULL,
    telefono   VARCHAR(15)  NULL,
    CONSTRAINT pk_agencia PRIMARY KEY (id_agencia)
);

CREATE TABLE GARAGE (
    id_garage  INT          NOT NULL,
    nombre     VARCHAR(60)  NOT NULL,
    direccion  VARCHAR(150) NOT NULL,
    CONSTRAINT pk_garage PRIMARY KEY (id_garage)
);

CREATE TABLE AUTO (
    placas     VARCHAR(10)  NOT NULL,
    marca      VARCHAR(30)  NOT NULL,
    modelo     VARCHAR(30)  NOT NULL,
    color      VARCHAR(20)  NOT NULL,
    id_garage  INT          NOT NULL,
    CONSTRAINT pk_auto PRIMARY KEY (placas),
    CONSTRAINT fk_auto_garage FOREIGN KEY (id_garage) REFERENCES GARAGE (id_garage)
);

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
    CONSTRAINT fk_res_agencia FOREIGN KEY (id_agencia) REFERENCES AGENCIA (id_agencia),
    CONSTRAINT ck_res_fechas  CHECK (fecha_fin >= fecha_inicio)
);

CREATE TABLE RESERVACION_AUTO (
    id_reservacion  INT           NOT NULL,
    placas          VARCHAR(10)   NOT NULL,
    precio_alquiler DECIMAL(10,2) NOT NULL,
    litros_gasolina DECIMAL(5,2)  NOT NULL,
    CONSTRAINT pk_res_auto PRIMARY KEY (id_reservacion, placas),
    CONSTRAINT fk_ra_reservacion FOREIGN KEY (id_reservacion) REFERENCES RESERVACION (id_reservacion),
    CONSTRAINT fk_ra_auto FOREIGN KEY (placas) REFERENCES AUTO (placas)
);
