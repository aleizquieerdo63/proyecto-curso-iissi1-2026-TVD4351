DELIMITER $$

    
DROP PROCEDURE IF EXISTS p_listado_deudores$$
CREATE PROCEDURE p_listado_deudores()
BEGIN
    DECLARE v_fin       INT DEFAULT 0;
    DECLARE v_clienteId INT;
    DECLARE v_nombre    VARCHAR(200);
    DECLARE v_telefono  VARCHAR(15);
    DECLARE v_deuda     DECIMAL(10, 2);

    DECLARE cur_deudores CURSOR FOR
        SELECT u.usuarioId, CONCAT(u.nombre, ' ', u.apellidos), u.telefono,
               SUM(c.coste)
        FROM Citas c
        JOIN Mascotas m ON m.mascotaId = c.mascotaId
        JOIN Usuarios u ON u.usuarioId = m.clienteId
        WHERE c.estado = 'ATENDIDA' AND c.pagada = FALSE
        GROUP BY u.usuarioId, u.nombre, u.apellidos, u.telefono;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;

    DROP TEMPORARY TABLE IF EXISTS tmp_deudores;
    CREATE TEMPORARY TABLE tmp_deudores (
        clienteId INT,
        cliente   VARCHAR(200),
        telefono  VARCHAR(15),
        deuda     DECIMAL(10, 2),
        nivel     VARCHAR(10)
    );

    OPEN cur_deudores;
    bucle: LOOP
        FETCH cur_deudores INTO v_clienteId, v_nombre, v_telefono, v_deuda;
        IF v_fin = 1 THEN
            LEAVE bucle;
        END IF;
        INSERT INTO tmp_deudores
        VALUES (v_clienteId, v_nombre, v_telefono, v_deuda,
                IF(v_deuda >= 100, 'ALTO', 'NORMAL'));
    END LOOP bucle;
    CLOSE cur_deudores;

    SELECT * FROM tmp_deudores ORDER BY deuda DESC;
    DROP TEMPORARY TABLE tmp_deudores;
END$$


DROP PROCEDURE IF EXISTS p_recordatorios_citas$$
CREATE PROCEDURE p_recordatorios_citas()
BEGIN
    DECLARE v_fin      INT DEFAULT 0;
    DECLARE v_citaId   INT;
    DECLARE v_fecha    DATETIME;
    DECLARE v_estado   VARCHAR(20);
    DECLARE v_cliente  VARCHAR(200);
    DECLARE v_telefono VARCHAR(15);
    DECLARE v_mascota  VARCHAR(60);
    DECLARE v_vet      VARCHAR(160);

    DECLARE cur_citas CURSOR FOR
        SELECT c.citaId, c.fechaHoraProgramada, c.estado,
               CONCAT(uc.nombre, ' ', uc.apellidos), uc.telefono,
               m.nombre, CONCAT(uv.nombre, ' ', uv.apellidos)
        FROM Citas c
        JOIN Mascotas m  ON m.mascotaId = c.mascotaId
        JOIN Usuarios uc ON uc.usuarioId = m.clienteId
        JOIN Usuarios uv ON uv.usuarioId = c.veterinarioId
        WHERE c.estado IN ('PENDIENTE', 'CONFIRMADA')
          AND c.fechaHoraProgramada BETWEEN NOW() AND DATE_ADD(NOW(), INTERVAL 72 HOUR)
        ORDER BY c.fechaHoraProgramada;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;

    DROP TEMPORARY TABLE IF EXISTS tmp_recordatorios;
    CREATE TEMPORARY TABLE tmp_recordatorios (
        citaId   INT,
        telefono VARCHAR(15),
        accion   VARCHAR(40),
        mensaje  VARCHAR(300)
    );

    OPEN cur_citas;
    bucle: LOOP
        FETCH cur_citas INTO v_citaId, v_fecha, v_estado,
                             v_cliente, v_telefono, v_mascota, v_vet;
        IF v_fin = 1 THEN
            LEAVE bucle;
        END IF;
        INSERT INTO tmp_recordatorios
        VALUES (v_citaId, v_telefono,
                IF(v_estado = 'PENDIENTE' AND TIMESTAMPDIFF(HOUR, NOW(), v_fecha) <= 48,
                   'LLAMAR YA: CONFIRMAR O ANULAR', 'RECORDATORIO'),
                CONCAT('Hola ', v_cliente, ', le recordamos la cita de ', v_mascota,
                       ' el ', DATE_FORMAT(v_fecha, '%d/%m/%Y a las %H:%i'),
                       ' con ', v_vet, '.'));
    END LOOP bucle;
    CLOSE cur_citas;

    SELECT * FROM tmp_recordatorios;
    DROP TEMPORARY TABLE tmp_recordatorios;
END$$

DELIMITER ;



SELECT u.usuarioId, u.dni, CONCAT(u.nombre, ' ', u.apellidos) AS cliente,
       u.telefono, u.correoElectronico, c.direccionPostal, c.activo
FROM Clientes c
JOIN Usuarios u ON u.usuarioId = c.usuarioId
ORDER BY u.apellidos, u.nombre;

SELECT m.mascotaId, m.numeroMicrochip, m.nombre AS mascota, m.especie, m.raza,
       CONCAT(u.nombre, ' ', u.apellidos) AS dueno, m.activo
FROM Mascotas m
JOIN Usuarios u ON u.usuarioId = m.clienteId
ORDER BY m.nombre;

SELECT c.citaId, c.fechaHoraProgramada, c.motivo, c.estado,
       m.nombre AS mascota,
       CONCAT(uc.nombre, ' ', uc.apellidos) AS cliente,
       CONCAT(uv.nombre, ' ', uv.apellidos) AS veterinario
FROM Citas c
JOIN Mascotas m  ON m.mascotaId = c.mascotaId
JOIN Usuarios uc ON uc.usuarioId = m.clienteId
JOIN Usuarios uv ON uv.usuarioId = c.veterinarioId
WHERE c.estado <> 'CANCELADA' AND c.fechaHoraProgramada >= NOW()
ORDER BY c.fechaHoraProgramada;

SELECT u.usuarioId, u.dni, CONCAT(u.nombre, ' ', u.apellidos) AS usuario,
       u.nombreUsuario,
       CASE WHEN v.usuarioId IS NOT NULL THEN 'VETERINARIO'
            WHEN c.usuarioId IS NOT NULL THEN 'CLIENTE'
            ELSE 'SIN ROL' END AS rol,
       COALESCE(v.activo, c.activo) AS activo
FROM Usuarios u
LEFT JOIN Veterinarios v ON v.usuarioId = u.usuarioId
LEFT JOIN Clientes c     ON c.usuarioId = u.usuarioId
ORDER BY rol, u.apellidos;

SELECT CONCAT(u.nombre, ' ', u.apellidos) AS veterinario,
       COUNT(*) AS citas_atendidas,
       SUM(c.coste) AS facturado,
       SUM(CASE WHEN c.pagada THEN c.coste ELSE 0 END) AS cobrado
FROM Citas c
JOIN Usuarios u ON u.usuarioId = c.veterinarioId
WHERE c.estado = 'ATENDIDA'
GROUP BY u.usuarioId, u.nombre, u.apellidos;

SELECT CONCAT(u.nombre, ' ', u.apellidos) AS cliente,
       fn_num_mascotas_activas(u.usuarioId) AS mascotas_activas
FROM Clientes c
JOIN Usuarios u ON u.usuarioId = c.usuarioId
ORDER BY mascotas_activas DESC;

SELECT CONCAT(u.nombre, ' ', u.apellidos) AS cliente
FROM Clientes c
JOIN Usuarios u ON u.usuarioId = c.usuarioId
WHERE NOT EXISTS (SELECT 1
                  FROM Mascotas m
                  JOIN Citas ci ON ci.mascotaId = m.mascotaId
                  WHERE m.clienteId = c.usuarioId);

CALL p_listado_deudores();
CALL p_recordatorios_citas();
