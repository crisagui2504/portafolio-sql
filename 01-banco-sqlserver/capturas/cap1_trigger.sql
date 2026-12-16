/* PUNTO 3 - TRIGGER: el saldo se actualiza solo al insertar en Operacion */
USE Banco;
GO
DELETE FROM Cuenta  WHERE rfc = 'DEMO800101AA1';
DELETE FROM Cliente WHERE rfc = 'DEMO800101AA1';
INSERT INTO Cliente (rfc, nombre) VALUES ('DEMO800101AA1', N'Cliente de Demostración');
INSERT INTO Cuenta (no_cuenta, tipo, saldo, rfc) VALUES
 ('2000000001', N'Ahorro', 0, 'DEMO800101AA1'), ('2000000002', N'Cheques', 0, 'DEMO800101AA1');

DECLARE @r TABLE (n INT IDENTITY, paso NVARCHAR(45), movimiento NVARCHAR(28),
                  saldo DECIMAL(14,2), suma_de_operaciones DECIMAL(14,2));

INSERT @r (paso, movimiento, saldo, suma_de_operaciones)
SELECT N'1. Cuenta recien creada', N'(ninguno)', saldo,
       ISNULL((SELECT SUM(monto) FROM Operacion WHERE no_cuenta='2000000001'), 0)
  FROM Cuenta WHERE no_cuenta = '2000000001';

INSERT INTO Operacion (no_cuenta, fecha_hora, monto) VALUES ('2000000001', SYSDATETIME(), 10000.00);
INSERT @r (paso, movimiento, saldo, suma_de_operaciones)
SELECT N'2. INSERT directo en Operacion', N'+10,000.00 (deposito)', saldo,
       (SELECT SUM(monto) FROM Operacion WHERE no_cuenta='2000000001')
  FROM Cuenta WHERE no_cuenta = '2000000001';

INSERT INTO Operacion (no_cuenta, fecha_hora, monto) VALUES ('2000000001', SYSDATETIME(), -2500.00);
INSERT @r (paso, movimiento, saldo, suma_de_operaciones)
SELECT N'3. INSERT directo en Operacion', N'-2,500.00 (retiro)', saldo,
       (SELECT SUM(monto) FROM Operacion WHERE no_cuenta='2000000001')
  FROM Cuenta WHERE no_cuenta = '2000000001';

-- El saldo nunca se escribio con UPDATE: lo calculo el trigger en cada INSERT.
SELECT paso, movimiento, saldo, suma_de_operaciones FROM @r ORDER BY n;
