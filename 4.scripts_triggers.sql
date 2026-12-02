CREATE OR REPLACE VIEW VistaAgendaVeterinarios AS
SELECT 
    c.citaId,
    c.fechaHoraProgramada,
    c.motivo,
    c.estado,
    c.coste,
    m.nombre AS nombre_mascota,
    m.especie,
    CONCAT(u_cli.nombre, ' ', u_cli.apellidos) AS nombre_cliente,
    CONCAT(u_vet.nombre, ' ', u_vet.apellidos) AS nombre_veterinario
FROM Citas c
JOIN Mascotas m ON c.mascotaId = m.mascotaId
JOIN Clientes cli ON c.clienteId = cli.usuarioId
JOIN Usuarios u_cli ON cli.usuarioId = u_cli.usuarioId
JOIN Veterinarios vet ON c.veterinarioId = vet.usuarioId
JOIN Usuarios u_vet ON vet.usuarioId = u_vet.usuarioId;

CREATE OR REPLACE VIEW VistaEstadisticasCitas AS
SELECT 
    estado,
    COUNT(*) AS total_citas,
    SUM(coste) AS recaudacion_total
FROM Citas
GROUP BY estado;
