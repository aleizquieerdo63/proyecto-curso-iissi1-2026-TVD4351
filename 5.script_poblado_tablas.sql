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
(1, 1, 1, '2026-11-02 9:00:00', 'CONSULTA_GENERAL', 'ATENDIDA', 'Chequeo anual completado', 35.00, TRUE),
(1, 2, 2, '2026-12-19 10:30:00', 'REVISION', 'CONFIRMADA', 'Siguiente revisión', 25.00, FALSE),
(2, 3, 1,'2026-12-10 '18:30:00', 'REVISION', 'ATENDIDA', 'Revisión de oído sin abonar', 25.00, FALSE),
(2, 3, 1, '2026-12-18 11:00:00', 'CONSULTA_GENERAL', 'CONFIRMADA', 'Nueva consulta cliente 2', 40.00, FALSE),
(3, 4, 2, '2026-12-20 17:00:00', 'CONSULTA_GENERAL', 'PENDIENTE', 'Vacunación anual', 40.00, FALSE),
(4, 5, 1, '2026-12-26 12:45:00', 'URGENCIA', 'PENDIENTE', 'Pequeña herida en almohadilla', 55.00, FALSE);


