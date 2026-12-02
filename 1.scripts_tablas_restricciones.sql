CREATE DATABASE IF NOT EXISTS clinica_veterinaria
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE clinica_veterinaria;

DROP TABLE IF EXISTS Citas;
DROP TABLE IF EXISTS Mascotas;
DROP TABLE IF EXISTS Veterinarios;
DROP TABLE IF EXISTS Clientes;
DROP TABLE IF EXISTS Usuarios;

CREATE TABLE Usuarios (
    usuarioId INT AUTO_INCREMENT PRIMARY KEY,
    dni VARCHAR(15) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(150) NOT NULL,
    nombreUsuario VARCHAR(50) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL CHECK (CHAR_LENGTH(contrasena) >= 8),
    telefono VARCHAR(20) NOT NULL,
    correoElectronico VARCHAR(255) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Clientes (
    usuarioId INT NOT NULL PRIMARY KEY,
    direccionPostal VARCHAR(255) NOT NULL,
    CONSTRAINT fk_clientes_usuario
        FOREIGN KEY (usuarioId) REFERENCES Usuarios(usuarioId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Veterinarios (
    usuarioId INT NOT NULL PRIMARY KEY,
    horarioTrabajo VARCHAR(100) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_veterinarios_usuario
        FOREIGN KEY (usuarioId) REFERENCES Usuarios(usuarioId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Mascotas (
    mascotaId INT AUTO_INCREMENT PRIMARY KEY,
    clienteId INT NOT NULL,
    numeroMicrochip VARCHAR(50) NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    especie VARCHAR(100) NOT NULL,
    raza VARCHAR(100) NOT NULL,
    sexo ENUM('MACHO', 'HEMBRA') NOT NULL,
    fechaNacimiento DATE NOT NULL,
    CONSTRAINT fk_mascotas_cliente
        FOREIGN KEY (clienteId) REFERENCES Clientes(usuarioId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Citas (
    citaId INT AUTO_INCREMENT PRIMARY KEY,
    clienteId INT NOT NULL,
    mascotaId INT NOT NULL,
    veterinarioId INT NOT NULL,
    fechaHoraProgramada DATETIME NOT NULL,
    motivo ENUM('CONSULTA_GENERAL', 'REVISION', 'URGENCIA') NOT NULL,
    estado ENUM('PENDIENTE', 'CONFIRMADA', 'ATENDIDA', 'CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
    observaciones TEXT NULL,
    coste DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (coste >= 0),
    pagada BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_citas_cliente
        FOREIGN KEY (clienteId) REFERENCES Clientes(usuarioId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_citas_mascota
        FOREIGN KEY (mascotaId) REFERENCES Mascotas(mascotaId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_citas_veterinario
        FOREIGN KEY (veterinarioId) REFERENCES Veterinarios(usuarioId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT uq_veterinario_fecha_hora UNIQUE (veterinarioId, fechaHoraProgramada)
) ENGINE=InnoDB;
