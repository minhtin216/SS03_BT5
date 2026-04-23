CREATE DATABASE bai4_ss03;
USE bai4_ss03;
-- 1. Cấu trúc bảng đơn hàng hiện tại
CREATE TABLE ORDERS (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerName VARCHAR(100),
    OrderDate DATETIME,
    TotalAmount DECIMAL(18, 2),
    Status VARCHAR(20), -- 'Completed', 'Canceled', 'Pending'
    IsDeleted TINYINT(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Dữ liệu thực tế: Hỗn hợp đơn thành công và đơn bị hủy
INSERT INTO ORDERS (CustomerName, OrderDate, TotalAmount, Status) VALUES
('Nguyễn Văn A', '2023-01-10', 500000, 'Completed'),
('Khách hàng vãng lai', '2023-02-15', 1200000, 'Canceled'), -- "Rác"
('Trần Thị B', '2023-05-20', 300000, 'Canceled'),       -- "Rác"
('Lê Văn C', '2024-01-05', 850000, 'Completed');

-- 3. Vấn đề: Mỗi khi tìm đơn hàng "Sống", hệ thống phải quét qua cả đơn "Hủy"
SELECT * FROM ORDERS WHERE Status = 'Completed';

-- BƯỚC 1: THỰC THI SOFT DELETE
-- "Xóa" các đơn hàng hủy bằng cách bật cờ IsDeleted
UPDATE ORDERS 
SET IsDeleted = 1 
WHERE Status = 'Canceled';

-- BƯỚC 2: TỐI ƯU HIỆU SUẤT (Bắt buộc để giải quyết bài toán truy vấn chậm)
-- Tạo Index trên cột IsDeleted để cơ sở dữ liệu lọc các đơn "Sống/Chết" cực nhanh
CREATE INDEX idx_is_deleted ON ORDERS(IsDeleted);

-- 1. Dành cho App Bán hàng (Mượt mà, không thấy đơn rác)
-- Nhờ Index, query này sẽ bỏ qua hàng ngàn đơn rác ngay lập tức
SELECT * FROM ORDERS 
WHERE IsDeleted = 0;

-- 2. Dành cho phòng Kế toán (Vẫn thấy đơn hủy để đối soát)
SELECT * FROM ORDERS 
WHERE Status = 'Canceled';
-- (Hoặc tinh tế hơn là SELECT * FROM ORDERS WHERE IsDeleted = 1;)