<?php
namespace App\Config;

final class Env
{
    public static function load(string $path = null): void
    {
        $path = $path ?? dirname(__DIR__, 2) . '/.env';
        if (!is_file($path)) return;
        foreach (file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
            if (str_starts_with(trim($line), '#')) continue;
            [$k, $v] = array_pad(explode('=', $line, 2), 2, '');
            $k = trim($k);
            $v = trim($v);
            if ($k !== '' && getenv($k) === false) {
                putenv("{$k}={$v}");
                $_ENV[$k] = $v;
                $_SERVER[$k] = $v;
            }
        }
    }

    public static function get(string $key, $default = null)
    {
        $val = getenv($key);
        return $val === false ? $default : $val;
    }
}
