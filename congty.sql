CREATE DATABASE IF NOT EXISTS congty CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE congty;
CREATE TABLE IF NOT EXISTS nhanvien (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ho_ten VARCHAR(100) NOT NULL,
  phong_ban VARCHAR(50),
  email VARCHAR(100),
  ngay_vao DATE
);
INSERT INTO nhanvien (ho_ten, phong_ban, email, ngay_vao) VALUES
('Nguyễn Văn An', 'Kỹ thuật', 'an@congty.vn', '2024-03-01'),
('Trần Thị Bình', 'Kế toán', 'binh@congty.vn', '2025-07-15'),
('Lê Minh Cường', 'Kinh doanh', 'cuong@congty.vn', '2026-01-10');
