/* =====================================================================
   TECNOLÓGICO DE ESTUDIOS SUPERIORES DE ECATEPEC
   FUNDAMENTOS DE BASES DE DATOS - Proyecto Unidades 5 y 6
   Base de datos: RentaAutos (empresa de renta de automóviles)
   ENTREGA 2 - Consultas
   Requiere haber ejecutado antes los scripts 1 y 2.
   Motor: Microsoft SQL Server (probado en SQL Server 2025 Express)
   ===================================================================== */

USE RentaAutos;
GO

-- 1. Nombre y apellido de los clientes de Lindavista
SELECT nombre, apellido
FROM CLIENTE
WHERE direccion = 'Lindavista';

-- 2. Placas, marca, modelo y color de los autos del garage "Rojo"
SELECT a.placas, a.marca, a.modelo, a.color
FROM AUTO a
JOIN GARAGE g ON g.id_garage = a.id_garage
WHERE g.nombre = 'Rojo';

-- 3. Placas, marca, modelo y color de los autos de la agencia "Este"
--    (los autos de una agencia son los que están en el garage de esa agencia)
SELECT a.placas, a.marca, a.modelo, a.color
FROM AUTO a
JOIN AGENCIA ag ON ag.id_garage = a.id_garage
WHERE ag.nombre = 'Este';

-- 4. Datos de los clientes que han reservado autos en 2023
SELECT DISTINCT c.rfc, c.nombre, c.apellido, c.direccion, c.telefono
FROM CLIENTE c
JOIN RESERVACION r ON r.rfc_cliente = c.rfc
WHERE YEAR(r.fecha_inicio) = 2023;

-- 5. Todas las reservaciones de las agencias "Norte" y "Oeste"
SELECT ag.nombre AS agencia, r.id_reservacion, r.fecha_inicio, r.fecha_fin,
       r.precio_total, r.entregado, r.rfc_cliente
FROM RESERVACION r
JOIN AGENCIA ag ON ag.id_agencia = r.id_agencia
WHERE ag.nombre IN ('Norte', 'Oeste')
ORDER BY ag.nombre, r.id_reservacion;

-- 6. Datos de los clientes que han reservado autos del garage "azul"
SELECT DISTINCT c.rfc, c.nombre, c.apellido, c.direccion, c.telefono
FROM CLIENTE c
JOIN RESERVACION r       ON r.rfc_cliente = c.rfc
JOIN RESERVACION_AUTO ra ON ra.id_reservacion = r.id_reservacion
JOIN AUTO a              ON a.placas = ra.placas
JOIN GARAGE g            ON g.id_garage = a.id_garage
WHERE g.nombre = 'azul';

-- 7. Reservaciones hechas por "Pedro Juárez" en las que sólo están
--    involucrados autos de la agencia "Sur"
--    (se descartan las reservaciones que tienen algún auto de otra agencia)
SELECT r.id_reservacion, r.fecha_inicio, r.fecha_fin, r.precio_total,
       r.entregado, r.rfc_cliente, r.id_agencia
FROM RESERVACION r
JOIN CLIENTE c ON c.rfc = r.rfc_cliente
WHERE c.nombre = 'Pedro' AND c.apellido = 'Juárez'
  AND r.id_reservacion NOT IN (
        SELECT ra.id_reservacion
        FROM RESERVACION_AUTO ra
        JOIN AUTO a     ON a.placas = ra.placas
        JOIN AGENCIA ag ON ag.id_garage = a.id_garage
        WHERE ag.nombre <> 'Sur');

-- 8. Nombre de la agencia donde "Gabriela Aguirre" ha reservado autos "Chevrolet"
SELECT DISTINCT ag.nombre AS agencia
FROM AGENCIA ag
JOIN RESERVACION r       ON r.id_agencia = ag.id_agencia
JOIN CLIENTE c           ON c.rfc = r.rfc_cliente
JOIN RESERVACION_AUTO ra ON ra.id_reservacion = r.id_reservacion
JOIN AUTO a              ON a.placas = ra.placas
WHERE c.nombre = 'Gabriela' AND c.apellido = 'Aguirre'
  AND a.marca = 'Chevrolet';

-- 9. Nombre del aval en las reservaciones hechas por "Eduardo Rivas"
--    cuando dichas reservaciones incluyen autos "BMW"
SELECT DISTINCT r.id_reservacion, aval.nombre AS nombre_aval, aval.apellido AS apellido_aval
FROM CLIENTE c
JOIN CLIENTE aval        ON aval.rfc = c.rfc_aval
JOIN RESERVACION r       ON r.rfc_cliente = c.rfc
JOIN RESERVACION_AUTO ra ON ra.id_reservacion = r.id_reservacion
JOIN AUTO a              ON a.placas = ra.placas
WHERE c.nombre = 'Eduardo' AND c.apellido = 'Rivas'
  AND a.marca = 'BMW';

-- 10. Nombre del cliente y nombre de su aval para todas las reservaciones
--     que involucran autos del garage "Azul"
SELECT DISTINCT r.id_reservacion,
       c.nombre + ' ' + c.apellido       AS cliente,
       aval.nombre + ' ' + aval.apellido AS aval
FROM RESERVACION r
JOIN CLIENTE c           ON c.rfc = r.rfc_cliente
JOIN CLIENTE aval        ON aval.rfc = c.rfc_aval
JOIN RESERVACION_AUTO ra ON ra.id_reservacion = r.id_reservacion
JOIN AUTO a              ON a.placas = ra.placas
JOIN GARAGE g            ON g.id_garage = a.id_garage
WHERE g.nombre = 'Azul'
ORDER BY r.id_reservacion;
GO
