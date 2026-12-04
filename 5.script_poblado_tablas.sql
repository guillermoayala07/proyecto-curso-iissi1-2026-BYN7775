USE visosport;

-- ===== USUARIOS =====

INSERT INTO usuarios (dni, email, telefono, nombre, apellidos)
VALUES ('11111111A', 'laura.gomez@visosport.es', '600000001', 'Laura', 'Gómez Ruiz'),
       ('22222222B', 'javier.mora@visosport.es', '600000002', 'Javier', 'Mora Díaz'),
       ('33333333C', 'carmen.lopez@visosport.es', '600000003', 'Carmen', 'López Vega'),
       ('44444444D', 'diego.santos@visosport.es', '600000004', 'Diego', 'Santos Gil'),
       ('55555555E', 'irene.navarro@visosport.es', '600000005', 'Irene', 'Navarro Pérez'),
       ('66666666F', 'elena.vega@visosport.es', '600000006', 'Elena', 'Vega Romero'),
       ('77777777G', 'marcos.ortiz@visosport.es', '600000007', 'Marcos', 'Ortiz León'),
       ('88888888H', 'marta.diaz@gmail.com', '611000008', 'Marta', 'Díaz Fernández'),
       ('99999999J', 'pedro.ramos@gmail.com', '611000009', 'Pedro', 'Ramos Castro'),
       ('10101010K', 'lucia.martin@gmail.com', '611000010', 'Lucía', 'Martín Sanz'),
       ('12121212L', 'hugo.serrano@gmail.com', '611000011', 'Hugo', 'Serrano Blanco'),
       ('13131313M', 'sara.molina@gmail.com', '611000012', 'Sara', 'Molina Rubio'),
       ('14141414N', 'ana.torres@gmail.com', '611000013', 'Ana', 'Torres Iglesias'),
       ('15151515P', 'pablo.cano@gmail.com', '611000014', 'Pablo', 'Cano Medina'),
       ('16161616Q', 'nuria.prieto@gmail.com', '611000015', 'Nuria', 'Prieto Herrera');

-- ===== PERSONAL =====

INSERT INTO personal (usuarioId, fechaContratacion, tipo)
VALUES (1, '2019-09-01', 'Gestor'),
       (2, '2022-01-10', 'Gestor'),
       (3, '2020-03-15', 'Monitor'),
       (4, '2021-06-01', 'Monitor'),
       (5, '2024-02-20', 'Monitor'),
       (6, '2021-10-04', 'EntrenadorPersonal'),
       (7, '2023-05-08', 'EntrenadorPersonal');

-- ===== SOCIOS =====

INSERT INTO socios (usuarioId, fechaAlta, plan)
VALUES (8, '2025-01-15', 'Bronce'),
       (9, '2026-03-02', 'Bronce'),
       (10, '2024-09-20', 'Oro'),
       (11, '2025-06-11', 'Oro'),
       (12, '2026-01-07', 'Oro'),
       (13, '2023-11-30', 'Platino'),
       (14, '2024-04-18', 'Platino'),
       (15, '2025-10-02', 'Platino');

-- ===== INSTALACIONES =====

INSERT INTO instalaciones (nombre, tipo, aforoMaximo)
VALUES ('Sala de Musculación', 'SalaMusculacion', 40),
       ('Piscina', 'Piscina', 25),
       ('Piscina de Relajación', 'PiscinaRelajacion', 10),
       ('Sala Multifuncional 1', 'SalaMultifuncional', 20),
       ('Sala Multifuncional 2', 'SalaMultifuncional', 15),
       ('Pista de Pádel 1', 'PistaPadel', 4),
       ('Pista de Pádel 2', 'PistaPadel', 4),
       ('Pista de Pádel 3', 'PistaPadel', 4),
       ('Pista de Pádel 4', 'PistaPadel', 4),
       ('Sala de Cardio', 'SalaCardio', 30),
       ('Sala de Hyrox', 'SalaHyrox', 12);

-- ===== ACTIVIDADES =====

INSERT INTO actividades (nombre, descripcion, tipoInstalacion)
VALUES ('Natación', 'Clases de natación por niveles.', 'Piscina'),
       ('Aquagym', 'Ejercicio aeróbico de bajo impacto en el agua.', 'Piscina'),
       ('Yoga', 'Posturas, respiración y relajación.', 'SalaMultifuncional'),
       ('Zumba', 'Baile aeróbico con música latina.', 'SalaMultifuncional'),
       ('Clases de pádel', 'Clases dirigidas de pádel en grupos reducidos.', 'PistaPadel'),
       ('Spinning', 'Ciclismo indoor por intervalos.', 'SalaCardio'),
       ('Hyrox', 'Entrenamiento funcional de carrera y estaciones de fuerza.', 'SalaHyrox');

-- ===== SESIONES =====

-- Las sesiones 11 y 12 no tienen monitor asignado todavía
INSERT INTO sesiones (fechaHoraInicio, fechaHoraFin, instalacionId, actividadId, monitorId)
VALUES ('2026-11-23 09:00:00', '2026-11-23 10:00:00', 2, 1, 3),
       ('2026-11-25 18:00:00', '2026-11-25 19:00:00', 4, 3, 4),
       ('2026-12-14 09:00:00', '2026-12-14 10:00:00', 2, 1, 3),
       ('2026-12-14 10:00:00', '2026-12-14 11:00:00', 2, 2, 3),
       ('2026-12-14 17:00:00', '2026-12-14 18:30:00', 6, 5, 5),
       ('2026-12-14 18:00:00', '2026-12-14 19:00:00', 4, 3, 4),
       ('2026-12-14 18:00:00', '2026-12-14 19:00:00', 5, 4, 3),
       ('2026-12-15 19:00:00', '2026-12-15 20:00:00', 10, 6, 4),
       ('2026-12-16 20:00:00', '2026-12-16 21:00:00', 11, 7, 5),
       ('2026-12-17 17:00:00', '2026-12-17 18:30:00', 7, 5, 5),
       ('2026-12-18 09:00:00', '2026-12-18 10:00:00', 4, 3, NULL),
       ('2026-12-18 19:00:00', '2026-12-18 20:00:00', 10, 6, NULL);

-- ===== RESERVAS =====

-- La sesión 5 (pista de pádel, aforo 4) queda completa
-- El socio 13 cancela su reserva en la sesión 8 y vuelve a reservar
INSERT INTO reservas (fechaReserva, estado, socioId, sesionId)
VALUES ('2026-11-20', 'Activa', 10, 1),
       ('2026-11-20', 'Activa', 13, 1),
       ('2026-11-22', 'Cancelada', 11, 2),
       ('2026-11-22', 'Activa', 14, 2),
       ('2026-12-01', 'Activa', 10, 3),
       ('2026-12-01', 'Activa', 12, 4),
       ('2026-12-02', 'Activa', 10, 5),
       ('2026-12-02', 'Activa', 11, 5),
       ('2026-12-02', 'Activa', 13, 5),
       ('2026-12-03', 'Activa', 14, 5),
       ('2026-12-03', 'Activa', 15, 6),
       ('2026-12-03', 'Activa', 12, 7),
       ('2026-12-04', 'Cancelada', 13, 8),
       ('2026-12-04', 'Activa', 13, 8),
       ('2026-12-04', 'Activa', 11, 9),
       ('2026-12-04', 'Activa', 15, 10);

-- ===== RUTINAS =====

INSERT INTO rutinas (fechaCreacion, socioId, entrenadorPersonalId)
VALUES ('2026-09-20', 13, 6),
       ('2026-11-15', 13, 6),
       ('2026-10-05', 14, 7);

-- ===== EJERCICIOS =====

INSERT INTO ejercicios (nombre, numeroSeries, numeroRepeticiones, rutinaId)
VALUES ('Sentadilla', 4, 10, 1),
       ('Press de banca', 4, 8, 1),
       ('Remo con barra', 3, 12, 1),
       ('Peso muerto', 4, 6, 2),
       ('Zancadas', 3, 12, 2),
       ('Dominadas', 3, 8, 2),
       ('Plancha abdominal', 3, 30, 2),
       ('Press militar', 4, 10, 3),
       ('Prensa de piernas', 4, 12, 3);

-- ===== SOLICITUDES DE CAMBIO DE PLAN =====

INSERT INTO solicitudesCambioPlan (plan, fechaSolicitud, estado, socioId)
VALUES ('Platino', '2025-09-25', 'Aprobada', 15),
       ('Oro', '2026-11-10', 'Rechazada', 9),
       ('Platino', '2026-12-01', 'Pendiente', 12),
       ('Oro', '2026-12-03', 'Pendiente', 8);


-- ===== PRUEBAS QUE DEBEN FALLAR =====
-- (comentadas para que el script se ejecute entero)

-- DNI repetido
-- INSERT INTO usuarios (dni, email, telefono, nombre, apellidos)
-- VALUES ('11111111A', 'otro@gmail.com', '699999999', 'Otro', 'Usuario');
/* Error de SQL (1062): Duplicate entry '11111111A' for key 'dni' */

-- Email repetido
-- INSERT INTO usuarios (dni, email, telefono, nombre, apellidos)
-- VALUES ('99999999Z', 'ana.torres@gmail.com', '699999999', 'Otro', 'Usuario');
/* Error de SQL (1062): Duplicate entry 'ana.torres@gmail.com' for key 'email' */

-- Tipo de trabajador que no existe
-- INSERT INTO personal (usuarioId, fechaContratacion, tipo)
-- VALUES (8, '2026-12-01', 'Director');
/* Error de SQL (1265): Data truncated for column 'tipo' at row 1 */

-- Plan que no existe
-- UPDATE socios
-- SET plan = 'Diamante'
-- WHERE usuarioId = 8;
/* Error de SQL (1265): Data truncated for column 'plan' at row 1 */

-- Socio que no es usuario
-- INSERT INTO socios (usuarioId, fechaAlta, plan)
-- VALUES (99, '2026-12-01', 'Oro');
/* Error de SQL (1452): Cannot add or update a child row: a foreign key constraint fails */

-- Instalación con nombre repetido
-- INSERT INTO instalaciones (nombre, tipo, aforoMaximo)
-- VALUES ('Piscina', 'Piscina', 20);
/* Error de SQL (1062): Duplicate entry 'Piscina' for key 'nombre' */

-- Instalación con aforo 0
-- INSERT INTO instalaciones (nombre, tipo, aforoMaximo)
-- VALUES ('Sala Nueva', 'SalaCardio', 0);
/* Error de SQL (4025): CONSTRAINT `instalaciones.aforoMaximo` failed for `visosport`.`instalaciones` */

-- Actividad con nombre repetido
-- INSERT INTO actividades (nombre, descripcion, tipoInstalacion)
-- VALUES ('Yoga', 'Repetida', 'SalaMultifuncional');
/* Error de SQL (1062): Duplicate entry 'Yoga' for key 'nombre' */

-- Sesión que termina antes de empezar
-- INSERT INTO sesiones (fechaHoraInicio, fechaHoraFin, instalacionId, actividadId, monitorId)
-- VALUES ('2026-12-20 10:00:00', '2026-12-20 09:00:00', 4, 3, 4);
/* Error de SQL (4025): CONSTRAINT `CONSTRAINT_1` failed for `visosport`.`sesiones` */

-- Reserva con un estado que no existe
-- INSERT INTO reservas (estado, socioId, sesionId)
-- VALUES ('Pendiente', 10, 6);
/* Error de SQL (1265): Data truncated for column 'estado' at row 1 */

-- Ejercicio con 0 series
-- INSERT INTO ejercicios (nombre, numeroSeries, numeroRepeticiones, rutinaId)
-- VALUES ('Curl de bíceps', 0, 10, 1);
/* Error de SQL (4025): CONSTRAINT `ejercicios.numeroSeries` failed for `visosport`.`ejercicios` */

-- Solicitud sin plan
-- INSERT INTO solicitudesCambioPlan (plan, socioId)
-- VALUES (NULL, 8);
/* Error de SQL (1048): Column 'plan' cannot be null */

-- Borrar una instalación que tiene sesiones
-- DELETE FROM instalaciones
-- WHERE instalacionId = 2;
/* Error de SQL (1451): Cannot delete or update a parent row: a foreign key constraint fails */

-- Borrar un entrenador que tiene rutinas
-- DELETE FROM personal
-- WHERE usuarioId = 6;
/* Error de SQL (1451): Cannot delete or update a parent row: a foreign key constraint fails */
