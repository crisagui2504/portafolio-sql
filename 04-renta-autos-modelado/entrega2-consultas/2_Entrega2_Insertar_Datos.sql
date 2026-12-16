/* =====================================================================
   TECNOLÓGICO DE ESTUDIOS SUPERIORES DE ECATEPEC
   FUNDAMENTOS DE BASES DE DATOS - Proyecto Unidades 5 y 6
   Base de datos: RentaAutos (empresa de renta de automóviles)
   ENTREGA 2 - Inserción de datos
   Carga agencias, garages, autos, clientes y 30 reservaciones.
   Motor: Microsoft SQL Server (probado en SQL Server 2025 Express)
   ===================================================================== */

USE RentaAutos;
GO

-- Se vacían las tablas (primero las que dependen de otras) para poder repetir la carga
DELETE FROM RESERVACION_AUTO;
DELETE FROM RESERVACION;
DELETE FROM AUTO;
DELETE FROM AGENCIA;
DELETE FROM GARAGE;
DELETE FROM CLIENTE;
GO

-- GARAGE (4)
INSERT INTO GARAGE (id_garage, nombre) VALUES
    (1, 'Azul'),
    (2, 'Rojo'),
    (3, 'Verde'),
    (4, 'Amarillo');

-- AGENCIA (4): cada agencia con su garage
INSERT INTO AGENCIA (id_agencia, nombre, id_garage) VALUES
    (1, 'Norte', 1),
    (2, 'Sur',   2),
    (3, 'Este',  3),
    (4, 'Oeste', 4);

-- AUTO (21)
INSERT INTO AUTO (placas, marca, modelo, color, id_garage) VALUES
    ('777ABC', 'Ford',      '2005', 'Azul',     1),
    ('123ZWS', 'Ford',      '2008', 'Gris',     1),
    ('222DDT', 'Chevrolet', '2006', 'Plata',    2),
    ('343SWT', 'Chevrolet', '2007', 'Rojo',     3),
    ('454DCB', 'VW',        '2008', 'Negro',    3),
    ('981RCT', 'VW',        '2007', 'Negro',    2),
    ('879TFV', 'Chrysler',  '2007', 'Rojo',     4),
    ('234GGF', 'Pontiac',   '2007', 'Gris',     1),
    ('345YHJ', 'Pontiac',   '2006', 'Amarillo', 1),
    ('456KLO', 'BMW',       '2008', 'Azul',     4),
    ('567PMX', 'BMW',       '2006', 'Plata',    2),
    ('678UZA', 'BMW',       '2007', 'Azul',     2),
    ('789QII', 'Ford',      '2007', 'Verde',    4),
    ('890JJD', 'Chevrolet', '2008', 'Negro',    1),
    ('107FDL', 'Chrysler',  '2006', 'Negro',    2),
    ('119LKD', 'Chrysler',  '2007', 'Azul',     3),
    ('236DLK', 'VW',        '2006', 'Negro',    3),
    ('248GFB', 'Chevrolet', '2007', 'Rojo',     4),
    ('327HHT', 'Ford',      '2008', 'Rojo',     4),
    ('412OPO', 'Pontiac',   '2008', 'Azul',     2),
    ('367AZA', 'Pontiac',   '2007', 'Gris',     3);

-- CLIENTE (22). Se insertan en una sola instrucción porque el aval (rfc_aval)
-- hace referencia a otro cliente de la misma tabla. Los tres clientes con aval
-- NULL todavía no han hecho ninguna reservación.
INSERT INTO CLIENTE (rfc, nombre, apellido, direccion, telefono, rfc_aval) VALUES
    ('XXXXXXXX', 'Angélica',  'López',      'Centro',         '5555555555', 'YYYYYYYY'),
    ('YYYYYYYY', 'Rubén',     'Silva',      'Lindavista',     '444444444', 'ZZZZZZZZ'),
    ('ZZZZZZZZ', 'Javier',    'Pérez',      'Pedregal',       '5454545454', 'WWWWWWWW'),
    ('WWWWWWWW', 'Mónica',    'Zamora',     'Satelite',       '4343434343', 'XXXXXXXX'),
    ('VVVVVVVV', 'Manuel',    'Domínguez',  'Nezahualcoyotl', '4534453445', 'UUUUUUUU'),
    ('UUUUUUUU', 'Genaro',    'Zavala',     'Lindavista',     '5533322343', 'RRRRRRRR'),
    ('MMMMMMMM', 'Eduardo',   'Rivas',      'Centro',         '7656676767', 'NNNNNNNN'),
    ('NNNNNNNN', 'Teresa',    'García',     'Nezahualcoyotl', '7867565656', 'VVVVVVVV'),
    ('OOOOOOOO', 'Everardo',  'Villaseñor', 'Ecatepec',       '2354236576', 'PPPPPPPP'),
    ('PPPPPPPP', 'Octavio',   'Velasco',    'Ecatepec',       '2198567892', 'QQQQQQQQ'),
    ('QQQQQQQQ', 'Jorge',     'Patiño',     'Satelite',       '2222222222', 'FFFFFFFF'),
    ('TTTTTTTT', 'Marcela',   'Méndez',     'Pedregal',       '3333333333', NULL),
    ('KKKKKKKK', 'Alejandro', 'Flores',     'Pedregal',       '6666666666', 'GGGGGGGG'),
    ('GGGGGGGG', 'Juan',      'Jiménez',    'San Angel',      '7777777777', 'DDDDDDDD'),
    ('DDDDDDDD', 'Pedro',     'Juárez',     'Centro',         '8888888888', 'AAAAAAAA'),
    ('AAAAAAAA', 'Gabriela',  'Aguirre',    'Ajusco',         '9999999999', 'BBBBBBBB'),
    ('RRRRRRRR', 'Isabel',    'Torres',     'Lindavista',     '8299231211', 'LLLLLLLL'),
    ('BBBBBBBB', 'Guadalupe', 'Ramírez',    'Ajusco',         '5557873445', 'KKKKKKKK'),
    ('LLLLLLLL', 'Enrique',   'Aguilar',    'San Angel',      '5545678909', 'HHHHHHHH'),
    ('JJJJJJJJ', 'Natalia',   'Gamboa',     'Centro',         '5589097865', NULL),
    ('HHHHHHHH', 'Roberto',   'Valencia',   'San Angel',      '5545654545', 'OOOOOOOO'),
    ('FFFFFFFF', 'Raúl',      'Villalobos', 'Satelite',       '5534762810', NULL);
GO

-- RESERVACION (30)
-- precio_total = días de renta x suma del precio de alquiler diario de sus autos
-- entregado: 1 = los autos ya fueron entregados, 0 = reservación pendiente
INSERT INTO RESERVACION (id_reservacion, fecha_inicio, fecha_fin, precio_total, entregado, rfc_cliente, id_agencia) VALUES
    (1,  '2023-01-05', '2023-01-10', 7500.00,  1, 'AAAAAAAA', 3),
    (2,  '2023-02-09', '2023-02-16', 9800.00,  1, 'RRRRRRRR', 3),
    (3,  '2023-03-03', '2023-03-05', 2600.00,  1, 'WWWWWWWW', 3),
    (4,  '2023-03-05', '2023-03-09', 3200.00,  1, 'VVVVVVVV', 3),
    (5,  '2023-03-31', '2023-04-04', 3200.00,  1, 'HHHHHHHH', 3),
    (6,  '2023-07-14', '2023-07-20', 7800.00,  1, 'MMMMMMMM', 4),
    (7,  '2023-07-17', '2023-07-23', 12000.00, 1, 'XXXXXXXX', 1),
    (8,  '2023-12-07', '2023-12-14', 9100.00,  1, 'DDDDDDDD', 2),
    (9,  '2024-01-11', '2024-01-18', 14700.00, 1, 'AAAAAAAA', 1),
    (10, '2024-03-31', '2024-04-06', 7200.00,  1, 'UUUUUUUU', 2),
    (11, '2024-04-14', '2024-04-19', 7000.00,  1, 'QQQQQQQQ', 4),
    (12, '2024-07-07', '2024-07-13', 9600.00,  1, 'LLLLLLLL', 3),
    (13, '2024-07-14', '2024-07-17', 5100.00,  1, 'DDDDDDDD', 1),
    (14, '2024-08-07', '2024-08-12', 13500.00, 1, 'MMMMMMMM', 2),
    (15, '2024-09-16', '2024-09-20', 2800.00,  1, 'WWWWWWWW', 4),
    (16, '2024-10-06', '2024-10-12', 3600.00,  1, 'ZZZZZZZZ', 2),
    (17, '2024-12-14', '2024-12-19', 18500.00, 1, 'ZZZZZZZZ', 2),
    (18, '2024-12-16', '2024-12-21', 14000.00, 1, 'NNNNNNNN', 4),
    (19, '2025-03-10', '2025-03-15', 11000.00, 1, 'HHHHHHHH', 1),
    (20, '2025-03-17', '2025-03-23', 4800.00,  1, 'DDDDDDDD', 3),
    (21, '2025-04-01', '2025-04-05', 2400.00,  1, 'HHHHHHHH', 3),
    (22, '2025-06-02', '2025-06-06', 3200.00,  1, 'RRRRRRRR', 2),
    (23, '2025-06-23', '2025-06-26', 6600.00,  1, 'PPPPPPPP', 3),
    (24, '2025-08-04', '2025-08-10', 4200.00,  1, 'MMMMMMMM', 4),
    (25, '2025-09-18', '2025-09-23', 3500.00,  1, 'AAAAAAAA', 2),
    (26, '2025-10-21', '2025-10-25', 6000.00,  1, 'ZZZZZZZZ', 1),
    (27, '2026-04-24', '2026-04-28', 5600.00,  1, 'KKKKKKKK', 2),
    (28, '2026-08-14', '2026-08-19', 3500.00,  1, 'LLLLLLLL', 3),
    (29, '2026-12-07', '2026-12-09', 3000.00,  0, 'BBBBBBBB', 3),
    (30, '2026-12-11', '2026-12-15', 8000.00,  0, 'YYYYYYYY', 3);

-- RESERVACION_AUTO (57): autos de cada reservación
-- precio_alquiler = precio por día del auto; litros_gasolina = litros en el tanque al reservar
INSERT INTO RESERVACION_AUTO (id_reservacion, placas, precio_alquiler, litros_gasolina) VALUES
    (1,  '343SWT', 700.00,  30.00),
    (1,  '454DCB', 800.00,  45.00),
    (2,  '454DCB', 800.00,  55.00),
    (2,  '222DDT', 600.00,  20.00),
    (3,  '234GGF', 700.00,  25.00),
    (3,  '345YHJ', 600.00,  20.00),
    (4,  '879TFV', 800.00,  37.50),
    (5,  '123ZWS', 800.00,  37.50),
    (6,  '456KLO', 1300.00, 55.00),
    (7,  '123ZWS', 800.00,  35.00),
    (7,  '777ABC', 500.00,  42.50),
    (7,  '234GGF', 700.00,  47.50),
    (8,  '222DDT', 600.00,  40.00),
    (8,  '981RCT', 700.00,  50.00),
    (9,  '890JJD', 800.00,  50.00),
    (9,  '234GGF', 700.00,  42.50),
    (9,  '345YHJ', 600.00,  20.00),
    (10, '777ABC', 500.00,  50.00),
    (10, '343SWT', 700.00,  47.50),
    (11, '789QII', 700.00,  47.50),
    (11, '367AZA', 700.00,  22.50),
    (12, '890JJD', 800.00,  35.00),
    (12, '123ZWS', 800.00,  40.00),
    (13, '678UZA', 1200.00, 27.50),
    (13, '777ABC', 500.00,  20.00),
    (14, '567PMX', 1100.00, 45.00),
    (14, '119LKD', 800.00,  55.00),
    (14, '879TFV', 800.00,  30.00),
    (15, '367AZA', 700.00,  32.50),
    (16, '222DDT', 600.00,  50.00),
    (17, '678UZA', 1200.00, 50.00),
    (17, '567PMX', 1100.00, 42.50),
    (17, '222DDT', 600.00,  50.00),
    (17, '412OPO', 800.00,  25.00),
    (18, '248GFB', 700.00,  40.00),
    (18, '879TFV', 800.00,  25.00),
    (18, '456KLO', 1300.00, 32.50),
    (19, '123ZWS', 800.00,  37.50),
    (19, '890JJD', 800.00,  37.50),
    (19, '345YHJ', 600.00,  25.00),
    (20, '412OPO', 800.00,  50.00),
    (21, '345YHJ', 600.00,  37.50),
    (22, '123ZWS', 800.00,  52.50),
    (23, '343SWT', 700.00,  40.00),
    (23, '367AZA', 700.00,  47.50),
    (23, '119LKD', 800.00,  50.00),
    (24, '789QII', 700.00,  55.00),
    (25, '981RCT', 700.00,  55.00),
    (26, '981RCT', 700.00,  55.00),
    (26, '879TFV', 800.00,  40.00),
    (27, '981RCT', 700.00,  40.00),
    (27, '343SWT', 700.00,  30.00),
    (28, '789QII', 700.00,  55.00),
    (29, '412OPO', 800.00,  45.00),
    (29, '367AZA', 700.00,  32.50),
    (30, '678UZA', 1200.00, 35.00),
    (30, '412OPO', 800.00,  45.00);
GO

-- Comprobación: registros por tabla
SELECT 'GARAGE' AS tabla, COUNT(*) AS registros FROM GARAGE
UNION ALL SELECT 'AGENCIA',          COUNT(*) FROM AGENCIA
UNION ALL SELECT 'AUTO',             COUNT(*) FROM AUTO
UNION ALL SELECT 'CLIENTE',          COUNT(*) FROM CLIENTE
UNION ALL SELECT 'RESERVACION',      COUNT(*) FROM RESERVACION
UNION ALL SELECT 'RESERVACION_AUTO', COUNT(*) FROM RESERVACION_AUTO;

-- Comprobación: clientes que han reservado más de 2 autos en una misma reservación
SELECT c.nombre, c.apellido, r.id_reservacion, COUNT(*) AS autos
FROM CLIENTE c
JOIN RESERVACION r       ON r.rfc_cliente = c.rfc
JOIN RESERVACION_AUTO ra ON ra.id_reservacion = r.id_reservacion
GROUP BY c.nombre, c.apellido, r.id_reservacion
HAVING COUNT(*) > 2
ORDER BY r.id_reservacion;
GO
