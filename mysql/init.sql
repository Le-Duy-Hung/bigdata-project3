CREATE DATABASE IF NOT EXISTS bigdata_news
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE bigdata_news;

CREATE TABLE IF NOT EXISTS table_trending_words (
  ngay VARCHAR(8) NOT NULL COMMENT 'Dinh dang yyyyMMdd',
  nguon VARCHAR(50) NOT NULL COMMENT 'ThanhNien, TuoiTre, VNN',
  chu_de VARCHAR(50) NOT NULL COMMENT 'GiaiTri, CongNghe, SucKhoe',
  tu_khoa VARCHAR(255) NOT NULL,
  so_lan_xuat_hien INT NOT NULL,
  INDEX idx_ngay_chude (ngay, chu_de)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'bigdata_user'@'%' IDENTIFIED WITH mysql_native_password BY 'BigData@2026';
ALTER USER 'bigdata_user'@'%' IDENTIFIED WITH mysql_native_password BY 'BigData@2026';
GRANT ALL PRIVILEGES ON bigdata_news.* TO 'bigdata_user'@'%';
FLUSH PRIVILEGES;
