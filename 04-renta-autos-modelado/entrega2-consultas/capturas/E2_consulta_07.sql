-- ENTREGA 2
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
