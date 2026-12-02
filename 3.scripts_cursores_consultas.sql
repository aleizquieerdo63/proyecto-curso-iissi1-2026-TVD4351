SELECT 
    c.citaId,
    c.fechaHoraProgramada,
    c.motivo,
    c.estado,
    c.coste,
    m.nombre AS nombreMascota,
    m.especie,
    CONCAT(uc.nombre, ' ', uc.apellidos) AS nombreCliente,
    CONCAT(uv.nombre, ' ', uv.apellidos) AS nombreVeterinario
FROM Citas c
JOIN Mascotas m ON c.mascotaId = m.mascotaId
JOIN Clientes cl ON c.clienteId = cl.usuarioId
JOIN Usuarios uc ON cl.usuarioId = uc.usuarioId
JOIN Veterinarios v ON c.veterinarioId = v.usuarioId
JOIN Usuarios uv ON v.usuarioId = uv.usuarioId
ORDER BY c.fechaHoraProgramada ASC;

SELECT 
    u.usuarioId,
    u.dni,
    CONCAT(u.nombre, ' ', u.apellidos) AS cliente,
    cl.direccionPostal,
    COUNT(m.mascotaId) AS totalMascotas
FROM Clientes cl
JOIN Usuarios u ON cl.usuarioId = u.usuarioId
LEFT JOIN Mascotas m ON cl.usuarioId = m.clienteId
GROUP BY u.usuarioId, u.dni, u.nombre, u.apellidos, cl.direccionPostal
ORDER BY totalMascotas DESC;

SELECT 
    u.usuarioId AS veterinarioId,
    CONCAT(u.nombre, ' ', u.apellidos) AS veterinario,
    v.horarioTrabajo,
    COUNT(c.citaId) AS citasAtendidas,
    IFNULL(SUM(c.coste), 0.00) AS ingresosGenerados
FROM Veterinarios v
JOIN Usuarios u ON v.usuarioId = u.usuarioId
LEFT JOIN Citas c ON v.usuarioId = c.veterinarioId AND c.estado = 'ATENDIDA'
WHERE v.activo = TRUE
GROUP BY u.usuarioId, u.nombre, u.apellidos, v.horarioTrabajo
ORDER BY ingresosGenerados DESC;

SELECT 
    motivo,
    COUNT(*) AS totalCitas,
    SUM(CASE WHEN estado = 'ATENDIDA' THEN 1 ELSE 0 END) AS atendidas,
    SUM(CASE WHEN estado = 'CANCELADA' THEN 1 ELSE 0 END) AS canceladas,
    ROUND(AVG(coste), 2) AS costeMedio
FROM Citas
GROUP BY motivo;

SELECT 
    m.mascotaId,
    m.nombre,
    m.especie,
    m.raza,
    CONCAT(u.nombre, ' ', u.apellidos) AS propietario
FROM Mascotas m
JOIN Usuarios u ON m.clienteId = u.usuarioId
WHERE m.mascotaId NOT IN (
    SELECT DISTINCT mascotaId FROM Citas
);


DROP PROCEDURE IF EXISTS p_cursor_confirmar_citas_proximas;
DROP PROCEDURE IF EXISTS p_cursor_resumen_mascotas_clientes;

DELIMITER //

  
CREATE PROCEDURE p_cursor_confirmar_citas_proximas()
BEGIN
    DECLARE v_fin INT DEFAULT FALSE;
    DECLARE v_citaId INT;
    DECLARE v_fecha DATETIME;
    DECLARE v_mascota VARCHAR(60);
    DECLARE v_cliente VARCHAR(160);
    
    DECLARE cur_citas CURSOR FOR
        SELECT c.citaId, c.fechaHoraProgramada, m.nombre, CONCAT(u.nombre, ' ', u.apellidos)
        FROM Citas c
        JOIN Mascotas m ON c.mascotaId = m.mascotaId
        JOIN Usuarios u ON c.clienteId = u.usuarioId
        WHERE c.estado = 'PENDIENTE'
          AND c.fechaHoraProgramada >= NOW();
          
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;
    
    DROP TEMPORARY TABLE IF EXISTS tmp_citas_confirmadas;
    CREATE TEMPORARY TABLE tmp_citas_confirmadas (
        citaId INT,
        fechaHora DATETIME,
        mascota VARCHAR(60),
        cliente VARCHAR(160),
        nuevoEstado VARCHAR(20)
    );
    
    OPEN cur_citas;
    
    bucle_citas: LOOP
        FETCH cur_citas INTO v_citaId, v_fecha, v_mascota, v_cliente;
        IF v_fin THEN
            LEAVE bucle_citas;
        END IF;
        
        UPDATE Citas
        SET estado = 'CONFIRMADA'
        WHERE citaId = v_citaId;
        
        INSERT INTO tmp_citas_confirmadas
        VALUES (v_citaId, v_fecha, v_mascota, v_cliente, 'CONFIRMADA');
    END LOOP;
    
    CLOSE cur_citas;
    
    SELECT * FROM tmp_citas_confirmadas;
    DROP TEMPORARY TABLE IF EXISTS tmp_citas_confirmadas;
END //

CREATE PROCEDURE p_cursor_resumen_mascotas_clientes()
BEGIN
    DECLARE v_fin INT DEFAULT FALSE;
    DECLARE v_clienteId INT;
    DECLARE v_nombreCliente VARCHAR(160);
    DECLARE v_listaMascotas TEXT;
    DECLARE v_numMascotas INT;
    
    DECLARE cur_clientes CURSOR FOR
        SELECT cl.usuarioId, CONCAT(u.nombre, ' ', u.apellidos)
        FROM Clientes cl
        JOIN Usuarios u ON cl.usuarioId = u.usuarioId;
        
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;
    
    DROP TEMPORARY TABLE IF EXISTS tmp_resumen_clientes;
    CREATE TEMPORARY TABLE tmp_resumen_clientes (
        clienteId INT,
        cliente VARCHAR(160),
        totalMascotas INT,
        mascotas TEXT
    );
    
    OPEN cur_clientes;
    
    bucle_clientes: LOOP
        FETCH cur_clientes INTO v_clienteId, v_nombreCliente;
        IF v_fin THEN
            LEAVE bucle_clientes;
        END IF;
        
        SELECT COUNT(*), IFNULL(GROUP_CONCAT(CONCAT(nombre, ' (', especie, ')') SEPARATOR ', '), 'Sin mascotas')
        INTO v_numMascotas, v_listaMascotas
        FROM Mascotas
        WHERE clienteId = v_clienteId;
        
        INSERT INTO tmp_resumen_clientes
        VALUES (v_clienteId, v_nombreCliente, v_numMascotas, v_listaMascotas);
    END LOOP;
    
    CLOSE cur_clientes;
    
    SELECT * FROM tmp_resumen_clientes;
    DROP TEMPORARY TABLE IF EXISTS tmp_resumen_clientes;
END //

DELIMITER ;
