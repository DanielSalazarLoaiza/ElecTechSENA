<?php
namespace App\Controllers;

use App\Helpers\Response;
use App\Middleware\AuthMiddleware;

final class SitesController extends BaseController
{
    public function index(): void
    {
        $stmt = $this->db->query('SELECT * FROM sites ORDER BY id ASC');
        Response::json($stmt->fetchAll());
    }

    public function create(): void
    {
        AuthMiddleware::requireUser();
        $in = Response::inputJSON();
        $nombre = trim($in['nombre'] ?? '');
        $ubic   = trim($in['ubicacion'] ?? '');
        if ($nombre === '' || $ubic === '') {
            Response::json(['error' => 'Campos requeridos: nombre, ubicacion'], 422);
        }
        $stmt = $this->db->prepare('INSERT INTO sites (nombre, ubicacion) VALUES (?,?)');
        $stmt->execute([$nombre, $ubic]);
        $id = (int)$this->db->lastInsertId();
        $this->audit('user', 0, 'create', 'sites', $id);
        Response::json(['id' => $id], 201);
    }

    public function update(array $params): void
    {
        AuthMiddleware::requireUser();
        $id = (int)$params['id'];
        $in = Response::inputJSON();
        $stmt = $this->db->prepare('UPDATE sites SET nombre = COALESCE(?, nombre), ubicacion = COALESCE(?, ubicacion) WHERE id = ?');
        $stmt->execute([$in['nombre'] ?? null, $in['ubicacion'] ?? null, $id]);
        $this->audit('user', 0, 'update', 'sites', $id);
        Response::json(['updated' => true]);
    }

    public function delete(array $params): void
    {
        AuthMiddleware::requireUser();
        $id = (int)$params['id'];
        $stmt = $this->db->prepare('DELETE FROM sites WHERE id = ?');
        $stmt->execute([$id]);
        $this->audit('user', 0, 'delete', 'sites', $id);
        Response::json(['deleted' => true]);
    }
}
