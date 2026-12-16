-- ENTREGA 2 - Clientes que han reservado más de 2 autos (se piden al menos cinco)
SELECT c.nombre, c.apellido, r.id_reservacion, COUNT(*) AS autos
FROM CLIENTE c
JOIN RESERVACION r       ON r.rfc_cliente = c.rfc
JOIN RESERVACION_AUTO ra ON ra.id_reservacion = r.id_reservacion
GROUP BY c.nombre, c.apellido, r.id_reservacion
HAVING COUNT(*) > 2
ORDER BY r.id_reservacion;
