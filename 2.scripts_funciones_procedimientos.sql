DELIMITER //

CREATE OR REPLACE FUNCTION fNumMascotasCliente(p_clienteId INT) RETURNS INT
BEGIN
    RETURN (
        SELECT COUNT(*)
        FROM Mascotas
        WHERE clienteId = p_clienteId
    );
END//

CREATE OR REPLACE FUNCTION fVeterinarioActivo(p_vetId INT) RETURNS BOOLEAN
BEGIN
    DECLARE v_activo BOOLEAN;
    SELECT activo INTO v_activo
    FROM Veterinarios
    WHERE usuarioId = p_vetId;
    
    RETURN IFNULL(v_activo, FALSE);
END//

CREATE OR REPLACE PROCEDURE pRegistrarCliente(
    IN p_dni VARCHAR(15),
    IN p_nombre VARCHAR(100),
    IN p_apellidos VARCHAR(150),
    IN p_nombreUsuario VARCHAR(50),
    IN p_contrasena VARCHAR(255),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(255),
    IN p_direccionPostal VARCHAR(255)
)
BEGIN
    DECLARE v_usuarioId INT;
    
    INSERT INTO Usuarios (dni, nombre, apellidos, nombreUsuario, contrasena, telefono, correoElectronico)
    VALUES (p_dni, p_nombre, p_apellidos, p_nombreUsuario, p_contrasena, p_telefono, p_correo);
    
    SET v_usuarioId = LAST_INSERT_ID();
    
    INSERT INTO Clientes (usuarioId, direccionPostal)
    VALUES (v_usuarioId, p_direccionPostal);
END//

CREATE OR REPLACE PROCEDURE pActualizarEstadoCita(IN p_citaId INT, IN p_nuevoEstado VARCHAR(20))
BEGIN
    DECLARE citaActual ROW TYPE OF Citas;
    
    SELECT * INTO citaActual
    FROM Citas
    WHERE citaId = p_citaId;
    
    IF citaActual.citaId IS NOT NULL THEN
        UPDATE Citas
        SET estado = p_nuevoEstado
        WHERE citaId = p_citaId;
    END IF;
END//

DELIMITER ;
