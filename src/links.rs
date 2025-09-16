use sea_orm::{Linked, RelationDef, RelationTrait};

use crate::entities::{cake, cake_filling, filling};

// 定义从 Cake → Filling 的多对多 Linker
pub struct CakeToFilling;

impl Linked for CakeToFilling {
    type FromEntity = cake::Entity; // 起点
    type ToEntity = filling::Entity; // 终点

    fn link(&self) -> Vec<RelationDef> {
        vec![
            cake_filling::Relation::Cake.def().rev(), // Cake ← CakeFilling
            cake_filling::Relation::Filling.def(),    // CakeFilling → Filling
        ]
    }
}
