INSERT INTO Usuarios (usuarioId, dni, nombre, apellidos, nombreUsuario, contrasena, telefono, correoElectronico) VALUES
(1, '12345678A', 'Juan', 'Pérez Gómez', 'jperez', 'password123', '600111222', 'juan@email.com'),
(2, '87654321B', 'Ana', 'López Ruiz', 'alopez', 'password123', '600333444', 'ana@email.com');

INSERT INTO Clientes (usuarioId, direccionPostal) VALUES
(1, 'Calle Falsa 123, Sevilla');

INSERT INTO Veterinarios (usuarioId, horarioTrabajo, activo) VALUES
(2, 'L-V 08:00-15:00', TRUE);

INSERT INTO Mascotas (mascotaId, clienteId, numeroMicrochip, nombre, especie, raza, sexo, fechaNacimiento) VALUES
(1, 1, '985141000111222', 'Firulais', 'Canina', 'Pastor Alemán', 'MACHO', '2020-05-10');
