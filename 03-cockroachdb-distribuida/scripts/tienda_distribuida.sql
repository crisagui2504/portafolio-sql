-- =====================================================================
-- TECNOLÓGICO DE ESTUDIOS SUPERIORES DE ECATEPEC
-- TALLER DE BASES DE DATOS - 3er parcial: Bases de datos distribuidas
-- Base de datos: tienda_distribuida (CockroachDB v26.4)
-- Cadena de tiendas de tecnología con sucursales en tres ciudades.
-- Se ejecuta conectado al NODO 1:  cockroach sql --insecure --host=localhost:26257 -f tienda_distribuida.sql
-- =====================================================================

DROP DATABASE IF EXISTS tienda_distribuida CASCADE;
CREATE DATABASE tienda_distribuida;
USE tienda_distribuida;

CREATE TABLE ciudad (
  id_ciudad  INT PRIMARY KEY,
  nombre     STRING NOT NULL,
  estado     STRING NOT NULL
);

CREATE TABLE sucursal (
  id_sucursal INT PRIMARY KEY,
  nombre      STRING NOT NULL,
  id_ciudad   INT NOT NULL REFERENCES ciudad (id_ciudad),
  direccion   STRING NOT NULL
);

CREATE TABLE cliente (
  id_cliente INT PRIMARY KEY,
  nombre     STRING NOT NULL,
  apellido   STRING NOT NULL,
  id_ciudad  INT NOT NULL REFERENCES ciudad (id_ciudad),
  correo     STRING UNIQUE
);

CREATE TABLE producto (
  id_producto INT PRIMARY KEY,
  nombre      STRING NOT NULL,
  categoria   STRING NOT NULL,
  precio      DECIMAL(10,2) NOT NULL CHECK (precio > 0)
);

CREATE TABLE venta (
  id_venta    INT PRIMARY KEY,
  id_sucursal INT NOT NULL REFERENCES sucursal (id_sucursal),
  id_cliente  INT NOT NULL REFERENCES cliente (id_cliente),
  fecha       TIMESTAMP NOT NULL,
  total       DECIMAL(10,2) NOT NULL CHECK (total >= 0)
);

CREATE TABLE detalle_venta (
  id_venta        INT NOT NULL REFERENCES venta (id_venta),
  id_producto     INT NOT NULL REFERENCES producto (id_producto),
  cantidad        INT NOT NULL CHECK (cantidad > 0),
  precio_unitario DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (id_venta, id_producto)
);

INSERT INTO ciudad (id_ciudad, nombre, estado) VALUES
  (1, 'Ciudad de México', 'Ciudad de México'),
  (2, 'Guadalajara', 'Jalisco'),
  (3, 'Monterrey', 'Nuevo León');

INSERT INTO sucursal (id_sucursal, nombre, id_ciudad, direccion) VALUES
  (1, 'TecnoMarket Centro', 1, 'Av. 5 de Mayo 32, Centro'),
  (2, 'TecnoMarket Coyoacán', 1, 'Av. Miguel Ángel de Quevedo 450'),
  (3, 'TecnoMarket Chapultepec', 2, 'Av. Chapultepec 120, Americana'),
  (4, 'TecnoMarket Zapopan', 2, 'Av. Patria 1891, Zapopan'),
  (5, 'TecnoMarket San Pedro', 3, 'Calzada del Valle 400, San Pedro Garza García'),
  (6, 'TecnoMarket Cumbres', 3, 'Av. Paseo de los Leones 2300, Cumbres');

INSERT INTO producto (id_producto, nombre, categoria, precio) VALUES
  (1, 'Laptop 14 pulgadas', 'Computadoras', 13999.00),
  (2, 'Monitor 24 pulgadas', 'Computadoras', 3299.00),
  (3, 'Teclado mecánico', 'Accesorios', 1199.00),
  (4, 'Mouse inalámbrico', 'Accesorios', 349.00),
  (5, 'Audífonos bluetooth', 'Audio', 899.00),
  (6, 'Bocina portátil', 'Audio', 1499.00),
  (7, 'Smartphone 128 GB', 'Telefonía', 6999.00),
  (8, 'Funda para smartphone', 'Telefonía', 249.00),
  (9, 'Memoria USB 64 GB', 'Almacenamiento', 189.00),
  (10, 'Disco SSD 1 TB', 'Almacenamiento', 1599.00),
  (11, 'Tableta 10 pulgadas', 'Computadoras', 4599.00),
  (12, 'Cargador USB-C 65 W', 'Accesorios', 599.00);

INSERT INTO cliente (id_cliente, nombre, apellido, id_ciudad, correo) VALUES
  (1, 'Ana', 'García', 1, 'ana.garcia1@correo.mx'),
  (2, 'Luis', 'Sánchez', 1, 'luis.sanchez2@correo.mx'),
  (3, 'María', 'Reyes', 1, 'maria.reyes3@correo.mx'),
  (4, 'Carlos', 'Ortiz', 1, 'carlos.ortiz4@correo.mx'),
  (5, 'Sofía', 'González', 1, 'sofia.gonzalez5@correo.mx'),
  (6, 'Jorge', 'Gómez', 1, 'jorge.gomez6@correo.mx'),
  (7, 'Fernanda', 'Mendoza', 1, 'fernanda.mendoza7@correo.mx'),
  (8, 'Diego', 'Hernández', 1, 'diego.hernandez8@correo.mx'),
  (9, 'Valeria', 'Ramírez', 2, 'valeria.ramirez9@correo.mx'),
  (10, 'Ricardo', 'Jiménez', 2, 'ricardo.jimenez10@correo.mx'),
  (11, 'Paola', 'Romero', 2, 'paola.romero11@correo.mx'),
  (12, 'Miguel', 'Pérez', 2, 'miguel.perez12@correo.mx'),
  (13, 'Daniela', 'Morales', 2, 'daniela.morales13@correo.mx'),
  (14, 'Alejandro', 'Ruiz', 2, 'alejandro.ruiz14@correo.mx'),
  (15, 'Camila', 'Martínez', 2, 'camila.martinez15@correo.mx'),
  (16, 'Andrés', 'Cruz', 2, 'andres.cruz16@correo.mx'),
  (17, 'Regina', 'Torres', 3, 'regina.torres17@correo.mx'),
  (18, 'Emilio', 'Aguilar', 3, 'emilio.aguilar18@correo.mx'),
  (19, 'Ximena', 'Rodríguez', 3, 'ximena.rodriguez19@correo.mx'),
  (20, 'Rodrigo', 'Vázquez', 3, 'rodrigo.vazquez20@correo.mx'),
  (21, 'Natalia', 'Castillo', 3, 'natalia.castillo21@correo.mx'),
  (22, 'Héctor', 'López', 3, 'hector.lopez22@correo.mx'),
  (23, 'Lucía', 'Flores', 3, 'lucia.flores23@correo.mx'),
  (24, 'Pablo', 'Díaz', 3, 'pablo.diaz24@correo.mx');

INSERT INTO venta (id_venta, id_sucursal, id_cliente, fecha, total) VALUES
  (20, 4, 14, '2026-10-02 20:49', 6999.00),
  (42, 6, 20, '2026-10-04 15:05', 12497.00),
  (17, 3, 10, '2026-10-04 18:38', 10644.00),
  (1, 1, 2, '2026-10-05 13:11', 747.00),
  (13, 2, 7, '2026-10-06 15:41', 2643.00),
  (31, 6, 18, '2026-10-08 12:32', 847.00),
  (7, 2, 2, '2026-10-08 15:51', 6598.00),
  (29, 3, 10, '2026-10-10 11:55', 9394.00),
  (16, 3, 11, '2026-10-11 14:45', 1797.00),
  (22, 3, 9, '2026-10-11 15:15', 9547.00),
  (2, 2, 2, '2026-10-17 20:05', 9643.00),
  (44, 6, 23, '2026-10-18 15:22', 15393.00),
  (6, 2, 5, '2026-10-18 18:38', 15594.00),
  (12, 1, 4, '2026-10-20 18:01', 3436.00),
  (5, 1, 4, '2026-10-21 17:47', 19284.00),
  (10, 2, 1, '2026-10-29 13:23', 4797.00),
  (11, 2, 7, '2026-10-29 15:02', 49895.00),
  (38, 5, 22, '2026-10-30 12:38', 21493.00),
  (45, 5, 20, '2026-10-31 17:39', 15493.00),
  (3, 1, 6, '2026-11-01 14:18', 5893.00),
  (43, 6, 17, '2026-11-03 16:46', 3198.00),
  (23, 3, 9, '2026-11-04 14:13', 1986.00),
  (14, 1, 3, '2026-11-04 19:01', 45544.00),
  (34, 6, 19, '2026-11-04 19:29', 6598.00),
  (15, 2, 8, '2026-11-07 12:51', 13494.00),
  (35, 6, 21, '2026-11-10 12:44', 3946.00),
  (8, 1, 2, '2026-11-10 15:52', 13999.00),
  (19, 3, 15, '2026-11-10 19:21', 51942.00),
  (37, 6, 21, '2026-11-11 16:02', 4797.00),
  (21, 3, 11, '2026-11-12 12:56', 1314.00),
  (40, 5, 22, '2026-11-12 20:19', 2398.00),
  (9, 2, 7, '2026-11-13 18:49', 13999.00),
  (26, 4, 15, '2026-11-13 20:15', 20997.00),
  (25, 3, 14, '2026-11-14 14:38', 4898.00),
  (36, 6, 18, '2026-11-14 15:13', 10644.00),
  (39, 5, 21, '2026-11-14 17:50', 28247.00),
  (18, 3, 9, '2026-11-15 13:03', 14694.00),
  (33, 6, 17, '2026-11-16 14:27', 498.00),
  (24, 4, 9, '2026-11-17 19:22', 1199.00),
  (27, 3, 9, '2026-11-17 19:58', 4245.00),
  (28, 4, 13, '2026-11-18 09:16', 1198.00),
  (41, 5, 18, '2026-11-18 12:49', 189.00),
  (32, 6, 21, '2026-11-18 17:23', 1047.00),
  (30, 3, 13, '2026-11-19 12:13', 3596.00),
  (4, 2, 7, '2026-11-19 13:23', 3297.00);

INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio_unitario) VALUES
  (1, 8, 3, 249.00),
  (2, 6, 3, 1499.00),
  (2, 10, 3, 1599.00),
  (2, 4, 1, 349.00),
  (3, 8, 3, 249.00),
  (3, 4, 1, 349.00),
  (3, 10, 3, 1599.00),
  (4, 5, 2, 899.00),
  (4, 6, 1, 1499.00),
  (5, 2, 3, 3299.00),
  (5, 11, 2, 4599.00),
  (5, 9, 1, 189.00),
  (6, 12, 3, 599.00),
  (6, 11, 3, 4599.00),
  (7, 2, 2, 3299.00),
  (8, 1, 1, 13999.00),
  (9, 1, 1, 13999.00),
  (10, 10, 3, 1599.00),
  (11, 7, 1, 6999.00),
  (11, 1, 3, 13999.00),
  (11, 5, 1, 899.00),
  (12, 8, 1, 249.00),
  (12, 9, 1, 189.00),
  (12, 6, 2, 1499.00),
  (13, 4, 2, 349.00),
  (13, 12, 2, 599.00),
  (13, 8, 3, 249.00),
  (14, 4, 1, 349.00),
  (14, 10, 2, 1599.00),
  (14, 1, 3, 13999.00),
  (15, 3, 3, 1199.00),
  (15, 2, 3, 3299.00),
  (16, 12, 3, 599.00),
  (17, 2, 3, 3299.00),
  (17, 8, 3, 249.00),
  (18, 10, 3, 1599.00),
  (18, 2, 3, 3299.00),
  (19, 1, 3, 13999.00),
  (19, 8, 3, 249.00),
  (19, 11, 2, 4599.00),
  (20, 7, 1, 6999.00),
  (21, 9, 3, 189.00),
  (21, 8, 3, 249.00),
  (22, 11, 2, 4599.00),
  (22, 4, 1, 349.00),
  (23, 12, 3, 599.00),
  (23, 9, 1, 189.00),
  (24, 3, 1, 1199.00),
  (25, 2, 1, 3299.00),
  (25, 10, 1, 1599.00),
  (26, 7, 3, 6999.00),
  (27, 10, 2, 1599.00),
  (27, 4, 3, 349.00),
  (28, 12, 2, 599.00),
  (29, 12, 2, 599.00),
  (29, 3, 3, 1199.00),
  (29, 11, 1, 4599.00),
  (30, 10, 1, 1599.00),
  (30, 6, 1, 1499.00),
  (30, 8, 2, 249.00),
  (31, 4, 1, 349.00),
  (31, 8, 2, 249.00),
  (32, 4, 3, 349.00),
  (33, 8, 2, 249.00),
  (34, 2, 2, 3299.00),
  (35, 4, 1, 349.00),
  (35, 3, 3, 1199.00),
  (36, 8, 3, 249.00),
  (36, 2, 3, 3299.00),
  (37, 10, 3, 1599.00),
  (38, 10, 3, 1599.00),
  (38, 5, 3, 899.00),
  (38, 1, 1, 13999.00),
  (39, 8, 1, 249.00),
  (39, 1, 2, 13999.00),
  (40, 3, 2, 1199.00),
  (41, 9, 1, 189.00),
  (42, 2, 1, 3299.00),
  (42, 11, 2, 4599.00),
  (43, 10, 2, 1599.00),
  (44, 7, 1, 6999.00),
  (44, 10, 3, 1599.00),
  (44, 3, 3, 1199.00),
  (45, 12, 2, 599.00),
  (45, 8, 2, 249.00),
  (45, 11, 3, 4599.00);

-- Comprobación: registros por tabla
SELECT 'ciudad' AS tabla, count(*) AS registros FROM ciudad
UNION ALL SELECT 'sucursal', count(*) FROM sucursal
UNION ALL SELECT 'cliente', count(*) FROM cliente
UNION ALL SELECT 'producto', count(*) FROM producto
UNION ALL SELECT 'venta', count(*) FROM venta
UNION ALL SELECT 'detalle_venta', count(*) FROM detalle_venta;
