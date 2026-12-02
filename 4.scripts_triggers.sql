DROP TRIGGER IF EXISTS trg_mascotas_bi_rn03;
DROP TRIGGER IF EXISTS trg_citas_bi_validaciones;
DROP TRIGGER IF EXISTS trg_citas_bu_validaciones;

DELIMITER //


-- Trigger 1: Control de máximo de mascotas por cliente (RN-03)
-- RN-03: Un cliente puede tener como máximo 5 mascotas registradas.

CREATE TRIGGER trg_mascotas_bi_rn03
BEFORE INSERT ON Mascotas
FOR EACH ROW
BEGIN
    DECLARE v_totalMascotas INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_totalMascotas
    FROM Mascotas
    WHERE clienteId = NEW.clienteId;
    
    IF v_totalMascotas >= 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error RN-03: El cliente ya tiene el máximo permitido de 5 mascotas registradas.';
    END IF;
END //


-- Trigger 2: Validaciones en la creación de Citas (RN-01, RN-02, RN-05, RN-06)
CREATE TRIGGER trg_citas_bi_validaciones
BEFORE INSERT ON Citas
FOR EACH ROW
BEGIN
    DECLARE v_vetActivo BOOLEAN DEFAULT FALSE;
    DECLARE v_solapamientos INT DEFAULT 0;
    DECLARE v_citasSinPagar INT DEFAULT 0;
    DECLARE v_duenoMascota INT DEFAULT NULL;
    
    -- Validación de coherencia: la mascota debe pertenecer al cliente que solicita la cita
    SELECT clienteId INTO v_duenoMascota
    FROM Mascotas
    WHERE mascotaId = NEW.mascotaId;
    
    IF v_duenoMascota IS NULL OR v_duenoMascota <> NEW.clienteId THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error de integridad: La mascota indicada no pertenece al cliente que solicita la cita.';
    END IF;

    -- RN-06: Fecha futura (la fecha de la cita no puede ser anterior a la actual)
    IF NEW.fechaHoraProgramada < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error RN-06: La fecha y hora de la cita no puede ser anterior a la actual.';
    END IF;
    
    -- RN-02: Veterinario válido (debe estar activo y dentro del horario de apertura: 09:00 a 20:30)
    SELECT activo INTO v_vetActivo
    FROM Veterinarios
    WHERE usuarioId = NEW.veterinarioId;
    
    IF v_vetActivo IS NULL OR v_vetActivo = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error RN-02: El veterinario asignado no está activo en la clínica.';
    END IF;
    
    IF TIME(NEW.fechaHoraProgramada) < '09:00:00' OR TIME(NEW.fechaHoraProgramada) > '20:30:00' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error RN-02: La cita está fuera del horario de apertura de la clínica (09:00 - 20:30).';
    END IF;
    
    -- RN-01: No solapamiento (tramos horarios de 30 minutos para un mismo veterinario)
    SELECT COUNT(*) INTO v_solapamientos
    FROM Citas
    WHERE veterinarioId = NEW.veterinarioId
      AND estado <> 'CANCELADA'
      AND ABS(TIMESTAMPDIFF(MINUTE, fechaHoraProgramada, NEW.fechaHoraProgramada)) < 30;
      
    IF v_solapamientos > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error RN-01: El veterinario ya tiene otra cita asignada en ese mismo tramo horario.';
    END IF;
    
    -- RN-05: Pago de cita anterior (excepto urgencias)
    IF NEW.motivo <> 'URGENCIA' THEN
        SELECT COUNT(*) INTO v_citasSinPagar
        FROM Citas
        WHERE clienteId = NEW.clienteId
          AND estado IN ('PENDIENTE', 'CONFIRMADA');
          
        IF v_citasSinPagar > 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-05: El cliente tiene una cita anterior pendiente de abono/finalización (solo se permiten urgencias).';
        END IF;
    END IF;
END //


-- Trigger 3: Validaciones en la actualización de Citas (RN-01, RN-02, RN-04, RN-06)
CREATE TRIGGER trg_citas_bu_validaciones
BEFORE UPDATE ON Citas
FOR EACH ROW
BEGIN
    DECLARE v_vetActivo BOOLEAN DEFAULT FALSE;
    DECLARE v_solapamientos INT DEFAULT 0;
    
    -- RN-04: Anulación con antelación mínima de 48 horas
    IF NEW.estado = 'CANCELADA' AND OLD.estado <> 'CANCELADA' THEN
        IF TIMESTAMPDIFF(HOUR, NOW(), OLD.fechaHoraProgramada) < 48 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-04: Una cita solo puede cancelarse con una antelación mínima de 48 horas.';
        END IF;
    END IF;
    
    -- Si se modifica la fecha/hora o el veterinario, revalidar RN-06, RN-02 y RN-01
    IF NEW.fechaHoraProgramada <> OLD.fechaHoraProgramada OR NEW.veterinarioId <> OLD.veterinarioId THEN
        -- RN-06: Nueva fecha futura
        IF NEW.fechaHoraProgramada < NOW() THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-06: La nueva fecha y hora de la cita no puede ser anterior a la actual.';
        END IF;
        
        -- RN-02: Veterinario activo y horario de apertura
        SELECT activo INTO v_vetActivo
        FROM Veterinarios
        WHERE usuarioId = NEW.veterinarioId;
        
        IF v_vetActivo IS NULL OR v_vetActivo = FALSE THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-02: El veterinario asignado no está activo.';
        END IF;
        
        IF TIME(NEW.fechaHoraProgramada) < '09:00:00' OR TIME(NEW.fechaHoraProgramada) > '20:30:00' THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-02: La cita está fuera del horario de apertura de la clínica (09:00 - 20:30).';
        END IF;
        
        -- RN-01: No solapamiento (excluyendo la propia cita que se actualiza)
        SELECT COUNT(*) INTO v_solapamientos
        FROM Citas
        WHERE veterinarioId = NEW.veterinarioId
          AND citaId <> OLD.citaId
          AND estado <> 'CANCELADA'
          AND ABS(TIMESTAMPDIFF(MINUTE, fechaHoraProgramada, NEW.fechaHoraProgramada)) < 30;
          
        IF v_solapamientos > 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-01: El veterinario ya tiene otra cita asignada en ese tramo horario.';
        END IF;
    END IF;
END //

DELIMITER ;
