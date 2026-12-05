# Boilerplate Library

Minimal, runnable starter templates — one per language/framework combination — used to
scaffold new client projects via `new-project.sh`.

## Boilerplates

| Language | Framework | Key | Dev port |
|---|---|---|---|
| PHP | Laravel | `php/laravel` | 8000 |
| PHP | Laravel + Filament | `php/filament` | 8010 |
| PHP | Laravel + Livewire | `php/livewire` | 8020 |
| PHP | Vanilla | `php/vanilla` | 8002 |
| Node.js | Express | `node/express` | 3001 |
| Node.js | NestJS | `node/nestjs` | 3002 |
| Node.js | Fastify | `node/fastify` | 3003 |
| Python | Flask | `python/flask` | 5001 |
| Python | FastAPI | `python/fastapi` | 5002 |
| Go | Gin | `go/gin` | 8081 |
| Go | Fiber | `go/fiber` | 8082 |
| Go | Goravel | `go/goravel` | 8083 |
| Rust | Loco | `rust/loco` | 8090 |
| .NET | ASP.NET Core | `dotnet/aspnetcore` | 5050 |
| .NET | Blazor | `dotnet/blazor` | 5060 |
| Frontend | React (Vite) | `frontend/react` | 5173 |
| Frontend | Vue (Vite) | `frontend/vue` | 5174 |
| Frontend | Next.js | `frontend/nextjs` | 3000 |

Each boilerplate includes: a minimal runnable app, `.env.example`, `.gitignore`,
`README.md`, `Dockerfile` + `docker-compose.yml`, lint/format config, and one passing
example test. The two .NET boilerplates are generated and verified entirely via Docker
(no local .NET SDK required).

## Starting a new project

```bash
./new-project.sh <key> <target-path> <project-name>

# Example
./new-project.sh node/express ~/claude/client-xyz-api client-xyz-api
```

This copies the chosen boilerplate to `<target-path>`, substitutes the project name
everywhere it's needed (or renames the Go module via `go mod edit`, for `go/*` keys), and
runs `git init` in the new directory. It does not install dependencies for you — follow
the copied project's own `README.md` for that.
