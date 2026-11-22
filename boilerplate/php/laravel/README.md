# __PROJECT_NAME__

Laravel boilerplate (current stable release, no major-version pin), generated via
`composer create-project laravel/laravel`, with a `/health` endpoint added and Docker support.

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
php artisan serve --port=8000
# or
docker compose up --build
```
Visit http://localhost:8000 and http://localhost:8000/health

## Test
```bash
php artisan test
```

## Lint
```bash
./vendor/bin/pint --test
```

See the [Laravel documentation](https://laravel.com/docs) for everything else.
