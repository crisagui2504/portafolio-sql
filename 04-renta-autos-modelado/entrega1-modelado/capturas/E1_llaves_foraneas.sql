-- ENTREGA 1 - Llaves foráneas registradas en el catálogo del sistema
SELECT fk.name AS restriccion,
       OBJECT_NAME(fk.parent_object_id) AS tabla,
       COL_NAME(c.parent_object_id, c.parent_column_id) AS columna,
       OBJECT_NAME(fk.referenced_object_id) + '(' +
       COL_NAME(c.referenced_object_id, c.referenced_column_id) + ')' AS referencia
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns c ON c.constraint_object_id = fk.object_id
ORDER BY tabla, restriccion;
