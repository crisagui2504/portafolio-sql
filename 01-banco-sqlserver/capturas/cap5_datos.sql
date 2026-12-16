/* PUNTO 2 - DATOS DE PRUEBA CARGADOS */
USE Banco;
GO
SELECT 'Cliente' AS tabla, COUNT(*) AS registros FROM Cliente
UNION ALL SELECT 'Cuenta',    COUNT(*) FROM Cuenta
UNION ALL SELECT 'Operacion', COUNT(*) FROM Operacion
UNION ALL SELECT 'TOTAL',     (SELECT COUNT(*) FROM Cliente)
                            + (SELECT COUNT(*) FROM Cuenta)
                            + (SELECT COUNT(*) FROM Operacion);

SELECT TOP 10 no_cuenta, tipo, cliente, saldo, num_operaciones, num_depositos, num_retiros
  FROM vw_EstadoCuenta ORDER BY no_cuenta;
GO
