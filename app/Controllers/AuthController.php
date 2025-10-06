<?php
namespace App\Controllers;

use App\Helpers\Response;
use App\Helpers\JWTAuth;
use App\Config\Env;

final class AuthController extends BaseController
{
    public function login(): void
    {
        $in = Response::inputJSON();
        $email = trim($in['email'] ?? '');
        $password = (string)($in['password'] ?? '');
        if ($email === '' || $password === '') {
            Response::json(['error' => 'email y password requeridos'], 422);
        }
        $stmt = $this->db->prepare('SELECT id, nombre, email, hash_password, rol FROM users WHERE email = ? LIMIT 1');
        $stmt->execute([$email]);
        $row = $stmt->fetch();
        if (!$row) {
            Response::json(['error' => 'Credenciales inválidas'], 401);
        }
        $hash = $row['hash_password'];
        $ok = false;
        if (str_starts_with($hash, '$2y$')) {
            $ok = password_verify($password, $hash);
        } else {
            $ok = hash('sha256', $password) === $hash;
        }
        if (!$ok) {
            Response::json(['error' => 'Credenciales inválidas'], 401);
        }
        $token = JWTAuth::issue(['uid' => (int)$row['id'], 'name' => $row['nombre'], 'role' => $row['rol']]);
        Response::json(['token' => $token, 'user' => ['id' => (int)$row['id'], 'nombre' => $row['nombre'], 'email' => $row['email'], 'rol' => $row['rol']]]);
    }
}
