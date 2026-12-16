/* PUNTO 1 - ESTRUCTURA REAL CREADA EN EL SERVIDOR (metadatos del propio SQL Server) */
USE Banco;
GO
SELECT  tabla   = t.name,
        columna = c.name,
        tipo    = UPPER(ty.name) + CASE
                    WHEN ty.name LIKE '%char%'  THEN '(' + CAST(IIF(ty.name LIKE 'n%', c.max_length/2, c.max_length) AS VARCHAR(5)) + ')'
                    WHEN ty.name = 'decimal'    THEN '(' + CAST(c.precision AS VARCHAR(5)) + ',' + CAST(c.scale AS VARCHAR(5)) + ')'
                    WHEN ty.name = 'datetime2'  THEN '(' + CAST(c.scale AS VARCHAR(5)) + ')'
                    ELSE '' END,
        nulo    = IIF(c.is_nullable = 1, 'SI', 'NO'),
        llave   = CASE WHEN EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.indexes i
                                      ON i.object_id = ic.object_id AND i.index_id = ic.index_id
                                   WHERE i.is_primary_key = 1 AND ic.object_id = c.object_id
                                     AND ic.column_id = c.column_id) THEN 'PK'
                       WHEN fk.name IS NOT NULL THEN 'FK' ELSE '' END,
        referencia = ISNULL(fk.name + ' -> ' + OBJECT_NAME(fk.referenced_object_id), '')
  FROM sys.tables t
  JOIN sys.columns c ON c.object_id = t.object_id
  JOIN sys.types ty  ON ty.user_type_id = c.user_type_id
  LEFT JOIN (SELECT fkc.parent_object_id, fkc.parent_column_id, f.name, f.referenced_object_id
               FROM sys.foreign_key_columns fkc JOIN sys.foreign_keys f ON f.object_id = fkc.constraint_object_id) fk
         ON fk.parent_object_id = c.object_id AND fk.parent_column_id = c.column_id
 ORDER BY t.name, c.column_id;
