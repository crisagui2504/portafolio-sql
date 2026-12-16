/* =====================================================================
   TECNOLÓGICO DE ESTUDIOS SUPERIORES DE ECATEPEC
   TALLER DE BASES DE DATOS - Prácticas y Proyecto 1er Parcial
   Base de datos: TurismoCDMX
   Aplicación que promueve el turismo en la Ciudad de México
   Motor: Microsoft SQL Server 2022
   ===================================================================== */

USE master;
GO

IF DB_ID(N'TurismoCDMX') IS NOT NULL
BEGIN
    ALTER DATABASE TurismoCDMX SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE TurismoCDMX;
END
GO

CREATE DATABASE TurismoCDMX;
GO

USE TurismoCDMX;
GO

/* =====================================================================
   1. CREACIÓN DE TABLAS
   ===================================================================== */

-- Catálogo de ciudades (ciudad donde vive el usuario)
CREATE TABLE Ciudad (
    id_ciudad     INT IDENTITY(1,1) NOT NULL,
    nombre        NVARCHAR(80)      NOT NULL,
    estado        NVARCHAR(80)      NOT NULL,
    pais          NVARCHAR(60)      NOT NULL CONSTRAINT DF_Ciudad_pais DEFAULT N'México',
    CONSTRAINT PK_Ciudad PRIMARY KEY (id_ciudad),
    CONSTRAINT UQ_Ciudad UNIQUE (nombre, estado, pais)
);
GO

-- Usuarios registrados en la aplicación
CREATE TABLE Usuario (
    id_usuario        INT IDENTITY(1,1) NOT NULL,
    correo            NVARCHAR(120)     NOT NULL,
    nombre            NVARCHAR(100)     NOT NULL,
    fecha_nacimiento  DATE              NOT NULL,
    id_ciudad         INT               NOT NULL,
    contrasena        VARBINARY(32)     NOT NULL,   -- hash SHA2_256
    fecha_registro    DATETIME2(0)      NOT NULL CONSTRAINT DF_Usuario_fecha DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Usuario PRIMARY KEY (id_usuario),
    CONSTRAINT UQ_Usuario_correo UNIQUE (correo),
    CONSTRAINT CK_Usuario_correo CHECK (correo LIKE N'%_@_%._%'),
    CONSTRAINT CK_Usuario_fnac CHECK (fecha_nacimiento < CAST(GETDATE() AS DATE)),
    CONSTRAINT FK_Usuario_Ciudad FOREIGN KEY (id_ciudad) REFERENCES Ciudad(id_ciudad)
);
GO

-- Categorías de sitios (Museos, Monumentos, Zonas Arqueológicas, Restaurantes, ...)
CREATE TABLE Categoria (
    id_categoria  INT IDENTITY(1,1) NOT NULL,
    nombre        NVARCHAR(60)      NOT NULL,
    descripcion   NVARCHAR(250)     NULL,
    CONSTRAINT PK_Categoria PRIMARY KEY (id_categoria),
    CONSTRAINT UQ_Categoria_nombre UNIQUE (nombre)
);
GO

-- Alcaldías de la Ciudad de México (parte de la dirección del sitio)
CREATE TABLE Alcaldia (
    id_alcaldia   INT IDENTITY(1,1) NOT NULL,
    nombre        NVARCHAR(60)      NOT NULL,
    CONSTRAINT PK_Alcaldia PRIMARY KEY (id_alcaldia),
    CONSTRAINT UQ_Alcaldia_nombre UNIQUE (nombre)
);
GO

-- Sitios de interés turístico
CREATE TABLE Sitio (
    id_sitio      INT IDENTITY(1,1) NOT NULL,
    nombre        NVARCHAR(120)     NOT NULL,
    descripcion   NVARCHAR(1000)    NULL,
    id_categoria  INT               NOT NULL,
    calle         NVARCHAR(120)     NOT NULL,
    numero        NVARCHAR(20)      NULL,
    colonia       NVARCHAR(80)      NOT NULL,
    codigo_postal CHAR(5)           NOT NULL,
    id_alcaldia   INT               NOT NULL,
    latitud       DECIMAL(9,6)      NULL,
    longitud      DECIMAL(9,6)      NULL,
    telefono      VARCHAR(15)       NULL,
    sitio_web     NVARCHAR(200)     NULL,
    CONSTRAINT PK_Sitio PRIMARY KEY (id_sitio),
    CONSTRAINT CK_Sitio_cp CHECK (codigo_postal LIKE '[0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Sitio_lat CHECK (latitud BETWEEN -90 AND 90),
    CONSTRAINT CK_Sitio_lon CHECK (longitud BETWEEN -180 AND 180),
    CONSTRAINT FK_Sitio_Categoria FOREIGN KEY (id_categoria) REFERENCES Categoria(id_categoria),
    CONSTRAINT FK_Sitio_Alcaldia  FOREIGN KEY (id_alcaldia)  REFERENCES Alcaldia(id_alcaldia)
);
GO

-- Fotos de cada sitio
CREATE TABLE Foto (
    id_foto       INT IDENTITY(1,1) NOT NULL,
    id_sitio      INT               NOT NULL,
    url           NVARCHAR(300)     NOT NULL,
    descripcion   NVARCHAR(200)     NULL,
    CONSTRAINT PK_Foto PRIMARY KEY (id_foto),
    CONSTRAINT FK_Foto_Sitio FOREIGN KEY (id_sitio) REFERENCES Sitio(id_sitio) ON DELETE CASCADE
);
GO

-- Videos de cada sitio
CREATE TABLE Video (
    id_video      INT IDENTITY(1,1) NOT NULL,
    id_sitio      INT               NOT NULL,
    url           NVARCHAR(300)     NOT NULL,
    titulo        NVARCHAR(150)     NULL,
    duracion_seg  INT               NULL,
    CONSTRAINT PK_Video PRIMARY KEY (id_video),
    CONSTRAINT CK_Video_duracion CHECK (duracion_seg > 0),
    CONSTRAINT FK_Video_Sitio FOREIGN KEY (id_sitio) REFERENCES Sitio(id_sitio) ON DELETE CASCADE
);
GO

-- Horarios de atención por día de la semana (1 = Lunes ... 7 = Domingo)
CREATE TABLE Horario (
    id_horario     INT IDENTITY(1,1) NOT NULL,
    id_sitio       INT               NOT NULL,
    dia_semana     TINYINT           NOT NULL,
    hora_apertura  TIME(0)           NOT NULL,
    hora_cierre    TIME(0)           NOT NULL,
    CONSTRAINT PK_Horario PRIMARY KEY (id_horario),
    CONSTRAINT UQ_Horario UNIQUE (id_sitio, dia_semana),
    CONSTRAINT CK_Horario_dia CHECK (dia_semana BETWEEN 1 AND 7),
    CONSTRAINT CK_Horario_horas CHECK (hora_cierre > hora_apertura),
    CONSTRAINT FK_Horario_Sitio FOREIGN KEY (id_sitio) REFERENCES Sitio(id_sitio) ON DELETE CASCADE
);
GO

-- Costos de acceso (si los hay) por tipo de visitante
CREATE TABLE Costo (
    id_costo        INT IDENTITY(1,1) NOT NULL,
    id_sitio        INT               NOT NULL,
    tipo_visitante  NVARCHAR(40)      NOT NULL,   -- General, Estudiante, INAPAM, Niño...
    monto           DECIMAL(8,2)      NOT NULL,
    CONSTRAINT PK_Costo PRIMARY KEY (id_costo),
    CONSTRAINT UQ_Costo UNIQUE (id_sitio, tipo_visitante),
    CONSTRAINT CK_Costo_monto CHECK (monto >= 0),
    CONSTRAINT FK_Costo_Sitio FOREIGN KEY (id_sitio) REFERENCES Sitio(id_sitio) ON DELETE CASCADE
);
GO

-- Catálogo de servicios adicionales (estacionamiento, guía, wifi, ...)
CREATE TABLE Servicio (
    id_servicio   INT IDENTITY(1,1) NOT NULL,
    nombre        NVARCHAR(60)      NOT NULL,
    CONSTRAINT PK_Servicio PRIMARY KEY (id_servicio),
    CONSTRAINT UQ_Servicio_nombre UNIQUE (nombre)
);
GO

-- Relación N:M entre Sitio y Servicio
CREATE TABLE Sitio_Servicio (
    id_sitio      INT NOT NULL,
    id_servicio   INT NOT NULL,
    CONSTRAINT PK_Sitio_Servicio PRIMARY KEY (id_sitio, id_servicio),
    CONSTRAINT FK_SS_Sitio    FOREIGN KEY (id_sitio)    REFERENCES Sitio(id_sitio) ON DELETE CASCADE,
    CONSTRAINT FK_SS_Servicio FOREIGN KEY (id_servicio) REFERENCES Servicio(id_servicio)
);
GO

-- Eventos que se realizan en un sitio
CREATE TABLE Evento (
    id_evento     INT IDENTITY(1,1) NOT NULL,
    id_sitio      INT               NOT NULL,
    nombre        NVARCHAR(150)     NOT NULL,
    descripcion   NVARCHAR(500)     NULL,
    fecha_inicio  DATETIME2(0)      NOT NULL,
    fecha_fin     DATETIME2(0)      NOT NULL,
    costo         DECIMAL(8,2)      NULL,
    CONSTRAINT PK_Evento PRIMARY KEY (id_evento),
    CONSTRAINT CK_Evento_fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT CK_Evento_costo CHECK (costo >= 0),
    CONSTRAINT FK_Evento_Sitio FOREIGN KEY (id_sitio) REFERENCES Sitio(id_sitio) ON DELETE CASCADE
);
GO

-- Visitas: registra qué usuario visitó qué sitio (N:M con atributo fecha)
CREATE TABLE Visita (
    id_usuario    INT  NOT NULL,
    id_sitio      INT  NOT NULL,
    fecha_visita  DATE NOT NULL,
    CONSTRAINT PK_Visita PRIMARY KEY (id_usuario, id_sitio, fecha_visita),
    CONSTRAINT FK_Visita_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE,
    CONSTRAINT FK_Visita_Sitio   FOREIGN KEY (id_sitio)   REFERENCES Sitio(id_sitio)     ON DELETE CASCADE
);
GO

-- Reseñas de un sitio creadas por usuarios (una por usuario y sitio)
CREATE TABLE Resena (
    id_resena     INT IDENTITY(1,1) NOT NULL,
    id_usuario    INT               NOT NULL,
    id_sitio      INT               NOT NULL,
    calificacion  TINYINT           NOT NULL,
    comentario    NVARCHAR(1000)    NULL,
    fecha         DATETIME2(0)      NOT NULL CONSTRAINT DF_Resena_fecha DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Resena PRIMARY KEY (id_resena),
    CONSTRAINT UQ_Resena UNIQUE (id_usuario, id_sitio),
    CONSTRAINT CK_Resena_calif CHECK (calificacion BETWEEN 1 AND 5),
    CONSTRAINT FK_Resena_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE,
    CONSTRAINT FK_Resena_Sitio   FOREIGN KEY (id_sitio)   REFERENCES Sitio(id_sitio)     ON DELETE CASCADE
);
GO

-- Historial de búsquedas realizadas por los usuarios
CREATE TABLE Busqueda (
    id_busqueda   INT IDENTITY(1,1) NOT NULL,
    id_usuario    INT               NOT NULL,
    texto         NVARCHAR(200)     NOT NULL,
    fecha         DATETIME2(0)      NOT NULL CONSTRAINT DF_Busqueda_fecha DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Busqueda PRIMARY KEY (id_busqueda),
    CONSTRAINT FK_Busqueda_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE
);
GO

/* =====================================================================
   2. DATOS DE PRUEBA
   ===================================================================== */

INSERT INTO Ciudad (nombre, estado) VALUES
 (N'Ciudad de México', N'Ciudad de México'),
 (N'Ecatepec de Morelos', N'Estado de México'),
 (N'Guadalajara', N'Jalisco'),
 (N'Monterrey', N'Nuevo León'),
 (N'Puebla', N'Puebla'),
 (N'Nezahualcóyotl', N'Estado de México');

INSERT INTO Usuario (correo, nombre, fecha_nacimiento, id_ciudad, contrasena) VALUES
 (N'ana.aguilar@ejemplo.com',   N'Ana Aguilar Martínez',  '2004-03-13', 2, HASHBYTES('SHA2_256', N'Ana#2024')),
 (N'luis.perez@ejemplo.com',  N'Luis Pérez Gómez',      '1998-07-22', 1, HASHBYTES('SHA2_256', N'Lu1sP!')),
 (N'maria.lopez@ejemplo.com',   N'María López Hernández', '1990-11-05', 3, HASHBYTES('SHA2_256', N'Mar1a$')),
 (N'carlos.ruiz@ejemplo.com', N'Carlos Ruiz Sánchez',   '1985-01-30', 4, HASHBYTES('SHA2_256', N'C4rl0s')),
 (N'sofia.torres@ejemplo.com',  N'Sofía Torres Díaz',     '2001-09-18', 5, HASHBYTES('SHA2_256', N'S0f1a!')),
 (N'jorge.mendez@ejemplo.com',  N'Jorge Méndez Castro',   '1995-05-10', 6, HASHBYTES('SHA2_256', N'J0rg3#'));

INSERT INTO Categoria (nombre, descripcion) VALUES
 (N'Museos',              N'Recintos que exhiben colecciones de arte, historia o ciencia'),
 (N'Monumentos',          N'Construcciones conmemorativas e históricas'),
 (N'Zonas Arqueológicas', N'Vestigios de culturas prehispánicas'),
 (N'Restaurantes',        N'Lugares para disfrutar la gastronomía mexicana'),
 (N'Parques y Recreación',N'Parques, bosques y lugares de esparcimiento'),
 (N'Centros Culturales',  N'Teatros, palacios y espacios para las artes');

INSERT INTO Alcaldia (nombre) VALUES
 (N'Álvaro Obregón'), (N'Azcapotzalco'), (N'Benito Juárez'), (N'Coyoacán'),
 (N'Cuajimalpa de Morelos'), (N'Cuauhtémoc'), (N'Gustavo A. Madero'), (N'Iztacalco'),
 (N'Iztapalapa'), (N'La Magdalena Contreras'), (N'Miguel Hidalgo'), (N'Milpa Alta'),
 (N'Tláhuac'), (N'Tlalpan'), (N'Venustiano Carranza'), (N'Xochimilco');

INSERT INTO Sitio (nombre, descripcion, id_categoria, calle, numero, colonia, codigo_postal, id_alcaldia, latitud, longitud, telefono, sitio_web) VALUES
 (N'Museo Nacional de Antropología', N'El museo más visitado de México; alberga la Piedra del Sol y colecciones de las culturas mesoamericanas.',
   1, N'Av. Paseo de la Reforma', N's/n', N'Bosque de Chapultepec I Secc.', '11560', 11, 19.426000, -99.186300, '5555536266', N'https://www.mna.inah.gob.mx'),
 (N'Museo Frida Kahlo (Casa Azul)', N'Casa donde nació y vivió Frida Kahlo, con obra y objetos personales.',
   1, N'Londres', N'247', N'Del Carmen', '04100', 4, 19.355200, -99.162500, '5555545999', N'https://www.museofridakahlo.org.mx'),
 (N'Museo Soumaya Plaza Carso', N'Museo con colección de arte europeo y mexicano; edificio icónico de Polanco.',
   1, N'Blvd. Miguel de Cervantes Saavedra', N'303', N'Granada', '11529', 11, 19.440700, -99.204700, '5511038638', N'https://www.museosoumaya.org'),
 (N'Ángel de la Independencia', N'Columna conmemorativa del centenario de la Independencia de México.',
   2, N'Av. Paseo de la Reforma', N's/n', N'Juárez', '06600', 6, 19.427000, -99.167700, NULL, NULL),
 (N'Monumento a la Revolución', N'Monumento y mirador con museo nacional de la Revolución en su base.',
   2, N'Plaza de la República', N's/n', N'Tabacalera', '06030', 6, 19.436100, -99.154700, '5555921700', N'https://www.mrm.cdmx.gob.mx'),
 (N'Templo Mayor', N'Principal templo de la antigua México-Tenochtitlan, con museo de sitio.',
   3, N'Seminario', N'8', N'Centro Histórico', '06060', 6, 19.434700, -99.131500, '5540405600', N'https://www.templomayor.inah.gob.mx'),
 (N'Zona Arqueológica de Cuicuilco', N'Uno de los asentamientos más antiguos del Valle de México, con su pirámide circular.',
   3, N'Av. Insurgentes Sur', N'Km 16', N'Isidro Fabela', '14030', 14, 19.301600, -99.181600, '5556064382', NULL),
 (N'Café de Tacuba', N'Restaurante tradicional fundado en 1912 en el Centro Histórico.',
   4, N'Tacuba', N'28', N'Centro Histórico', '06000', 6, 19.436000, -99.138400, '5555218403', N'https://cafedetacuba.com.mx'),
 (N'Bosque de Chapultepec', N'Uno de los parques urbanos más grandes de América, con lago, zoológico y castillo.',
   5, N'Av. Paseo de la Reforma', N's/n', N'Bosque de Chapultepec', '11100', 11, 19.420400, -99.181900, NULL, N'https://chapultepec.org.mx'),
 (N'Embarcadero Nativitas, Xochimilco', N'Paseos en trajinera por los canales de Xochimilco, Patrimonio de la Humanidad.',
   5, N'Del Mercado', N's/n', N'Barrio de Santa Cruz Acalpixca', '16050', 16, 19.254400, -99.093100, NULL, NULL),
 (N'Palacio de Bellas Artes', N'Recinto cultural emblemático con murales de Rivera, Orozco y Siqueiros.',
   6, N'Av. Juárez', N's/n', N'Centro Histórico', '06050', 6, 19.435200, -99.141200, '5555121330', N'https://inba.gob.mx/recinto/51');

INSERT INTO Foto (id_sitio, url, descripcion) VALUES
 (1, N'https://img.turismocdmx.mx/mna/piedra_sol.jpg',    N'Piedra del Sol'),
 (1, N'https://img.turismocdmx.mx/mna/paraguas.jpg',      N'Fuente El Paraguas del patio central'),
 (2, N'https://img.turismocdmx.mx/fk/fachada_azul.jpg',   N'Fachada de la Casa Azul'),
 (3, N'https://img.turismocdmx.mx/soumaya/edificio.jpg',  N'Edificio del museo'),
 (4, N'https://img.turismocdmx.mx/angel/columna.jpg',     N'Columna de la Independencia'),
 (5, N'https://img.turismocdmx.mx/revolucion/noche.jpg',  N'Monumento iluminado de noche'),
 (6, N'https://img.turismocdmx.mx/templo/vista.jpg',      N'Vista general de las ruinas'),
 (8, N'https://img.turismocdmx.mx/tacuba/salon.jpg',      N'Salón principal'),
 (9, N'https://img.turismocdmx.mx/chapultepec/lago.jpg',  N'Lago de Chapultepec'),
 (10,N'https://img.turismocdmx.mx/xochi/trajineras.jpg',  N'Trajineras en el canal'),
 (11,N'https://img.turismocdmx.mx/bellasartes/fachada.jpg',N'Fachada de mármol');

INSERT INTO Video (id_sitio, url, titulo, duracion_seg) VALUES
 (1, N'https://video.turismocdmx.mx/mna/recorrido.mp4',   N'Recorrido virtual por las salas', 420),
 (6, N'https://video.turismocdmx.mx/templo/historia.mp4', N'Historia de Tenochtitlan',         300),
 (10,N'https://video.turismocdmx.mx/xochi/paseo.mp4',     N'Paseo en trajinera',               180),
 (11,N'https://video.turismocdmx.mx/bellasartes/ballet.mp4',N'Ballet Folklórico de México',    240);

-- Horarios: museos martes a domingo 9:00-17:00
INSERT INTO Horario (id_sitio, dia_semana, hora_apertura, hora_cierre)
SELECT s.id_sitio, d.dia, '09:00', '17:00'
FROM (VALUES (1),(6),(7)) s(id_sitio)
CROSS JOIN (VALUES (2),(3),(4),(5),(6),(7)) d(dia);

INSERT INTO Horario (id_sitio, dia_semana, hora_apertura, hora_cierre) VALUES
 (2, 2, '10:00', '18:00'), (2, 3, '10:00', '18:00'), (2, 4, '10:00', '18:00'),
 (2, 5, '10:00', '18:00'), (2, 6, '10:00', '18:00'), (2, 7, '10:00', '18:00'),
 (3, 1, '10:30', '18:30'), (3, 2, '10:30', '18:30'), (3, 3, '10:30', '18:30'),
 (3, 4, '10:30', '18:30'), (3, 5, '10:30', '18:30'), (3, 6, '10:30', '18:30'), (3, 7, '10:30', '18:30'),
 (5, 2, '10:00', '20:00'), (5, 6, '10:00', '21:00'), (5, 7, '10:00', '21:00'),
 (8, 1, '08:00', '23:00'), (8, 5, '08:00', '23:30'), (8, 6, '08:00', '23:30'), (8, 7, '08:00', '23:00'),
 (9, 2, '05:00', '18:00'), (9, 7, '05:00', '18:00'),
 (10,6, '08:00', '18:00'), (10,7, '08:00', '18:00'),
 (11,2, '10:00', '17:00'), (11,6, '10:00', '17:00'), (11,7, '10:00', '17:00');

INSERT INTO Costo (id_sitio, tipo_visitante, monto) VALUES
 (1, N'General', 95.00), (1, N'Estudiante', 0.00), (1, N'INAPAM', 0.00),
 (2, N'General', 320.00),(2, N'Estudiante', 120.00),
 (3, N'General', 0.00),
 (5, N'General', 110.00),(5, N'Estudiante', 70.00),
 (6, N'General', 95.00), (6, N'Estudiante', 0.00),
 (7, N'General', 0.00),
 (9, N'General', 0.00),
 (10,N'Trajinera por hora', 600.00),
 (11,N'General', 90.00), (11,N'Estudiante', 0.00);

INSERT INTO Servicio (nombre) VALUES
 (N'Estacionamiento'), (N'Visitas guiadas'), (N'Wi-Fi gratuito'), (N'Cafetería'),
 (N'Tienda de recuerdos'), (N'Acceso para silla de ruedas'), (N'Guardarropa'), (N'Sanitarios'),
 (N'Audioguía');

INSERT INTO Sitio_Servicio (id_sitio, id_servicio) VALUES
 (1,1),(1,2),(1,4),(1,5),(1,6),(1,7),(1,8),(1,9),
 (2,2),(2,4),(2,5),(2,8),
 (3,1),(3,5),(3,6),(3,8),
 (5,2),(5,4),(5,8),
 (6,2),(6,5),(6,6),(6,8),
 (7,1),(7,8),
 (8,3),(8,6),(8,8),
 (9,4),(9,6),(9,8),
 (10,1),(10,8),
 (11,2),(11,4),(11,5),(11,6),(11,7),(11,8);

INSERT INTO Evento (id_sitio, nombre, descripcion, fecha_inicio, fecha_fin, costo) VALUES
 (11, N'Ballet Folklórico de México de Amalia Hernández', N'Espectáculo de danza tradicional mexicana',
      '2026-10-04 20:30', '2026-10-04 22:30', 900.00),
 (10, N'La Llorona en Xochimilco', N'Representación nocturna sobre los canales',
      '2026-10-30 19:00', '2026-11-02 23:00', 450.00),
 (1,  N'Exposición temporal: Culturas del Golfo', N'Muestra de piezas olmecas y totonacas',
      '2026-09-01 09:00', '2026-12-15 17:00', 0.00),
 (9,  N'Noche de Museos en Chapultepec', N'Recorridos nocturnos gratuitos',
      '2026-09-30 18:00', '2026-09-30 22:00', 0.00),
 (5,  N'Festival de Luz en el Monumento', N'Proyecciones de video mapping',
      '2026-11-20 19:00', '2026-11-22 23:00', NULL);

INSERT INTO Visita (id_usuario, id_sitio, fecha_visita) VALUES
 (1,1,'2026-02-14'),(1,6,'2026-02-14'),(1,11,'2026-03-01'),(1,10,'2026-05-10'),
 (2,1,'2026-01-20'),(2,8,'2026-01-20'),(2,9,'2026-04-02'),
 (3,1,'2026-03-15'),(3,2,'2026-03-16'),(3,3,'2026-03-17'),
 (4,4,'2026-06-01'),(4,5,'2026-06-01'),(4,8,'2026-06-02'),
 (5,2,'2026-07-12'),(5,10,'2026-07-13'),(5,11,'2026-07-14'),
 (6,6,'2026-08-05'),(6,7,'2026-08-06'),(6,1,'2026-08-20'),(1,1,'2026-08-20');

INSERT INTO Resena (id_usuario, id_sitio, calificacion, comentario, fecha) VALUES
 (1, 1, 5, N'Impresionante, se necesita un día completo para verlo todo.', '2026-02-15'),
 (1, 10,4, N'Muy divertido con amigos, pero negocien el precio antes de subir.', '2026-05-11'),
 (2, 8, 5, N'Las enchiladas y el ambiente son excelentes.', '2026-01-21'),
 (3, 2, 4, N'Muy bonita la casa; hay que comprar boletos en línea.', '2026-03-16'),
 (3, 3, 5, N'Gratis y con una colección enorme.', '2026-03-17'),
 (4, 5, 5, N'La vista desde el mirador es increíble.', '2026-06-02'),
 (5, 11,5, N'El ballet folklórico es imperdible.', '2026-07-15'),
 (6, 6, 4, N'Mucha historia, recomiendo tomar la visita guiada.', '2026-08-06'),
 (6, 7, 3, N'Interesante pero hace falta más señalización.', '2026-08-07');

INSERT INTO Busqueda (id_usuario, texto, fecha) VALUES
 (1, N'museos gratis domingo', '2026-02-10'),
 (2, N'restaurantes centro histórico', '2026-01-19'),
 (3, N'Frida Kahlo', '2026-03-10'),
 (5, N'trajineras Xochimilco precio', '2026-07-01'),
 (6, N'pirámides en la ciudad', '2026-08-01');
GO

/* =====================================================================
   3. VISTA Y CONSULTAS DE COMPROBACIÓN
   ===================================================================== */

-- Vista con el detalle que la app muestra al seleccionar un sitio
CREATE VIEW vw_DetalleSitio AS
SELECT  s.id_sitio,
        s.nombre,
        c.nombre AS categoria,
        CONCAT(s.calle, N' ', ISNULL(s.numero, N''), N', Col. ', s.colonia,
               N', C.P. ', s.codigo_postal, N', ', a.nombre, N', CDMX') AS direccion,
        (SELECT COUNT(DISTINCT v.id_usuario) FROM Visita v WHERE v.id_sitio = s.id_sitio) AS usuarios_visitantes,
        (SELECT COUNT(*) FROM Resena r WHERE r.id_sitio = s.id_sitio)                     AS num_resenas,
        (SELECT CAST(AVG(CAST(r.calificacion AS DECIMAL(3,1))) AS DECIMAL(3,1))
           FROM Resena r WHERE r.id_sitio = s.id_sitio)                                    AS calificacion_promedio,
        (SELECT COUNT(*) FROM Foto f  WHERE f.id_sitio = s.id_sitio)                       AS num_fotos,
        (SELECT COUNT(*) FROM Video vd WHERE vd.id_sitio = s.id_sitio)                     AS num_videos
FROM Sitio s
JOIN Categoria c ON c.id_categoria = s.id_categoria
JOIN Alcaldia  a ON a.id_alcaldia  = s.id_alcaldia;
GO

-- Lista de sitios organizados por categoría
SELECT c.nombre AS categoria, s.nombre AS sitio
FROM Sitio s JOIN Categoria c ON c.id_categoria = s.id_categoria
ORDER BY c.nombre, s.nombre;

-- Búsqueda de sitios por texto
SELECT id_sitio, nombre FROM Sitio
WHERE nombre LIKE N'%museo%' OR descripcion LIKE N'%museo%';

-- Detalle de todos los sitios
SELECT * FROM vw_DetalleSitio ORDER BY usuarios_visitantes DESC;

-- Horarios, costos y servicios del Museo Nacional de Antropología
SELECT dia_semana, hora_apertura, hora_cierre FROM Horario WHERE id_sitio = 1 ORDER BY dia_semana;
SELECT tipo_visitante, monto FROM Costo WHERE id_sitio = 1;
SELECT sv.nombre AS servicio
FROM Sitio_Servicio ss JOIN Servicio sv ON sv.id_servicio = ss.id_servicio
WHERE ss.id_sitio = 1;

-- Reseñas de un sitio con el nombre del autor
SELECT s.nombre AS sitio, u.nombre AS usuario, r.calificacion, r.comentario, r.fecha
FROM Resena r
JOIN Usuario u ON u.id_usuario = r.id_usuario
JOIN Sitio   s ON s.id_sitio   = r.id_sitio
ORDER BY s.nombre, r.fecha;

-- Inicio de sesión: validar correo y contraseña
SELECT id_usuario, nombre FROM Usuario
WHERE correo = N'ana.aguilar@ejemplo.com'
  AND contrasena = HASHBYTES('SHA2_256', N'Ana#2024');
GO
