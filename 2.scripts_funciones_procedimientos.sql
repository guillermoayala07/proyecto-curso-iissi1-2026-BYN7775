-- ==================
-- RESERVAR PLAZAS
-- ==================

DELIMITER //
CREATE OR REPLACE PROCEDURE pReservarPlaza(
	IN p_socioId INT,
	IN p_sesionID INT
	)
BEGIN
	-- INICIO DE LA SESION (NO ES FECHA RESERVA)
	DECLARE v_inicio DATETIME;
	
	-- MANEJO DE ERRORES
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	
	-- EMPIEZA LA TRANSACCION
	START TRANSACTION;
	
	-- INICIALIZACION DE LA HORA DE INICIO
	SELECT fechaHoraInicio INTO v_inicio
	FROM sesiones
	WHERE sesionId = p_sesionID
	FOR UPDATE;
	
	-- COMPROBAR QUE LA SESION EXISTE
	IF v_inicio IS NULL THEN 
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'La sesión indicada no existe';
	END IF;
	
	-- COMPROBAR QUE LA SESION NO HAYA CADUCADO
	IF v_inicio <= NOW() THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'No se puede reservar una sesión que ya ha comenzado';
	END IF;
	
	INSERT INTO reservas (socioId, sesionId)
	VALUES (p_socioId, p_sesionId);

	COMMIT;
END //
DELIMITER ; 

-- COMPROBACION CON RESERVAS

/* -- Reservas correctas
CALL pReservarPlaza(15, 3);
CALL pReservarPlaza(14, 12);
CALL pReservarPlaza(11, 6);*/

/*-- Sesiones ya pasadas (deben fallar)
CALL pReservarPlaza(15, 1);
CALL pReservarPlaza(14, 2);

-- Sesión que no existe (debe fallar)
CALL pReservarPlaza(15, 999);

-- Usuario que no existe (debe fallar)
CALL pReservarPlaza(999, 3);

-- Usuario que existe pero no es socio: es un gestor (debe fallar)
CALL pReservarPlaza(1, 3);*/

-- ==================
-- CANCELAR RESERVA PLAZAS
-- ==================

DELIMITER //
CREATE OR REPLACE PROCEDURE pCancelarReserva(
	IN p_socioId INT,
	IN p_reservaId INT
)
BEGIN 
	DECLARE v_estado VARCHAR(10);
	
	-- MANEJO DE ERRORES
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	
	-- EMPIEZA LA TRANSACCION
	START TRANSACTION;
	
	-- BUSCAR ESTADO DE LA RESERVA DEL SOCIO 
	SELECT estado INTO v_estado
	FROM reservas
	WHERE socioId = p_socioId AND reservaId = p_reservaId;
	
	-- COMPROBAR ESTADO DE LA RESERVA
	-- (SI LA RESERVA NO ES DEL SOCIO O NO EXISTE FALLARA)
	IF v_estado IS NULL THEN 
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'El socio no tiene esa reserva';
	END IF;
	
	-- SI LA RESERVA YA ESTABA CANCELADA
	IF v_estado = 'Cancelada' THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'La reserva ya etsa cancelada';
	END IF;
	
	UPDATE reservas
	SET estado = 'Cancelada'
	WHERE reservaId = p_reservaId;
	
	COMMIT;
END //
DELIMITER ; 

/*-- DEBE FUNCIONAR
CALL pCancelarReserva(10, 5);*/

/*-- DEBE FALLAR
CALL pCancelarReserva(10, 5);
CALL pCancelarReserva(11, 3)
CALL pCancelarReserva(10, 6);
CALL pCancelarReserva(10, 999);
CALL pCancelarReserva(10, 1);*/

-- ==================
-- DAR DE ALTA SOCIO
-- ==================

DELIMITER //
CREATE OR REPLACE PROCEDURE pAltaSocio (
	IN p_dni VARCHAR(9),
	IN p_email VARCHAR(255),
	IN p_telefono VARCHAR(9),
	IN p_nombre VARCHAR(255),
	IN p_apellidos VARCHAR(255),
	IN p_plan ENUM ('Bronce', 'Oro', 'Platino')
)
BEGIN
	DECLARE v_fechaAlta DATE;
	DECLARE v_usuarioId INT;
	
	-- MANEJO DE ERRORES
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	
	-- EMPIEZA LA TRANSACCION
	START TRANSACTION;
	SET v_fechaAlta = CURDATE();
	
	-- REGISTRAR SOCIO
	INSERT INTO usuarios (dni, email, telefono, nombre, apellidos) 
	VALUES (p_dni, p_email, p_telefono, p_nombre, p_apellidos);
	SET v_usuarioId = LAST_INSERT_ID();
	
	INSERT INTO socios (usuarioId, fechaAlta, plan)
	VALUES (v_usuarioId, v_fechaAlta, p_plan);
	
	COMMIT;
END //
DELIMITER ; 

/*-- Correcta
CALL pAltaSocio('20202020R', 'a@x.com', '622000001', 'Luis', 'Pérez', 'Oro');*/

/* -- DEBEN FALLAR
CALL pAltaSocio('20202020R', 'b@x.com', '622000002', 'Eva', 'Sanz', 'Oro');

CALL pAltaSocio('30303030S', 'c@x.com', '622000003', 'Eva', 'Sanz', 'Diamante');
*/

-- ==================
-- TRAMITAR SOLICITUD
-- ==================

DELIMITER // 
CREATE OR REPLACE PROCEDURE pTramitarSolicitud(
	IN p_solicitudCambioPlanId INT,
	IN p_estado ENUM ('Aprobada', 'Rechazada')
)
BEGIN
	DECLARE v_socioId INT;
	DECLARE v_plan VARCHAR(10);
	DECLARE v_estadoActual VARCHAR(10);
	
	-- MANEJO DE ERRORES
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	
	-- EMPIEZA LA TRANSACCION
	START TRANSACTION;
	
	SELECT socioId, plan, estado INTO v_socioId, v_plan, v_estadoActual
	FROM solicitudesCambioPlan
	WHERE solicitudCambioPlanId = p_solicitudCambioPlanId
	FOR UPDATE;
	
	-- COMPROBACIONES
	IF v_estadoActual IS NULL THEN 
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'La solicitud indicada no existe';
	END IF;
	
	IF v_estadoActual <> 'Pendiente' THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'La solicitud ya esta tramitada';
	END IF;
	
	-- TRAMITAR SOLICITUD
	UPDATE solicitudesCambioPlan 
	SET estado = p_estado 
	WHERE solicitudCambioPlanId = p_solicitudCambioPlanId;
	
	IF p_estado = 'Aprobada' THEN
		UPDATE socios
		SET plan = v_plan
		WHERE usuarioId = v_socioId;
	END IF;
	
	COMMIT;
END //
DELIMITER ;

-- ==================
-- PROGRAMAR SESION
-- ==================

DELIMITER //
CREATE OR REPLACE PROCEDURE pProgramarSesion (
	IN p_fechaHoraInicio DATETIME,
	IN p_fechaHoraFIn DATETIME,
	IN p_instalacionId INT,
	IN p_actividadId INT,
	IN p_monitorId INT
)
BEGIN
	-- MANEJO DE ERRORES
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	
	-- EMPIEZA LA TRANSACCION
	START TRANSACTION;
	
	-- PROGRAMAR SESION
	INSERT INTO sesiones (fechaHoraInicio, fechaHoraFin, instalacionId, actividadId, monitorId)
	VALUES (p_fechaHoraInicio, p_fechaHoraFin, p_instalacionId, p_actividadId, p_monitorId);
	
	COMMIT;
END //
DELIMITER ;

/* -- DEBE FUNCIONAR
CALL pProgramarSesion('2026-12-20 10:00', '2026-12-20 11:00', 4, 3, NULL);*/
/* -- DEBE FALLAR
CALL pProgramarSesion('2026-12-20 12:00', '2026-12-20 11:00', 4, 3, NULL);*/ 


-- ==================
-- FUNCIONES
-- ==================

-- Nombre y apellidos de un usuario
DELIMITER //
CREATE OR REPLACE FUNCTION fNombreCompleto(p_usuarioId INT) RETURNS VARCHAR(511)
BEGIN
	RETURN (
		SELECT CONCAT(nombre, ' ', apellidos)
		FROM usuarios
		WHERE usuarioId = p_usuarioId
	);
END //
DELIMITER ;

-- SELECT fNombreCompleto(3); -- Carmen López Vega

-- Devuelve 1 si el plan del socio incluye actividades dirigidas (Oro o Platino) y 0 si es Bronce (R.N.02)
DELIMITER //
CREATE OR REPLACE FUNCTION fPermiteActividades(p_socioId INT) RETURNS INT
BEGIN
	RETURN (
		SELECT COUNT(*)
		FROM socios
		WHERE usuarioId = p_socioId AND plan <> 'Bronce'
	);
END //
DELIMITER ;

-- SELECT fPermiteActividades(10); -- 1 (Oro)
-- SELECT fPermiteActividades(8);  -- 0 (Bronce)

-- Numero de reservas activas de una sesion (las canceladas no ocupan plaza)
DELIMITER //
CREATE OR REPLACE FUNCTION fNumReservasActivas(p_sesionId INT) RETURNS INT
BEGIN
	RETURN (
		SELECT COUNT(*)
		FROM reservas
		WHERE sesionId = p_sesionId AND estado = 'Activa'
	);
END //
DELIMITER ;

-- SELECT fNumReservasActivas(5); -- 4

-- Plazas libres de una sesion = aforo de la instalacion - reservas activas
DELIMITER //
CREATE OR REPLACE FUNCTION fPlazasLibres(p_sesionId INT) RETURNS INT
BEGIN
	DECLARE v_aforo INT;
	DECLARE v_reservas INT;

	SET v_aforo = (
		SELECT i.aforoMaximo
		FROM sesiones s
			JOIN instalaciones i ON i.instalacionId = s.instalacionId
		WHERE s.sesionId = p_sesionId
	);
	SET v_reservas = fNumReservasActivas(p_sesionId);

	RETURN v_aforo - v_reservas;
END //
DELIMITER ;

-- SELECT fPlazasLibres(5); -- 0 (pista de padel, aforo 4 y 4 reservas)
-- SELECT fPlazasLibres(3); -- 24

-- Fecha de la rutina mas reciente que un entrenador ha disenado a un socio
DELIMITER //
CREATE OR REPLACE FUNCTION fFechaUltimaRutina(p_socioId INT, p_entrenadorId INT) RETURNS DATE
BEGIN
	RETURN (
		SELECT MAX(fechaCreacion)
		FROM rutinas
		WHERE socioId = p_socioId AND entrenadorPersonalId = p_entrenadorId
	);
END //
DELIMITER ;

-- SELECT fFechaUltimaRutina(13, 6); -- 2026-11-15

