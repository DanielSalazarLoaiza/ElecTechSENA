<?php
declare(strict_types=1);

require __DIR__ . '/../vendor/autoload.php';

use App\Config\Env;
use App\Config\Database;

Env::load();

$pdo = Database::getInstance();

$email = 'admin@example.com';
$name  = 'Administrador';
$pass  = 'admin123';
$hash  = password_hash($pass, PASSWORD_BCRYPT);
$rol   = 'admin';

$stmt = $pdo->prepare('SELECT id, hash_password FROM users WHERE email = ?');
$stmt->execute([$email]);
$row = $stmt->fetch(PDO::FETCH_ASSOC);

if ($row) {
    // actualizar a bcrypt si era sha256 u otro
    $current = $row['hash_password'];
    if (strpos($current, '$2y$') !== 0) {
        $u = $pdo->prepare('UPDATE users SET hash_password = ? WHERE email = ?');
        $u->execute([$hash, $email]);
        echo "Usuario admin actualizado a bcrypt.\n";
    } else {
        echo "Usuario admin ya en bcrypt.\n";
    }
} else {
    $ins = $pdo->prepare('INSERT INTO users (nombre, email, hash_password, rol) VALUES (?, ?, ?, ?)');
    $ins->execute([$name, $email, $hash, $rol]);
    echo "Usuario admin creado.\n";
}

echo "Listo.\n";
