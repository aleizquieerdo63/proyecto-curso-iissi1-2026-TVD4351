DELIMITER //

DROP TRIGGER IF EXISTS trg_mascotas_before_insert;
CREATE TRIGGER trg_mascotas_before_insert
BEFORE INSERT ON Mascotas
FOR EACH ROW
BEGIN
    DECLARE num_mascotas INT;
    SET num_mascotas = fNumMascotasCliente(NEW.clienteId);

    IF num_mascotas >= 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-03: Un cliente no puede tener más de 5 mascotas registradas en la clínica.';
    END IF;
END//

DROP TRIGGER IF EXISTS trg_citas_before_insert;
CREATE TRIGGER trg_citas_before_insert
BEFORE INSERT ON Citas
FOR EACH ROW
BEGIN
    DECLARE v_dueno_mascota INT;
    DECLARE v_solapamientos INT;
    DECLARE v_pendientes_pago INT;
    DECLARE v_dia_semana INT;
    DECLARE v_hora TIME;

    SELECT clienteId INTO v_dueno_mascota
    FROM Mascotas
    WHERE mascotaId = NEW.mascotaId;

    IF v_dueno_mascota IS NULL OR v_dueno_mascota <> NEW.clienteId THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: La mascota seleccionada no pertenece al cliente indicado.';
    END IF;

    IF NEW.fechaHoraProgramada <= NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-06: La fecha y hora de la cita deben ser posteriores al momento actual.';
    END IF;

    IF fVeterinarioActivo(NEW.veterinarioId) = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-02: El veterinario asignado no se encuentra activo.';
    END IF;

    SET v_dia_semana = DAYOFWEEK(NEW.fechaHoraProgramada);
    SET v_hora = TIME(NEW.fechaHoraProgramada);

    IF v_dia_semana = 1 OR v_hora < '08:00:00' OR v_hora > '20:00:00' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-02: La cita está fuera del horario comercial (L-S de 08:00 a 20:00).';
    END IF;

    SELECT COUNT(*) INTO v_solapamientos
    FROM Citas
    WHERE veterinarioId = NEW.veterinarioId
      AND estado <> 'CANCELADA'
      AND ABS(TIMESTAMPDIFF(MINUTE, fechaHoraProgramada, NEW.fechaHoraProgramada)) < 30;

    IF v_solapamientos > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-01: El veterinario ya tiene una cita asignada en ese tramo horario.';
    END IF;

    IF NEW.motivo <> 'URGENCIA' THEN
        SELECT COUNT(*) INTO v_pendientes_pago
        FROM Citas
        WHERE clienteId = NEW.clienteId
          AND estado = 'ATENDIDA'
          AND pagada = FALSE
          AND coste > 0;

        IF v_pendientes_pago > 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN-05: El cliente tiene una cita anterior pendiente de pago.';
        END IF;
    END IF;
END//

DROP TRIGGER IF EXISTS trg_citas_before_update;
CREATE TRIGGER trg_citas_before_update
BEFORE UPDATE ON Citas
FOR EACH ROW
BEGIN
    IF OLD.estado <> NEW.estado AND NEW.estado = 'CANCELADA' THEN
        IF TIMESTAMPDIFF(HOUR, NOW(), OLD.fechaHoraProgramada) < 48 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN-04: No se puede anular una cita con menos de 48 horas de antelación.';
        END IF;
    END IF;
END//

DELIMITER ;
