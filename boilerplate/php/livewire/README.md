# __PROJECT_NAME__

Laravel + Livewire boilerplate — a reactive counter component at `/counter`, proving the
Livewire request/render loop works end to end, generated via `composer create-project
laravel/laravel` + `composer require livewire/livewire`.

## Prerequisites
- PHP >= 8.3
- Composer

## Install
```bash
composer install
cp .env.example .env
php artisan key:generate
```

## Run
```bash
php artisan serve --port=8020
# or
docker compose up --build
```
Visit http://localhost:8020/counter and http://localhost:8020/health

## Test
```bash
php artisan test
```

## Lint
```bash
./vendor/bin/pint --test
```

See the [Livewire documentation](https://livewire.laravel.com/docs) for adding more
components.
