DELIMITER //

CREATE TRIGGER t_mascotas
BEFORE INSERT ON Mascotas
FOR EACH ROW
BEGIN
    DECLARE num_mascotas INT;
    SET num_mascotas = fNumMascotas(NEW.clienteId);

    IF num_mascotas >= 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Un cliente no puede tener más de 5 mascotas registradas en la clínica.';
    END IF;
END//

CREATE TRIGGER t_citas_anulacion
BEFORE UPDATE ON Citas
FOR EACH ROW
BEGIN
    IF OLD.estado != NEW.estado AND NEW.estado = 'CANCELADA' THEN
        IF TIMESTAMPDIFF(HOUR, NOW(), OLD.fechaHoraProgramada) < 48 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se puede anular una cita con menos de 48 horas de antelación.';
        END IF;
    END IF;
END//

CREATE TRIGGER t_citas_solapadas
BEFORE INSERT ON citas
FOR EACH ROW
BEGIN
    DECLARE v_activo BOOLEAN;
    DECLARE v_solapes INT;

    IF NEW.fechaHoraProgramada <= NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-06: No se permite asignar una cita para una fecha pasada.';
    END IF;

    SELECT activo
    INTO v_activo
    FROM veterinarios
    WHERE id = NEW.veterinarioId;

    IF v_activo IS NULL OR v_activo = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La cita debe asignarse a un veterinario en activo.';
    END IF;

    SELECT COUNT(*)
    INTO v_solapes
    FROM citas
    WHERE veterinarioId = NEW.veterinarioId
      AND estado IN ('PENDIENTE', 'CONFIRMADA')
      AND ABS(TIMESTAMPDIFF(MINUTE, fechaHoraProgramada, NEW.fechaHoraProgramada)) < 30;

    IF v_solapes > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El veterinario ya tiene otra cita asignada en ese mismo tramo de fecha y hora.';
    END IF;
END//

DELIMITER ;

