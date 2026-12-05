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

## CI pipelines

Every boilerplate has a `ci.sh` that holds its lint, test and Docker build commands. All
steps run inside Docker, so a CI host only needs bash, git and Docker. GitLab and GitHub
run the same script, and you can run it locally too:

```bash
./node/express/ci.sh check build      # lint + test, then docker build
./node/express/ci.sh push             # push to the registry (needs REGISTRY_USER/PASSWORD)
```

| File | What it does |
|---|---|
| `<key>/ci.sh` | Per-boilerplate commands: toolchain image, install, lint, test |
| `ci/lib.sh` | Shared step logic (`check`, `build`, `push`) sourced by every `ci.sh` |
| `ci/changed.sh` | Lists the boilerplates changed since a commit |
| `ci/run.sh` | Monorepo job body: runs one boilerplate's CI if it changed |
| `.gitlab-ci.yml` | GitLab pipeline for this library: one matrix job per boilerplate |
| `../.github/workflows/boilerplate.yml` | GitHub pipeline for this library: detect changes, then a matrix |
| `ci/templates/` | GitLab and GitHub configs that `new-project.sh` copies into new projects |

Pushes to the default branch also push images to
`telur.enigmacode.com.my/enigma/boilerplate/<name>`. Scaffolded projects push to
`telur.enigmacode.com.my/enigma/<repo-name>`. Without `REGISTRY_USER` and
`REGISTRY_PASSWORD` set as CI variables or secrets, the push step is skipped.

The GitLab configs target a shell runner with Docker. Rename `RUNNER_TAG` (default
`deploy-server`) to your runner's tag.

`new-project.sh` gives each new project `.ci/lib.sh`, `.gitlab-ci.yml` and
`.github/workflows/ci.yml`, so it has a working pipeline on either platform from the first push.
