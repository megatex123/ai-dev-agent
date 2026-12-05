use app::app::App;
use loco_rs::testing::prelude::*;
use serial_test::serial;

#[tokio::test]
#[serial]
async fn can_get_health() {
    request::<App, _, _>(|request, _ctx| async move {
        let res = request.get("/health").await;
        assert_eq!(res.status_code(), 200);
        res.assert_json(&serde_json::json!({ "status": "healthy" }));
    })
    .await;
}
