-- ENTREGA 3
-- 3. Agencias con autos Pontiac
SELECT id_agencia, nombre
FROM AGENCIA
WHERE id_garage IN (
        SELECT id_garage
        FROM AUTO
        WHERE marca = 'Pontiac');
