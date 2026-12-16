-- Paso 6: ¿dónde están guardados los datos? Cada rango tiene 3 réplicas, una en cada nodo
SELECT target, raw_config_sql FROM [SHOW ZONE CONFIGURATION FROM DATABASE tienda_distribuida];
SELECT range_id, lease_holder, replicas, replica_localities
FROM [SHOW RANGES FROM TABLE tienda_distribuida.venta WITH DETAILS];
