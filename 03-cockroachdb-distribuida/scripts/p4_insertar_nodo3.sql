-- Paso 4: registrar una venta nueva desde el NODO 3 (Monterrey)
UPSERT INTO tienda_distribuida.cliente (id_cliente, nombre, apellido, id_ciudad, correo)
  VALUES (25, 'Mariana', 'Salazar', 3, 'mariana.salazar25@correo.mx');
UPSERT INTO tienda_distribuida.venta (id_venta, id_sucursal, id_cliente, fecha, total)
  VALUES (46, 5, 25, '2026-11-21 18:30', 1599.00);
UPSERT INTO tienda_distribuida.detalle_venta (id_venta, id_producto, cantidad, precio_unitario)
  VALUES (46, 10, 1, 1599.00);
SELECT v.id_venta, cl.nombre || ' ' || cl.apellido AS cliente, s.nombre AS sucursal, v.fecha, v.total
FROM tienda_distribuida.venta v
JOIN tienda_distribuida.cliente cl ON cl.id_cliente = v.id_cliente
JOIN tienda_distribuida.sucursal s ON s.id_sucursal = v.id_sucursal
WHERE v.id_venta = 46;
