-- Paso 7: con el NODO 3 apagado, el clúster sigue respondiendo
SELECT count(*) AS total_ventas FROM tienda_distribuida.venta;
SELECT c.nombre AS ciudad, count(*) AS ventas, sum(v.total) AS total_vendido
FROM tienda_distribuida.venta v
JOIN tienda_distribuida.sucursal s ON s.id_sucursal = v.id_sucursal
JOIN tienda_distribuida.ciudad c ON c.id_ciudad = s.id_ciudad
GROUP BY c.nombre
ORDER BY total_vendido DESC;
