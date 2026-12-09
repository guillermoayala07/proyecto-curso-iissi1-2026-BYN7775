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
