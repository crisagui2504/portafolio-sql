# Portafolio SQL · Modelado, consultas y bases de datos distribuidas

> Cuatro proyectos de bases de datos de mi carrera de Ingeniería en Sistemas Computacionales:
> desde el modelo Entidad-Relación hasta procedimientos almacenados, triggers y un clúster
> distribuido de 3 nodos.

| # | Proyecto | Motor | Lo que demuestra |
|---|---|---|---|
| 01 | [Banco](01-banco-sqlserver/) | SQL Server | Transacciones, **trigger** de saldo, **procedimientos almacenados** (depósito, retiro, transferencia), vista de estado de cuenta, índices, integridad |
| 02 | [Turismo CDMX](02-turismo-cdmx/) | SQL Server | Modelo de **15 tablas** (sitios, eventos, reseñas, visitas, búsquedas), relaciones N:M y vista de detalle |
| 03 | [Tienda distribuida](03-cockroachdb-distribuida/) | CockroachDB | Clúster de **3 nodos** en una VM de Azure: replicación, lectura/escritura desde cualquier nodo, **tolerancia a fallas** y recuperación |
| 04 | [Renta de autos](04-renta-autos-modelado/) | SQL Server | Modelado E-R → relacional, carga de datos y consultas con **JOIN, GROUP BY, HAVING y subconsultas** |

## 01 · Banco (SQL Server)

![Modelo E-R del banco](01-banco-sqlserver/modelo_ER_banco.png)

- Tablas `Cliente → Cuenta → Operacion` con llaves, `CHECK` e índices (`INCLUDE (monto)`).
- `TR_Operacion_ActualizaSaldo`: el saldo se recalcula solo en cada operación.
- `sp_Deposito`, `sp_Retiro` y `sp_Transferencia` con validaciones y transacciones.
- `vw_EstadoCuenta` para consultar movimientos. Datos de prueba generados con una función
  determinista (`fn_Aleatorio`), sin datos reales.
- Pruebas y capturas de cada caso en [`capturas/`](01-banco-sqlserver/capturas/).

## 02 · Turismo CDMX (SQL Server)

![Modelo relacional](02-turismo-cdmx/modelo_relacional.png)

Base para una app que promueve sitios turísticos: alcaldías, categorías, sitios, fotos, videos,
horarios, costos, servicios, eventos, visitas, reseñas y búsquedas de usuarios.

## 03 · Tienda distribuida (CockroachDB)

![Arquitectura del clúster](03-cockroachdb-distribuida/diagrama_arquitectura.png)

Cadena de tiendas con sucursales en tres ciudades, cada una en un nodo (`locality=ciudad=...`):

1. Inicializar el clúster y crear la base desde el nodo 1.
2. Consultar desde el nodo 2 e insertar desde el nodo 3: los datos están en todos.
3. Revisar réplicas y *leaseholders* por rango (`SHOW RANGES`).
4. **Apagar el nodo 3**: la base sigue respondiendo; al regresar, el nodo se reincorpora solo.

Los scripts `.cmd` automatizan cada paso por SSH. Para correrlos en tu propia VM cambia
`USUARIO@IP_DE_TU_VM` y el grupo de recursos de Azure.

![3 nodos vivos](03-cockroachdb-distribuida/capturas/consola_web_3_nodos.png)

## 04 · Renta de autos (SQL Server)

![Diagrama E-R](04-renta-autos-modelado/Diagrama%20E-R.png)

Proyecto en tres entregas: modelado y construcción, inserción de datos y consultas, y consultas
con subconsultas. Cada consulta tiene su `.sql` y la captura de su resultado.

## Cómo correrlo

- **SQL Server** (Express sirve): abre cada `.sql` en SSMS o Azure Data Studio y ejecútalo
  completo; cada script crea su propia base desde cero.
- **CockroachDB**: `cockroach sql --insecure --host=localhost:26257 -f scripts/tienda_distribuida.sql`.

---

Hecho por **Rodrigo Aguilar** · Ingeniería en Sistemas Computacionales (TESE) ·
[GitHub](https://github.com/crisagui2504)
