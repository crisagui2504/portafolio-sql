-- ENTREGA 2
-- 5. Todas las reservaciones de las agencias "Norte" y "Oeste"
SELECT ag.nombre AS agencia, r.id_reservacion, r.fecha_inicio, r.fecha_fin,
       r.precio_total, r.entregado, r.rfc_cliente
FROM RESERVACION r
JOIN AGENCIA ag ON ag.id_agencia = r.id_agencia
WHERE ag.nombre IN ('Norte', 'Oeste')
ORDER BY ag.nombre, r.id_reservacion;
