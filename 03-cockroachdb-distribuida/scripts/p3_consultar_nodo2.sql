-- Paso 3: consultar desde el NODO 2 los datos que se crearon en el nodo 1
SELECT * FROM tienda_distribuida.ciudad;
SELECT s.id_sucursal, s.nombre AS sucursal, c.nombre AS ciudad
FROM tienda_distribuida.sucursal s
JOIN tienda_distribuida.ciudad c ON c.id_ciudad = s.id_ciudad
ORDER BY s.id_sucursal;
SELECT c.nombre AS ciudad, count(*) AS ventas, sum(v.total) AS total_vendido
FROM tienda_distribuida.venta v
JOIN tienda_distribuida.sucursal s ON s.id_sucursal = v.id_sucursal
JOIN tienda_distribuida.ciudad c ON c.id_ciudad = s.id_ciudad
GROUP BY c.nombre
ORDER BY total_vendido DESC;
