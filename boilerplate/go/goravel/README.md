# __PROJECT_NAME__

Goravel boilerplate — a Laravel-style Go framework (facades, service container,
MVC, Artisan-style CLI), cloned from the official `goravel/goravel` skeleton, with a
`/health` route added.

## Prerequisites
- Go >= 1.25 (per the cloned skeleton's `go.mod`)

## Install
```bash
go mod tidy
cp .env.example .env
./artisan key:generate
```

## Run
```bash
go run .
# or
docker compose up --build
```
Visit http://localhost:8083 and http://localhost:8083/health

## Test
```bash
go test ./tests/...
```

## Lint
```bash
gofmt -l .
```

See the [Goravel documentation](https://www.goravel.dev/) for everything else — the
Artisan-style CLI is available via `./artisan` (POSIX) / `artisan.bat` (Windows).
