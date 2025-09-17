use crate::common::valid::{ValidPath, ValidQuery};
use crate::entities::{prelude::*, *};
use crate::links::CakeToFilling;
use crate::response::ApiResult;
use crate::response::errors::ApiError;
use crate::response::resp::ApiResponse;
use crate::state::AppState;
use axum::debug_handler;
use axum::extract::State;
use sea_orm::QueryOrder;
use sea_orm::prelude::*;
use validator::Validate;

// 定义查询所有数据接口
#[debug_handler]
pub async fn query_cakes_all_handler(
    State(AppState { db_pool, .. }): State<AppState>,
) -> ApiResult<ApiResponse<Vec<cake::Model>>> {
    // 查询所有数据
    let cheeses: Vec<cake::Model> = Cake::find().all(db_pool).await?;
    // 打印日志
    for item in cheeses.iter() {
        tracing::info!("cheese: {:?}", item);
    }
    // 返回查询结果
    Ok(ApiResponse::ok("success", Some(cheeses)))
}

// cake 相关
// 通过 id 查询 cake 信息
#[derive(Debug, serde::Deserialize, Validate, Clone, Copy)]
pub struct QueryCakeInfoByIdParams {
    #[validate(range(min = 1, message = "ID 必须是正数"))]
    pub id: i32,
}

// 定义查询指定ID数据接口 (路径参数)
#[debug_handler]
pub async fn query_cake_by_id_handler(
    State(AppState { db_pool, .. }): State<AppState>,
    ValidPath(params): ValidPath<QueryCakeInfoByIdParams>,
) -> ApiResult<ApiResponse<cake::Model>> {
    // 查询指定ID的数据
    // Find by Primary Key
    let cheese: Option<cake::Model> = Cake::find_by_id(params.id).one(db_pool).await?;
    // 打印日志
    if let Some(item) = cheese.as_ref() {
        tracing::info!("cheese: {:?}", item);
    }
    // 返回查询结果
    if let Some(cheese) = cheese {
        Ok(ApiResponse::ok("success", Some(cheese)))
    } else {
        Ok(ApiResponse::not_found("not found"))
    }
}

// 通过关键字条件查询 cake 信息
#[derive(Debug, serde::Deserialize, Validate)]
pub struct CakeKeywordParams {
    keyword: Option<String>,
}

// 使用关键字条件和排序查询数据
pub async fn query_cakes_by_keyword_handler(
    State(AppState { db_pool, .. }): State<AppState>,
    ValidQuery(params): ValidQuery<CakeKeywordParams>,
) -> ApiResult<ApiResponse<Vec<cake::Model>>> {
    let chocolate: Vec<cake::Model> = Cake::find()
        .filter(cake::Column::Name.contains(params.keyword.as_deref().unwrap_or_default()))
        .order_by_asc(cake::Column::Id)
        .all(db_pool)
        .await?;
    // 打印日志
    for item in chocolate.iter() {
        tracing::info!("chocolate: {:?}", item);
    }
    // 返回查询结果
    Ok(ApiResponse::ok("success", Some(chocolate)))
}

// 查找相关模型信息
pub async fn query_cake_fruits_models_handler(
    State(AppState { db_pool, .. }): State<AppState>,
    ValidPath(params): ValidPath<QueryCakeInfoByIdParams>,
) -> ApiResult<ApiResponse<Vec<fruit::Model>>> {
    // Find a cake model first，先查询出指定ID的 Cake 模型
    let cake: Option<cake::Model> = Cake::find_by_id(params.id).one(db_pool).await?;
    // Then, find all related fruits of this cake，再查询出所有与此 Cake 相关的 Fruit 模型
    if let Some(cake) = cake {
        let fruits: Vec<fruit::Model> = Fruit::find()
            .filter(fruit::Column::CakeId.eq(cake.id))
            .order_by_asc(fruit::Column::Id)
            .all(db_pool)
            .await?;
        // 打印日志
        for item in fruits.iter() {
            tracing::info!("fruit: {:?}", item);
        }
        // 返回查询结果
        Ok(ApiResponse::ok("success", Some(fruits)))
    } else {
        Ok(ApiResponse::not_found("not found"))
    }
}

// 一对一关系查询。通过 Fruit 模型查找相关的 Cake 模型
pub async fn query_fruit_cake_models_handler(
    State(AppState { db_pool, .. }): State<AppState>,
    ValidPath(params): ValidPath<QueryCakeInfoByIdParams>,
) -> ApiResult<ApiResponse<Vec<(fruit::Model, Option<cake::Model>)>>> {
    let fruits_and_cakes: Vec<(fruit::Model, Option<cake::Model>)> = Fruit::find_by_id(params.id)
        .find_also_related(Cake)
        .all(db_pool)
        .await?;
    // 打印日志
    // for item in fruits_and_cakes.iter() {
    //     tracing::info!("fruit_and_cake: {:?}", item);
    // }
    // 先查询出所有 Cake 的模型
    let cakes: Vec<cake::Model> = Cake::find().all(db_pool).await?;
    // 通过 Cake 模型查找所有与之相关的 Filling 模型，关联表为 CakeFilling
    let fillings: Vec<Vec<filling::Model>> = cakes
        .load_many_to_many(Filling, CakeFilling, db_pool)
        .await?;
    // 打印日志
    for item in fillings.iter() {
        tracing::info!("filling: {:?}", item);
    }
    // 返回查询结果
    Ok(ApiResponse::ok("success", Some(fruits_and_cakes)))
}

// 一对多关系查询。通过 Cake 模型查找相关的 Fruit 模型
pub async fn query_cake_fruits_models_by_cake_id_handler(
    State(AppState { db_pool, .. }): State<AppState>,
    ValidPath(params): ValidPath<QueryCakeInfoByIdParams>,
) -> ApiResult<ApiResponse<Vec<(cake::Model, Vec<fruit::Model>)>>> {
    // Find a cake model first，先查询出指定ID的 Cake 模型
    let cake_with_fruits: Vec<(cake::Model, Vec<fruit::Model>)> = Cake::find_by_id(params.id)
        .find_with_related(Fruit)
        .all(db_pool)
        .await?;
    // // 打印日志
    // for item in cake_with_fruits.iter() {
    //     tracing::info!("cake_with_fruits: {:?}", item);
    // }
    // 通过 Cake 模型查找所有与之相关的 Filling 模型，关联表为 CakeFilling
    let cake_with_fillings: Vec<(cake::Model, Option<filling::Model>)> = Cake::find()
        .find_also_linked(CakeToFilling) // ✅ 必须是 also_linked
        .all(db_pool)
        .await?;
    // 打印日志
    for item in cake_with_fillings.iter() {
        tracing::info!("cake_with_filling: {:?}", item);
    }

    // 返回查询结果
    Ok(ApiResponse::ok("success", Some(cake_with_fruits)))
}

#[derive(serde::Serialize)]
pub struct FruitItem {
    pub fruit_id: i32,
    pub fruit_name: String,
}

#[derive(serde::Serialize)]
pub struct FillingItem {
    pub filling_id: i32,
    pub filling_name: String,
}

#[derive(serde::Serialize)]
pub struct CakeWithRelations {
    pub cake_id: i32,
    pub cake_name: String,
    pub fruits: Vec<FruitItem>,
    pub fillings: Vec<FillingItem>,
}

// 查询多张表。查询 Cake 模型、Fruit 模型、Filling 模型
pub async fn query_cake_fruits_fillings_models_handler(
    State(AppState { db_pool, .. }): State<AppState>,
    ValidPath(params): ValidPath<QueryCakeInfoByIdParams>,
) -> ApiResult<ApiResponse<CakeWithRelations>> {
    // 1. 查蛋糕
    let cake: cake::Model = Cake::find_by_id(params.id)
        .one(db_pool)
        .await?
        .ok_or_else(|| ApiError::Biz(String::from("待查询的蛋糕不存在")))?;
    // 打印日志
    tracing::info!("cake: {:?}", cake);
    // 2. 查水果（通过关联）
    let fruits: Vec<fruit::Model> = Fruit::find()
        .filter(fruit::Column::CakeId.eq(cake.id))
        .all(db_pool)
        .await?;
    // 打印日志
    for item in fruits.iter() {
        tracing::info!("fruit: {:?}", item);
    }
    // 3. 查馅料（通过关联表）
    let fillings: Vec<filling::Model> = Filling::find()
        .inner_join(CakeFilling)
        .filter(cake_filling::Column::CakeId.eq(cake.id))
        .all(db_pool)
        .await?;
    // 打印日志
    for item in fillings.iter() {
        tracing::info!("filling: {:?}", item);
    }
    // 4. 组合数据
    let result = CakeWithRelations {
        cake_id: cake.id,
        cake_name: cake.name,
        fruits: fruits
            .into_iter()
            .map(|f| FruitItem {
                fruit_id: f.id,
                fruit_name: f.name,
            })
            .collect(),
        fillings: fillings
            .into_iter()
            .map(|fi| FillingItem {
                filling_id: fi.id,
                filling_name: fi.name,
            })
            .collect(),
    };

    // 返回查询结果
    Ok(ApiResponse::ok("success", Some(result)))
}
