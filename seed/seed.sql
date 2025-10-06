USE voting_system;

-- Usuario admin con bcrypt (admin123). Este hash se generará por seed.php si no existe.
-- Aquí dejamos un usuario con SHA-256 por compatibilidad (el backend soporta ambos).
INSERT INTO users (nombre, email, hash_password, rol) VALUES
('Administrador', 'admin@example.com', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'admin')
ON DUPLICATE KEY UPDATE email=email;

-- Sitios
INSERT INTO sites (nombre, ubicacion) VALUES
('Mesa 1', 'Dosquebradas Centro'),
('Mesa 2', 'Pereira Norte')
ON DUPLICATE KEY UPDATE nombre=VALUES(nombre), ubicacion=VALUES(ubicacion);

-- Eventos
INSERT INTO events (nombre, fecha_inicio, fecha_fin, estado) VALUES
('Elección Local', '2025-01-01 08:00:00', '2025-01-01 18:00:00', 'activo'),
('Consulta Ciudadana', '2025-02-01 08:00:00', '2025-02-01 18:00:00', 'borrador')
ON DUPLICATE KEY UPDATE nombre=VALUES(nombre);

-- Candidatos (2 por evento + voto en blanco)
INSERT INTO candidates (event_id, nombre, foto_url) VALUES
(1, 'Carlos Pérez', NULL),
(1, 'Ana Gómez',    NULL),
(1, 'Voto en Blanco', NULL),
(2, 'Luis Martínez', NULL),
(2, 'María López',   NULL),
(2, 'Voto en Blanco', NULL);

-- 20 votantes
INSERT INTO voters (document_number, nombre, activo) VALUES
('1000001', 'Votante 1', 1),
('1000002', 'Votante 2', 1),
('1000003', 'Votante 3', 1),
('1000004', 'Votante 4', 1),
('1000005', 'Votante 5', 1),
('1000006', 'Votante 6', 1),
('1000007', 'Votante 7', 1),
('1000008', 'Votante 8', 1),
('1000009', 'Votante 9', 1),
('1000010', 'Votante 10', 1),
('1000011', 'Votante 11', 1),
('1000012', 'Votante 12', 1),
('1000013', 'Votante 13', 1),
('1000014', 'Votante 14', 1),
('1000015', 'Votante 15', 1),
('1000016', 'Votante 16', 1),
('1000017', 'Votante 17', 1),
('1000018', 'Votante 18', 1),
('1000019', 'Votante 19', 1),
('1000020', 'Votante 20', 1)
ON DUPLICATE KEY UPDATE nombre=VALUES(nombre), activo=VALUES(activo);

-- Asignación 10 y 10
INSERT INTO event_voters (event_id, voter_id) VALUES
(1, 1),(1, 2),(1, 3),(1, 4),(1, 5),(1, 6),(1, 7),(1, 8),(1, 9),(1, 10),
(2, 11),(2, 12),(2, 13),(2, 14),(2, 15),(2, 16),(2, 17),(2, 18),(2, 19),(2, 20);
