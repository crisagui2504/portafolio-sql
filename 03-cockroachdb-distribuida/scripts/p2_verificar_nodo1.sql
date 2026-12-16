-- Paso 2: comprobar en el NODO 1 la base de datos recién creada
SHOW TABLES FROM tienda_distribuida;
SELECT 'ciudad' AS tabla, count(*) AS registros FROM tienda_distribuida.ciudad
UNION ALL SELECT 'sucursal', count(*) FROM tienda_distribuida.sucursal
UNION ALL SELECT 'cliente', count(*) FROM tienda_distribuida.cliente
UNION ALL SELECT 'producto', count(*) FROM tienda_distribuida.producto
UNION ALL SELECT 'venta', count(*) FROM tienda_distribuida.venta
UNION ALL SELECT 'detalle_venta', count(*) FROM tienda_distribuida.detalle_venta;
