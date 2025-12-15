-- Tạo database
CREATE DATABASE IF NOT EXISTS fashion_shop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE fashion_shop;

-- =====================================================
-- BẢNG CƠ SỞ
-- =====================================================

-- Bảng Role (Vai trò)
CREATE TABLE role (
    roleId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    roleName VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    isActive BOOLEAN DEFAULT TRUE,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Bảng Permission (Quyền)
CREATE TABLE permission (
    permissionId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    permissionName VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    isActive BOOLEAN DEFAULT TRUE,
    apiPath VARCHAR(255),
    method ENUM('GET', 'POST', 'PUT', 'PATCH', 'DELETE') NOT NULL,
    module VARCHAR(50),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Bảng trung gian Role_Permission
CREATE TABLE role_permission (
    roleId VARCHAR(36),
    permissionId VARCHAR(36),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (roleId, permissionId),
    FOREIGN KEY (roleId) REFERENCES role(roleId) ON DELETE CASCADE,
    FOREIGN KEY (permissionId) REFERENCES permission(permissionId) ON DELETE CASCADE
);

-- Bảng User (Người dùng)
CREATE TABLE user (
    userId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    fullName VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    gender ENUM('Female', 'Male', 'Other'),
    address TEXT,
    password VARCHAR(255) NOT NULL,
    refreshToken TEXT,
    isActive BOOLEAN DEFAULT TRUE,
    roleId VARCHAR(36),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (roleId) REFERENCES role(roleId) ON DELETE SET NULL
);

-- Bảng Category (Danh mục)
CREATE TABLE category (
    categoryId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    categoryName VARCHAR(100) NOT NULL UNIQUE,
    parentCategoryId VARCHAR(36) NULL,
    slug VARCHAR(150) NOT NULL UNIQUE,
    images JSON,
    isActive BOOLEAN DEFAULT TRUE,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (parentCategoryId) REFERENCES category(categoryId) ON DELETE SET NULL
);

-- Bảng Product (Sản phẩm) - XÓA cột images JSON
CREATE TABLE product (
    productId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    sku VARCHAR(50) NOT NULL UNIQUE,
    productName VARCHAR(200) NOT NULL,
    description TEXT,
    stock INT DEFAULT 0 CHECK (stock >= 0),
    price DECIMAL(15, 2) NOT NULL CHECK (price > 0),
    categoryId VARCHAR(36),
    discount DECIMAL(5, 2) DEFAULT 0 CHECK (discount >= 0 AND discount <= 100),
    isActive BOOLEAN DEFAULT TRUE,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (categoryId) REFERENCES category(categoryId) ON DELETE SET NULL
);

-- Bảng Image (Hình ảnh) - Sử dụng bảng này thay vì JSON
CREATE TABLE image (
    imageId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    productId VARCHAR(36) NOT NULL,
    urlImage VARCHAR(500) NOT NULL,
    altText VARCHAR(200),
    isMain BOOLEAN DEFAULT FALSE,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (productId) REFERENCES product(productId) ON DELETE CASCADE
);

-- Bảng ProductVariant (Biến thể sản phẩm)
CREATE TABLE product_variant (
    variantId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    productId VARCHAR(36) NOT NULL,
    size ENUM('XS', 'S', 'M', 'L', 'XL', 'XXL'),
    color VARCHAR(50),
    stock INT DEFAULT 0 CHECK (stock >= 0),
    skuVariant VARCHAR(50) NOT NULL UNIQUE,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (productId) REFERENCES product(productId) ON DELETE CASCADE
);

-- Bảng Cart (Giỏ hàng)
CREATE TABLE cart (
    cartId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    userId VARCHAR(36) NOT NULL UNIQUE,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (userId) REFERENCES user(userId) ON DELETE CASCADE
);

-- Bảng CartItem (Mục giỏ hàng)
CREATE TABLE cart_item (
    cartItemId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    cartId VARCHAR(36) NOT NULL,
    variantId VARCHAR(36) NOT NULL,
    quantity INT DEFAULT 1 CHECK (quantity >= 1),
    unitPrice DECIMAL(15, 2) NOT NULL,
    totalPrice DECIMAL(15, 2) AS (quantity * unitPrice) STORED,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (cartId) REFERENCES cart(cartId) ON DELETE CASCADE,
    FOREIGN KEY (variantId) REFERENCES product_variant(variantId) ON DELETE CASCADE,
    UNIQUE KEY unique_cart_variant (cartId, variantId)
);

-- Bảng Order (Đơn hàng)
CREATE TABLE `order` (
    orderId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    userId VARCHAR(36) NOT NULL,
    totalAmount DECIMAL(15, 2) NOT NULL CHECK (totalAmount >= 0),
    paymentMethod ENUM('COD', 'Bank_Transfer') NOT NULL,
    orderStatus ENUM('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled') DEFAULT 'Pending',
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (userId) REFERENCES user(userId) ON DELETE RESTRICT
);

-- Bảng OrderItem (Mục đơn hàng)
CREATE TABLE order_item (
    orderItemId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    orderId VARCHAR(36) NOT NULL,
    variantId VARCHAR(36) NOT NULL,
    quantity INT DEFAULT 1 CHECK (quantity >= 1),
    unitPrice DECIMAL(15, 2) NOT NULL CHECK (unitPrice >= 0),
    totalPrice DECIMAL(15, 2) AS (quantity * unitPrice) STORED,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (orderId) REFERENCES `order`(orderId) ON DELETE CASCADE,
    FOREIGN KEY (variantId) REFERENCES product_variant(variantId) ON DELETE RESTRICT
);

-- Bảng OrderAddress (Địa chỉ đơn hàng)
CREATE TABLE order_address (
    addressId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    orderId VARCHAR(36) NOT NULL,
    recipientName VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    addressLine TEXT NOT NULL,
    ward VARCHAR(100),
    district VARCHAR(100),
    city VARCHAR(100),
    note TEXT,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (orderId) REFERENCES `order`(orderId) ON DELETE CASCADE
);

-- Bảng Payment (Thanh toán)
CREATE TABLE payment (
    paymentId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    orderId VARCHAR(36) NOT NULL UNIQUE,
    method ENUM('COD', 'Bank_Transfer') NOT NULL,
    status ENUM('Pending', 'Success', 'Failed') DEFAULT 'Pending',
    amount DECIMAL(15, 2) NOT NULL,
    paidAt TIMESTAMP NULL,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (orderId) REFERENCES `order`(orderId) ON DELETE CASCADE
);

-- Bảng Payment_Transaction (Giao dịch thanh toán)
CREATE TABLE payment_transaction (
    transactionId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    paymentId VARCHAR(36) NOT NULL,
    gateway ENUM('Momo', 'VNPay') NOT NULL,
    txnRef VARCHAR(100) NOT NULL,
    gatewayTxnId VARCHAR(100),
    responseMessage TEXT,
    secureHash VARCHAR(255),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (paymentId) REFERENCES payment(paymentId) ON DELETE CASCADE
);

-- Bảng Review (Đánh giá)
CREATE TABLE review (
    reviewId VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    productId VARCHAR(36) NOT NULL,
    userId VARCHAR(36) NOT NULL,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    image JSON,
    isApproved BOOLEAN DEFAULT FALSE,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (productId) REFERENCES product(productId) ON DELETE CASCADE,
    FOREIGN KEY (userId) REFERENCES user(userId) ON DELETE CASCADE
);

-- =====================================================
-- TẠO INDEXES ĐỂ TỐI ƯU HIỆU SUẤT
-- =====================================================
CREATE INDEX idx_user_email ON user(email);
CREATE INDEX idx_user_phone ON user(phone);
CREATE INDEX idx_user_role ON user(roleId);
CREATE INDEX idx_product_category ON product(categoryId);
CREATE INDEX idx_product_sku ON product(sku);
CREATE INDEX idx_variant_product ON product_variant(productId);
CREATE INDEX idx_variant_sku ON product_variant(skuVariant);
CREATE INDEX idx_order_user ON `order`(userId);
CREATE INDEX idx_order_status ON `order`(orderStatus);
CREATE INDEX idx_orderitem_order ON order_item(orderId);
CREATE INDEX idx_cartitem_cart ON cart_item(cartId);
CREATE INDEX idx_review_product ON review(productId);
CREATE INDEX idx_review_user ON review(userId);
CREATE INDEX idx_category_parent ON category(parentCategoryId);

-- =====================================================
-- INSERT DỮ LIỆU MẪU
-- =====================================================

-- 1. Insert Role
INSERT INTO role (roleName, description) VALUES
('customer', 'Khách hàng đã đăng ký'),
('admin', 'Quản trị viên hệ thống'),
('staff', 'Nhân viên giao hàng');

-- 2. Insert Permission
INSERT INTO permission (permissionName, description, apiPath, method, module) VALUES
('view_products', 'Xem danh sách sản phẩm', '/api/products', 'GET', 'products'),
('create_product', 'Tạo sản phẩm mới', '/api/products', 'POST', 'products'),
('update_product', 'Cập nhật sản phẩm', '/api/products/:id', 'PUT', 'products'),
('delete_product', 'Xóa sản phẩm', '/api/products/:id', 'DELETE', 'products'),
('manage_users', 'Quản lý người dùng', '/api/users', 'GET', 'users'),
('view_orders', 'Xem đơn hàng', '/api/orders', 'GET', 'orders'),
('update_order_status', 'Cập nhật trạng thái đơn', '/api/orders/:id/status', 'PATCH', 'orders'),
('manage_categories', 'Quản lý danh mục', '/api/categories', 'POST', 'categories'),
('manage_reviews', 'Quản lý đánh giá', '/api/reviews', 'PATCH', 'reviews'),
('view_statistics', 'Xem thống kê', '/api/statistics', 'GET', 'statistics');

-- 3. Gán quyền cho Admin (tất cả quyền)
INSERT INTO role_permission (roleId, permissionId)
SELECT 
    (SELECT roleId FROM role WHERE roleName = 'admin'),
    permissionId
FROM permission;

-- 4. Gán quyền cho Customer (chỉ xem sản phẩm và đơn hàng)
INSERT INTO role_permission (roleId, permissionId) VALUES
((SELECT roleId FROM role WHERE roleName = 'customer'),
 (SELECT permissionId FROM permission WHERE permissionName = 'view_products')),
((SELECT roleId FROM role WHERE roleName = 'customer'),
 (SELECT permissionId FROM permission WHERE permissionName = 'view_orders'));

-- 5. Gán quyền cho Staff (xem và cập nhật đơn hàng)
INSERT INTO role_permission (roleId, permissionId) VALUES
((SELECT roleId FROM role WHERE roleName = 'staff'),
 (SELECT permissionId FROM permission WHERE permissionName = 'view_orders')),
((SELECT roleId FROM role WHERE roleName = 'staff'),
 (SELECT permissionId FROM permission WHERE permissionName = 'update_order_status'));

-- 6. Insert Category
INSERT INTO category (categoryName, slug, isActive) VALUES
('Thời trang Nam', 'thoi-trang-nam', TRUE),
('Thời trang Nữ', 'thoi-trang-nu', TRUE),
('Phụ kiện', 'phu-kien', TRUE);

-- 7. Insert User với roleId
INSERT INTO user (fullName, email, phone, gender, address, password, roleId) VALUES
('Nguyễn Văn A', 'nguyenvana@gmail.com', '0901234567', 'Male', 
 '123 Đường ABC, Quận 1, TP.HCM', '$2a$10$abcdefghijklmnopqrstuvwxyz', 
 (SELECT roleId FROM role WHERE roleName = 'customer')),
 
('Trần Thị B', 'tranthib@gmail.com', '0912345678', 'Female', 
 '456 Đường XYZ, Quận 3, TP.HCM', '$2a$10$abcdefghijklmnopqrstuvwxyz', 
 (SELECT roleId FROM role WHERE roleName = 'customer')),
 
('Admin User', 'admin@fashionshop.com', '0923456789', 'Male', 
 'Văn phòng Fashion Shop, Quận 1, TP.HCM', '$2a$10$abcdefghijklmnopqrstuvwxyz', 
 (SELECT roleId FROM role WHERE roleName = 'admin')),
 
('Nhân viên Giao hàng', 'staff@fashionshop.com', '0934567890', 'Male', 
 'Kho hàng Fashion Shop, Quận 7, TP.HCM', '$2a$10$abcdefghijklmnopqrstuvwxyz', 
 (SELECT roleId FROM role WHERE roleName = 'staff'));

-- 8. Insert Product với categoryId
INSERT INTO product (sku, productName, description, stock, price, categoryId, discount, isActive) VALUES
('SP001', 'Áo Sơ Mi Nam Trắng', 'Áo sơ mi nam chất liệu cotton cao cấp, form regular fit phù hợp đi làm và dự tiệc', 
 100, 299000, 
 (SELECT categoryId FROM category WHERE categoryName = 'Thời trang Nam'), 10, TRUE),
 
('SP002', 'Quần Jean Nam Xanh', 'Quần jean nam form slim fit, chất liệu denim co giãn thoải mái', 
 80, 499000, 
 (SELECT categoryId FROM category WHERE categoryName = 'Thời trang Nam'), 15, TRUE),
 
('SP003', 'Váy Đầm Nữ Hoa', 'Váy đầm nữ họa tiết hoa nhẹ nhàng, thiết kế dáng A thanh lịch', 
 50, 399000, 
 (SELECT categoryId FROM category WHERE categoryName = 'Thời trang Nữ'), 0, TRUE),
 
('SP004', 'Áo Thun Nam Basic', 'Áo thun nam cotton 100%, form rộng thoải mái', 
 120, 149000, 
 (SELECT categoryId FROM category WHERE categoryName = 'Thời trang Nam'), 5, TRUE),
 
('SP005', 'Túi Xách Nữ Da', 'Túi xách nữ da PU cao cấp, nhiều ngăn tiện lợi', 
 30, 350000, 
 (SELECT categoryId FROM category WHERE categoryName = 'Phụ kiện'), 20, TRUE);

-- 9. Insert Image cho sản phẩm
INSERT INTO image (productId, urlImage, altText, isMain) VALUES
-- Áo Sơ Mi Nam Trắng
((SELECT productId FROM product WHERE sku = 'SP001'), 
 'https://example.com/images/sp001-main.jpg', 'Áo Sơ Mi Nam Trắng - Mặt trước', TRUE),
((SELECT productId FROM product WHERE sku = 'SP001'), 
 'https://example.com/images/sp001-2.jpg', 'Áo Sơ Mi Nam Trắng - Mặt sau', FALSE),
((SELECT productId FROM product WHERE sku = 'SP001'), 
 'https://example.com/images/sp001-3.jpg', 'Áo Sơ Mi Nam Trắng - Chi tiết', FALSE),

-- Quần Jean Nam Xanh
((SELECT productId FROM product WHERE sku = 'SP002'), 
 'https://example.com/images/sp002-main.jpg', 'Quần Jean Nam Xanh - Mặt trước', TRUE),
((SELECT productId FROM product WHERE sku = 'SP002'), 
 'https://example.com/images/sp002-2.jpg', 'Quần Jean Nam Xanh - Mặt sau', FALSE),

-- Váy Đầm Nữ Hoa
((SELECT productId FROM product WHERE sku = 'SP003'), 
 'https://example.com/images/sp003-main.jpg', 'Váy Đầm Nữ Hoa - Mặt trước', TRUE),
((SELECT productId FROM product WHERE sku = 'SP003'), 
 'https://example.com/images/sp003-2.jpg', 'Váy Đầm Nữ Hoa - Mặt sau', FALSE),

-- Áo Thun Nam Basic
((SELECT productId FROM product WHERE sku = 'SP004'), 
 'https://example.com/images/sp004-main.jpg', 'Áo Thun Nam Basic', TRUE),

-- Túi Xách Nữ Da
((SELECT productId FROM product WHERE sku = 'SP005'), 
 'https://example.com/images/sp005-main.jpg', 'Túi Xách Nữ Da', TRUE);

-- 10. Insert ProductVariant
INSERT INTO product_variant (productId, size, color, stock, skuVariant) VALUES
-- Áo Sơ Mi Nam Trắng
((SELECT productId FROM product WHERE sku = 'SP001'), 'M', 'Trắng', 30, 'SP001-M-WHITE'),
((SELECT productId FROM product WHERE sku = 'SP001'), 'L', 'Trắng', 40, 'SP001-L-WHITE'),
((SELECT productId FROM product WHERE sku = 'SP001'), 'XL', 'Trắng', 30, 'SP001-XL-WHITE'),

-- Quần Jean Nam Xanh
((SELECT productId FROM product WHERE sku = 'SP002'), 'M', 'Xanh đậm', 25, 'SP002-M-DBLUE'),
((SELECT productId FROM product WHERE sku = 'SP002'), 'L', 'Xanh đậm', 30, 'SP002-L-DBLUE'),
((SELECT productId FROM product WHERE sku = 'SP002'), 'XL', 'Xanh đậm', 25, 'SP002-XL-DBLUE'),

-- Váy Đầm Nữ Hoa
((SELECT productId FROM product WHERE sku = 'SP003'), 'S', 'Hồng', 15, 'SP003-S-PINK'),
((SELECT productId FROM product WHERE sku = 'SP003'), 'M', 'Hồng', 20, 'SP003-M-PINK'),
((SELECT productId FROM product WHERE sku = 'SP003'), 'L', 'Hồng', 15, 'SP003-L-PINK'),

-- Áo Thun Nam Basic
((SELECT productId FROM product WHERE sku = 'SP004'), 'M', 'Đen', 40, 'SP004-M-BLACK'),
((SELECT productId FROM product WHERE sku = 'SP004'), 'L', 'Đen', 40, 'SP004-L-BLACK'),
((SELECT productId FROM product WHERE sku = 'SP004'), 'XL', 'Đen', 40, 'SP004-XL-BLACK'),

-- Túi Xách Nữ Da (không có size)
((SELECT productId FROM product WHERE sku = 'SP005'), NULL, 'Nâu', 15, 'SP005-BROWN'),
((SELECT productId FROM product WHERE sku = 'SP005'), NULL, 'Đen', 15, 'SP005-BLACK');

-- 11. Insert Cart cho user
INSERT INTO cart (userId) VALUES
((SELECT userId FROM user WHERE email = 'nguyenvana@gmail.com')),
((SELECT userId FROM user WHERE email = 'tranthib@gmail.com'));

-- 12. Insert CartItem (giỏ hàng mẫu)
INSERT INTO cart_item (cartId, variantId, quantity, unitPrice) VALUES
-- Giỏ hàng của Nguyễn Văn A
((SELECT cartId FROM cart WHERE userId = (SELECT userId FROM user WHERE email = 'nguyenvana@gmail.com')),
 (SELECT variantId FROM product_variant WHERE skuVariant = 'SP001-L-WHITE'),
 2, 269100), -- Giá sau giảm 10%
 
((SELECT cartId FROM cart WHERE userId = (SELECT userId FROM user WHERE email = 'nguyenvana@gmail.com')),
 (SELECT variantId FROM product_variant WHERE skuVariant = 'SP004-L-BLACK'),
 1, 141550); -- Giá sau giảm 5%

-- =====================================================
-- HOÀN THÀNH
-- =====================================================