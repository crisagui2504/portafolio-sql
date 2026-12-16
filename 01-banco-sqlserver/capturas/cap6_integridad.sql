/* COMPROBACION FINAL: el saldo de cada cuenta es la suma de sus operaciones */
USE Banco;
GO
SELECT  cuentas_revisadas     = COUNT(*),
        saldos_correctos      = SUM(CASE WHEN saldo = suma_operaciones THEN 1 ELSE 0 END),
        saldos_con_diferencia = SUM(CASE WHEN saldo <> suma_operaciones THEN 1 ELSE 0 END),
        saldos_negativos      = (SELECT COUNT(*) FROM Cuenta WHERE saldo < 0)
  FROM vw_EstadoCuenta;

SELECT  depositos        = SUM(CASE WHEN monto > 0 THEN 1 ELSE 0 END),
        retiros          = SUM(CASE WHEN monto < 0 THEN 1 ELSE 0 END),
        monto_depositado = SUM(CASE WHEN monto > 0 THEN monto ELSE 0 END),
        monto_retirado   = SUM(CASE WHEN monto < 0 THEN -monto ELSE 0 END),
        suma_movimientos = SUM(monto),
        suma_de_saldos   = (SELECT SUM(saldo) FROM Cuenta)
  FROM Operacion;

SELECT  llave_foranea = fk.name,
        tabla_origen  = OBJECT_NAME(fk.parent_object_id),
        tabla_destino = OBJECT_NAME(fk.referenced_object_id),
        al_borrar     = fk.delete_referential_action_desc
  FROM sys.foreign_keys fk ORDER BY fk.name;
GO
