USE visosport;

-- =====================================================================
-- CONSULTAS (R.F.01 a R.F.10)
-- Cada consulta lleva un valor de ejemplo (socio, sesion, fecha...) que se puede cambiar.
-- Las funciones fNombreCompleto, fPermiteActividades, fNumReservasActivas,
-- fPlazasLibres y fFechaUltimaRutina estan en el script 2.
-- =====================================================================

-- R.F.01. Consultar sesiones disponibles (socio 10, plan Oro)
-- fPermiteActividades aplica R.N.02: con plan Bronce no sale ninguna fila.
-- LEFT JOIN con usuarios para que salgan tambien las sesiones sin monitor.
SELECT s.sesionId,
	a.nombre AS actividad,
	DATE(s.fechaHoraInicio) AS fecha,
	TIME(s.fechaHoraInicio) AS horaInicio,
	TIME(s.fechaHoraFin) AS horaFin,
	i.nombre AS instalacion,
	IFNULL(fNombreCompleto(s.monitorId), 'Monitor pendiente de asignar') AS monitor,
	fPlazasLibres(s.sesionId) AS plazasLibres
FROM sesiones s
	JOIN actividades a ON a.actividadId = s.actividadId
	JOIN instalaciones i ON i.instalacionId = s.instalacionId
WHERE fPermiteActividades(10) = 1
	AND s.fechaHoraInicio > NOW() -- solo sesiones futuras
ORDER BY s.fechaHoraInicio;

-- Para filtrar por actividad o fecha, anadir al WHERE:
--	AND a.nombre = 'Yoga'
--	AND DATE(s.fechaHoraInicio) = '2026-12-14'

-- R.F.02. Consultar mis reservas (socio 13)
SELECT r.reservaId,
	a.nombre AS actividad,
	DATE(s.fechaHoraInicio) AS fecha,
	TIME(s.fechaHoraInicio) AS horaInicio,
	TIME(s.fechaHoraFin) AS horaFin,
	i.nombre AS instalacion
FROM reservas r
	JOIN sesiones s ON s.sesionId = r.sesionId
	JOIN actividades a ON a.actividadId = s.actividadId
	JOIN instalaciones i ON i.instalacionId = s.instalacionId
WHERE r.socioId = 13
	AND r.estado = 'Activa' -- las canceladas no salen
ORDER BY s.fechaHoraInicio;

-- R.F.03. Ocupacion de una instalacion entre dos fechas (instalacion 4)
SELECT i.nombre AS instalacion,
	a.nombre AS actividad,
	s.fechaHoraInicio,
	s.fechaHoraFin
FROM sesiones s
	JOIN instalaciones i ON i.instalacionId = s.instalacionId
	JOIN actividades a ON a.actividadId = s.actividadId
WHERE s.instalacionId = 4
	AND DATE(s.fechaHoraInicio) BETWEEN '2026-12-14' AND '2026-12-18'
ORDER BY s.fechaHoraInicio;

-- R.F.04. Sesiones futuras sin monitor
SELECT s.sesionId,
	a.nombre AS actividad,
	i.nombre AS instalacion,
	s.fechaHoraInicio,
	s.fechaHoraFin
FROM sesiones s
	JOIN actividades a ON a.actividadId = s.actividadId
	JOIN instalaciones i ON i.instalacionId = s.instalacionId
WHERE s.monitorId IS NULL -- con NULL se usa IS NULL, no "= NULL"
	AND s.fechaHoraInicio > NOW()
ORDER BY s.fechaHoraInicio;

-- R.F.05. Socios con reserva activa en una sesion (sesion 5)
SELECT fNombreCompleto(r.socioId) AS socio,
	fNumReservasActivas(r.sesionId) AS totalAsistentes
FROM reservas r
	JOIN usuarios u ON u.usuarioId = r.socioId
WHERE r.sesionId = 5
	AND r.estado = 'Activa'
ORDER BY u.apellidos, u.nombre;

-- R.F.06. Agenda diaria de un monitor (monitor 3, dia 14/12/2026)
SELECT s.sesionId,
	a.nombre AS actividad,
	TIME(s.fechaHoraInicio) AS horaInicio,
	TIME(s.fechaHoraFin) AS horaFin,
	i.nombre AS instalacion,
	fNumReservasActivas(s.sesionId) AS sociosConReserva
FROM sesiones s
	JOIN actividades a ON a.actividadId = s.actividadId
	JOIN instalaciones i ON i.instalacionId = s.instalacionId
WHERE s.monitorId = 3
	AND DATE(s.fechaHoraInicio) = '2026-12-14'
ORDER BY s.fechaHoraInicio;

-- R.F.07. Consultar mi rutina (socio 13). La mas reciente sale primero.
SELECT ru.fechaCreacion,
	e.nombre AS ejercicio,
	e.numeroSeries,
	e.numeroRepeticiones,
	fNombreCompleto(ru.entrenadorPersonalId) AS entrenador
FROM rutinas ru
	JOIN ejercicios e ON e.rutinaId = ru.rutinaId
WHERE ru.socioId = 13
ORDER BY ru.fechaCreacion DESC, e.ejercicioId;

-- R.F.08. Socios de un entrenador con la fecha de su rutina mas reciente (entrenador 6)
-- DISTINCT para que cada socio salga una sola vez aunque tenga varias rutinas.
SELECT DISTINCT fNombreCompleto(ru.socioId) AS socio,
	fFechaUltimaRutina(ru.socioId, ru.entrenadorPersonalId) AS fechaUltimaRutina
FROM rutinas ru
WHERE ru.entrenadorPersonalId = 6;

-- R.F.09. Listado de trabajadores
-- Sin filtro:
SELECT fNombreCompleto(p.usuarioId) AS trabajador,
	p.tipo,
	u.email,
	u.telefono
FROM personal p
	JOIN usuarios u ON u.usuarioId = p.usuarioId
ORDER BY u.apellidos, u.nombre;

-- Filtrado por tipo (Gestor, Monitor o EntrenadorPersonal):
SELECT fNombreCompleto(p.usuarioId) AS trabajador,
	p.tipo,
	u.email,
	u.telefono
FROM personal p
	JOIN usuarios u ON u.usuarioId = p.usuarioId
WHERE p.tipo = 'Monitor'
ORDER BY u.apellidos, u.nombre;

-- R.F.10. Solicitudes de cambio de plan pendientes
SELECT sc.solicitudCambioPlanId,
	fNombreCompleto(sc.socioId) AS socio,
	sc.plan AS planSolicitado,
	sc.fechaSolicitud
FROM solicitudesCambioPlan sc
WHERE sc.estado = 'Pendiente'
ORDER BY sc.fechaSolicitud;
