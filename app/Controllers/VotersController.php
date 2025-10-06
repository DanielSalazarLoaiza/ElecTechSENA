<?php
namespace App\Controllers;

use App\Helpers\Response;
use App\Middleware\AuthMiddleware;

final class VotersController extends BaseController
{
    public function index(): void
    {
        // Listar votantes junto con sus eventos asignados (como lista de IDs separada por comas)
        $stmt = $this->db->query(
            'SELECT v.id, v.document_number, v.nombre, v.activo, v.created_at, 
                    GROUP_CONCAT(ev.event_id) AS events
             FROM voters v
             LEFT JOIN event_voters ev ON v.id = ev.voter_id
             GROUP BY v.id
             ORDER BY v.id ASC'
        );
        Response::json($stmt->fetchAll());
    }

    public function create(): void
    {
        AuthMiddleware::requireUser();
        $in = Response::inputJSON();
        $doc   = trim($in['document_number'] ?? '');
        $name  = trim($in['nombre'] ?? '');
        $act   = isset($in['activo']) ? (int)$in['activo'] : 1;
        $eventId = isset($in['event_id']) ? (int)$in['event_id'] : 0;
        if ($doc === '' || $name === '') {
            Response::json(['error' => 'Campos requeridos: document_number, nombre'], 422);
        }
        // Validar event_id si se provee
        if ($eventId > 0) {
            $chk = $this->db->prepare('SELECT 1 FROM events WHERE id = ?');
            $chk->execute([$eventId]);
            if (!$chk->fetch()) {
                Response::json(['error' => 'event_id no válido'], 422);
            }
        }
        // Insertar votante (sin site_id)
        $stmt = $this->db->prepare('INSERT INTO voters (document_number, nombre, activo) VALUES (?,?,?)');
        $stmt->execute([$doc, $name, $act]);
        $id = (int)$this->db->lastInsertId();
        // Asignar votante a evento si corresponde
        if ($eventId > 0) {
            $map = $this->db->prepare('INSERT INTO event_voters (event_id, voter_id) VALUES (?,?)');
            $map->execute([$eventId, $id]);
        }
        $this->audit('user', 0, 'create', 'voters', $id);
        Response::json(['id' => $id], 201);
    }

    public function update(array $params): void
    {
        AuthMiddleware::requireUser();
        $id = (int)$params['id'];
        $in = Response::inputJSON();
        $eventId = isset($in['event_id']) ? (int)$in['event_id'] : 0;
        // Validar event_id si viene en el payload
        if ($eventId > 0) {
            $chk = $this->db->prepare('SELECT 1 FROM events WHERE id=?');
            $chk->execute([$eventId]);
            if (!$chk->fetch()) {
                Response::json(['error' => 'event_id no válido'], 422);
            }
        }
        // Actualizar datos básicos del votante
        $stmt = $this->db->prepare('UPDATE voters SET document_number = COALESCE(?, document_number), nombre = COALESCE(?, nombre), activo = COALESCE(?, activo) WHERE id = ?');
        $stmt->execute([
            $in['document_number'] ?? null,
            $in['nombre'] ?? null,
            $in['activo'] ?? null,
            $id
        ]);
        // Si el payload incluye event_id, actualizar asignaciones
        if (array_key_exists('event_id', $in)) {
            // Eliminar mapeos existentes
            $del = $this->db->prepare('DELETE FROM event_voters WHERE voter_id = ?');
            $del->execute([$id]);
            if ($eventId > 0) {
                $ins = $this->db->prepare('INSERT INTO event_voters (event_id, voter_id) VALUES (?,?)');
                $ins->execute([$eventId, $id]);
            }
        }
        $this->audit('user', 0, 'update', 'voters', $id);
        Response::json(['updated' => true]);
    }

    public function delete(array $params): void
    {
        AuthMiddleware::requireUser();
        $id = (int)$params['id'];
        $stmt = $this->db->prepare('DELETE FROM voters WHERE id = ?');
        $stmt->execute([$id]);
        $this->audit('user', 0, 'delete', 'voters', $id);
        Response::json(['deleted' => true]);
    }
}
