DELIMITER //

CREATE TRIGGER t_mascotas
BEFORE INSERT ON Mascotas
FOR EACH ROW
BEGIN
    DECLARE num_mascotas INT;
    SET num_mascotas = fNumMascotas(NEW.clienteId);

    IF num_mascotas >= 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-03: Un cliente no puede tener más de 5 mascotas registradas en la clínica.';
    END IF;
END//

CREATE TRIGGER t_citas_anulacion
BEFORE UPDATE ON Citas
FOR EACH ROW
BEGIN
    IF OLD.estado != NEW.estado AND NEW.estado = 'CANCELADA' THEN
        IF TIMESTAMPDIFF(HOUR, NOW(), OLD.fechaHoraProgramada) < 48 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN-04: No se puede anular una cita con menos de 48 horas de antelación.';
        END IF;
    END IF;
END//
DELIMITER ;
