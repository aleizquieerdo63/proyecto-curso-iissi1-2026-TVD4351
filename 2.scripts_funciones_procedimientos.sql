DELIMITER $$

DROP FUNCTION IF EXISTS fn_dentro_horario_apertura$$
CREATE FUNCTION fn_dentro_horario_apertura(p_fecha DATETIME)
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    RETURN WEEKDAY(p_fecha) <= 4
       AND TIME(p_fecha) >= '09:00:00'
       AND TIME(p_fecha) <= '19:30:00';
END$$

DROP FUNCTION IF EXISTS fn_num_mascotas_activas$$
CREATE FUNCTION fn_num_mascotas_activas(p_clienteId INT)
RETURNS INT
READS SQL DATA
BEGIN
    RETURN (SELECT COUNT(*) FROM Mascotas
            WHERE clienteId = p_clienteId AND activo = TRUE);
END$$

DROP FUNCTION IF EXISTS fn_importe_pendiente$$
CREATE FUNCTION fn_importe_pendiente(p_clienteId INT)
RETURNS DECIMAL(10, 2)
READS SQL DATA
BEGIN
    RETURN IFNULL((SELECT SUM(c.coste)
                   FROM Citas c
                   JOIN Mascotas m ON m.mascotaId = c.mascotaId
                   WHERE m.clienteId = p_clienteId
                     AND c.estado = 'ATENDIDA'
                     AND c.pagada = FALSE), 0);
END$$

DROP FUNCTION IF EXISTS fn_tiene_deuda$$
CREATE FUNCTION fn_tiene_deuda(p_clienteId INT)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    RETURN EXISTS (SELECT 1
                   FROM Citas c
                   JOIN Mascotas m ON m.mascotaId = c.mascotaId
                   WHERE m.clienteId = p_clienteId
                     AND c.estado = 'ATENDIDA'
                     AND c.pagada = FALSE
                     AND c.coste > 0);
END$$


DROP PROCEDURE IF EXISTS p_validar_cita$$
CREATE PROCEDURE p_validar_cita(
    IN p_citaId        INT,          -- 0 si es una cita nueva
    IN p_veterinarioId INT,
    IN p_mascotaId     INT,
    IN p_fecha         DATETIME,
    IN p_motivo        VARCHAR(20),
    IN p_estado        VARCHAR(20)
)
BEGIN
    DECLARE v_solapadas INT DEFAULT 0;
    DECLARE v_activo    BOOLEAN;
    DECLARE v_clienteId INT;

    IF p_estado <> 'CANCELADA' THEN
        SELECT COUNT(*) INTO v_solapadas
        FROM Citas
        WHERE veterinarioId = p_veterinarioId
          AND citaId <> p_citaId
          AND estado <> 'CANCELADA'
          AND ABS(TIMESTAMPDIFF(MINUTE, fechaHoraProgramada, p_fecha)) < 30;

        IF v_solapadas > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN-01: el veterinario ya tiene una cita en ese tramo horario';
        END IF;
    END IF;

    IF p_estado IN ('PENDIENTE', 'CONFIRMADA') THEN
        IF p_fecha <= NOW() THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN-06: la cita debe programarse en una fecha y hora futuras';
        END IF;

        SET v_activo = (SELECT activo FROM Veterinarios WHERE usuarioId = p_veterinarioId);
        IF v_activo IS NULL OR v_activo = FALSE THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN-02: el veterinario no existe o está dado de baja';
        END IF;

        IF NOT fn_dentro_horario_apertura(p_fecha) THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN-02: la cita está fuera del horario de apertura de la clínica';
        END IF;

        SET v_clienteId = (SELECT clienteId FROM Mascotas
                           WHERE mascotaId = p_mascotaId AND activo = TRUE);
        IF v_clienteId IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'La mascota no existe o está dada de baja';
        END IF;

        SET v_activo = (SELECT activo FROM Clientes WHERE usuarioId = v_clienteId);
        IF v_activo = FALSE THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'El cliente está dado de baja';
        END IF;

        -- RN-05: cita anterior sin pagar (salvo urgencias)
        IF p_motivo <> 'URGENCIA' AND fn_tiene_deuda(v_clienteId) THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN-05: el cliente tiene una cita anterior sin pagar';
        END IF;
    END IF;
END$$



DROP PROCEDURE IF EXISTS p_registrar_cita$$
CREATE PROCEDURE p_registrar_cita(
    IN  p_mascotaId     INT,
    IN  p_veterinarioId INT,
    IN  p_fecha         DATETIME,
    IN  p_motivo        VARCHAR(20),
    IN  p_coste         DECIMAL(8, 2),
    IN  p_observaciones TEXT,
    OUT p_citaId        INT
)
BEGIN
    INSERT INTO Citas (veterinarioId, mascotaId, fechaHoraProgramada,
                       motivo, observaciones, coste)
    VALUES (p_veterinarioId, p_mascotaId, p_fecha,
            p_motivo, p_observaciones, p_coste);
    SET p_citaId = LAST_INSERT_ID();
END$$

DROP PROCEDURE IF EXISTS p_cambiar_estado_cita$$
CREATE PROCEDURE p_cambiar_estado_cita(
    IN p_citaId INT,
    IN p_estado VARCHAR(20)
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Citas WHERE citaId = p_citaId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cita no existe';
    END IF;
    UPDATE Citas SET estado = p_estado WHERE citaId = p_citaId;
END$$

DROP PROCEDURE IF EXISTS p_pagar_cita$$
CREATE PROCEDURE p_pagar_cita(IN p_citaId INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Citas WHERE citaId = p_citaId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cita no existe';
    END IF;
    UPDATE Citas SET pagada = TRUE WHERE citaId = p_citaId;
END$$

DROP PROCEDURE IF EXISTS p_baja_cliente$$
CREATE PROCEDURE p_baja_cliente(IN p_clienteId INT)
BEGIN
    UPDATE Clientes SET activo = FALSE WHERE usuarioId = p_clienteId;
    UPDATE Mascotas SET activo = FALSE WHERE clienteId = p_clienteId;
END$$

DROP PROCEDURE IF EXISTS p_baja_mascota$$
CREATE PROCEDURE p_baja_mascota(IN p_mascotaId INT)
BEGIN
    UPDATE Mascotas SET activo = FALSE WHERE mascotaId = p_mascotaId;
END$$

DROP PROCEDURE IF EXISTS p_baja_veterinario$$
CREATE PROCEDURE p_baja_veterinario(IN p_veterinarioId INT)
BEGIN
    UPDATE Veterinarios SET activo = FALSE WHERE usuarioId = p_veterinarioId;
END$$

DELIMITER ;
