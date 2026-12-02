-- Limpieza previa respetando el orden de claves ajenas
DELETE FROM Citas;
DELETE FROM Mascotas;
DELETE FROM Clientes;
DELETE FROM Veterinarios;
DELETE FROM Usuarios;

ALTER TABLE Usuarios AUTO_INCREMENT = 1;
ALTER TABLE Mascotas AUTO_INCREMENT = 1;
ALTER TABLE Citas AUTO_INCREMENT = 1;


INSERT INTO Usuarios (usuarioId, dni, nombre, apellidos, nombreUsuario, contrasena, telefono, correoElectronico) VALUES
(1, '28745123A', 'Laura', 'Gómez Serrano', 'lgomez', 'hash_pass_1', '611223344', 'laura.gomez@clinicavet.es'),
(2, '30456789B', 'Carlos', 'Mendoza Ruiz', 'cmendoza', 'hash_pass_2', '622334455', 'carlos.mendoza@clinicavet.es'),
(3, '45123987C', 'Elena', 'Navarro Gil', 'enavarro', 'hash_pass_3', '633445566', 'elena.navarro@email.com');


INSERT INTO Veterinarios (usuarioId, horarioTrabajo, activo) VALUES
(1, 'Lunes a Viernes 09:00 - 15:00', TRUE),
(2, 'Lunes a Viernes 15:00 - 20:30', TRUE),
(3, 'Baja temporal', FALSE);


INSERT INTO Clientes (usuarioId, direccionPostal) VALUES
(1, 'Avda. Reina Mercedes 42, 41012 Sevilla'),
(2, 'Calle Feria 18, 2ºB, 41003 Sevilla'),
(3, 'Avda. de la Constitución 10, 41004 Sevilla');


INSERT INTO Mascotas (mascotaId, clienteId, numeroMicrochip, nombre, especie, raza, sexo, fechaNacimiento) VALUES
(1, 1, '941000024587101', 'Toby', 'Perro', 'Labrador Retriever', 'MACHO', '2021-05-14'),
(2, 2, '941000024587102', 'Luna', 'Gato', 'Común Europeo', 'HEMBRA', '2022-09-20'),
(3, 3, NULL, 'Nube', 'Conejo', 'Belier', 'HEMBRA', '2024-01-12');


INSERT INTO Citas (veterinarioId, clienteId, mascotaId, fechaHoraProgramada, motivo, estado, observaciones, coste) VALUES
(1, 1, 1, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 2 DAY), '10:00:00'), 'REVISION', 'PENDIENTE', 'Vacunación anual y desparasitación.', 40.00),
(2, 2, 2, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 3 DAY), '16:30:00'), 'CONSULTA_GENERAL', 'CONFIRMADA', 'Revisión dermatológica.', 35.00),
(1, 3, 3, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 4 DAY), '12:00:00'), 'URGENCIA', 'ATENDIDA', 'Ingesta accidental de planta.', 75.00);
(2, 7, 6, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 6 DAY), '17:00:00'), 'CONSULTA_GENERAL', 'CONFIRMADA', NULL, 35.00);
