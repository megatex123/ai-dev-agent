#![allow(clippy::missing_errors_doc)]
#![allow(clippy::unnecessary_struct_initialization)]
#![allow(clippy::unused_async)]
use loco_rs::prelude::*;

#[debug_handler]
pub async fn index(State(_ctx): State<AppContext>) -> Result<Response> {
    format::json(serde_json::json!({ "status": "healthy" }))
}

pub fn routes() -> Routes {
    Routes::new().add("/health", get(index))
}
