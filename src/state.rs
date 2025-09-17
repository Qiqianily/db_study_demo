use std::ops::Deref;
use std::sync::Arc;

#[derive(Debug, Clone)]
pub struct AppStateInner {}

#[derive(Debug, Clone)]
pub struct AppState {
    pub db_pool: &'static sea_orm::DatabaseConnection,
    pub inner: Arc<AppStateInner>,
}

impl AppState {
    pub async fn new(db_pool: &'static sea_orm::DatabaseConnection) -> Self {
        Self {
            db_pool,
            inner: Arc::new(AppStateInner {}),
        }
    }
}

impl Deref for AppState {
    type Target = AppStateInner; // the type of the inner struct
    fn deref(&self) -> &Self::Target {
        &self.inner
    }
}
