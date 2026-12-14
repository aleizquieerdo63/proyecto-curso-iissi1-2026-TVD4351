-- Vista para tener los datos de la mascota y los nombres y apellidos del dueño

CREATE OR REPLACE VIEW vistaMascotaCliente AS
SELECT 
	m.id,
	m.numeroMicrochip,
	m.nombre,
	m.especie,
	m.raza,
	m.sexo,
	m.fechaNacimiento,
	usuarios.nombre AS nombreCliente,
	usuarios.apellidos
FROM mascotas m
JOIN clientes ON clientes.id = m.clienteId
JOIN usuarios ON usuarios.id = clientes.usuarioId;

-- Consulta para obtener una lista de perros ordenado de mas mayor a mas joven

SELECT 
    mascotas.id,
    mascotas.nombre,
    especie,
    raza,
    usuarios.nombre,
    usuarios.apellidos
FROM mascotas
JOIN clientes ON clientes.id = mascotas.clienteId
JOIN usuarios ON usuarios.id = clientes.usuarioId
WHERE especie = 'Perro'
ORDER BY fechaNacimiento DESC;
