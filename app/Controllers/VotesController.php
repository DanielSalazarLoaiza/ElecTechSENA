<?php
namespace App\Controllers;

use App\Helpers\Response;
use App\Helpers\GeoIP;
use App\Config\Env;
use PDO;

final class VotesController extends BaseController
{
    public function create(): void
    {
        $in = Response::inputJSON();
        $event_id     = (int)($in['event_id'] ?? 0);
        $document     = trim($in['document_number'] ?? '');
        $candidate_id = (int)($in['candidate_id'] ?? 0);

        // Validaciones de campos mínimos
        if ($event_id <= 0 || $document === '' || $candidate_id <= 0) {
            Response::json(['error' => 'Campos requeridos: event_id, document_number, candidate_id'], 422);
        }

        // Validar evento activo y ventana de tiempo
        $ev = $this->db->prepare('SELECT * FROM events WHERE id = ?');
        $ev->execute([$event_id]);
        $event = $ev->fetch();
        if (!$event) Response::json(['error' => 'Evento no existe'], 404);
        $now = new \DateTimeImmutable('now');
        if ($event['estado'] !== 'activo' || $now < new \DateTimeImmutable($event['fecha_inicio']) || $now > new \DateTimeImmutable($event['fecha_fin'])) {
            Response::json(['error' => 'Evento no está activo'], 409);
        }

        // Verificar que el votante exista y esté activo
        $v = $this->db->prepare('SELECT * FROM voters WHERE document_number = ? AND activo = 1 LIMIT 1');
        $v->execute([$document]);
        $voter = $v->fetch();
        if (!$voter) {
            Response::json(['error' => 'Votante no existe o inactivo'], 404);
        }

        // Si hay asignaciones específicas en event_voters para este evento, exigir pertenencia
        $countMap = $this->db->prepare('SELECT COUNT(*) AS c FROM event_voters WHERE event_id = ?');
        $countMap->execute([$event_id]);
        $c = (int)$countMap->fetch()['c'];
        if ($c > 0) {
            $chk = $this->db->prepare('SELECT 1 FROM event_voters WHERE event_id = ? AND voter_id = ?');
            $chk->execute([$event_id, (int)$voter['id']]);
            if (!$chk->fetch()) {
                Response::json(['error' => 'Votante no habilitado para este evento'], 403);
            }
        }

        // IP y ubicación
        $ip  = GeoIP::clientIp();
        $loc = GeoIP::lookup($ip);
        $ua  = $_SERVER['HTTP_USER_AGENT'] ?? 'unknown';

        try {
            $this->db->beginTransaction();
            // Insert voto (único por (event_id, voter_id))
            $ins = $this->db->prepare('INSERT INTO votes (event_id, voter_id, candidate_id, ip_address, location) VALUES (?,?,?,?,?)');
            $ins->execute([$event_id, (int)$voter['id'], $candidate_id, $ip, $loc]);

            // Auditoría
            $aud = $this->db->prepare('INSERT INTO audit_logs (actor_type, actor_id, action, entity, entity_id, ip, user_agent, location) VALUES (?,?,?,?,?,?,?,?)');
            $aud->execute(['voter', (int)$voter['id'], 'vote', 'votes', (int)$this->db->lastInsertId(), $ip, $ua, $loc]);

            $this->db->commit();
        } catch (\PDOException $e) {
            $this->db->rollBack();
            // Doble voto
            if ((int)$e->errorInfo[1] === 1062) {
                Response::json(['error' => 'El votante ya emitió su voto'], 409);
            }
            Response::json(['error' => 'Error al guardar voto', 'details' => $e->getMessage()], 500);
        }

        // Disparar broadcast al servidor WS
        $push = Env::get('PUSH_SERVER', 'http://127.0.0.1:8081/broadcast');
        $broadcast_result = self::notifyBroadcast($push, $event_id);
        
        // Log para debugging
        error_log("[VOTE] Voto registrado para evento {$event_id}, broadcast enviado: " . ($broadcast_result ? 'OK' : 'FAILED'));

        Response::json(['ok' => true]);
    }

    private static function notifyBroadcast(string $url, int $event_id): bool
    {
        // Fallback simple con cURL (para no depender de Guzzle aquí)
        $payload = json_encode(['event_id' => $event_id], JSON_UNESCAPED_UNICODE);
        $ch = curl_init($url);
        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POST => true,
            CURLOPT_HTTPHEADER => ['Content-Type: application/json'],
            CURLOPT_POSTFIELDS => $payload,
            CURLOPT_TIMEOUT => 2,
        ]);
        $result = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $error = curl_error($ch);
        curl_close($ch);
        
        // Log detallado
        error_log("[BROADCAST] URL: {$url}, Payload: {$payload}, HTTP: {$httpCode}, Result: {$result}, Error: {$error}");
        
        return $httpCode === 200;
    }

    public function index(): void
    {
        $event_id = isset($_GET['event_id']) ? (int)$_GET['event_id'] : 0;
        
        if ($event_id > 0) {
            // Obtener votos con información del votante y candidato
            $stmt = $this->db->prepare('
                SELECT v.id, v.event_id, v.voter_id, v.candidate_id, v.created_at,
                       vt.document_number, vt.nombre as voter_name,
                       c.nombre as candidate_name
                FROM votes v
                JOIN voters vt ON v.voter_id = vt.id
                JOIN candidates c ON v.candidate_id = c.id
                WHERE v.event_id = ?
                ORDER BY v.created_at DESC
            ');
            $stmt->execute([$event_id]);
            Response::json($stmt->fetchAll());
        } else {
            // Obtener todos los votos
            $stmt = $this->db->query('
                SELECT v.id, v.event_id, v.voter_id, v.candidate_id, v.created_at,
                       vt.document_number, vt.nombre as voter_name,
                       c.nombre as candidate_name
                FROM votes v
                JOIN voters vt ON v.voter_id = vt.id
                JOIN candidates c ON v.candidate_id = c.id
                ORDER BY v.created_at DESC
            ');
            Response::json($stmt->fetchAll());
        }
    }
}
