INSERT INTO Usuarios (dni, nombre, apellidos, nombreUsuario, contrasena, telefono, correoElectronico) VALUES
('12345678A', 'Juan', 'Pérez Gómez', 'jperez', 'password123', '600111222', 'juan@email.com'),
('87654321B', 'Ana', 'López Ruiz', 'alopez', 'password123', '600333444', 'ana@email.com');

INSERT INTO Clientes (direccionPostal, usuarioId) VALUES
('Calle Nueva 123, Sevilla', 1);

INSERT INTO Veterinarios (horarioTrabajo, activo, usuarioId) VALUES
('L-V 08:00-15:00', TRUE, 2);

INSERT INTO Mascotas (clienteId, numeroMicrochip, nombre, especie, raza, sexo, fechaNacimiento) VALUES
(1, '985141000111222', 'Firulais', 'Canina', 'Pastor Alemán', 'MACHO', '2020-05-10');
