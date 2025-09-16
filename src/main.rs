use db_study::app::{EnvConfig, init_logger};
use db_study::conn::init_database_pool;
use db_study::route::create_router;
use db_study::state::AppState;

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    // 1. 读取配置信息
    let env_config = EnvConfig::new()?;
    // 2. 初始化日志
    init_logger(&env_config.log_level).await?;
    tracing::info!("日志系统初始化完成，当前级别: {}", env_config.log_level);
    // 3. 获取数据库连接
    let mysql_db = init_database_pool(&env_config.database_url, 10, 100).await?;
    // 4. 创建 state 数据
    let app_state = AppState::new(mysql_db).await;
    // 5. 创建服务
    let addr = format!("0.0.0.0:{}", &env_config.port);
    let listener = tokio::net::TcpListener::bind(addr).await?;
    tracing::info!("listening on http://{}", listener.local_addr()?);
    axum::serve(listener, create_router(app_state)).await?;
    Ok(())
}
