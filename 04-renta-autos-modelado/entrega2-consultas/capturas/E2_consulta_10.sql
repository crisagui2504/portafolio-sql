-- ENTREGA 2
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
