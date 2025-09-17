use std::sync::OnceLock;

use db_study::app::{EnvConfig, init_logger};
use db_study::conn::init_database_pool;
use db_study::route::create_router;
use db_study::state::AppState;
use sea_orm::DatabaseConnection;

/// 全局 RedisClient 实例
static GLOBAL_DATABASE_POOL: OnceLock<DatabaseConnection> = OnceLock::new();

/// 获取全局的静态 database pool 引用
pub fn get_global_database_pool() -> &'static DatabaseConnection {
    GLOBAL_DATABASE_POOL.get().expect("database pool lost")
}

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    // 1. 读取配置信息
    let env_config = EnvConfig::new()?;
    // 2. 初始化日志
    init_logger(&env_config.log_level).await?;
    tracing::info!("日志系统初始化完成，当前级别: {}", env_config.log_level);
    // 3. 获取数据库连接
    let mysql_db = init_database_pool(&env_config.database_url, 10, 100).await?;
    GLOBAL_DATABASE_POOL
        .set(mysql_db)
        .expect("Set GLOBAL_DATABASE_POOL failed.");
    // 4. 创建 state 数据
    let app_state = AppState::new(get_global_database_pool()).await;
    // 5. 创建服务
    let addr = format!("0.0.0.0:{}", &env_config.port);
    let listener = tokio::net::TcpListener::bind(addr).await?;
    tracing::info!("listening on http://{}", listener.local_addr()?);
    axum::serve(listener, create_router(app_state)).await?;
    Ok(())
}
