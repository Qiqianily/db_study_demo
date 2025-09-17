use crate::handlers::query::{
    query_cake_by_id_handler, query_cake_fruits_fillings_models_handler, query_cake_fruits_models_by_cake_id_handler, query_cake_fruits_models_handler, query_cakes_all_handler, query_cakes_by_keyword_handler, query_fruit_cake_models_handler
};
use crate::state::AppState;
use axum::routing::get;

pub fn create_router(app_state: AppState) -> axum::Router {
    axum::Router::new()
        .route("/", get(|| async { "version: v0.1.1" }))
        .route("/api/query/cakes", get(query_cakes_all_handler))
        .route("/api/query/cake/id/{id}", get(query_cake_by_id_handler))
        .route(
            "/api/query/cake/info/by_keyword",
            get(query_cakes_by_keyword_handler),
        )
        .route(
            "/api/query/cake/fruits/infos/cake_id/{id}",
            get(query_cake_fruits_models_handler),
        )
        .route(
            "/api/query/fruit/cake/infos/fruit_id/{id}",
            get(query_fruit_cake_models_handler),
        )
        .route(
            "/api/query/cake/fruits/models/cake_id/{id}",
            get(query_cake_fruits_models_by_cake_id_handler),
        )
        .route("/api/query/cake/fruits/fillings/models/cake_id/{id}", get(query_cake_fruits_fillings_models_handler))
        .with_state(app_state)
}
