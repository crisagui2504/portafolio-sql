/* PUNTO 6 - PROCEDIMIENTO ALMACENADO DE TRANSFERENCIA */
USE Banco;
GO
DECLARE @r TABLE (n INT IDENTITY, prueba NVARCHAR(42), detalle NVARCHAR(130),
                  saldo_origen DECIMAL(14,2), saldo_destino DECIMAL(14,2));
DECLARE @sp TABLE (origen CHAR(10), destino CHAR(10), resultado NVARCHAR(40),
                   monto DECIMAL(14,2), s_origen DECIMAL(14,2), s_destino DECIMAL(14,2));

INSERT @r (prueba, detalle, saldo_origen, saldo_destino)
SELECT N'Saldos antes', N'-',
       (SELECT saldo FROM Cuenta WHERE no_cuenta='2000000001'),
       (SELECT saldo FROM Cuenta WHERE no_cuenta='2000000002');

-- Caso valido: 4,000 de la cuenta 2000000001 a la 2000000002
INSERT @sp EXEC sp_Transferencia '2000000001', '2000000002', 4000.00;
INSERT @r (prueba, detalle, saldo_origen, saldo_destino)
SELECT N'Transferencia aplicada', N'EXEC sp_Transferencia 001, 002, 4000.00',
       (SELECT saldo FROM Cuenta WHERE no_cuenta='2000000001'),
       (SELECT saldo FROM Cuenta WHERE no_cuenta='2000000002');

BEGIN TRY
    EXEC sp_Transferencia '2000000001', '2000000002', 999999.00;
END TRY
BEGIN CATCH
    INSERT @r (prueba, detalle, saldo_origen, saldo_destino)
    SELECT N'Rechazado: fondos insuficientes', CONCAT(N'Error ', ERROR_NUMBER(), N' - ', ERROR_MESSAGE()),
           (SELECT saldo FROM Cuenta WHERE no_cuenta='2000000001'),
           (SELECT saldo FROM Cuenta WHERE no_cuenta='2000000002');
END CATCH

BEGIN TRY
    EXEC sp_Transferencia '2000000001', '2000000001', 100.00;
END TRY
BEGIN CATCH
    INSERT @r (prueba, detalle, saldo_origen, saldo_destino)
    SELECT N'Rechazado: misma cuenta', CONCAT(N'Error ', ERROR_NUMBER(), N' - ', ERROR_MESSAGE()),
           (SELECT saldo FROM Cuenta WHERE no_cuenta='2000000001'),
           (SELECT saldo FROM Cuenta WHERE no_cuenta='2000000002');
END CATCH

-- Los dos movimientos que genero la transferencia llevan la misma fecha y hora
INSERT @r (prueba, detalle, saldo_origen, saldo_destino)
SELECT CONCAT(N'Movimiento ', o.id_operacion, N' en ', o.no_cuenta),
       CONCAT(o.tipo_operacion, N' de ', o.monto, N'  el ', CONVERT(NVARCHAR(20), o.fecha_hora, 120)),
       NULL, NULL
  FROM (SELECT TOP 2 * FROM Operacion
         WHERE no_cuenta IN ('2000000001','2000000002') ORDER BY id_operacion DESC) o;

SELECT prueba, detalle, saldo_origen, saldo_destino FROM @r ORDER BY n;
