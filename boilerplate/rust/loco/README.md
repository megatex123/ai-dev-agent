# app

Loco boilerplate — a Rails/Laravel-style Rust framework (MVC, generators, background
jobs), generated via `loco new`. The crate name stays the fixed literal `app` — unlike
most boilerplates in this library, `new-project.sh` does NOT rename it (see this
boilerplate's entry in the root README for why).

## Prerequisites
- Rust + Cargo
- `cargo install loco` (the Loco CLI, only needed if you want to use its generators —
  not required just to run this boilerplate)

## Install
```bash
cargo build
cp .env.example .env
```

## Run
```bash
cargo loco start
# or
docker compose up --build
```
Visit http://localhost:8090 and http://localhost:8090/health

`cargo loco start` loads `.env` automatically (via `dotenvy` in `src/bin/main.rs`), so
the `PORT`/`BINDING` overrides in `.env` apply to both the local run and the Docker
container. Without a `.env` file, Loco's own default is port `5150` bound to `localhost`.

## Test
```bash
cargo test
```

## Lint
```bash
cargo clippy
cargo fmt --check
```
