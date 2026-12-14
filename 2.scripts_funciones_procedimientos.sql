DELIMITER //

CREATE OR REPLACE FUNCTION fNumMascotas(p_clienteId INT)
RETURNS INT
BEGIN
	DECLARE num INT;
	SET num = (
		SELECT COUNT(*)
		FROM mascotas
		WHERE clienteId = p_clienteId
	);
	RETURN num;
END //

CREATE OR REPLACE FUNCTION fVeterinarioActivo(p_vetId INT)
RETURNS BOOLEAN 
BEGIN
	RETURN (SELECT activo
		FROM veterinarios
		WHERE veterinarios.id = p_vetId
	);
END//

CREATE OR REPLACE PROCEDURE sp_registrar_cliente(
    IN p_dni VARCHAR(9),
    IN p_nombre VARCHAR(100),
    IN p_apellidos VARCHAR(150),
    IN p_nombre_usuario VARCHAR(50),
    IN p_contrasena VARCHAR(255),
    IN p_telefono VARCHAR(20),
    IN p_correo_electronico VARCHAR(150),
    IN p_direccion_postal VARCHAR(255)
)

BEGIN

	DECLARE v_usuarioId INT;
	
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
   	ROLLBACK;
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error al registrar cliente premium';
   END;
	
 	START TRANSACTION;
	
   INSERT INTO Usuarios (
      dni, nombre, apellidos, nombreUsuario, contrasena, telefono, correoElectronico
   ) VALUES (
      p_dni, p_nombre, p_apellidos, p_nombre_usuario, p_contrasena, p_telefono, p_correo_electronico
   );

	SET v_usuarioId = LAST_INSERT_ID();
	
   INSERT INTO Clientes (
   	direccionPostal, usuarioId
   ) VALUES (
     p_direccion_postal, v_usuarioId
   );
   
   COMMIT;
END //

DELIMITER ;
