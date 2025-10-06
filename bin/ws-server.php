<?php
declare(strict_types=1);

require __DIR__ . '/../vendor/autoload.php';

use Ratchet\MessageComponentInterface;
use Ratchet\ConnectionInterface;
use Ratchet\Http\HttpServer;
use Ratchet\WebSocket\WsServer;
use Ratchet\Server\IoServer;
use React\EventLoop\Loop;
use React\Socket\SocketServer as ReactSocket;
use React\Http\HttpServer as ReactHttp;
use Psr\Http\Message\ServerRequestInterface;
use App\Config\Database;

// --- Componente WS ---
class VoteBroadcast implements MessageComponentInterface
{
    /** @var \SplObjectStorage */
    private $clients;
    /** @var array<int,int> connectionEventMap */
    private $connEvent = [];

    public function __construct()
    {
        $this->clients = new \SplObjectStorage();
        echo "[WS] Iniciado en ws://localhost:8080\n";
    }

    public function onOpen(ConnectionInterface $conn): void
    {
        // Suscripción por ?event_id=
        $query = [];
        parse_str($conn->httpRequest->getUri()->getQuery(), $query);
        $event_id = (int)($query['event_id'] ?? 0);
        $conn->event_id = $event_id;
        $this->clients->attach($conn);
        $this->connEvent[$conn->resourceId] = $event_id;
        echo "[WS] Conexion #{$conn->resourceId} suscrita a event {$event_id}\n";
    }

    public function onMessage(ConnectionInterface $from, $msg): void
    {
        // No manejamos mensajes entrantes; solo broadcast desde HTTP push
    }

    public function onClose(ConnectionInterface $conn): void
    {
        $this->clients->detach($conn);
        unset($this->connEvent[$conn->resourceId]);
        echo "[WS] Conexion #{$conn->resourceId} cerrada\n";
    }

    public function onError(ConnectionInterface $conn, \Exception $e): void
    {
        echo "[WS] Error: {$e->getMessage()}\n";
        $conn->close();
    }

    public function broadcastTotals(int $event_id): void
    {
        $pdo = Database::getInstance();
        $stmt = $pdo->prepare('SELECT candidate_id, COUNT(*) AS votes FROM votes WHERE event_id = ? GROUP BY candidate_id ORDER BY candidate_id');
        $stmt->execute([$event_id]);
        $totals = $stmt->fetchAll();

        $payload = json_encode(['event_id' => $event_id, 'totals' => $totals], JSON_UNESCAPED_UNICODE);
        foreach ($this->clients as $client) {
            if ((int)$client->event_id === $event_id) {
                $client->send($payload);
            }
        }
        echo "[WS] Broadcast event {$event_id}: {$payload}\n";
    }
}

$loop = Loop::get();

// Servidor WS en :8080
$ws = new VoteBroadcast();
$socket = new ReactSocket('0.0.0.0:8080', [], $loop);
$server = new IoServer(new HttpServer(new WsServer($ws)), $socket, $loop);

// Servidor HTTP interno para gatillar broadcasts (POST /broadcast {event_id})
$http = new ReactHttp(function (ServerRequestInterface $request) use ($ws) {
    $path = $request->getUri()->getPath();
    if ($request->getMethod() === 'POST' && $path === '/broadcast') {
        $data = json_decode((string)$request->getBody(), true);
        $event_id = (int)($data['event_id'] ?? 0);
        if ($event_id <= 0) {
            return new React\Http\Message\Response(400, ['Content-Type' => 'application/json'], json_encode(['error' => 'event_id requerido']));
        }
        $ws->broadcastTotals($event_id);
        return new React\Http\Message\Response(200, ['Content-Type' => 'application/json'], json_encode(['ok' => true]));
    }
    return new React\Http\Message\Response(404, ['Content-Type' => 'application/json'], json_encode(['error' => 'Not found']));
});
$httpSock = new ReactSocket('127.0.0.1:8081', [], $loop);
$http->listen($httpSock);
echo "[WS] HTTP push en http://127.0.0.1:8081/broadcast\n";

$loop->run();
