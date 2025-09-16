-- Add up migration script here
-- 蛋糕表
CREATE TABLE IF NOT EXISTS `cake` (
    `id` INT PRIMARY KEY AUTO_INCREMENT PRIMARY KEY ,
    `name` VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='蛋糕表';

-- 水果表
CREATE TABLE IF NOT EXISTS `fruit` (
    `id` INT PRIMARY KEY AUTO_INCREMENT  PRIMARY KEY ,
    `name` VARCHAR(255) NOT NULL,
    `cake_id` INT DEFAULT NULL,
    FOREIGN KEY (`cake_id`) REFERENCES `cake` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='水果表';

-- 蛋糕馅表
CREATE TABLE IF NOT EXISTS `filling` (
    `id` INT PRIMARY KEY AUTO_INCREMENT  PRIMARY KEY ,
    `name` VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='蛋糕馅表';

-- 蛋糕与蛋糕馅的关联表
CREATE TABLE IF NOT EXISTS `cake_filling` (
    `id` INT PRIMARY KEY AUTO_INCREMENT  PRIMARY KEY ,
    `cake_id` INT DEFAULT NULL,
    `filling_id` INT DEFAULT NULL,
    FOREIGN KEY (`cake_id`) REFERENCES `cake` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (`filling_id`) REFERENCES `filling` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='水果表';

-- 插入15种蛋糕
INSERT INTO `cake` (`name`) VALUES
('巧克力蛋糕'),
('草莓奶油蛋糕'),
('抹茶千层蛋糕'),
('红丝绒蛋糕'),
('芝士蛋糕'),
('黑森林蛋糕'),
('芒果慕斯蛋糕'),
('提拉米苏'),
('拿破仑蛋糕'),
('柠檬磅蛋糕'),
('咖啡摩卡蛋糕'),
('蓝莓乳酪蛋糕'),
('椰香蛋糕'),
('香草戚风蛋糕'),
('胡萝卜蛋糕');

-- 插入45种水果（每种蛋糕3种）
INSERT INTO `fruit` (`name`, `cake_id`) VALUES
('草莓', 1), ('香蕉', 1), ('猕猴桃', 1),
('蓝莓', 2), ('覆盆子', 2), ('黑莓', 2),
('芒果', 3), ('椰子', 3), ('菠萝', 3),
('樱桃', 4), ('葡萄', 4), ('李子', 4),
('橙子', 5), ('柠檬', 5), ('青柠', 5),
('苹果', 6), ('梨', 6), ('柿子', 6),
('桃子', 7), ('杏子', 7), ('油桃', 7),
('石榴', 8), ('火龙果', 8), ('荔枝', 8),
('哈密瓜', 9), ('甜瓜', 9), ('西瓜', 9),
('柚子', 10), ('金桔', 10), ('佛手柑', 10),
('桑葚', 11), ('杨梅', 11), ('山楂', 11),
('无花果', 12), ('榴莲', 12), ('百香果', 12),
('番石榴', 13), ('莲雾', 13), ('人参果', 13),
('杨桃', 14), ('枇杷', 14), ('红毛丹', 14),
('龙眼', 15), ('山竹', 15), ('黄皮', 15);

-- 插入20种蛋糕馅
INSERT INTO `filling` (`name`) VALUES
('香草奶油馅'),
('巧克力甘纳许'),
('柠檬凝乳'),
('卡仕达酱'),
('奶油奶酪馅'),
('咖啡奶油馅'),
('抹茶白巧克力馅'),
('焦糖海盐馅'),
('花生酱馅'),
('杏仁奶油馅'),
('红豆沙馅'),
('椰子奶油馅'),
('芒果奶油馅'),
('奥利奥奶油馅'),
('栗子泥馅'),
('黑芝麻馅'),
('树莓果酱馅'),
('白巧克力慕斯馅'),
('红酒梨馅'),
('开心果奶油馅');

-- 插入18条随机关联
INSERT INTO `cake_filling` (`cake_id`, `filling_id`) VALUES
(1, 2), (1, 14),
(2, 1), (2, 17),
(3, 7),
(4, 4), (4, 8),
(5, 5),
(6, 2), (6, 16),
(7, 13),
(8, 6), (8, 18),
(9, 4), (9, 19),
(10, 3),
(11, 6),
(12, 5), (12, 12),
(13, 11);