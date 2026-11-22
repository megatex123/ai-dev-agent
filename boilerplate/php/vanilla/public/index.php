<?php

require __DIR__ . '/../vendor/autoload.php';

use App\Router;

header('Content-Type: application/json');

$router = new Router();

$router->get('/', function () {
    return json_encode(['message' => 'OK']);
});

$router->get('/health', function () {
    return json_encode(['status' => 'healthy']);
});

$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);

echo $router->dispatch($_SERVER['REQUEST_METHOD'], $path);
