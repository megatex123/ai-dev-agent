<?php

namespace Tests\Feature;

use App\Livewire\Counter;
use Livewire\Livewire;
use Tests\TestCase;

class CounterTest extends TestCase
{
    public function test_counter_starts_at_zero(): void
    {
        Livewire::test(Counter::class)
            ->assertSet('count', 0);
    }

    public function test_increment_increases_the_count(): void
    {
        Livewire::test(Counter::class)
            ->call('increment')
            ->assertSet('count', 1);
    }

    public function test_decrement_decreases_the_count(): void
    {
        Livewire::test(Counter::class)
            ->call('decrement')
            ->assertSet('count', -1);
    }

    public function test_health_route_returns_healthy_status(): void
    {
        $response = $this->get('/health');

        $response->assertOk();
        $response->assertJson(['status' => 'healthy']);
    }
}
