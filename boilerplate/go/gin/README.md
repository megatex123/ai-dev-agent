# __PROJECT_NAME__

Gin boilerplate — single `main` package, standard `go test`.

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
Visit http://localhost:8081

## Test
```bash
go test ./...
```

## Lint
```bash
gofmt -l .
```
