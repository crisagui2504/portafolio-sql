/* =====================================================================
   TECNOLÓGICO DE ESTUDIOS SUPERIORES DE ECATEPEC
   TALLER DE BASES DE DATOS - Práctica y Proyecto 2º Parcial
   Base de datos: Banco
   Cliente - Cuenta - Operación, con trigger de actualización de saldo
   y procedimientos almacenados de depósito, retiro y transferencia.
   Motor: Microsoft SQL Server 2025 (Express Edition)
   ===================================================================== */

USE master;
GO

IF DB_ID(N'Banco') IS NOT NULL
BEGIN
    ALTER DATABASE Banco SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Banco;
END
GO

CREATE DATABASE Banco;
GO

USE Banco;
GO

/* =====================================================================
   1. CREACIÓN DE TABLAS (transformación del modelo Entidad/Relación)
   ===================================================================== */

-- Entidad Cliente. El RFC es el identificador del modelo E/R, por lo que
-- se usa directamente como llave primaria (no se agrega una sustituta).
CREATE TABLE Cliente (
    rfc     CHAR(13)      NOT NULL,
    nombre  NVARCHAR(120) NOT NULL,
    CONSTRAINT PK_Cliente PRIMARY KEY (rfc),
    CONSTRAINT CK_Cliente_rfc CHECK (rfc LIKE '[A-Z][A-Z][A-Z][A-Z][0-9][0-9][0-9][0-9][0-9][0-9][0-9A-Z][0-9A-Z][0-9A-Z]'),
    CONSTRAINT CK_Cliente_nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0)
);
GO

-- Entidad Cuenta. La relación "pertenece" es 1:N (un cliente tiene una o
-- más cuentas y una cuenta pertenece a un solo cliente), por lo que el
-- RFC del lado "1" viaja como llave foránea al lado "N".
CREATE TABLE Cuenta (
    no_cuenta  CHAR(10)       NOT NULL,
    tipo       NVARCHAR(10)   NOT NULL,
    saldo      DECIMAL(14,2)  NOT NULL CONSTRAINT DF_Cuenta_saldo DEFAULT 0,
    rfc        CHAR(13)       NOT NULL,
    CONSTRAINT PK_Cuenta PRIMARY KEY (no_cuenta),
    CONSTRAINT CK_Cuenta_tipo   CHECK (tipo IN (N'Ahorro', N'Cheques')),
    CONSTRAINT CK_Cuenta_saldo  CHECK (saldo >= 0),
    CONSTRAINT CK_Cuenta_numero CHECK (no_cuenta LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT FK_Cuenta_Cliente FOREIGN KEY (rfc) REFERENCES Cliente(rfc)
);
GO

CREATE INDEX IX_Cuenta_rfc ON Cuenta(rfc);
GO

-- Entidad Operación. La relación "contiene" es 1:N (una cuenta contiene
-- muchas operaciones y una operación pertenece a una sola cuenta).
-- En el modelo E/R la entidad no muestra identificador propio, por lo que
-- en la transformación se agrega la llave sustituta id_operacion.
-- El signo del monto distingue el movimiento: positivo = depósito,
-- negativo = retiro, tal como lo indica el planteamiento del problema.
CREATE TABLE Operacion (
    id_operacion   INT IDENTITY(1,1) NOT NULL,
    no_cuenta      CHAR(10)          NOT NULL,
    fecha_hora     DATETIME2(0)      NOT NULL CONSTRAINT DF_Operacion_fecha DEFAULT SYSDATETIME(),
    monto          DECIMAL(14,2)     NOT NULL,
    tipo_operacion AS (CASE WHEN monto >= 0 THEN N'Depósito' ELSE N'Retiro' END) PERSISTED,
    CONSTRAINT PK_Operacion PRIMARY KEY (id_operacion),
    CONSTRAINT CK_Operacion_monto CHECK (monto <> 0),
    CONSTRAINT FK_Operacion_Cuenta FOREIGN KEY (no_cuenta) REFERENCES Cuenta(no_cuenta) ON DELETE CASCADE
);
GO

CREATE INDEX IX_Operacion_cuenta ON Operacion(no_cuenta) INCLUDE (monto);
GO

/* =====================================================================
   2. TRIGGER: actualiza el saldo de la cuenta en cada inserción
      Se dispara al insertar en Operacion (depósito o retiro) y suma el
      monto -con su signo- al saldo actual de la cuenta correspondiente.
      Está escrito en conjunto (no fila por fila) para que funcione
      correctamente cuando se insertan varios renglones a la vez.
   ===================================================================== */
CREATE OR ALTER TRIGGER TR_Operacion_ActualizaSaldo
ON Operacion
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE c
       SET c.saldo = c.saldo + i.suma_montos
      FROM Cuenta AS c
      JOIN (SELECT no_cuenta, SUM(monto) AS suma_montos
              FROM inserted
             GROUP BY no_cuenta) AS i
        ON i.no_cuenta = c.no_cuenta;
END;
GO

/* =====================================================================
   3. PROCEDIMIENTOS ALMACENADOS
   ===================================================================== */

/* ---------------------------------------------------------------------
   3.1 Depósito: recibe el número de cuenta y el monto a depositar.
       Registra la operación con monto positivo; el trigger se encarga
       de sumar ese monto al saldo de la cuenta.
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE sp_Deposito
    @no_cuenta CHAR(10),
    @monto     DECIMAL(14,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF @monto IS NULL OR @monto <= 0
            THROW 50001, N'El monto a depositar debe ser mayor que cero.', 1;

        IF NOT EXISTS (SELECT 1 FROM Cuenta WHERE no_cuenta = @no_cuenta)
            THROW 50002, N'La cuenta indicada no existe.', 1;

        BEGIN TRANSACTION;

            INSERT INTO Operacion (no_cuenta, fecha_hora, monto)
            VALUES (@no_cuenta, SYSDATETIME(), @monto);   -- el trigger suma al saldo

        COMMIT TRANSACTION;

        SELECT  @no_cuenta           AS no_cuenta,
                N'Depósito aplicado' AS resultado,
                @monto               AS monto_depositado,
                (SELECT saldo FROM Cuenta WHERE no_cuenta = @no_cuenta) AS saldo_actual;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* ---------------------------------------------------------------------
   3.2 Retiro: recibe el número de cuenta y el monto a retirar (valor
       positivo). Verifica que el monto no sea mayor al saldo y registra
       la operación con monto negativo.
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE sp_Retiro
    @no_cuenta CHAR(10),
    @monto     DECIMAL(14,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF @monto IS NULL OR @monto <= 0
            THROW 50003, N'El monto a retirar debe ser un valor positivo mayor que cero.', 1;

        IF NOT EXISTS (SELECT 1 FROM Cuenta WHERE no_cuenta = @no_cuenta)
            THROW 50002, N'La cuenta indicada no existe.', 1;

        BEGIN TRANSACTION;

            -- Se bloquea el renglón de la cuenta mientras se valida el saldo,
            -- para que dos retiros simultáneos no puedan sobregirarla.
            DECLARE @saldo DECIMAL(14,2);

            SELECT @saldo = saldo
              FROM Cuenta WITH (UPDLOCK, ROWLOCK)
             WHERE no_cuenta = @no_cuenta;

            IF @monto > @saldo
                THROW 50004, N'Fondos insuficientes: el monto a retirar es mayor al saldo de la cuenta.', 1;

            INSERT INTO Operacion (no_cuenta, fecha_hora, monto)
            VALUES (@no_cuenta, SYSDATETIME(), -@monto);  -- el retiro se guarda negativo

        COMMIT TRANSACTION;

        SELECT  @no_cuenta         AS no_cuenta,
                N'Retiro aplicado' AS resultado,
                @monto             AS monto_retirado,
                (SELECT saldo FROM Cuenta WHERE no_cuenta = @no_cuenta) AS saldo_actual;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* ---------------------------------------------------------------------
   3.3 Transferencia: recibe la cuenta de origen, la cuenta de destino y
       el monto. Verifica que el monto no sea mayor al saldo de la cuenta
       de origen y registra las dos operaciones dentro de una sola
       transacción (retiro en el origen y depósito en el destino).
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE sp_Transferencia
    @cuenta_origen  CHAR(10),
    @cuenta_destino CHAR(10),
    @monto          DECIMAL(14,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF @monto IS NULL OR @monto <= 0
            THROW 50005, N'El monto a transferir debe ser un valor positivo mayor que cero.', 1;

        IF @cuenta_origen = @cuenta_destino
            THROW 50006, N'La cuenta de origen y la de destino deben ser diferentes.', 1;

        IF NOT EXISTS (SELECT 1 FROM Cuenta WHERE no_cuenta = @cuenta_origen)
            THROW 50007, N'La cuenta de origen no existe.', 1;

        IF NOT EXISTS (SELECT 1 FROM Cuenta WHERE no_cuenta = @cuenta_destino)
            THROW 50008, N'La cuenta de destino no existe.', 1;

        BEGIN TRANSACTION;

            -- Se bloquean las dos cuentas con una sola consulta para evitar
            -- interbloqueos entre transferencias simultáneas.
            DECLARE @saldo_origen DECIMAL(14,2);

            SELECT @saldo_origen = SUM(CASE WHEN no_cuenta = @cuenta_origen THEN saldo ELSE 0 END)
              FROM Cuenta WITH (UPDLOCK, ROWLOCK)
             WHERE no_cuenta IN (@cuenta_origen, @cuenta_destino);

            IF @monto > @saldo_origen
                THROW 50009, N'Fondos insuficientes: el monto a transferir es mayor al saldo de la cuenta de origen.', 1;

            DECLARE @ahora DATETIME2(0) = SYSDATETIME();

            INSERT INTO Operacion (no_cuenta, fecha_hora, monto) VALUES
                (@cuenta_origen,  @ahora, -@monto),   -- sale de la cuenta de origen
                (@cuenta_destino, @ahora,  @monto);   -- entra a la cuenta de destino

        COMMIT TRANSACTION;

        SELECT  @cuenta_origen            AS cuenta_origen,
                @cuenta_destino           AS cuenta_destino,
                N'Transferencia aplicada' AS resultado,
                @monto                    AS monto_transferido,
                (SELECT saldo FROM Cuenta WHERE no_cuenta = @cuenta_origen)  AS saldo_origen,
                (SELECT saldo FROM Cuenta WHERE no_cuenta = @cuenta_destino) AS saldo_destino;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* =====================================================================
   4. DATOS DE PRUEBA
      500 clientes, 1,000 cuentas y 6,000 operaciones generadas con
      nombres y apellidos reales combinados. Los saldos NO se capturan
      a mano: se construyen solos porque el trigger suma cada operación
      conforme se va insertando.
   ===================================================================== */

/* Función auxiliar para generar los datos de prueba.
   Devuelve un entero entre 0 y @rango-1 a partir de una semilla de texto.
   Se usa SHA2_256 porque CHECKSUM() reparte muy mal los números pequeños
   y terminaría repitiendo siempre los mismos nombres y montos.
   Es determinista: con la misma semilla siempre da el mismo resultado,
   así que el script genera exactamente los mismos datos cada vez. */
CREATE OR ALTER FUNCTION dbo.fn_Aleatorio (@semilla NVARCHAR(100), @rango INT)
RETURNS INT
AS
BEGIN
    RETURN ABS(CONVERT(INT, SUBSTRING(HASHBYTES('SHA2_256', @semilla), 1, 4)) % @rango);
END;
GO

-- Tabla auxiliar de números consecutivos
SELECT TOP (10000)
       n = ROW_NUMBER() OVER (ORDER BY (SELECT NULL))
  INTO #N
  FROM sys.all_objects a CROSS JOIN sys.all_objects b;
GO

-- Catálogos de nombres y apellidos para combinar
CREATE TABLE #Nombre (i INT PRIMARY KEY, v NVARCHAR(30));
CREATE TABLE #ApPat  (i INT PRIMARY KEY, v NVARCHAR(30));
CREATE TABLE #ApMat  (i INT PRIMARY KEY, v NVARCHAR(30));
GO

INSERT INTO #Nombre (i, v) VALUES
 (0,N'Ana'),(1,N'Luis'),(2,N'María'),(3,N'Carlos'),(4,N'Sofía'),(5,N'Jorge'),(6,N'Fernanda'),(7,N'Miguel'),
 (8,N'Lucía'),(9,N'Ricardo'),(10,N'Gabriela'),(11,N'Eduardo'),(12,N'Daniela'),(13,N'Alejandro'),(14,N'Paola'),
 (15,N'Roberto'),(16,N'Valeria'),(17,N'Javier'),(18,N'Carmen'),(19,N'Andrés'),(20,N'Mariana'),(21,N'Rodrigo'),
 (22,N'Patricia'),(23,N'Hugo'),(24,N'Adriana'),(25,N'Sergio'),(26,N'Isabel'),(27,N'Raúl'),(28,N'Verónica'),
 (29,N'Óscar'),(30,N'Claudia'),(31,N'Arturo'),(32,N'Rosa'),(33,N'Manuel'),(34,N'Teresa'),(35,N'Felipe'),
 (36,N'Alicia'),(37,N'Diego'),(38,N'Norma'),(39,N'Emilio');

INSERT INTO #ApPat (i, v) VALUES
 (0,N'Aguilar'),(1,N'Pérez'),(2,N'López'),(3,N'Ruiz'),(4,N'Torres'),(5,N'Méndez'),(6,N'Ramírez'),(7,N'Flores'),
 (8,N'Castillo'),(9,N'Vargas'),(10,N'Herrera'),(11,N'Jiménez'),(12,N'Morales'),(13,N'Ortega'),(14,N'Guzmán'),
 (15,N'Ríos'),(16,N'Navarro'),(17,N'Cordero'),(18,N'Salazar'),(19,N'Mendoza'),(20,N'Delgado'),(21,N'Cabrera'),
 (22,N'Fuentes'),(23,N'Espinoza'),(24,N'Rojas'),(25,N'Medina'),(26,N'Cruz'),(27,N'Reyes'),(28,N'Campos'),
 (29,N'Peña'),(30,N'Solís'),(31,N'Bautista'),(32,N'Lara'),(33,N'Rivas'),(34,N'Sandoval'),(35,N'Trejo'),
 (36,N'Zamora'),(37,N'Velázquez'),(38,N'Quintero'),(39,N'Ibarra');

INSERT INTO #ApMat (i, v) VALUES
 (0,N'Muñoz'),(1,N'Gómez'),(2,N'Hernández'),(3,N'Sánchez'),(4,N'Díaz'),(5,N'Castro'),(6,N'Romero'),(7,N'Álvarez'),
 (8,N'Vega'),(9,N'Molina'),(10,N'Soto'),(11,N'Estrada'),(12,N'Cervantes'),(13,N'Padilla'),(14,N'Carrillo'),
 (15,N'Valdez'),(16,N'Escobar'),(17,N'Montes'),(18,N'Acosta'),(19,N'Nava'),(20,N'Franco'),(21,N'Pacheco'),
 (22,N'Aguirre'),(23,N'Barrera'),(24,N'Duarte'),(25,N'Galván'),(26,N'Luna'),(27,N'Maldonado'),(28,N'Ochoa'),
 (29,N'Pineda'),(30,N'Rangel'),(31,N'Serrano'),(32,N'Tapia'),(33,N'Urbina'),(34,N'Villanueva'),(35,N'Yáñez'),
 (36,N'Zúñiga'),(37,N'Benítez'),(38,N'Contreras'),(39,N'Domínguez');
GO

/* ---------------------------------------------------------------------
   4.1 Clientes (500)
       El RFC se arma con 4 letras (2 del apellido paterno, 1 del materno
       y 1 del nombre), 6 dígitos de fecha de nacimiento y una homoclave
       de 3 caracteres derivada del consecutivo, de modo que siempre
       resulte único y con el formato de 13 posiciones.
   --------------------------------------------------------------------- */
;WITH base AS (
    SELECT  n,
            nom = np.v,
            apP = pa.v,
            apM = ma.v,
            -- fecha de nacimiento entre 1960 y 1999
            yy = RIGHT('00' + CAST(60 + dbo.fn_Aleatorio(CONCAT(n, N'|yy'), 40) AS VARCHAR(2)), 2),
            mm = RIGHT('0'  + CAST(1  + dbo.fn_Aleatorio(CONCAT(n, N'|mm'), 12) AS VARCHAR(2)), 2),
            dd = RIGHT('0'  + CAST(1  + dbo.fn_Aleatorio(CONCAT(n, N'|dd'), 28) AS VARCHAR(2)), 2)
      FROM #N
      -- cada posición se toma de un hash distinto, de modo que las
      -- 40 x 40 x 40 = 64,000 combinaciones posibles se repartan de verdad
      JOIN #Nombre np ON np.i = dbo.fn_Aleatorio(CONCAT(n, N'|nom'), 40)
      JOIN #ApPat  pa ON pa.i = dbo.fn_Aleatorio(CONCAT(n, N'|app'), 40)
      JOIN #ApMat  ma ON ma.i = dbo.fn_Aleatorio(CONCAT(n, N'|apm'), 40)
     WHERE n <= 500
), limpio AS (
    SELECT  b.*,
            -- se quitan los acentos para que el RFC sólo contenga A-Z
            apP_s = UPPER(TRANSLATE(b.apP, N'ÁÉÍÓÚÜÑáéíóúüñ', N'AEIOUUNaeiouun')),
            apM_s = UPPER(TRANSLATE(b.apM, N'ÁÉÍÓÚÜÑáéíóúüñ', N'AEIOUUNaeiouun')),
            nom_s = UPPER(TRANSLATE(b.nom, N'ÁÉÍÓÚÜÑáéíóúüñ', N'AEIOUUNaeiouun'))
      FROM base b
)
INSERT INTO Cliente (rfc, nombre)
SELECT  LEFT(apP_s, 2) + LEFT(apM_s, 1) + LEFT(nom_s, 1)
        + yy + mm + dd
        + SUBSTRING('0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ', (n / 1296) % 36 + 1, 1)
        + SUBSTRING('0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ', (n / 36)   % 36 + 1, 1)
        + SUBSTRING('0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ',  n         % 36 + 1, 1),
        CONCAT(nom, N' ', apP, N' ', apM)
  FROM limpio;
GO

/* ---------------------------------------------------------------------
   4.2 Cuentas (1,000)
       Se reparten de forma desigual para que el 1:N del modelo quede
       demostrado: 200 clientes con 3 cuentas, 100 con 2 y 200 con 1.
       El saldo arranca en 0 y lo va construyendo el trigger.
   --------------------------------------------------------------------- */
;WITH cli AS (
    SELECT rfc, idx = ROW_NUMBER() OVER (ORDER BY rfc) FROM Cliente
), ctas AS (
    SELECT  k = n,
            cliente_idx = CASE WHEN n <= 500 THEN n          -- 1a cuenta de los 500
                               WHEN n <= 800 THEN n - 500    -- 2a cuenta de los primeros 300
                               ELSE               n - 800    -- 3a cuenta de los primeros 200
                          END
      FROM #N WHERE n <= 1000
)
INSERT INTO Cuenta (no_cuenta, tipo, saldo, rfc)
SELECT  CAST(1000000000 + c.k AS CHAR(10)),
        CASE WHEN dbo.fn_Aleatorio(CONCAT(c.k, N'|tipo'), 100) < 60 THEN N'Ahorro' ELSE N'Cheques' END,
        0,
        cli.rfc
  FROM ctas c
  JOIN cli ON cli.idx = c.cliente_idx;
GO

/* ---------------------------------------------------------------------
   4.3 Operaciones de apertura (1,000: una por cuenta)
       Depósito inicial de entre $30,000 y $199,900.
   --------------------------------------------------------------------- */
INSERT INTO Operacion (no_cuenta, fecha_hora, monto)
SELECT  c.no_cuenta,
        DATEADD(DAY,  -(365 + dbo.fn_Aleatorio(CONCAT(c.no_cuenta, N'|apd'), 400)),
        DATEADD(MINUTE, -dbo.fn_Aleatorio(CONCAT(c.no_cuenta, N'|aph'), 600), SYSDATETIME())),
        CAST(30000 + dbo.fn_Aleatorio(CONCAT(c.no_cuenta, N'|apm'), 170000) AS DECIMAL(14,2))
  FROM Cuenta c;
GO

/* ---------------------------------------------------------------------
   4.4 Movimientos posteriores (5,000: cinco por cuenta)
       Aproximadamente una de cada tres operaciones es un retiro, que se
       guarda con monto negativo. Los retiros están acotados a $2,000
       para que ninguna cuenta quede sobregirada.
   --------------------------------------------------------------------- */
;WITH ops AS (
    SELECT c.no_cuenta, v.j
      FROM Cuenta c
     CROSS JOIN (VALUES (1),(2),(3),(4),(5)) v(j)
)
INSERT INTO Operacion (no_cuenta, fecha_hora, monto)
SELECT  o.no_cuenta,
        DATEADD(MINUTE, -dbo.fn_Aleatorio(CONCAT(o.no_cuenta, N'|', o.j, N'|fh'), 525600), SYSDATETIME()),
        CASE WHEN dbo.fn_Aleatorio(CONCAT(o.no_cuenta, N'|', o.j, N'|tp'), 3) = 0
             THEN -CAST(100 + dbo.fn_Aleatorio(CONCAT(o.no_cuenta, N'|', o.j, N'|rt'), 1900) AS DECIMAL(14,2))
             ELSE  CAST(100 + dbo.fn_Aleatorio(CONCAT(o.no_cuenta, N'|', o.j, N'|dp'), 9900) AS DECIMAL(14,2))
        END
  FROM ops o;
GO

DROP TABLE #N, #Nombre, #ApPat, #ApMat;
GO

/* =====================================================================
   5. VISTA DE CONSULTA
   ===================================================================== */
CREATE OR ALTER VIEW vw_EstadoCuenta AS
SELECT  c.no_cuenta,
        c.tipo,
        cl.rfc,
        cl.nombre                                   AS cliente,
        c.saldo,
        (SELECT COUNT(*) FROM Operacion o WHERE o.no_cuenta = c.no_cuenta)                          AS num_operaciones,
        (SELECT COUNT(*) FROM Operacion o WHERE o.no_cuenta = c.no_cuenta AND o.monto > 0)          AS num_depositos,
        (SELECT COUNT(*) FROM Operacion o WHERE o.no_cuenta = c.no_cuenta AND o.monto < 0)          AS num_retiros,
        (SELECT ISNULL(SUM(o.monto), 0) FROM Operacion o WHERE o.no_cuenta = c.no_cuenta)           AS suma_operaciones
FROM Cuenta c
JOIN Cliente cl ON cl.rfc = c.rfc;
GO
