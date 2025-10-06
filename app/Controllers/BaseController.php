<?php
namespace App\Controllers;

use App\Config\Database;
use App\Services\AuditService;

abstract class BaseController
{
    protected \PDO $db;

    public function __construct()
    {
        $this->db = Database::getInstance();
    }

    protected function audit(string $actorType, int $actorId, string $action, string $entity, int $entityId): void
    {
        AuditService::log($actorType, $actorId, $action, $entity, $entityId);
    }
}
