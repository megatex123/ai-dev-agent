use loco_rs::prelude::*;

#[debug_handler]
async fn current() -> Result<Response> {
    format::json(serde_json::json!({ "message": "OK" }))
}

pub fn routes() -> Routes {
    Routes::new().add("/", get(current))
}
