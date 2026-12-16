-- ENTREGA 2
-- 4. Datos de los clientes que han reservado autos en 2023
SELECT DISTINCT c.rfc, c.nombre, c.apellido, c.direccion, c.telefono
FROM CLIENTE c
JOIN RESERVACION r ON r.rfc_cliente = c.rfc
WHERE YEAR(r.fecha_inicio) = 2023;
