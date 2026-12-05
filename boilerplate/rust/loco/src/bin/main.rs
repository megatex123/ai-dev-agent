use app::app::App;
use loco_rs::cli;

#[tokio::main]
async fn main() -> loco_rs::Result<()> {
    // Load .env for local development so `cp .env.example .env && cargo loco
    // start` picks up PORT/BINDING overrides. Docker Compose injects the same
    // vars directly into the container's environment via `env_file`, so this
    // is a no-op (and harmless) when no .env file is present on disk.
    dotenvy::dotenv().ok();
    cli::main::<App>().await
}
