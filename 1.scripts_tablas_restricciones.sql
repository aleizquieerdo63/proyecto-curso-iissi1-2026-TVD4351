DROP TABLE IF EXISTS Citas;
DROP TABLE IF EXISTS Mascotas;
DROP TABLE IF EXISTS Veterinarios;
DROP TABLE IF EXISTS Clientes;
DROP TABLE IF EXISTS Usuarios;

CREATE TABLE Usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    dni VARCHAR(9) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(150) NOT NULL,
    nombreUsuario VARCHAR(50) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL CHECK (CHAR_LENGTH(contrasena) >= 8),
    telefono INT NOT NULL,
    correoElectronico VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE Clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    direccionPostal VARCHAR(255) NOT NULL,
    usuarioId INT NOT NULL,
    FOREIGN KEY (usuarioId) REFERENCES Usuarios(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Veterinarios (
   id INT AUTO_INCREMENT PRIMARY KEY,
   horarioTrabajo VARCHAR(100) NOT NULL,
   activo BOOLEAN NOT NULL DEFAULT TRUE,
   usuarioId INT NOT NULL,
   FOREIGN KEY (usuarioId) REFERENCES Usuarios(id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
);

CREATE TABLE Mascotas (
   id INT AUTO_INCREMENT PRIMARY KEY,
   clienteId INT NOT NULL,
   numeroMicrochip VARCHAR(50) NULL UNIQUE,
   nombre VARCHAR(100) NOT NULL,
   especie VARCHAR(100) NOT NULL,
   raza VARCHAR(100) NOT NULL,
   sexo ENUM('MACHO', 'HEMBRA') NOT NULL,
   fechaNacimiento DATE NOT NULL,
   FOREIGN KEY (clienteId) REFERENCES Clientes(id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE
);

CREATE TABLE Citas (
   id INT AUTO_INCREMENT PRIMARY KEY,
   clienteId INT NOT NULL,
   mascotaId INT NOT NULL,
   veterinarioId INT NOT NULL,
   fechaHoraProgramada DATETIME NOT NULL,
   motivo ENUM('CONSULTA_GENERAL', 'REVISION', 'URGENCIA') NOT NULL,
   estado ENUM('PENDIENTE', 'CONFIRMADA', 'ATENDIDA', 'CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
   observaciones TEXT NULL,
   coste DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (coste >= 0),
   pagada BOOLEAN NOT NULL DEFAULT FALSE,
   FOREIGN KEY (clienteId) REFERENCES Clientes(id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE,
   FOREIGN KEY (mascotaId) REFERENCES Mascotas(id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE,
   FOREIGN KEY (veterinarioId) REFERENCES Veterinarios(id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE
);
