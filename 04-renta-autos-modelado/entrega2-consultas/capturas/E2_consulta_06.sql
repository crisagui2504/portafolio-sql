-- ENTREGA 2
-- 6. Datos de los clientes que han reservado autos del garage "azul"
SELECT DISTINCT c.rfc, c.nombre, c.apellido, c.direccion, c.telefono
FROM CLIENTE c
JOIN RESERVACION r       ON r.rfc_cliente = c.rfc
JOIN RESERVACION_AUTO ra ON ra.id_reservacion = r.id_reservacion
JOIN AUTO a              ON a.placas = ra.placas
JOIN GARAGE g            ON g.id_garage = a.id_garage
WHERE g.nombre = 'azul';
