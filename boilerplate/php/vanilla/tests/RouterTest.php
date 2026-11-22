<?php

namespace Tests;

use App\Router;
use PHPUnit\Framework\TestCase;

class RouterTest extends TestCase
{
    public function testDispatchesRegisteredRoute(): void
    {
        $router = new Router();
        $router->get('/', fn () => json_encode(['message' => 'OK']));

        $result = $router->dispatch('GET', '/');

        $this->assertSame(['message' => 'OK'], json_decode($result, true));
    }

    public function testReturns404ForUnknownRoute(): void
    {
        $router = new Router();

        $result = $router->dispatch('GET', '/missing');

        $this->assertSame(['error' => 'Not Found'], json_decode($result, true));
    }
}
