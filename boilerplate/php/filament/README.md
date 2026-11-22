# __PROJECT_NAME__

Laravel + Filament boilerplate — a working admin panel at `/admin`, generated via
`composer create-project laravel/laravel` + the official Filament installer.

## Prerequisites
- PHP >= 8.3
- Composer

## Install
```bash
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate --seed
```

## Run
```bash
php artisan serve --port=8010
# or
docker compose up --build
```
Visit http://localhost:8010/admin — default login: `admin@example.com` / `password`
(change this before any real deployment). Visit http://localhost:8010/health for the
health check.

## Test
```bash
php artisan test
```

## Lint
```bash
./vendor/bin/pint --test
```

See the [Filament documentation](https://filamentphp.com/docs) for adding resources,
widgets, and more.
