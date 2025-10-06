<?php
declare(strict_types=1);

// Configuración CORS
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require __DIR__ . '/../../vendor/autoload.php';

use App\Config\Env;
use App\Helpers\Response;
use App\Router\Router;
use App\Controllers\AuthController;
use App\Controllers\EventsController;
use App\Controllers\CandidatesController;
use App\Controllers\VotersController;
use App\Controllers\SitesController;
use App\Controllers\VotesController;
use App\Controllers\ResultsController;

Env::load();
Response::cors();

$router = new Router();

// Auth
$router->add('POST', '/api/auth/login', function() {
    (new AuthController())->login();
});

// Events
$router->add('GET', '/api/events', function() {
    (new EventsController())->index();
});
$router->add('GET', '/api/events/{id}', function($p) {
    (new EventsController())->show($p);
});
$router->add('POST', '/api/events', function() {
    (new EventsController())->create();
});
$router->add('PUT', '/api/events/{id}', function($p) {
    (new EventsController())->update($p);
});
$router->add('DELETE', '/api/events/{id}', function($p) {
    (new EventsController())->delete($p);
});
// Endpoint especial para agregar voto en blanco a todos los eventos
$router->add('POST', '/api/events/add-blank-votes', function() {
    (new EventsController())->addBlankVoteToAllEvents();
});

// Candidates
$router->add('GET', '/api/candidates', function() {
    (new CandidatesController())->index();
});
$router->add('POST', '/api/candidates', function() {
    (new CandidatesController())->create();
});
$router->add('PUT', '/api/candidates/{id}', function($p) {
    (new CandidatesController())->update($p);
});
$router->add('DELETE', '/api/candidates/{id}', function($p) {
    (new CandidatesController())->delete($p);
});

// Voters
$router->add('GET', '/api/voters', function() {
    (new VotersController())->index();
});
$router->add('POST', '/api/voters', function() {
    (new VotersController())->create();
});
$router->add('PUT', '/api/voters/{id}', function($p) {
    (new VotersController())->update($p);
});
$router->add('DELETE', '/api/voters/{id}', function($p) {
    (new VotersController())->delete($p);
});

// Sites
$router->add('GET', '/api/sites', function() {
    (new SitesController())->index();
});
$router->add('POST', '/api/sites', function() {
    (new SitesController())->create();
});
$router->add('PUT', '/api/sites/{id}', function($p) {
    (new SitesController())->update($p);
});
$router->add('DELETE', '/api/sites/{id}', function($p) {
    (new SitesController())->delete($p);
});

// Votes
$router->add('GET', '/api/votes', function() {
    (new VotesController())->index();
});
$router->add('POST', '/api/votes', function() {
    (new VotesController())->create();
});

// Results
$router->add('GET', '/api/results/{event_id}', function($p) {
    (new ResultsController())->totals($p);
});

$router->dispatch($_SERVER['REQUEST_METHOD'], $_SERVER['REQUEST_URI']);
