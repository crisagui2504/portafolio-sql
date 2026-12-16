-- Paso 5: leer desde el NODO 1 la venta que se registró en el nodo 3
SELECT v.id_venta, cl.nombre || ' ' || cl.apellido AS cliente, s.nombre AS sucursal, v.fecha, v.total
FROM tienda_distribuida.venta v
JOIN tienda_distribuida.cliente cl ON cl.id_cliente = v.id_cliente
JOIN tienda_distribuida.sucursal s ON s.id_sucursal = v.id_sucursal
WHERE v.id_venta = 46;
SELECT count(*) AS total_ventas FROM tienda_distribuida.venta;
