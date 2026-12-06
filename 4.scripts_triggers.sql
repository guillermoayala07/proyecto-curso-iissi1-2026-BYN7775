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
CREATE OR REPLACE TRIGGER tRutinaAforo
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
	IF v_reservasActivas >= v_aforo THEN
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
CREATE OR REPLACE TRIGGER tReservasAforo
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
