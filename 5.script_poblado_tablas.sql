-- Borrar
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE `citas`;
TRUNCATE TABLE `mascotas`;
TRUNCATE TABLE `veterinarios`;
TRUNCATE TABLE `clientes`;
TRUNCATE TABLE `usuarios`;

ALTER TABLE `usuarios` AUTO_INCREMENT = 1;
ALTER TABLE `clientes` AUTO_INCREMENT = 1;
ALTER TABLE `veterinarios` AUTO_INCREMENT = 1;
ALTER TABLE `mascotas` AUTO_INCREMENT = 1;
ALTER TABLE `citas` AUTO_INCREMENT = 1;

SET FOREIGN_KEY_CHECKS = 1;

-- DATOS PARA INSERTAR
INSERT INTO Usuarios (dni, nombre, apellidos, nombreUsuario, contrasena, telefono, correoElectronico) VALUES
-- Clientes (IDs 1 a 5)
('11111111A', 'Lucía', 'Martín Gómez', 'lmartin', 'pass1234', 611111111, 'lucia.martin@email.com'),
('22222222B', 'Carlos', 'Ruiz Sánchez', 'cruiz', 'pass1234', 622222222, 'carlos.ruiz@email.com'),
('33333333C', 'Sofía', 'Díaz Navarro', 'sdiaz', 'pass1234', 633333333, 'sofia.diaz@email.com'),
('44444444D', 'Javier', 'Moreno Gil', 'jmoreno', 'pass1234', 644444444, 'javier.moreno@email.com'),
('55555555E', 'Elena', 'Torres Vega', 'etorres', 'pass1234', 655555555, 'elena.torres@email.com'),
-- Veterinarios (IDs 6 a 8)
('66666666F', 'Dr. Mateo', 'Castro León', 'mcastro', 'vet12345', 666666666, 'mateo.castro@clinica.es'),
('77777777G', 'Dra. Paula', 'Ramos Ortiz', 'pramos', 'vet12345', 677777777, 'paula.ramos@clinica.es'),
('88888888H', 'Dr. Hugo', 'Delgado Marín', 'hdelgado', 'vet12345', 688888888, 'hugo.delgado@clinica.es');

INSERT INTO Clientes (direccionPostal, usuarioId) VALUES
('Calle Betis 14, Sevilla', 1),
('Avenida de la Constitución 28, Sevilla', 2),
('Calle Sierpes 45, Sevilla', 3),
('Calle Torneo 19, Sevilla', 4),
('Avenida Eduardo Dato 62, Sevilla', 5);

INSERT INTO Veterinarios (horarioTrabajo, activo, usuarioId) VALUES
('L-V 08:00-15:00', TRUE, 6),   -- veterinarioId = 1 (Activo)
('L-V 15:00-21:00', TRUE, 7),   -- veterinarioId = 2 (Activo)
('L-J 09:00-14:00', FALSE, 8);  -- veterinarioId = 3 (Inactivo)

INSERT INTO Mascotas (clienteId, numeroMicrochip, nombre, especie, raza, sexo, fechaNacimiento) VALUES
(1, '985141001000001', 'Rocky', 'Canina', 'Golden Retriever', 'MACHO', '2021-04-12'),
(1, '985141001000002', 'Nala', 'Felina', 'Europeo Común', 'HEMBRA', '2022-09-03'),
(2, '985141001000003', 'Thor', 'Canina', 'Beagle', 'MACHO', '2020-01-25'),
(3, '985141001000004', 'Mía', 'Felina', 'Siamés', 'HEMBRA', '2023-06-18'),
(4, '985141001000005', 'Kira', 'Canina', 'Border Collie', 'HEMBRA', '2019-11-08'),
(5, '985141001000006', 'Simba', 'Felina', 'Persa', 'MACHO', '2021-07-30');


INSERT INTO Citas (
    clienteId, mascotaId, veterinarioId, fechaHoraProgramada, motivo, estado, observaciones, coste, pagada
) VALUES
-- Cliente 1: tiene una cita ATENDIDA y PAGADA (podrá volver a ser atendido sin problema)
(1, 1, 1, DATE_ADD(DATE_FORMAT(NOW(), '%Y-%m-%d 09:00:00'), INTERVAL 2 DAY), 'CONSULTA_GENERAL', 'ATENDIDA', 'Chequeo anual completado', 35.00, TRUE),
(1, 2, 2, DATE_ADD(DATE_FORMAT(NOW(), '%Y-%m-%d 16:00:00'), INTERVAL 4 DAY), 'REVISION', 'CONFIRMADA', 'Siguiente revisión', 25.00, FALSE),

-- Cliente 2: tiene una cita ATENDIDA y NO PAGADA (pagada = FALSE) -> bloqueará su próxima atención
(2, 3, 1, DATE_ADD(DATE_FORMAT(NOW(), '%Y-%m-%d 10:00:00'), INTERVAL 2 DAY), 'REVISION', 'ATENDIDA', 'Revisión de oído sin abonar', 25.00, FALSE),
(2, 3, 1, DATE_ADD(DATE_FORMAT(NOW(), '%Y-%m-%d 11:00:00'), INTERVAL 5 DAY), 'CONSULTA_GENERAL', 'CONFIRMADA', 'Nueva consulta cliente 2', 40.00, FALSE),

-- Otros clientes con citas futuras normales
(3, 4, 2, DATE_ADD(DATE_FORMAT(NOW(), '%Y-%m-%d 17:00:00'), INTERVAL 5 DAY), 'CONSULTA_GENERAL', 'PENDIENTE', 'Vacunación anual', 40.00, FALSE),
(4, 5, 1, DATE_ADD(DATE_FORMAT(NOW(), '%Y-%m-%d 09:30:00'), INTERVAL 4 DAY), 'URGENCIA', 'PENDIENTE', 'Pequeña herida en almohadilla', 55.00, FALSE);


--  RN-03:
--  El cliente 1 ya tiene 2 mascotas (Rocky y Nala). Insertamos 3 más.
INSERT INTO Mascotas (clienteId, numeroMicrochip, nombre, especie, raza, sexo, fechaNacimiento) VALUES
(1, '985141001000011', 'Bimba', 'Canina', 'Poodle', 'HEMBRA', '2022-01-15'),
(1, '985141001000012', 'Max', 'Canina', 'Boxer', 'MACHO', '2021-08-20'),
(1, '985141001000013', 'Pelusa', 'Felina', 'Angora', 'HEMBRA', '2023-02-11');

-- Esta 6.ª mascota para clienteId = 1 DEBE FALLAR:
INSERT INTO Mascotas (clienteId, numeroMicrochip, nombre, especie, raza, sexo, fechaNacimiento) VALUES
(1, '985141001000014', 'Rex Fallo', 'Canina', 'Mastín', 'MACHO', '2020-05-05');


-- DEBE FALLAR "RN-06: No se permite asignar una cita para una fecha pasada."
INSERT INTO Citas (clienteId, mascotaId, veterinarioId, fechaHoraProgramada, motivo, estado, observaciones, coste) VALUES
(2, 3, 1, DATE_SUB(NOW(), INTERVAL 3 HOUR), 'CONSULTA_GENERAL', 'PENDIENTE', 'Prueba fecha pasada', 35.00);



--    RN-02:El veterinarioId = 3 está inactivo (activo = FALSE).
--    DEBE FALLAR con: "La cita debe asignarse a un veterinario en activo."
INSERT INTO Citas (clienteId, mascotaId, veterinarioId, fechaHoraProgramada, motivo, estado, observaciones, coste) VALUES
(3, 4, 3, DATE_ADD(NOW(), INTERVAL 2 DAY), 'REVISION', 'PENDIENTE', 'Prueba veterinario inactivo', 25.00);



--    RN-01: Ya existe una cita del veterinarioId = 1 a las 09:00 dentro de 3 días
--    en estado PENDIENTE. Intentamos meter otra a las 09:20 (20 min después).
--    DEBE FALLAR con: "El veterinario ya tiene otra cita asignada en ese mismo tramo de fecha y hora."
INSERT INTO Citas (clienteId, mascotaId, veterinarioId, fechaHoraProgramada, motivo, estado, observaciones, coste) VALUES
(3, 4, 1, DATE_ADD(DATE_FORMAT(NOW(), '%Y-%m-%d 09:20:00'), INTERVAL 3 DAY), 'REVISION', 'CONFIRMADA', 'Prueba solape a los 20 min', 25.00);


--    RN-04: Creamos una cita para dentro de 18 horas (válido al insertar)
--    y luego intentamos ponerla en 'CANCELADA'.
--    El UPDATE DEBE FALLAR con:
--    "No se puede anular una cita con menos de 48 horas de antelación."
INSERT INTO Citas (clienteId, mascotaId, veterinarioId, fechaHoraProgramada, motivo, estado, observaciones, coste) VALUES
(4, 5, 2, DATE_ADD(NOW(), INTERVAL 18 HOUR), 'URGENCIA', 'PENDIENTE', 'Cita a menos de 48h', 50.00);

SET @id_cita_corta = LAST_INSERT_ID();

-- Este UPDATE DEBE FALLAR:
UPDATE Citas
SET estado = 'CANCELADA'
WHERE id = @id_cita_corta;


-- Fallo RN-02B: fuera de horario de apertura 
INSERT INTO Citas (clienteId, mascotaId, veterinarioId, fechaHoraProgramada, motivo, estado, observaciones, coste) VALUES
(1, 1, 1, DATE_ADD(DATE_FORMAT(NOW(), '%Y-%m-%d 22:30:00'), INTERVAL 2 DAY), 'CONSULTA_GENERAL', 'PENDIENTE', 'Fallo fuera de horario de apertura', 35.00);


-- RN-05: CASO A (VÁLIDO): Cliente 1 tiene su cita anterior PAGADA (TRUE).
-- Pasar su nueva cita a 'ATENDIDA' DEBE FUNCIONAR.
UPDATE Citas
SET estado = 'ATENDIDA'
WHERE clienteId = 1 AND estado = 'CONFIRMADA';

-- CASO B (FALLO): Cliente 2 tiene una cita anterior ATENDIDA
-- con pagada = FALSE. Al intentar pasar su nueva cita a'ATENDIDA' DEBE FALLAR con:"RN-05: El cliente tiene una cita anterior atendida pendiente de pago."
UPDATE Citas
SET estado = 'ATENDIDA'
WHERE clienteId = 2 AND estado = 'CONFIRMADA';
