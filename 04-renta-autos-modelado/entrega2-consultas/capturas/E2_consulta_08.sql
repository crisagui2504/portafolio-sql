-- ENTREGA 2
-- 8. Nombre de la agencia donde "Gabriela Aguirre" ha reservado autos "Chevrolet"
SELECT DISTINCT ag.nombre AS agencia
FROM AGENCIA ag
JOIN RESERVACION r       ON r.id_agencia = ag.id_agencia
JOIN CLIENTE c           ON c.rfc = r.rfc_cliente
JOIN RESERVACION_AUTO ra ON ra.id_reservacion = r.id_reservacion
JOIN AUTO a              ON a.placas = ra.placas
WHERE c.nombre = 'Gabriela' AND c.apellido = 'Aguirre'
  AND a.marca = 'Chevrolet';
