/* PUNTO 5 - PROCEDIMIENTO ALMACENADO DE RETIRO */
USE Banco;
GO
DECLARE @r TABLE (n INT IDENTITY, prueba NVARCHAR(40), detalle NVARCHAR(95), saldo DECIMAL(14,2));
-- La salida del propio procedimiento se guarda aqui para que el resultado
-- de la prueba quede en una sola cuadricula.
DECLARE @sp TABLE (no_cuenta CHAR(10), resultado NVARCHAR(40), monto DECIMAL(14,2), saldo DECIMAL(14,2));

INSERT @r (prueba, detalle, saldo)
SELECT N'Saldo antes', N'-', saldo FROM Cuenta WHERE no_cuenta = '2000000001';

-- Caso valido: el monto se recibe positivo y se guarda negativo
INSERT @sp EXEC sp_Retiro @no_cuenta = '2000000001', @monto = 2500.00;
INSERT @r (prueba, detalle, saldo)
SELECT N'Retiro aplicado', N'EXEC sp_Retiro ''2000000001'', 2500.00', saldo
  FROM Cuenta WHERE no_cuenta = '2000000001';

-- Caso que debe ser rechazado: el monto es mayor al saldo
BEGIN TRY
    EXEC sp_Retiro @no_cuenta = '2000000001', @monto = 999999.00;
END TRY
BEGIN CATCH
    INSERT @r (prueba, detalle, saldo)
    SELECT N'Rechazado: fondos insuficientes', CONCAT(N'Error ', ERROR_NUMBER(), N' - ', ERROR_MESSAGE()), saldo
      FROM Cuenta WHERE no_cuenta = '2000000001';
END CATCH

SELECT prueba, detalle, saldo FROM @r ORDER BY n;
