-- ==============================
-- COMPROBAR PLAN RESERVA (RN 02)
-- ==============================

DELIMITER //
CREATE OR REPLACE TRIGGER tReservasPlan
BEFORE INSERT OR UPDATE ON reservas
FOR EACH ROW
BEGIN
	DECLARE v_plan VARCHAR(10);
	
	-- OBTENER EL PLAN DEL SOCIO
	SELECT s.plan INTO v_plan
	FROM socios s
	WHERE s.usuarioId = NEW.socioId;
	
	-- HAY QUE COMPROBAR EL ESTADO POR SI ES UN UPDATE
	IF NEW.estado = 'Activa' AND v_plan = 'Bronce' THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'R.N.02: el plan bronce no incluye actividades dirigidas';
	END IF;
END //
DELIMITER ;

/* -- DEBE FALLAR
CALL pReservarPlaza(8, 3); */

-- ==============================
-- COMPROBAR ASIGNACION RUTINAS (RN 06)
-- ==============================

DELIMITER //
CREATE OR REPLACE TRIGGER tAsignacionRutina
BEFORE INSERT OR UPDATE ON rutinas 
FOR EACH ROW
BEGIN
	DECLARE v_plan VARCHAR(10);
	
	-- OBTENER PLAN SOCIO
	SELECT s.plan INTO v_plan
	FROM socios s
	WHERE s.usuarioId = NEW.socioId;
	
	-- COMPROBAR QUE SEA PLATINO
	IF v_plan <> 'Platino' THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'R.N.06: No se puede asignar una rutina a un socio no platino';
	END IF;
END //
DELIMITER ;

-- ==============================
-- COMPROBAR AFORO (RN 01)
-- ==============================

DELIMITER //
CREATE OR REPLACE TRIGGER tReservasAforo
BEFORE INSERT OR UPDATE ON reservas
FOR EACH ROW
BEGIN
	DECLARE v_reservasActivas INT;
	DECLARE v_aforo INT;
	
	-- OBTENER RESERVAS ACTIVAS
	SELECT COUNT(r.reservaId) INTO v_reservasActivas
		FROM reservas r
		WHERE r.sesionId = NEW.sesionId AND r.estado = 'Activa';
		
	SELECT i.aforoMaximo INTO v_aforo
		FROM sesiones s
			JOIN instalaciones i ON i.instalacionId = s.instalacionId
		WHERE s.sesionId = NEW.sesionId;
		
	-- COMPROBAR AFORO
	IF v_reservasActivas >= v_aforo AND NEW.estado = 'Activa' THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'R.N.01: El aforo esta completo';
	END IF;
END // 
DELIMITER ;

/*-- DEBE FALLAR
CALL pReservarPlaza(12, 5);*/

-- ==============================
-- COMPROBAR CANCELACION CON MENOS DE DOS HORAS DE ANTELACION (RN 05)
-- ==============================

DELIMITER // 
CREATE OR REPLACE TRIGGER tReservasCancelacion
BEFORE UPDATE ON reservas
FOR EACH ROW 
BEGIN
	DECLARE v_fechaHoraInicio DATETIME;
	
	IF OLD.estado = 'Activa' AND NEW.estado = 'Cancelada' THEN
		-- OBTENER HORA INICIO SESION
		SELECT s.fechaHoraInicio INTO v_fechaHoraInicio
			FROM sesiones s
			WHERE s.sesionId = NEW.sesionId;
		
		-- COMOPROBAR QUE NO HAYA PASADO LA HORA
		IF TIMESTAMPDIFF(MINUTE, NOW(), v_fechaHoraInicio) < 120 THEN
				SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'R.N.05: La cancelacion de una reserva debe hacerse con más de dos horas de anteación';
		END IF;
	END IF;
END //
DELIMITER ;

UPDATE reservas SET estado = 'Cancelada' WHERE reservaId = 5;
/*-- DEBE FALLAR
UPDATE reservas SET estado = 'Cancelada' WHERE reservaId = 1;*/


-- ==============================
-- COMPROBAR SESIONES SOLAPADAS (RN 03)
-- ==============================

DELIMITER //
CREATE OR REPLACE TRIGGER tSesionesSolapadas
BEFORE INSERT OR UPDATE ON sesiones
FOR EACH ROW
BEGIN
	DECLARE v_solapadas INT;
	
	SELECT COUNT(s.sesionId) INTO v_solapadas
	FROM sesiones s
	WHERE s.instalacionId = NEW.instalacionId 
		AND s.sesionId <> NEW.sesionId -- EXCLUIRSE A SI MISMA POR SI ES UN UPDATE
		AND s.fechaHoraInicio < NEW.fechaHoraFin
		AND NEW.fechaHoraInicio < s.fechaHoraFin;
		
	IF v_solapadas > 0 THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'R.N.03: No puedes fijar la franja horaria de una sesión en la franja horaria de otra sesión';
	END IF;
END //
DELIMITER ;

/*-- DEBE FALLAR
INSERT INTO sesiones (fechaHoraInicio, fechaHoraFin, instalacionId, actividadId)
VALUES ('2026-12-14 18:15', '2026-12-14 18:45', 4, 3);*/

-- ==============================
-- COMPROBAR DOS RESERVAS ACTIVAS DE UN SOCIO (RI 07)
-- ==============================

DELIMITER //
CREATE OR REPLACE TRIGGER tSesionReservasDuplicada
BEFORE INSERT OR UPDATE ON reservas
FOR EACH ROW
BEGIN
	DECLARE v_reservasActivasSocio INT;
	
	SELECT COUNT(socioId) INTO v_reservasActivasSocio
	FROM reservas  
	WHERE socioId = NEW.socioId 
		AND estado = 'Activa'
		AND sesionId = NEW.sesionId 
		AND reservaId <> NEW.reservaId; -- HAY QUE EXCLUIRSE A SI MISMA PO SI ES UN UPDATE
	
	-- SI ES UN UPDATE LA RESERVA PODRIA NO SER ACTIVA SINO UNA CANCELACION, EN ESE CASO SI SE PUEDE HACER UPDATE
	IF NEW.estado = 'Activa' AND v_reservasActivasSocio >= 1 THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'R.I.07: Un socio no puede tener dos reservas activas en la misma sesion';
	END IF;
END //
DELIMITER ;

-- COMPROBAR QUE LA CANCELACION SIGUE FUNCIONANDO
UPDATE reservas SET estado = 'Cancelada' WHERE reservaId = 5;

/* -- DEBE FALLAR
INSERT INTO reservas (socioId, sesionId) VALUES (10, 3);
UPDATE reservas SET estado = 'Activa' WHERE reservaId = 5; */

-- ==============================
-- COMPROBAR UN MONITOR SOLAPADO EN DOS SESIONES (RN 04)
-- ==============================

DELIMITER // 
CREATE OR REPLACE TRIGGER tMonitorSolapado
BEFORE INSERT OR UPDATE ON sesiones
FOR EACH ROW
BEGIN
	DECLARE v_sesionesSolapadas INT;
	
	SELECT COUNT(sesionId) INTO v_sesionesSolapadas
	FROM sesiones 
	WHERE sesionId <> NEW.sesionId -- EXCLUIRSE A SI MISMO POR SI ES UN UPDATE
		AND monitorId IS NOT NULL -- SI LA SESION TIENE UN MONITOR
		AND monitorId = NEW.monitorId -- Y ESTE MONITOR ES EL QUE ESTAMOS ASIGNANDO
		AND fechaHoraInicio < NEW.fechaHoraFin -- COMPROBAMOS LA SOLAPACION
		AND NEW.fechaHoraInicio < fechaHoraFin;
		
	IF v_sesionesSolapadas > 0 THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'R.N 04: Un monitor no puede estar asignado en dos sesiones que se solapen';
	END IF;
END // 
DELIMITER ;

/* -- DEBE FALLAR
INSERT INTO sesiones (fechaHoraInicio, fechaHoraFin, instalacionId, actividadId, monitorId)
VALUES ('2026-12-14 18:30', '2026-12-14 19:30', 8, 3, 4);*/

UPDATE sesiones SET monitorId = 4 WHERE sesionId = 7;   -- falla: la sesión 7 se solapa con la 6 que ya tiene el monitor 4
UPDATE sesiones SET monitorId = 3 WHERE sesionId = 11;  -- correcta: asignar monitor a una sesión sin monitor
