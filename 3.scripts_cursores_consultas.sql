-- NO SE PORQUE ME SALEN TABLAS VACÍAS
-- ===== CONSULTA 1 =====

SELECT
    s.sesionId,
    a.nombre AS actividad,
    s.fechaHoraInicio,
    s.fechaHoraFin,
    i.nombre AS instalacion,

    CASE
        WHEN s.monitorId IS NULL
        THEN 'Monitor pendiente de asignar'
        ELSE CONCAT(u.nombre, ' ', u.apellidos)
    END AS monitor,

    i.aforoMaximo - COUNT(r.reservaId) AS plazasLibres

FROM socios so

JOIN sesiones s
    ON so.usuarioId = s.monitorId  

JOIN actividades a
    ON s.actividadId = a.actividadId

JOIN instalaciones i
    ON s.instalacionId = i.instalacionId

LEFT JOIN personal p
    ON s.monitorId = p.usuarioId

LEFT JOIN usuarios u
    ON p.usuarioId = u.usuarioId

LEFT JOIN reservas r
    ON s.sesionId = r.sesionId
    AND r.estado = 'Activa'

-- ===== ESTO LO PODRIAMOS HACER CON FUNCIONES =====
--WHERE
--    so.usuarioId = 11
--    AND so.plan IN ('Oro', 'Platino')
--   AND s.fechaHoraInicio > CURRENT_TIMESTAMP

GROUP BY
    s.sesionId,
    a.nombre,
    s.fechaHoraInicio,
    s.fechaHoraFin,
    i.nombre,
    i.aforoMaximo,
    s.monitorId,
    u.nombre,
    u.apellidos

ORDER BY s.fechaHoraInicio;
-- ===== CONSULTA 2 =====
SELECT
    r.reservaId,
    s.fechaHoraInicio,
    s.fechaHoraFin,
    i.nombre AS instalacion
FROM reservas r
JOIN sesiones s
    ON r.sesionId = s.sesionId
JOIN instalaciones i
    ON s.instalacionId = i.instalacionId
WHERE r.socioId = 5
    AND r.estado = 'Activa'
ORDER BY
    s.fechaHoraInicio;
-- ===== CONSULTA 3 =====
-- REVISAR PRUEBAS DE ACEPTACIÓN HAY UNA QUE NO SE SI LA CUMPLE 
SELECT
    s.sesionId,
    a.nombre AS actividad,
    s.fechaHoraInicio,
    s.fechaHoraFin
FROM sesiones s
JOIN actividades a
    ON s.actividadId = a.actividadId
WHERE s.instalacionId = 2
    AND s.fechaHoraInicio >= '2026-12-08 00:00:00'
    AND s.fechaHoraInicio < '2026-12-11 00:00:00'
ORDER BY
    s.fechaHoraInicio;
-- ===== CONSULTA 4 =====
SELECT
    s.sesionId,
    a.nombre AS actividad,
    s.fechaHoraInicio,
    s.fechaHoraFin,
    i.nombre AS instalacion
FROM sesiones s
JOIN actividades a
    ON s.actividadId = a.actividadId
JOIN instalaciones i
    ON s.instalacionId = i.instalacionId
WHERE s.monitorId IS NULL
    AND s.fechaHoraInicio > CURRENT_TIMESTAMP
ORDER BY
    s.fechaHoraInicio;
-- ===== CONSULTA 5 =====
SELECT
    u.nombre,
    u.apellidos,
    COUNT(r.reservaId) AS totalAsistentes
FROM reservas r
JOIN socios so
    ON r.socioId = so.usuarioId
JOIN usuarios u

    ON so.usuarioId = u.usuarioId
WHERE r.sesionId = 2
    AND r.estado = 'Activa'
GROUP BY u.usuarioId, u.nombre, u.apellidos;

-- ===== CONSULTA 6 =====
-- Mismo problema con las variables
SELECT
    s.sesionId,
    s.fechaHoraInicio,
    s.fechaHoraFin,
    i.nombre AS instalacion,
    COUNT(DISTINCT r.socioId) AS totalSocios
FROM sesiones s
JOIN instalaciones i ON s.instalacionId = i.instalacionId
LEFT JOIN reservas r ON s.sesionId = r.sesionId
    AND r.estado = 'Activa'
WHERE
    s.monitorId = 5
    AND s.fechaHoraInicio >= '2026-12-10 00:00:00'
    AND s.fechaHoraInicio < '2026-12-11 00:00:00'
GROUP BY
    s.sesionId,
    s.fechaHoraInicio,
    s.fechaHoraFin,
    i.nombre
ORDER BY s.fechaHoraInicio;

-- ===== CONSULTA 7 =====
-- Mismo problema con las variables
SELECT
    e.nombre AS ejercicio,
    e.numeroSeries,
    e.numeroRepeticiones
FROM socios s
JOIN rutinas r ON s.usuarioId = r.socioId
JOIN ejercicios e ON r.rutinaId = e.rutinaId
JOIN personal p ON r.entrenadorPersonalId = p.usuarioId
JOIN usuarios u ON p.usuarioId = u.usuarioId
JOIN (
        SELECT rutinaId
        FROM rutinas
        WHERE socioId=14
        ORDER BY fechaCreacion DESC
        LIMIT 1
    ) rutina_mas_reciente ON rutina_mas_reciente.rutinaId = r.rutinaId
    
ORDER BY  r.fechaCreacion DESC
