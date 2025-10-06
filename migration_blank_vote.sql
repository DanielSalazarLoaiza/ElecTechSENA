-- Migración para agregar voto en blanco a todos los eventos
USE voting_system;

-- Agregar voto en blanco a todos los eventos existentes que no lo tengan
INSERT INTO candidates (event_id, nombre, foto_url)
SELECT e.id, 'Voto en Blanco', NULL
FROM events e
WHERE NOT EXISTS (
    SELECT 1 FROM candidates c 
    WHERE c.event_id = e.id AND c.nombre = 'Voto en Blanco'
);

-- Verificar que se agregaron correctamente
SELECT 
    e.id as event_id,
    e.nombre as event_name,
    COUNT(c.id) as total_candidates,
    SUM(CASE WHEN c.nombre = 'Voto en Blanco' THEN 1 ELSE 0 END) as blank_vote_count
FROM events e
LEFT JOIN candidates c ON e.id = c.event_id
GROUP BY e.id, e.nombre
ORDER BY e.id;