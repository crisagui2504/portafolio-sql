-- ENTREGA 2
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
