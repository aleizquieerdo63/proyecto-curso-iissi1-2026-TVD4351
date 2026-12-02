DROP FUNCTION IF EXISTS f_num_mascotas_cliente;
DROP FUNCTION IF EXISTS f_gasto_total_cliente;
DROP PROCEDURE IF EXISTS p_registrar_cliente;
DROP PROCEDURE IF EXISTS p_registrar_veterinario;
DROP PROCEDURE IF EXISTS p_programar_cita;
DROP PROCEDURE IF EXISTS p_cancelar_cita;

DELIMITER //

  
CREATE FUNCTION f_num_mascotas_cliente(p_clienteId INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_total
    FROM Mascotas
    WHERE clienteId = p_clienteId;
    
    RETURN v_total;
END //


CREATE FUNCTION f_gasto_total_cliente(p_clienteId INT)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10, 2) DEFAULT 0.00;
    
    SELECT IFNULL(SUM(coste), 0.00) INTO v_total
    FROM Citas
    WHERE clienteId = p_clienteId
      AND estado = 'ATENDIDA';
      
    RETURN v_total;
END //


CREATE PROCEDURE p_registrar_cliente(
    IN p_dni VARCHAR(9),
    IN p_nombre VARCHAR(60),
    IN p_apellidos VARCHAR(100),
    IN p_nombreUsuario VARCHAR(40),
    IN p_contrasena VARCHAR(255),
    IN p_telefono VARCHAR(15),
    IN p_correoElectronico VARCHAR(120),
    IN p_direccionPostal VARCHAR(200)
)
BEGIN
    DECLARE v_nuevoUsuarioId INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    INSERT INTO Usuarios (dni, nombre, apellidos, nombreUsuario, contrasena, telefono, correoElectronico)
    VALUES (p_dni, p_nombre, p_apellidos, p_nombreUsuario, p_contrasena, p_telefono, p_correoElectronico);
    
    SET v_nuevoUsuarioId = LAST_INSERT_ID();
    
    INSERT INTO Clientes (usuarioId, direccionPostal)
    VALUES (v_nuevoUsuarioId, p_direccionPostal);
    
    COMMIT;
END //


CREATE PROCEDURE p_registrar_veterinario(
    IN p_dni VARCHAR(9),
    IN p_nombre VARCHAR(60),
    IN p_apellidos VARCHAR(100),
    IN p_nombreUsuario VARCHAR(40),
    IN p_contrasena VARCHAR(255),
    IN p_telefono VARCHAR(15),
    IN p_correoElectronico VARCHAR(120),
    IN p_horarioTrabajo VARCHAR(100),
    IN p_activo BOOLEAN
)
BEGIN
    DECLARE v_nuevoUsuarioId INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    INSERT INTO Usuarios (dni, nombre, apellidos, nombreUsuario, contrasena, telefono, correoElectronico)
    VALUES (p_dni, p_nombre, p_apellidos, p_nombreUsuario, p_contrasena, p_telefono, p_correoElectronico);
    
    SET v_nuevoUsuarioId = LAST_INSERT_ID();
    
    INSERT INTO Veterinarios (usuarioId, horarioTrabajo, activo)
    VALUES (v_nuevoUsuarioId, p_horarioTrabajo, IFNULL(p_activo, TRUE));
    
    COMMIT;
END //


CREATE PROCEDURE p_programar_cita(
    IN p_veterinarioId INT,
    IN p_clienteId INT,
    IN p_mascotaId INT,
    IN p_fechaHoraProgramada DATETIME,
    IN p_motivo ENUM('CONSULTA_GENERAL', 'REVISION', 'URGENCIA'),
    IN p_observaciones TEXT,
    IN p_coste DECIMAL(8, 2)
)
BEGIN
    INSERT INTO Citas (
        veterinarioId, clienteId, mascotaId, fechaHoraProgramada,
        motivo, estado, observaciones, coste
    )
    VALUES (
        p_veterinarioId, p_clienteId, p_mascotaId, p_fechaHoraProgramada,
        p_motivo, 'PENDIENTE', p_observaciones, p_coste
    );
END //


CREATE PROCEDURE p_cancelar_cita(
    IN p_citaId INT
)
BEGIN
    UPDATE Citas
    SET estado = 'CANCELADA'
    WHERE citaId = p_citaId;
END //

DELIMITER ;
