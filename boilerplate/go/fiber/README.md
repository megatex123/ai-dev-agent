# __PROJECT_NAME__

Fiber boilerplate — single `main` package, standard `go test`.

## Prerequisites
- Go >= 1.22

## Install
```bash
go mod download
cp .env.example .env
```

## Run
```bash
go run .
# or
docker compose up --build
```
Visit http://localhost:8082

## Test
```bash
go test ./...
```

## Lint
```bash
gofmt -l .
```
