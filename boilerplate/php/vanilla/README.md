# __PROJECT_NAME__

Vanilla PHP boilerplate — no framework, PSR-4 autoloading, a tiny router, PHPUnit tests.

## Prerequisites
- PHP >= 8.1
- Composer

## Install
```bash
composer install
cp .env.example .env
```

## Run
```bash
php -S 0.0.0.0:8002 -t public
# or
docker compose up --build
```
Visit http://localhost:8002

## Test
```bash
composer test
```

## Lint
```bash
composer lint
```
