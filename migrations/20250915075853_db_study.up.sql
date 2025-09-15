-- Add up migration script here
-- 1. 先创建不依赖外键的表，避免循环依赖问题
-- 班级表
CREATE TABLE IF NOT EXISTS `tb_class` (
    `id` INT UNSIGNED PRIMARY KEY AUTO_INCREMENT COMMENT '班级编号',
    `name` VARCHAR(20) NOT NULL COMMENT '班级名称',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY `uk_class_name` (`name`)  -- 班级名称唯一索引
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='班级表';

-- 教师表
CREATE TABLE IF NOT EXISTS `tb_teacher` (
    `id` INT UNSIGNED PRIMARY KEY AUTO_INCREMENT COMMENT '教师编号',
    `name` VARCHAR(20) NOT NULL COMMENT '教师姓名',
    `mail` VARCHAR(255) NOT NULL COMMENT '联系邮箱',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY `uk_teacher_mail` (`mail`)  -- 邮箱唯一索引
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='教师表';

-- 2. 创建学生表（依赖班级表）
CREATE TABLE IF NOT EXISTS `tb_student` (
    `id` INT UNSIGNED PRIMARY KEY AUTO_INCREMENT COMMENT '学生编号',
    `name` VARCHAR(20) NOT NULL COMMENT '学生姓名',
    `mobile` CHAR(11) NOT NULL COMMENT '联系方式',  -- 改为定长存储
    `gender` ENUM('male','female') NOT NULL COMMENT '性别',
    `class_id` INT UNSIGNED DEFAULT NULL COMMENT '班级编号',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (`class_id`) REFERENCES `tb_class` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX `idx_student_class` (`class_id`),
    INDEX `idx_student_mobile` (`mobile`)  -- 手机号查询索引
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='学生表';

-- 3. 创建关联表（最后创建，避免外键依赖问题）
-- 班级和老师关联表
CREATE TABLE IF NOT EXISTS `class_teacher` (
    `id` INT UNSIGNED PRIMARY KEY AUTO_INCREMENT COMMENT '关联编号',
    `class_id` INT UNSIGNED NOT NULL COMMENT '班级编号',
    `teacher_id` INT UNSIGNED NOT NULL COMMENT '教师编号',
    `created_by` VARCHAR(20) NOT NULL COMMENT '创建人',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY `uk_class_teacher` (`class_id`,`teacher_id`),
    FOREIGN KEY (`class_id`) REFERENCES `tb_class` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (`teacher_id`) REFERENCES `tb_teacher` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='班级教师关联表';

-- 学生和老师关联表
CREATE TABLE IF NOT EXISTS `student_teacher` (
    `id` INT UNSIGNED PRIMARY KEY AUTO_INCREMENT COMMENT '关联编号',
    `student_id` INT UNSIGNED NOT NULL COMMENT '学生编号',
    `teacher_id` INT UNSIGNED NOT NULL COMMENT '教师编号',
    `relationship_type` VARCHAR(20) NOT NULL DEFAULT '代课老师' COMMENT '关系类型',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY `uk_student_teacher` (`student_id`,`teacher_id`),
    FOREIGN KEY (`student_id`) REFERENCES `tb_student` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (`teacher_id`) REFERENCES `tb_teacher` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX `idx_relationship_type` (`relationship_type`)  -- 关系类型查询索引
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='学生教师关联表';


-- 1. 插入班级数据 (5个班级)
INSERT INTO `tb_class` (`name`) VALUES
('一年级一班'),
('一年级二班'),
('二年级一班'),
('二年级二班'),
('三年级一班');

-- 2. 插入教师数据 (15名教师)
INSERT INTO `tb_teacher` (`name`, `mail`) VALUES
('张老师', 'zhang@school.com'),
('王老师', 'wang@school.com'),
('李老师', 'li@school.com'),
('赵老师', 'zhao@school.com'),
('刘老师', 'liu@school.com'),
('陈老师', 'chen@school.com'),
('杨老师', 'yang@school.com'),
('黄老师', 'huang@school.com'),
('周老师', 'zhou@school.com'),
('吴老师', 'wu@school.com'),
('郑老师', 'zheng@school.com'),
('孙老师', 'sun@school.com'),
('马老师', 'ma@school.com'),
('朱老师', 'zhu@school.com'),
('胡老师', 'hu@school.com');

-- 3. 建立班级与教师的关联 (每个班级3名教师)
INSERT INTO `class_teacher` (`class_id`, `teacher_id`, `created_by`) VALUES
-- 一年级一班 (1-3号老师)
(1, 1, '系统管理员'),
(1, 2, '系统管理员'),
(1, 3, '系统管理员'),
-- 一年级二班 (4-6号老师)
(2, 4, '系统管理员'),
(2, 5, '系统管理员'),
(2, 6, '系统管理员'),
-- 二年级一班 (7-9号老师)
(3, 7, '系统管理员'),
(3, 8, '系统管理员'),
(3, 9, '系统管理员'),
-- 二年级二班 (10-12号老师)
(4, 10, '系统管理员'),
(4, 11, '系统管理员'),
(4, 12, '系统管理员'),
-- 三年级一班 (13-15号老师)
(5, 13, '系统管理员'),
(5, 14, '系统管理员'),
(5, 15, '系统管理员');

-- 4. 插入学生数据 (50名学生，每个班级10名)
INSERT INTO `tb_student` (`name`, `mobile`, `gender`, `class_id`) VALUES
-- 一年级一班 (10名学生)
('小明', '13800000001', 'male', 1),
('小红', '13800000002', 'female', 1),
('小刚', '13800000003', 'male', 1),
('小丽', '13800000004', 'female', 1),
('小强', '13800000005', 'male', 1),
('小芳', '13800000006', 'female', 1),
('小伟', '13800000007', 'male', 1),
('小燕', '13800000008', 'female', 1),
('小杰', '13800000009', 'male', 1),
('小梅', '13800000010', 'female', 1),
-- 一年级二班 (10名学生)
('小华', '13800000011', 'male', 2),
('小玲', '13800000012', 'female', 2),
('小军', '13800000013', 'male', 2),
('小琴', '13800000014', 'female', 2),
('小涛', '13800000015', 'male', 2),
('小玉', '13800000016', 'female', 2),
('小亮', '13800000017', 'male', 2),
('小洁', '13800000018', 'female', 2),
('小勇', '13800000019', 'male', 2),
('小霞', '13800000020', 'female', 2),
-- 二年级一班 (10名学生)
('大壮', '13800000021', 'male', 3),
('大美', '13800000022', 'female', 3),
('大力', '13800000023', 'male', 3),
('大芳', '13800000024', 'female', 3),
('大勇', '13800000025', 'male', 3),
('大丽', '13800000026', 'female', 3),
('大伟', '13800000027', 'male', 3),
('大娟', '13800000028', 'female', 3),
('大强', '13800000029', 'male', 3),
('大妮', '13800000030', 'female', 3),
-- 二年级二班 (10名学生)
('二明', '13800000031', 'male', 4),
('二红', '13800000032', 'female', 4),
('二刚', '13800000033', 'male', 4),
('二丽', '13800000034', 'female', 4),
('二强', '13800000035', 'male', 4),
('二芳', '13800000036', 'female', 4),
('二伟', '13800000037', 'male', 4),
('二燕', '13800000038', 'female', 4),
('二杰', '13800000039', 'male', 4),
('二梅', '13800000040', 'female', 4),
-- 三年级一班 (10名学生)
('三明', '13800000041', 'male', 5),
('三红', '13800000042', 'female', 5),
('三刚', '13800000043', 'male', 5),
('三丽', '13800000044', 'female', 5),
('三强', '13800000045', 'male', 5),
('三芳', '13800000046', 'female', 5),
('三伟', '13800000047', 'male', 5),
('三燕', '13800000048', 'female', 5),
('三杰', '13800000049', 'male', 5),
('三梅', '13800000050', 'female', 5);

-- 5. 建立学生与教师的关联 (每个学生关联自己班级的3名教师)
INSERT INTO `student_teacher` (`student_id`, `teacher_id`, `relationship_type`)
SELECT
    s.id AS student_id,
    ct.teacher_id,
    CASE
        WHEN ct.teacher_id = MIN(ct.teacher_id) OVER(PARTITION BY ct.class_id) THEN '班主任'
        WHEN ct.teacher_id = MAX(ct.teacher_id) OVER(PARTITION BY ct.class_id) THEN '辅导员'
        ELSE '代课老师'
        END AS relationship_type
FROM
    tb_student s
        JOIN
    class_teacher ct ON s.class_id = ct.class_id
ORDER BY
    s.id, ct.teacher_id;
