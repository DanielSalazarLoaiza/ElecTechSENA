<?php
namespace App\Helpers;

use App\Config\Env;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Exception;

final class JWTAuth
{
    public static function issue(array $payload): string
    {
        $secret = Env::get('JWT_SECRET', 'dev-secret');
        $ttl    = (int) Env::get('JWT_TTL', 86400);
        $now    = time();
        $payload = array_merge($payload, ['iat'=>$now,'exp'=>$now+$ttl]);
        return JWT::encode($payload, $secret, 'HS256');
    }

    public static function verify(string $token): array
    {
        $secret = Env::get('JWT_SECRET', 'dev-secret');
        $decoded = JWT::decode($token, new Key($secret, 'HS256'));
        return (array) $decoded;
    }
}
