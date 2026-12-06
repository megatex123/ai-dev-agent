# Replace Goravel/Loco with official Laravel Go/Rust

Date: 2026-12-06

## Context

Laravel LLC has released official full-stack frameworks for Go and Rust —
Laravel Go and Laravel Rust (both 0.x, pre-1.0 beta, confirmed via their own
install warnings: "may include breaking changes to APIs and configuration").
They share Laravel's conventions (routes, models, queues, auth) but are
separate codebases, not ports of Laravel PHP.

This repo's `go/goravel` and `rust/loco` boilerplates currently wrap
third-party community frameworks (Goravel, Loco) that predate this
announcement and are unrelated to Laravel LLC. This spec replaces them with
the official frameworks.

## Decisions

- **Replace, don't add alongside.** `go/goravel` → `go/laravel`,
  `rust/loco` → `rust/laravel`, under
  `/home/penyahpepijat/claude/boilerplate/go/` and
  `/home/penyahpepijat/claude/boilerplate/rust/` respectively. Dev ports
  unchanged (8083, 8090). Mirrors the existing `php/laravel` naming.
- **Keep the frameworks' full default scaffold**: Inertia + React +
  TypeScript + Tailwind + Vite, Node.js required to build/dev. This is a
  deliberate departure from this repo's other backend boilerplates (which
  are API-only with frontend kept separate under `frontend/`) — the user
  chose to match the framework's own quickstart instead of stripping it
  down.
- **Beta status accepted.** Each new boilerplate's README notes the 0.x /
  pre-1.0 status so consumers know to expect possible breaking changes.
- **CI test database: SQLite**, not Postgres. The frameworks' tests need a
  live DB connection (`RefreshDatabase` / `refresh_database`), but
  production defaults to Postgres and this repo's `ci/lib.sh` runs each
  boilerplate's checks in a single isolated Docker container with no
  database service attached. Rather than adding a Postgres service to CI,
  override the test environment's database to SQLite (both frameworks
  document SQLite as a supported driver swap). Production code and docs
  keep Postgres as the real default.

## Content generation approach

Framework internals (generated Go/Rust source, `go.mod`/`Cargo.toml`,
default models/routes) are **not hand-authored** — they're produced by
actually running the real `laravel` CLI (`curl -fsSL https://laravel.com/install.sh | sh`,
then `laravel new <name> --go` / `--rust`) inside throwaway Docker
containers, validated during brainstorming:

- Go: `golang:1.27` + Node 26 → `laravel new testgo --go` → scaffolded
  successfully, `go build` succeeded.
- Rust: `rust:latest` (rustc 1.100.1) + Node 26 → `laravel new testrust --rust`
  → scaffolded successfully, framework's own build step reported
  "Application compiled".

The same process gets re-run to produce the committed `go/laravel` and
`rust/laravel` directories, so the committed code is exactly what the
official tooling produces — not an approximation.

## Stripping framework-generated CI/agent scaffolding

`laravel new` also generates its own `.github/workflows/ci.yml`,
`AGENTS.md`, `CLAUDE.md`, and `.agents/skills/` — none of which exist in
any of this repo's other 17 boilerplates. These get **removed** from what's
committed, to stay consistent with this repo's own convention: one `ci.sh`
per boilerplate (sourcing `ci/lib.sh`), invoked by the root
`.gitlab-ci.yml` / `.github/workflows/ci.yml` matrix, with
`ci/templates/{gitlab,github}-ci.yml` copied in by `new-project.sh` when a
boilerplate is scaffolded out into its own standalone repo.

## Per-boilerplate changes

For both `go/laravel` and `rust/laravel`:

- `ci.sh`: same shape as the current `go/goravel`/`rust/loco` scripts —
  sources `.ci/lib.sh` or `../../ci/lib.sh`, defines `CI_IMAGE`,
  `CI_SETUP`, `CI_LINT`, `CI_TEST`, delegates to `ci_main "$@"`.
  - Go: toolchain image bumped to `golang:1.27-alpine` (current
    `go/goravel` uses `golang:1.25-alpine`; Laravel Go needs Go 1.27+).
    `CI_TEST` runs against SQLite (env override), not Postgres.
  - Rust: toolchain image bumped to match Laravel Rust's minimum (current
    `rust/loco` pins `rust:1.94.0-slim`; needs bumping — exact minimum
    confirmed as "1.99 or later" in the framework's own docs). `CI_TEST`
    same SQLite override.
- `Dockerfile`: multi-stage build, adding a Node.js stage/step to build
  frontend assets (`npm run build`) before the Go/Rust binary build, since
  neither current Dockerfile installs Node today. Final stage stays a slim
  runtime image serving on the existing port.
- `docker-compose.yml`: kept for local dev, same shape as today.
- `README.md` (and `README_zh.md` if applicable): framework's generated
  README, trimmed/adapted the way `go/goravel`'s currently is, plus a note
  on 0.x beta status.

## Repo-wide updates

- `README.md`: table rows for Go/Rust updated to "Laravel Go" / "Laravel
  Rust", keys `go/laravel` / `rust/laravel`, ports unchanged.
- `.gitlab-ci.yml` matrix: `go/goravel` → `go/laravel`,
  `rust/loco` → `rust/laravel`.
- `.github/workflows/ci.yml` matrix: same key swap.
- `ci/changed.sh` needs no change — it derives its key list from
  `ls -d */*/ci.sh`, so it picks up the renamed directories automatically.
- `docs/superpowers/plans/2026-11-22-boilerplate-library.md` is left
  untouched — it's a historical record of how the library was originally
  built, not live documentation.

## Out of scope

- No change to any other boilerplate.
- Not adding Goravel/Loco back as a separate "legacy" option — this is a
  straight replacement per the user's decision.
- Not attempting to pin to a specific Laravel Go/Rust release beyond
  whatever `laravel new` installs at generation time (both are 0.x; no
  stable version to pin to yet).

## Testing plan

Before committing, for each of `go/laravel` and `rust/laravel`:

1. Run `./ci.sh check build` locally exactly as CI would.
2. `docker build .` the final image and confirm it starts and serves on
   its port.
3. Confirm `ci/changed.sh` lists the new keys and no longer lists the old
   ones.
