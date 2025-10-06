<?php
namespace App\Router;

final class Router
{
    private array $routes = [];

    public function add(string $method, string $path, callable $handler): void
    {
        $this->routes[] = [$method, $path, $handler];
    }

    public function dispatch(string $method, string $uri): void
    {
        $path = parse_url($uri, PHP_URL_PATH) ?? '/';
        foreach ($this->routes as [$m, $p, $h]) {
            $params = [];
            $regex = preg_replace('#\{([a-zA-Z_][a-zA-Z0-9_]*)\}#', '(?P<$1>[^/]+)', $p);
            $regex = '#^' . $regex . '$#';
            if (strcasecmp($m, $method) === 0 && preg_match($regex, $path, $mch)) {
                foreach ($mch as $k => $v) {
                    if (!is_int($k)) $params[$k] = $v;
                }
                echo $h($params) ?? '';
                return;
            }
        }
        http_response_code(404);
        header('Content-Type: application/json');
        echo json_encode(['error' => 'Not found']);
    }
}
