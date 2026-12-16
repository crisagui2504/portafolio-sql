-- ENTREGA 3
-- 2. Clientes que viven en la misma dirección que Rubén Silva
SELECT rfc, nombre, apellido, direccion, telefono
FROM CLIENTE
WHERE direccion = (
        SELECT direccion
        FROM CLIENTE
        WHERE nombre = 'Rubén' AND apellido = 'Silva')
  AND NOT (nombre = 'Rubén' AND apellido = 'Silva');
