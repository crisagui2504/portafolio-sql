/* =====================================================================
   TECNOLÓGICO DE ESTUDIOS SUPERIORES DE ECATEPEC
   TALLER DE BASES DE DATOS - Práctica y Proyecto 2º Parcial
   Base de datos: Banco - PRUEBAS DE COMPROBACIÓN
   Se ejecuta DESPUÉS de Banco.sql
   ===================================================================== */

USE Banco;
GO

/* =====================================================================
   PRUEBA 0. Volumen de datos cargados
   ===================================================================== */
PRINT '=== P0. REGISTROS POR TABLA ===';
SELECT 'Cliente' AS tabla, COUNT(*) AS registros FROM Cliente
UNION ALL SELECT 'Cuenta',    COUNT(*) FROM Cuenta
UNION ALL SELECT 'Operacion', COUNT(*) FROM Operacion
UNION ALL SELECT 'TOTAL',     (SELECT COUNT(*) FROM Cliente)
                            + (SELECT COUNT(*) FROM Cuenta)
                            + (SELECT COUNT(*) FROM Operacion);
GO

/* =====================================================================
   Cuentas de demostración, con cifras redondas para que se pueda
   seguir la aritmética a simple vista.
   ===================================================================== */
DELETE FROM Cuenta  WHERE rfc = 'DEMO800101AA1';
DELETE FROM Cliente WHERE rfc = 'DEMO800101AA1';

INSERT INTO Cliente (rfc, nombre) VALUES ('DEMO800101AA1', N'Cliente de Demostración');
INSERT INTO Cuenta (no_cuenta, tipo, saldo, rfc) VALUES
 ('2000000001', N'Ahorro',  0, 'DEMO800101AA1'),
 ('2000000002', N'Cheques', 0, 'DEMO800101AA1');

SELECT no_cuenta, tipo, saldo FROM Cuenta WHERE rfc = 'DEMO800101AA1';
GO

/* =====================================================================
   PRUEBA 1. TRIGGER: el saldo se actualiza solo al insertar en Operacion
   ===================================================================== */
PRINT '=== P1.1 SALDO ANTES DE CUALQUIER OPERACION ===';
SELECT no_cuenta, saldo FROM Cuenta WHERE no_cuenta = '2000000001';

PRINT '=== P1.2 INSERT DIRECTO DE UN DEPOSITO DE 10,000 (sin procedimiento) ===';
INSERT INTO Operacion (no_cuenta, fecha_hora, monto)
VALUES ('2000000001', SYSDATETIME(), 10000.00);
SELECT no_cuenta, saldo FROM Cuenta WHERE no_cuenta = '2000000001';

PRINT '=== P1.3 INSERT DIRECTO DE UN RETIRO DE 2,500 (monto negativo) ===';
INSERT INTO Operacion (no_cuenta, fecha_hora, monto)
VALUES ('2000000001', SYSDATETIME(), -2500.00);
SELECT no_cuenta, saldo FROM Cuenta WHERE no_cuenta = '2000000001';

PRINT '=== P1.4 EL SALDO ES IGUAL A LA SUMA DE SUS OPERACIONES ===';
SELECT  c.no_cuenta,
        saldo_en_la_tabla  = c.saldo,
        suma_operaciones   = (SELECT SUM(o.monto) FROM Operacion o WHERE o.no_cuenta = c.no_cuenta),
        coinciden          = CASE WHEN c.saldo = (SELECT SUM(o.monto) FROM Operacion o WHERE o.no_cuenta = c.no_cuenta)
                                  THEN N'SI' ELSE N'NO' END
  FROM Cuenta c WHERE c.no_cuenta = '2000000001';
GO

/* =====================================================================
   PRUEBA 2. sp_Deposito
   ===================================================================== */
PRINT '=== P2.1 DEPOSITO DE 5,000 EN LA CUENTA 2000000001 (saldo previo 7,500) ===';
EXEC sp_Deposito @no_cuenta = '2000000001', @monto = 5000.00;
GO

PRINT '=== P2.2 CASO RECHAZADO: DEPOSITO DE UN MONTO NEGATIVO ===';
EXEC sp_Deposito @no_cuenta = '2000000001', @monto = -100.00;
GO

/* =====================================================================
   PRUEBA 3. sp_Retiro
   ===================================================================== */
PRINT '=== P3.1 RETIRO DE 2,500 EN LA CUENTA 2000000001 (saldo previo 12,500) ===';
EXEC sp_Retiro @no_cuenta = '2000000001', @monto = 2500.00;
GO

PRINT '=== P3.2 CASO RECHAZADO: RETIRO MAYOR AL SALDO ===';
EXEC sp_Retiro @no_cuenta = '2000000001', @monto = 999999.00;
GO

PRINT '=== P3.3 EL SALDO NO CAMBIO DESPUES DEL RETIRO RECHAZADO ===';
SELECT no_cuenta, saldo FROM Cuenta WHERE no_cuenta = '2000000001';
GO

/* =====================================================================
   PRUEBA 4. sp_Transferencia
   ===================================================================== */
PRINT '=== P4.1 SALDOS ANTES DE LA TRANSFERENCIA ===';
SELECT no_cuenta, tipo, saldo FROM Cuenta WHERE rfc = 'DEMO800101AA1' ORDER BY no_cuenta;

PRINT '=== P4.2 TRANSFERENCIA DE 4,000 DE LA CUENTA 2000000001 A LA 2000000002 ===';
EXEC sp_Transferencia @cuenta_origen = '2000000001', @cuenta_destino = '2000000002', @monto = 4000.00;
GO

PRINT '=== P4.3 LAS DOS OPERACIONES QUE GENERO LA TRANSFERENCIA ===';
SELECT TOP 2 id_operacion, no_cuenta, fecha_hora, monto, tipo_operacion
  FROM Operacion
 WHERE no_cuenta IN ('2000000001','2000000002')
 ORDER BY id_operacion DESC;
GO

PRINT '=== P4.4 CASO RECHAZADO: TRANSFERENCIA MAYOR AL SALDO DEL ORIGEN ===';
EXEC sp_Transferencia @cuenta_origen = '2000000001', @cuenta_destino = '2000000002', @monto = 999999.00;
GO

PRINT '=== P4.5 CASO RECHAZADO: MISMA CUENTA DE ORIGEN Y DESTINO ===';
EXEC sp_Transferencia @cuenta_origen = '2000000001', @cuenta_destino = '2000000001', @monto = 100.00;
GO

PRINT '=== P4.6 SALDOS FINALES DE LAS CUENTAS DE DEMOSTRACION ===';
SELECT no_cuenta, tipo, saldo FROM Cuenta WHERE rfc = 'DEMO800101AA1' ORDER BY no_cuenta;
GO

/* =====================================================================
   PRUEBA 5. Integridad sobre TODA la base de datos
   ===================================================================== */
PRINT '=== P5.1 EN LAS 1,002 CUENTAS, EL SALDO ES LA SUMA DE SUS OPERACIONES ===';
SELECT  cuentas_revisadas     = COUNT(*),
        saldos_correctos      = SUM(CASE WHEN saldo = suma_operaciones THEN 1 ELSE 0 END),
        saldos_con_diferencia = SUM(CASE WHEN saldo <> suma_operaciones THEN 1 ELSE 0 END)
  FROM vw_EstadoCuenta;

PRINT '=== P5.2 NINGUNA CUENTA QUEDO CON SALDO NEGATIVO ===';
SELECT cuentas_con_saldo_negativo = COUNT(*) FROM Cuenta WHERE saldo < 0;

PRINT '=== P5.3 TOTALES DE LA OPERACION DEL BANCO ===';
SELECT  depositos        = SUM(CASE WHEN monto > 0 THEN 1 ELSE 0 END),
        retiros          = SUM(CASE WHEN monto < 0 THEN 1 ELSE 0 END),
        monto_depositado = SUM(CASE WHEN monto > 0 THEN monto ELSE 0 END),
        monto_retirado   = SUM(CASE WHEN monto < 0 THEN -monto ELSE 0 END),
        saldo_del_banco  = SUM(monto)
  FROM Operacion;
GO

PRINT '=== P5.4 MUESTRA DE ESTADO DE CUENTA ===';
SELECT TOP 10 no_cuenta, tipo, cliente, saldo, num_operaciones, num_depositos, num_retiros
  FROM vw_EstadoCuenta
 ORDER BY saldo DESC;
GO

PRINT '=== P5.5 LLAVES FORANEAS CREADAS EN EL SERVIDOR ===';
SELECT  llave_foranea = fk.name,
        tabla_origen  = OBJECT_NAME(fk.parent_object_id),
        tabla_destino = OBJECT_NAME(fk.referenced_object_id),
        borrado       = fk.delete_referential_action_desc
  FROM sys.foreign_keys fk
 ORDER BY fk.name;
GO
