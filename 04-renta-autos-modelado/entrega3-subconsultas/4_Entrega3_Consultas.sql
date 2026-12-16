/* =====================================================================
   TECNOLÓGICO DE ESTUDIOS SUPERIORES DE ECATEPEC
   FUNDAMENTOS DE BASES DE DATOS - Proyecto Unidades 5 y 6
   Base de datos: RentaAutos (empresa de renta de automóviles)
   ENTREGA 3 - Consultas con subconsultas
   Requiere haber ejecutado antes los scripts 1 y 2.
   Motor: Microsoft SQL Server (probado en SQL Server 2025 Express)
   ===================================================================== */

USE RentaAutos;
GO

-- 1. Autos cuyo precio de alquiler es igual al del Ford 2008 Gris
--    (la subconsulta obtiene el precio del Ford; se excluye al propio Ford)
SELECT DISTINCT a.placas, a.marca, a.modelo, a.color, ra.precio_alquiler
FROM AUTO a
JOIN RESERVACION_AUTO ra ON ra.placas = a.placas
WHERE ra.precio_alquiler IN (
        SELECT ra2.precio_alquiler
        FROM RESERVACION_AUTO ra2
        JOIN AUTO a2 ON a2.placas = ra2.placas
        WHERE a2.marca = 'Ford' AND a2.modelo = '2008' AND a2.color = 'Gris')
  AND NOT (a.marca = 'Ford' AND a.modelo = '2008' AND a.color = 'Gris');

-- 2. Clientes que viven en la misma dirección que Rubén Silva
SELECT rfc, nombre, apellido, direccion, telefono
FROM CLIENTE
WHERE direccion = (
        SELECT direccion
        FROM CLIENTE
        WHERE nombre = 'Rubén' AND apellido = 'Silva')
  AND NOT (nombre = 'Rubén' AND apellido = 'Silva');

-- 3. Agencias con autos Pontiac
SELECT id_agencia, nombre
FROM AGENCIA
WHERE id_garage IN (
        SELECT id_garage
        FROM AUTO
        WHERE marca = 'Pontiac');

-- 4. Reservaciones cuyo precio total es mayor al precio total de la reservación no. 10
SELECT id_reservacion, fecha_inicio, fecha_fin, precio_total, entregado, rfc_cliente, id_agencia
FROM RESERVACION
WHERE precio_total > (
        SELECT precio_total
        FROM RESERVACION
        WHERE id_reservacion = 10)
ORDER BY precio_total;

-- 5. Marcas de autos que no maneja la agencia Norte
SELECT DISTINCT marca
FROM AUTO
WHERE marca NOT IN (
        SELECT a.marca
        FROM AUTO a
        JOIN AGENCIA ag ON ag.id_garage = a.id_garage
        WHERE ag.nombre = 'Norte');

-- 6. Autos que no han sido reservados
SELECT placas, marca, modelo, color
FROM AUTO
WHERE placas NOT IN (
        SELECT placas
        FROM RESERVACION_AUTO);
GO
