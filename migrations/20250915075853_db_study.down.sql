-- Add down migration script here
-- 1. 删除关联表
DROP TABLE IF EXISTS `cake_filling`;
-- 2. 删除
DROP TABLE IF EXISTS `filling`;
DROP TABLE IF EXISTS `fruit`;
-- 3. 删除基础表
DROP TABLE IF EXISTS `cake`;
