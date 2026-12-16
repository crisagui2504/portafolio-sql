-- ENTREGA 3
-- 4. Reservaciones cuyo precio total es mayor al precio total de la reservación no. 10
SELECT id_reservacion, fecha_inicio, fecha_fin, precio_total, entregado, rfc_cliente, id_agencia
FROM RESERVACION
WHERE precio_total > (
        SELECT precio_total
        FROM RESERVACION
        WHERE id_reservacion = 10)
ORDER BY precio_total;
