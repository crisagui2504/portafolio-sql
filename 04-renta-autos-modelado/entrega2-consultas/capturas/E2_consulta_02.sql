-- ENTREGA 2
-- 2. Placas, marca, modelo y color de los autos del garage "Rojo"
SELECT a.placas, a.marca, a.modelo, a.color
FROM AUTO a
JOIN GARAGE g ON g.id_garage = a.id_garage
WHERE g.nombre = 'Rojo';
