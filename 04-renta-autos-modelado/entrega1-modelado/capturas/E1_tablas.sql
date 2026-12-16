-- ENTREGA 1 - Tablas creadas en la base de datos RentaAutos
SELECT t.name AS tabla,
       (SELECT COUNT(*) FROM sys.columns c WHERE c.object_id = t.object_id) AS columnas,
       (SELECT COUNT(*) FROM sys.foreign_keys f WHERE f.parent_object_id = t.object_id) AS llaves_foraneas,
       t.create_date AS fecha_creacion
FROM sys.tables t
ORDER BY t.name;
