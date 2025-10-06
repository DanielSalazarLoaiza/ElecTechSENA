<?php
namespace App\Services;

use App\Config\Database;
use App\Helpers\GeoIP;

final class AuditService
{
    public static function log(string $actorType, int $actorId, string $action, string $entity, int $entityId): void
    {
        $pdo = Database::getInstance();
        $ip  = GeoIP::clientIp();
        $ua  = $_SERVER['HTTP_USER_AGENT'] ?? 'unknown';
        $loc = \App\Helpers\GeoIP::lookup($ip);
        $stmt = $pdo->prepare('INSERT INTO audit_logs (actor_type, actor_id, action, entity, entity_id, ip, user_agent, location) VALUES (?, ?, ?, ?, ?, ?, ?, ?)');
        $stmt->execute([$actorType, $actorId, $action, $entity, $entityId, $ip, $ua, $loc]);
    }
}
