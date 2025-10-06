<?php
namespace App\Middleware;

use App\Helpers\Response;
use App\Helpers\JWTAuth;

final class AuthMiddleware
{
    public static function requireUser(): array
    {
        $hdr = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
        if (!str_starts_with($hdr, 'Bearer ')) {
            Response::json(['error' => 'Unauthorized'], 401);
        }
        $token = substr($hdr, 7);
        try {
            $claims = JWTAuth::verify($token);
            return $claims;
        } catch (\Throwable $e) {
            Response::json(['error' => 'Invalid token'], 401);
        }
    }
}
