-- ENTREGA 3
-- 5. Marcas de autos que no maneja la agencia Norte
SELECT DISTINCT marca
FROM AUTO
WHERE marca NOT IN (
        SELECT a.marca
        FROM AUTO a
        JOIN AGENCIA ag ON ag.id_garage = a.id_garage
        WHERE ag.nombre = 'Norte');
