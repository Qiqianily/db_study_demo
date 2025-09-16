use crate::utc::LocalTimer;
use std::env;
use tracing_subscriber::EnvFilter;
use tracing_subscriber::{Layer as _, fmt::Layer, layer::SubscriberExt, util::SubscriberInitExt};

#[derive(Debug)]
pub struct EnvConfig {
    pub database_url: String,
    pub log_level: String,
    pub port: String,
}

impl EnvConfig {
    pub fn new() -> anyhow::Result<Self> {
        // 1. 加载 .env 文件到环境变量
        dotenv::dotenv().ok(); // 使用 .ok() 避免文件不存在时报错
        // 读取输出日志的等级
        let database_url = env::var("DATABASE_URL").expect("DATABASE_URL must be set");
        let log_level = env::var("LOG_LEVEL").unwrap_or_else(|_| "info".to_string());
        let port = env::var("PORT").unwrap_or_else(|_| "3001".to_string());
        Ok(Self {
            database_url,
            log_level,
            port,
        })
    }
}

/// 初始化日志
///
/// - log_level : 日志等级
pub async fn init_logger(log_level: &str) -> anyhow::Result<()> {
    // 创建一个日志等级过滤器
    let filter = EnvFilter::new(log_level);
    // 初始化日志记录器,并设置日志级别为Info
    let layer = Layer::new().with_timer(LocalTimer).with_filter(filter);
    // 注册日志
    tracing_subscriber::registry().with(layer).init();

    Ok(())
}
