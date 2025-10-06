<?php
namespace App\Controllers;

use App\Helpers\Response;
use App\Middleware\AuthMiddleware;

final class EventsController extends BaseController
{
    public function index(): void
    {
        $stmt = $this->db->query('SELECT * FROM events ORDER BY id DESC');
        Response::json($stmt->fetchAll());
    }

    public function show(array $params): void
    {
        $id = (int)$params['id'];
        $stmt = $this->db->prepare('SELECT * FROM events WHERE id = ?');
        $stmt->execute([$id]);
        $row = $stmt->fetch();
        if (!$row) Response::json(['error' => 'Not found'], 404);
        Response::json($row);
    }

    public function create(): void
    {
        AuthMiddleware::requireUser();
        $in = Response::inputJSON();
        $nombre = trim($in['nombre'] ?? '');
        $inicio = trim($in['fecha_inicio'] ?? '');
        $fin    = trim($in['fecha_fin'] ?? '');
        $estado = $in['estado'] ?? 'borrador';
        if ($nombre === '' || $inicio === '' || $fin === '') {
            Response::json(['error' => 'Campos requeridos: nombre, fecha_inicio, fecha_fin'], 422);
        }
        
        // Iniciar transacción para crear evento y candidato voto en blanco
        $this->db->beginTransaction();
        
        try {
            // Crear el evento
            $stmt = $this->db->prepare('INSERT INTO events (nombre, fecha_inicio, fecha_fin, estado) VALUES (?,?,?,?)');
            $stmt->execute([$nombre, $inicio, $fin, $estado]);
            $id = (int)$this->db->lastInsertId();
            
            // Crear automáticamente el candidato "Voto en Blanco"
            $this->addBlankVoteCandidate($id);
            
            $this->db->commit();
            $this->audit('user', 0, 'create', 'events', $id);
            Response::json(['id' => $id], 201);
            
        } catch (\Exception $e) {
            $this->db->rollBack();
            Response::json(['error' => 'Error al crear evento: ' . $e->getMessage()], 500);
        }
    }

    public function update(array $params): void
    {
        AuthMiddleware::requireUser();
        $id = (int)$params['id'];
        $in = Response::inputJSON();
        $stmt = $this->db->prepare('UPDATE events SET nombre = COALESCE(?, nombre), fecha_inicio = COALESCE(?, fecha_inicio), fecha_fin = COALESCE(?, fecha_fin), estado = COALESCE(?, estado) WHERE id = ?');
        $stmt->execute([ $in['nombre'] ?? null, $in['fecha_inicio'] ?? null, $in['fecha_fin'] ?? null, $in['estado'] ?? null, $id ]);
        
        // Asegurar que el evento tenga voto en blanco después de la actualización
        $this->ensureBlankVoteExists($id);
        
        $this->audit('user', 0, 'update', 'events', $id);
        Response::json(['updated' => true]);
    }

    public function delete(array $params): void
    {
        AuthMiddleware::requireUser();
        $id = (int)$params['id'];
        $stmt = $this->db->prepare('DELETE FROM events WHERE id = ?');
        $stmt->execute([$id]);
        $this->audit('user', 0, 'delete', 'events', $id);
        Response::json(['deleted' => true]);
    }

    /**
     * Agregar candidato "Voto en Blanco" a un evento específico
     */
    private function addBlankVoteCandidate(int $eventId): void
    {
        $blankStmt = $this->db->prepare('INSERT INTO candidates (event_id, nombre, foto_url) VALUES (?, ?, ?)');
        $blankStmt->execute([$eventId, 'Voto en Blanco', null]);
    }

    /**
     * Verificar y agregar voto en blanco si no existe
     */
    private function ensureBlankVoteExists(int $eventId): void
    {
        $checkStmt = $this->db->prepare('SELECT COUNT(*) FROM candidates WHERE event_id = ? AND nombre = ?');
        $checkStmt->execute([$eventId, 'Voto en Blanco']);
        $count = $checkStmt->fetchColumn();
        
        if ($count == 0) {
            $this->addBlankVoteCandidate($eventId);
        }
    }

    /**
     * Endpoint para agregar voto en blanco a todos los eventos existentes
     */
    public function addBlankVoteToAllEvents(): void
    {
        AuthMiddleware::requireUser();
        
        try {
            $this->db->beginTransaction();
            
            // Obtener todos los eventos
            $eventsStmt = $this->db->query('SELECT id FROM events');
            $events = $eventsStmt->fetchAll();
            
            $addedCount = 0;
            foreach ($events as $event) {
                $eventId = (int)$event['id'];
                
                // Verificar si ya tiene voto en blanco
                $checkStmt = $this->db->prepare('SELECT COUNT(*) FROM candidates WHERE event_id = ? AND nombre = ?');
                $checkStmt->execute([$eventId, 'Voto en Blanco']);
                $count = $checkStmt->fetchColumn();
                
                if ($count == 0) {
                    $this->addBlankVoteCandidate($eventId);
                    $addedCount++;
                }
            }
            
            $this->db->commit();
            Response::json([
                'success' => true,
                'message' => "Voto en blanco agregado a {$addedCount} eventos",
                'events_processed' => count($events),
                'blank_votes_added' => $addedCount
            ]);
            
        } catch (\Exception $e) {
            $this->db->rollBack();
            Response::json(['error' => 'Error al agregar votos en blanco: ' . $e->getMessage()], 500);
        }
    }
}
