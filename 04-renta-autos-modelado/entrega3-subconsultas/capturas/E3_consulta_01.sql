-- ENTREGA 3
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
