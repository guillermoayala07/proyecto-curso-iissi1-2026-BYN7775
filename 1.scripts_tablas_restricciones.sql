USE visosport;

DROP TABLE IF EXISTS solicitudesCambioPlan;
DROP TABLE IF EXISTS ejercicios;
DROP TABLE IF EXISTS rutinas;
DROP TABLE IF EXISTS reservas;
DROP TABLE IF EXISTS sesiones;
DROP TABLE IF EXISTS actividades;
DROP TABLE IF EXISTS instalaciones;
DROP TABLE IF EXISTS socios;
DROP TABLE IF EXISTS personal;
DROP TABLE IF EXISTS usuarios;

CREATE TABLE usuarios (
	usuarioId INT PRIMARY KEY AUTO_INCREMENT,
	dni VARCHAR(9) UNIQUE NOT NULL,
	email VARCHAR(255) UNIQUE NOT NULL,
	telefono VARCHAR(9) UNIQUE NOT NULL,
	nombre VARCHAR(255) NOT NULL,
	apellidos VARCHAR(255) NOT NULL
);

CREATE TABLE personal (
	usuarioId INT PRIMARY KEY,
	fechaContratacion DATE NOT NULL,
	tipo ENUM ('Gestor', 'Monitor', 'EntrenadorPersonal') NOT NULL,
	FOREIGN KEY (usuarioId) REFERENCES usuarios(usuarioId)
	ON DELETE CASCADE 
	ON UPDATE CASCADE
);

CREATE TABLE socios (
	usuarioId INT PRIMARY KEY,
	fechaAlta DATE NOT NULL,
	plan ENUM ('Bronce', 'Oro', 'Platino') NOT NULL,
	FOREIGN KEY (usuarioId) REFERENCES usuarios(usuarioId)
	ON DELETE CASCADE 
	ON UPDATE CASCADE
);
	
CREATE TABLE instalaciones (
	instalacionId INT PRIMARY KEY AUTO_INCREMENT,
	nombre VARCHAR(255) UNIQUE NOT NULL,
	tipo ENUM ('SalaMusculacion', 'Piscina', 'PiscinaRelajacion',
   'SalaMultifuncional', 'PistaPadel', 'SalaCardio', 'SalaHyrox') NOT NULL,
	aforoMaximo INT NOT NULL CHECK (aforoMaximo > 0)
);

CREATE TABLE actividades (
	actividadId INT PRIMARY KEY AUTO_INCREMENT,
	nombre VARCHAR(255) UNIQUE NOT NULL,
	descripcion TEXT NOT NULL,
	tipoInstalacion ENUM ('SalaMusculacion', 'Piscina', 'PiscinaRelajacion',
   'SalaMultifuncional', 'PistaPadel', 'SalaCardio', 'SalaHyrox') NOT NULL
);
	
CREATE TABLE sesiones ( 
	 sesionId INT PRIMARY KEY AUTO_INCREMENT,
	 fechaHoraInicio DATETIME NOT NULL,
	 fechaHoraFin DATETIME NOT NULL,
	 instalacionId INT NOT NULL,
	 actividadId INT NOT NULL,
	 monitorId INT,
	FOREIGN KEY (instalacionId) REFERENCES instalaciones(instalacionId)
	ON DELETE RESTRICT 
	ON UPDATE CASCADE,
	FOREIGN KEY (actividadId) REFERENCES actividades(actividadId)
	ON DELETE RESTRICT 
	ON UPDATE CASCADE,
	FOREIGN KEY (monitorId) REFERENCES personal(usuarioId)
	ON DELETE SET NULL  
	ON UPDATE CASCADE,
	CHECK (fechaHoraFin > fechaHoraInicio)
);

CREATE TABLE reservas ( 
	 reservaId INT PRIMARY KEY AUTO_INCREMENT,
	 fechaReserva DATE NOT NULL DEFAULT (CURDATE()),
	 estado ENUM ('Activa', 'Cancelada') NOT NULL DEFAULT 'Activa',
	 socioId INT NOT NULL,
	 sesionId INT NOT NULL,
	FOREIGN KEY (socioId) REFERENCES socios(usuarioId)
	ON DELETE CASCADE
	ON UPDATE CASCADE,
	FOREIGN KEY (sesionId) REFERENCES sesiones(sesionId)
	ON DELETE CASCADE 
	ON UPDATE CASCADE
);
	 
CREATE TABLE rutinas (
	rutinaId INT PRIMARY KEY AUTO_INCREMENT,
	fechaCreacion DATE NOT NULL DEFAULT (CURDATE()),
	socioId INT NOT NULL,
	entrenadorPersonalId INT NOT NULL,
	FOREIGN KEY (socioId) REFERENCES socios(usuarioId)
	ON DELETE CASCADE
	ON UPDATE CASCADE,
	FOREIGN KEY (entrenadorPersonalId) REFERENCES personal(usuarioId)
	ON DELETE RESTRICT 
	ON UPDATE CASCADE
);

CREATE TABLE ejercicios (
	ejercicioId INT PRIMARY KEY AUTO_INCREMENT,
	nombre VARCHAR(255) NOT NULL,
	numeroSeries INT NOT NULL CHECK (numeroSeries > 0),
	numeroRepeticiones INT NOT NULL CHECK (numeroRepeticiones > 0),
	rutinaId INT NOT NULL,
	FOREIGN KEY (rutinaId) REFERENCES rutinas(rutinaId)
	ON DELETE CASCADE
	ON UPDATE CASCADE
);

CREATE TABLE solicitudesCambioPlan (
	solicitudCambioPlanId INT PRIMARY KEY AUTO_INCREMENT,
	plan ENUM ('Bronce', 'Oro', 'Platino') NOT NULL,
	fechaSolicitud DATE NOT NULL DEFAULT (CURDATE()),
	estado ENUM ('Pendiente', 'Aprobada', 'Rechazada') NOT NULL DEFAULT 'Pendiente',
	socioId INT NOT NULL,
	FOREIGN KEY (socioId) REFERENCES socios(usuarioId)
	ON DELETE CASCADE
	ON UPDATE CASCADE
);
