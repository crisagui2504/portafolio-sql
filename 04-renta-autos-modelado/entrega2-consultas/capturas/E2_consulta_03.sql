-- ENTREGA 2
-- 3. Placas, marca, modelo y color de los autos de la agencia "Este"
--    (los autos de una agencia son los que están en el garage de esa agencia)
SELECT a.placas, a.marca, a.modelo, a.color
FROM AUTO a
JOIN AGENCIA ag ON ag.id_garage = a.id_garage
WHERE ag.nombre = 'Este';
