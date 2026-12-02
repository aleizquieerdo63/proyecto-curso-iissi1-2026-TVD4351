DROP TABLE IF EXISTS Citas;
DROP TABLE IF EXISTS Mascotas;
DROP TABLE IF EXISTS Clientes;
DROP TABLE IF EXISTS Veterinarios;
DROP TABLE IF EXISTS Usuarios;


CREATE TABLE Usuarios (
    usuarioId         INT AUTO_INCREMENT,
    dni               VARCHAR(9)   NOT NULL,
    nombre            VARCHAR(60)  NOT NULL,
    apellidos         VARCHAR(100) NOT NULL,
    nombreUsuario     VARCHAR(40)  NOT NULL,
    contrasena        VARCHAR(255) NOT NULL,
    telefono          VARCHAR(15)  NOT NULL,
    correoElectronico VARCHAR(120) NOT NULL,

    CONSTRAINT pk_usuarios PRIMARY KEY (usuarioId),
    CONSTRAINT ak_usuarios_dni UNIQUE (dni),
    CONSTRAINT ak_usuarios_nombreUsuario UNIQUE (nombreUsuario),
    CONSTRAINT ak_usuarios_correo UNIQUE (correoElectronico),
    CONSTRAINT ck_usuarios_dni CHECK (CHAR_LENGTH(dni) = 9),
    CONSTRAINT ck_usuarios_correo CHECK (correoElectronico LIKE '%_@_%._%')
);


CREATE TABLE Veterinarios (
    usuarioId      INT,
    horarioTrabajo VARCHAR(100) NOT NULL,
    activo         BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT pk_veterinarios PRIMARY KEY (usuarioId),
    CONSTRAINT fk_veterinarios_usuario FOREIGN KEY (usuarioId)
        REFERENCES Usuarios(usuarioId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


CREATE TABLE Clientes (
    usuarioId       INT,
    direccionPostal VARCHAR(200) NOT NULL,
    activo          BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT pk_clientes PRIMARY KEY (usuarioId),
    CONSTRAINT fk_clientes_usuario FOREIGN KEY (usuarioId)
        REFERENCES Usuarios(usuarioId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


CREATE TABLE Mascotas (
    mascotaId       INT AUTO_INCREMENT,
    clienteId       INT NOT NULL,
    numeroMicrochip VARCHAR(25) NULL,
    nombre          VARCHAR(60) NOT NULL,
    especie         VARCHAR(50) NOT NULL,
    raza            VARCHAR(60) NOT NULL,
    sexo            ENUM('MACHO', 'HEMBRA') NOT NULL,
    fechaNacimiento DATE NOT NULL,
    activo          BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT pk_mascotas PRIMARY KEY (mascotaId),
    CONSTRAINT ak_mascotas_microchip UNIQUE (numeroMicrochip),
    CONSTRAINT fk_mascotas_cliente FOREIGN KEY (clienteId)
        REFERENCES Clientes(usuarioId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);


CREATE TABLE Citas (
    citaId              INT AUTO_INCREMENT,
    veterinarioId       INT NOT NULL,
    mascotaId           INT NOT NULL,
    fechaHoraProgramada DATETIME NOT NULL,
    motivo              ENUM('CONSULTA_GENERAL', 'REVISION', 'URGENCIA') NOT NULL,
    estado              ENUM('PENDIENTE', 'CONFIRMADA', 'ATENDIDA', 'CANCELADA')
                        NOT NULL DEFAULT 'PENDIENTE',
    observaciones       TEXT NULL,
    coste               DECIMAL(8, 2) NOT NULL,
    pagada              BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT pk_citas PRIMARY KEY (citaId),
    CONSTRAINT fk_citas_veterinario FOREIGN KEY (veterinarioId)
        REFERENCES Veterinarios(usuarioId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_citas_mascota FOREIGN KEY (mascotaId)
        REFERENCES Mascotas(mascotaId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT ck_citas_coste CHECK (coste >= 0)
);
CREATE INDEX ix_citas_vet_fecha ON Citas (veterinarioId, fechaHoraProgramada);
