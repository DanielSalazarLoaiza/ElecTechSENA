<?php
namespace App\Controllers;

use App\Helpers\Response;
use App\Middleware\AuthMiddleware;

final class CandidatesController extends BaseController
{
    public function index(): void
    {
        $event_id = isset($_GET['event_id']) ? (int)$_GET['event_id'] : 0;
        if ($event_id > 0) {
            $stmt = $this->db->prepare('SELECT * FROM candidates WHERE event_id = ? ORDER BY id ASC');
            $stmt->execute([$event_id]);
            Response::json($stmt->fetchAll());
        } else {
            $stmt = $this->db->query('SELECT * FROM candidates ORDER BY id DESC');
            Response::json($stmt->fetchAll());
        }
    }

    public function create(): void
    {
        AuthMiddleware::requireUser();
        $in = Response::inputJSON();
        $event_id = (int)($in['event_id'] ?? 0);
        $nombre   = trim($in['nombre'] ?? '');
        $foto_url = trim($in['foto_url'] ?? '');
        if ($event_id <= 0 || $nombre === '') {
            Response::json(['error' => 'Campos requeridos: event_id, nombre'], 422);
        }
        $stmt = $this->db->prepare('INSERT INTO candidates (event_id, nombre, foto_url) VALUES (?,?,?)');
        $stmt->execute([$event_id, $nombre, $foto_url ?: null]);
        $id = (int)$this->db->lastInsertId();
        $this->audit('user', 0, 'create', 'candidates', $id);
        Response::json(['id' => $id], 201);
    }

    public function update(array $params): void
    {
        AuthMiddleware::requireUser();
        $id = (int)$params['id'];
        $in = Response::inputJSON();
        // Permitimos actualizar nombre, foto_url y event_id
        $event_id = isset($in['event_id']) ? (int)$in['event_id'] : null;
        if ($event_id !== null) {
            // Validar que el evento exista
            $chk = $this->db->prepare('SELECT 1 FROM events WHERE id=?');
            $chk->execute([$event_id]);
            if (!$chk->fetch()) {
                Response::json(['error' => 'event_id no válido'], 422);
            }
        }
        $stmt = $this->db->prepare('UPDATE candidates SET nombre = COALESCE(?, nombre), foto_url = COALESCE(?, foto_url), event_id = COALESCE(?, event_id) WHERE id = ?');
        $stmt->execute([$in['nombre'] ?? null, $in['foto_url'] ?? null, $event_id, $id]);
        $this->audit('user', 0, 'update', 'candidates', $id);
        Response::json(['updated' => true]);
    }

    public function delete(array $params): void
    {
        AuthMiddleware::requireUser();
        $id = (int)$params['id'];
        $stmt = $this->db->prepare('DELETE FROM candidates WHERE id = ?');
        $stmt->execute([$id]);
        $this->audit('user', 0, 'delete', 'candidates', $id);
        Response::json(['deleted' => true]);
    }
}
