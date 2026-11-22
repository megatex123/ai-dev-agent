# Boilerplate Library — Design

Date: 2026-11-22
Status: Approved

## Purpose

Build a library of minimal, runnable starter templates — one per language/framework
combination the user's client work actually touches — so a new client project can be
scaffolded in seconds instead of rebuilt from scratch each time.

## Scope

11 boilerplates across 5 languages, matching the user's core stack
(React/Next.js, Node.js, Python Flask, Go, PHP) plus common sibling frameworks:

| Language | Frameworks |
|---|---|
| PHP | Laravel, vanilla PHP |
| Node.js | Express, NestJS, Fastify |
| Python | Flask, FastAPI |
| Go | Gin, Fiber |
| Frontend | React (Vite), Next.js |

Language variant: plain JavaScript for all Node/frontend boilerplates (Express, Fastify,
React, Next.js). NestJS remains TypeScript — the Nest CLI does not support a JS target.

## Folder layout

```
boilerplate/
├── README.md                 # index of all boilerplates + usage instructions
├── new-project.sh            # scaffolding script
├── php/
│   ├── laravel/
│   └── vanilla/
├── node/
│   ├── express/
│   ├── nestjs/
│   └── fastify/
├── python/
│   ├── flask/
│   └── fastapi/
├── go/
│   ├── gin/
│   └── fiber/
└── frontend/
    ├── react/
    └── nextjs/
```

## Per-boilerplate contents (applied uniformly)

Every boilerplate includes:

- A minimal, runnable skeleton appropriate to the framework
- `.env.example`
- `.gitignore` (excludes `node_modules/`, `vendor/`, `__pycache__/`, build output, `.env`)
- `README.md` — prerequisites, install, run, folder overview
- `Dockerfile` + `docker-compose.yml`
- Lint/format config, pre-wired
- One working example test proving the test setup actually runs

No `node_modules`, `vendor`, or other installed dependencies are committed.

## Generation approach per framework

Frameworks with an official, well-maintained generator use it, to stay aligned with
current ecosystem convention and dependency versions. Unopinionated frameworks with no
single "official" scaffold are hand-crafted.

| Boilerplate | Generation method |
|---|---|
| php/laravel | `composer create-project laravel/laravel` |
| php/vanilla | Hand-crafted: front-controller (`public/index.php`), PSR-4 `src/`, simple router |
| node/express | Hand-crafted JS: `src/app.js`, `src/routes/`, `src/server.js` |
| node/nestjs | `nest new` (TypeScript) |
| node/fastify | Hand-crafted JS: plugin-based structure (`app.js`, `routes/`, `plugins/`) |
| python/flask | Hand-crafted: app-factory pattern (`app/__init__.py`, `app/routes.py`) |
| python/fastapi | Hand-crafted: `main.py`, `routers/`, `schemas/` |
| go/gin | Hand-crafted: `main.go`, `handlers/` |
| go/fiber | Hand-crafted: `main.go`, `handlers/` |
| frontend/react | `npm create vite@latest` (react template, JS) |
| frontend/nextjs | `create-next-app` (JS, App Router) |

Lint/test tooling per language:

- PHP: Laravel Pint (ships with Laravel) / PHP-CS-Fixer (vanilla); PHPUnit for tests
- Node/Frontend: ESLint + Prettier; Jest (Express/Fastify/NestJS default), Vitest (React),
  Jest via `next/jest` (Next.js)
- Python: Ruff + Black; Pytest (FastAPI tests use `httpx` test client)
- Go: `gofmt` + `golangci-lint` config; standard `go test`

## `new-project.sh`

```bash
./new-project.sh <language>/<framework> <target-path> <project-name>
# e.g.
./new-project.sh node/express ~/claude/client-xyz-api client-xyz-api
```

Behavior:

1. Validate `boilerplate/<language>/<framework>` exists.
2. Copy it to `<target-path>` (excluding `node_modules/`, `vendor/`, `.git/`,
   `__pycache__/`, build artifacts).
3. Replace a `__PROJECT_NAME__` placeholder token — present in `package.json`
   and the README title of each boilerplate — with `<project-name>` via `sed`
   text substitution across the copied tree. For `go/*` keys, the Go module
   path is instead renamed via `go mod edit -module <project-name>` (not text
   substitution). PHP's `composer.json` `name` field and .NET's project
   filenames are left as fixed values and are not substituted.
4. Run `git init` in `<target-path>` (fresh history, independent of the boilerplate
   repo's own history).
5. Print next steps: install dependencies, copy `.env.example` to `.env`, run the dev
   command (printed per-framework).

The script does **not** auto-install dependencies — scaffolding stays fast and doesn't
assume network access at that exact moment. The user runs the install step themselves
per the printed instructions.

## Root `README.md`

A table listing all 11 boilerplates (language, framework, default dev port, one-line
description) plus `new-project.sh` usage instructions.

## Verification plan

For each of the 11 boilerplates, before considering it done:

1. Install its dependencies.
2. Start it in dev mode.
3. Hit its root route/endpoint and confirm a response.
4. Run its test suite and confirm the example test passes.
5. Run its lint command and confirm no errors on the fresh skeleton.

This applies per-boilerplate during implementation — "files exist" is not sufficient;
each boilerplate must actually run.

## Out of scope

- Auth, database integration, or any business logic beyond "hello world" / health-check
  routes — these are starter skeletons, not application templates.
- CI/CD pipeline configs (e.g. GitHub Actions) — not requested, can be added later per
  client project if needed.
- A full interactive CLI tool for scaffolding — a shell script is sufficient per the
  user's choice.
