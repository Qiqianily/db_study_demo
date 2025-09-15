-- Add down migration script here
-- 1. 删除关联表
DROP TABLE IF EXISTS `student_teacher`;
DROP TABLE IF EXISTS `class_teacher`;

-- 2. 删除学生表
DROP TABLE IF EXISTS `tb_student`;

-- 3. 删除基础表
DROP TABLE IF EXISTS `tb_class`;
DROP TABLE IF EXISTS `tb_teacher`;