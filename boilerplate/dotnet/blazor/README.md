# __PROJECT_NAME__

Blazor Web App boilerplate (server interactivity), generated via `dotnet new blazor`, with
a `/health` endpoint added and the sample Counter/Weather pages removed. Project/assembly
filenames (`App.csproj`, `App.Tests.csproj`) stay fixed when scaffolded via
`new-project.sh` — only this README's title, the home page title, and the `.env`/port are
project-specific.

## Prerequisites
- .NET 8 SDK, OR just Docker (see below — no local SDK install needed)

## Install & run (via Docker, no local SDK needed)
```bash
cp .env.example .env
docker compose up --build
```
Visit http://localhost:5060 and http://localhost:5060/health

## Install & run (with a local .NET 8 SDK)
```bash
cp .env.example .env
dotnet run --project App.csproj
```

## Test
```bash
dotnet test tests/App.Tests/App.Tests.csproj
# or, without a local SDK:
docker run --rm -v "$(pwd):/src" -w /src mcr.microsoft.com/dotnet/sdk:8.0 dotnet test tests/App.Tests/App.Tests.csproj
```

## Lint
```bash
dotnet format App.csproj --verify-no-changes
```
