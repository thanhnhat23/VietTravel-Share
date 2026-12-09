-- =====================================================
-- VietTravel Share - Co so du lieu MySQL
-- Cach chay: mo MySQL Workbench -> File > Open SQL Script -> chon file nay -> bam nut tia set (Execute)
-- Hoac dung dong lenh: mysql -u root -p < travel_share.sql
-- =====================================================

DROP DATABASE IF EXISTS travel_share;
CREATE DATABASE travel_share CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE travel_share;

SET NAMES utf8mb4;

-- =====================================================
-- 1. TAO BANG
-- =====================================================

CREATE TABLE users (
    user_id    INT AUTO_INCREMENT PRIMARY KEY,
    username   VARCHAR(50)  NOT NULL UNIQUE,
    password   VARCHAR(100) NOT NULL,
    fullname   VARCHAR(100) NOT NULL,
    email      VARCHAR(100),
    role       VARCHAR(10)  NOT NULL DEFAULT 'user',    -- 'user' | 'admin'
    status     VARCHAR(10)  NOT NULL DEFAULT 'active',  -- 'active' | 'locked'
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE provinces (
    province_id   INT AUTO_INCREMENT PRIMARY KEY,
    province_name VARCHAR(100) NOT NULL UNIQUE,
    region        VARCHAR(20)  NOT NULL,                -- 'Miền Bắc' | 'Miền Trung' | 'Miền Nam'
    note          VARCHAR(255)
);

CREATE TABLE categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description   VARCHAR(255)
);

CREATE TABLE places (
    place_id    INT AUTO_INCREMENT PRIMARY KEY,
    title       VARCHAR(200) NOT NULL,
    description TEXT         NOT NULL,
    address     VARCHAR(255),
    image_url   VARCHAR(255),
    province_id INT NOT NULL,
    category_id INT NOT NULL,
    user_id     INT NOT NULL,
    status      VARCHAR(10) NOT NULL DEFAULT 'pending', -- 'pending' | 'approved' | 'rejected'
    views       INT NOT NULL DEFAULT 0,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    -- Khong cho xoa tinh / danh muc neu con dia diem dang dung
    CONSTRAINT fk_places_province FOREIGN KEY (province_id) REFERENCES provinces(province_id),
    CONSTRAINT fk_places_category FOREIGN KEY (category_id) REFERENCES categories(category_id),
    -- Xoa nguoi dung thi xoa luon bai cua ho
    CONSTRAINT fk_places_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE reviews (
    review_id  INT AUTO_INCREMENT PRIMARY KEY,
    place_id   INT NOT NULL,
    user_id    INT NOT NULL,
    rating     INT NOT NULL,
    comment    TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT fk_reviews_place FOREIGN KEY (place_id) REFERENCES places(place_id) ON DELETE CASCADE,
    CONSTRAINT fk_reviews_user  FOREIGN KEY (user_id)  REFERENCES users(user_id)   ON DELETE CASCADE
);

-- =====================================================
-- 2. DU LIEU MAU: 34 TINH / THANH PHO SAU SAP NHAP 2025
-- =====================================================

INSERT INTO provinces (province_id, province_name, region, note) VALUES
(1,  'TP. Hà Nội',      'Miền Bắc',   'Giữ nguyên'),
(2,  'TP. Hồ Chí Minh', 'Miền Nam',   'Hợp nhất TP. Hồ Chí Minh, Bình Dương và Bà Rịa - Vũng Tàu'),
(3,  'TP. Hải Phòng',   'Miền Bắc',   'Hợp nhất TP. Hải Phòng và Hải Dương'),
(4,  'TP. Đà Nẵng',     'Miền Trung', 'Hợp nhất TP. Đà Nẵng và Quảng Nam'),
(5,  'TP. Cần Thơ',     'Miền Nam',   'Hợp nhất TP. Cần Thơ, Sóc Trăng và Hậu Giang'),
(6,  'TP. Huế',         'Miền Trung', 'Giữ nguyên'),
(7,  'Tuyên Quang',     'Miền Bắc',   'Hợp nhất Hà Giang và Tuyên Quang'),
(8,  'Cao Bằng',        'Miền Bắc',   'Giữ nguyên'),
(9,  'Lào Cai',         'Miền Bắc',   'Hợp nhất Lào Cai và Yên Bái'),
(10, 'Thái Nguyên',     'Miền Bắc',   'Hợp nhất Bắc Kạn và Thái Nguyên'),
(11, 'Lai Châu',        'Miền Bắc',   'Giữ nguyên'),
(12, 'Điện Biên',       'Miền Bắc',   'Giữ nguyên'),
(13, 'Sơn La',          'Miền Bắc',   'Giữ nguyên'),
(14, 'Lạng Sơn',        'Miền Bắc',   'Giữ nguyên'),
(15, 'Phú Thọ',         'Miền Bắc',   'Hợp nhất Vĩnh Phúc, Hòa Bình và Phú Thọ'),
(16, 'Bắc Ninh',        'Miền Bắc',   'Hợp nhất Bắc Giang và Bắc Ninh'),
(17, 'Quảng Ninh',      'Miền Bắc',   'Giữ nguyên'),
(18, 'Hưng Yên',        'Miền Bắc',   'Hợp nhất Thái Bình và Hưng Yên'),
(19, 'Ninh Bình',       'Miền Bắc',   'Hợp nhất Hà Nam, Nam Định và Ninh Bình'),
(20, 'Thanh Hóa',       'Miền Trung', 'Giữ nguyên'),
(21, 'Nghệ An',         'Miền Trung', 'Giữ nguyên'),
(22, 'Hà Tĩnh',         'Miền Trung', 'Giữ nguyên'),
(23, 'Quảng Trị',       'Miền Trung', 'Hợp nhất Quảng Bình và Quảng Trị'),
(24, 'Quảng Ngãi',      'Miền Trung', 'Hợp nhất Kon Tum và Quảng Ngãi'),
(25, 'Gia Lai',         'Miền Trung', 'Hợp nhất Bình Định và Gia Lai'),
(26, 'Khánh Hòa',       'Miền Trung', 'Hợp nhất Ninh Thuận và Khánh Hòa'),
(27, 'Lâm Đồng',        'Miền Trung', 'Hợp nhất Đắk Nông, Bình Thuận và Lâm Đồng'),
(28, 'Đắk Lắk',         'Miền Trung', 'Hợp nhất Phú Yên và Đắk Lắk'),
(29, 'Đồng Nai',        'Miền Nam',   'Hợp nhất Bình Phước và Đồng Nai'),
(30, 'Tây Ninh',        'Miền Nam',   'Hợp nhất Long An và Tây Ninh'),
(31, 'Vĩnh Long',       'Miền Nam',   'Hợp nhất Bến Tre, Trà Vinh và Vĩnh Long'),
(32, 'Đồng Tháp',       'Miền Nam',   'Hợp nhất Tiền Giang và Đồng Tháp'),
(33, 'An Giang',        'Miền Nam',   'Hợp nhất Kiên Giang và An Giang'),
(34, 'Cà Mau',          'Miền Nam',   'Hợp nhất Bạc Liêu và Cà Mau');

-- =====================================================
-- 3. DU LIEU MAU: 6 DANH MUC
-- =====================================================

INSERT INTO categories (category_id, category_name, description) VALUES
(1, 'Biển đảo',        'Bãi biển, vịnh và đảo đẹp'),
(2, 'Núi rừng',        'Đèo, núi, cao nguyên và trekking'),
(3, 'Di sản văn hóa',  'Di tích lịch sử, phố cổ, kiến trúc truyền thống'),
(4, 'Ẩm thực',         'Chợ, phố ẩm thực và đặc sản địa phương'),
(5, 'Sinh thái',       'Vườn quốc gia, rừng ngập mặn, hang động'),
(6, 'Nghỉ dưỡng',      'Khu nghỉ dưỡng, resort và thành phố du lịch');

-- =====================================================
-- 4. DU LIEU MAU: 5 TAI KHOAN
-- =====================================================

INSERT INTO users (user_id, username, password, fullname, email, role, status) VALUES
(1, 'admin',     '123456', 'Quản Trị Viên',   'admin@viettravel.vn',     'admin', 'active'),
(2, 'minhanh',   '123456', 'Nguyễn Minh Anh', 'minhanh@viettravel.vn',   'user',  'active'),
(3, 'hoangnam',  '123456', 'Trần Hoàng Nam',  'hoangnam@viettravel.vn',  'user',  'active'),
(4, 'thuytrang', '123456', 'Lê Thùy Trang',   'thuytrang@viettravel.vn', 'user',  'active'),
(5, 'quocbao',   '123456', 'Phạm Quốc Bảo',   'quocbao@viettravel.vn',   'user',  'active');

-- =====================================================
-- 5. DU LIEU MAU: 19 DIA DIEM
-- (province_id, category_id, user_id) tuong ung cac bang tren
-- =====================================================

INSERT INTO places (place_id, title, description, address, image_url, province_id, category_id, user_id, status, views) VALUES
(1,  'Vịnh Hạ Long',
     'Di sản thiên nhiên thế giới với hàng nghìn đảo đá vôi. Nên đi thuyền kayak buổi sáng để ngắm vịnh yên tĩnh.',
     'Thành phố Hạ Long, Quảng Ninh', 'assets/images/places/halong.jpg', 17, 1, 2, 'approved', 1200),
(2,  'Phố cổ Hội An',
     'Phố cổ với đèn lồng rực rỡ về đêm, nhiều quán cao lầu và bánh mì ngon. Nên đi vào buổi tối để thả đèn hoa đăng.',
     'Phường Hội An, Đà Nẵng', 'assets/images/places/hoian.jpg', 4, 3, 2, 'approved', 980),
(3,  'Thị xã Sa Pa',
     'Ruộng bậc thang, bản làng người H''Mông và đỉnh Fansipan. Mùa lúa chín (tháng 9-10) là đẹp nhất.',
     'Sa Pa, Lào Cai', 'assets/images/places/sapa.jpg', 9, 2, 2, 'approved', 870),
(4,  'Đảo Phú Quốc',
     'Đảo ngọc với bãi Sao, bãi Dài và các resort cao cấp. Có thể lặn ngắm san hô và thưởng thức hải sản.',
     'Đặc khu Phú Quốc, An Giang', 'assets/images/places/phuquoc.jpg', 33, 6, 2, 'pending', 0),
(5,  'Khu danh thắng Tràng An',
     'Quần thể hang động và núi đá vôi, đi thuyền qua các hang xuyên thủy rất thú vị. Di sản thế giới UNESCO.',
     'Hoa Lư, Ninh Bình', 'assets/images/places/trangan.jpg', 19, 5, 3, 'approved', 640),
(6,  'Bà Nà Hills',
     'Khu du lịch trên đỉnh núi với Cầu Vàng nổi tiếng, cáp treo dài và khí hậu mát mẻ quanh năm.',
     'Hòa Vang, Đà Nẵng', 'assets/images/places/banahills.jpg', 4, 6, 3, 'approved', 760),
(7,  'Thành phố Đà Lạt',
     'Thành phố ngàn hoa với hồ Xuân Hương, đồi chè và nhiều quán cà phê view đẹp. Khí hậu se lạnh quanh năm.',
     'Đà Lạt, Lâm Đồng', 'assets/images/places/dalat.jpg', 27, 6, 3, 'pending', 0),
(8,  'Đại Nội Huế',
     'Kinh thành triều Nguyễn với cung điện, lăng tẩm và nhã nhạc cung đình. Nên thuê hướng dẫn viên để hiểu lịch sử.',
     'Phường Thuận Hóa, TP. Huế', 'assets/images/places/dainoihue.jpg', 6, 3, 4, 'approved', 540),
(9,  'Chợ nổi Cái Răng',
     'Chợ nổi trên sông lớn nhất miền Tây, mua bán trái cây và ăn hủ tiếu ngay trên thuyền. Đi từ 5-7 giờ sáng.',
     'Cái Răng, TP. Cần Thơ', 'assets/images/places/cairang.jpg', 5, 4, 4, 'approved', 430),
(10, 'Đồi cát Mũi Né',
     'Đồi cát bay và suối Tiên, có thể trượt cát và ngắm bình minh. Nội dung bài còn quá sơ sài.',
     'Mũi Né, Lâm Đồng', 'assets/images/places/muine.jpg', 27, 1, 4, 'rejected', 5),
(11, 'Biển Nha Trang',
     'Bãi biển dài với nước trong xanh, nhiều tour lặn biển và đảo Hòn Mun. Hải sản tươi và giá hợp lý.',
     'Nha Trang, Khánh Hòa', 'assets/images/places/nhatrang.jpg', 26, 1, 5, 'approved', 910),
(12, 'Vườn quốc gia Phong Nha - Kẻ Bàng',
     'Nơi có hang Sơn Đoòng và nhiều hang động đẹp. Di sản thiên nhiên thế giới, phù hợp người thích khám phá.',
     'Bố Trạch, Quảng Trị', 'assets/images/places/phongnha.jpg', 23, 5, 5, 'approved', 580),
(13, 'Ẩm thực phố cổ Hà Nội',
     'Phở, bún chả, chả cá Lã Vọng và cà phê trứng quanh khu phố cổ. Nên đi bộ khám phá các con phố nhỏ.',
     'Hoàn Kiếm, TP. Hà Nội', 'assets/images/places/hanoi_food.jpg', 1, 4, 5, 'pending', 0),
(14, 'Đèo Mã Pì Lèng',
     'Một trong tứ đại đỉnh đèo của Việt Nam với view sông Nho Quế bên dưới vực sâu. Nên đi xe máy vào mùa khô.',
     'Đồng Văn, Tuyên Quang', 'assets/images/places/mapileng.jpg', 7, 2, 2, 'approved', 690),
(15, 'Đảo Cát Bà',
     'Đảo lớn nhất vịnh Hạ Long với bãi tắm đẹp, vườn quốc gia và vịnh Lan Hạ. Phù hợp đi nghỉ cuối tuần.',
     'Cát Hải, TP. Hải Phòng', 'assets/images/places/catba.jpg', 3, 1, 3, 'approved', 350),
(16, 'Địa đạo Củ Chi',
     'Hệ thống đường hầm thời chiến dài hàng trăm km, có thể chui thử hầm và thưởng thức củ mì.',
     'Củ Chi, TP. Hồ Chí Minh', 'assets/images/places/cuchi.jpg', 2, 3, 4, 'approved', 410),
(17, 'Rừng U Minh Hạ',
     'Rừng tràm ngập nước với hệ sinh thái phong phú, đi xuồng len lỏi giữa rừng và ngắm chim.',
     'U Minh, Cà Mau', 'assets/images/places/uminhha.jpg', 34, 5, 5, 'approved', 220),
(18, 'Ghềnh Đá Đĩa',
     'Những khối đá hình lục giác xếp chồng bên bờ biển, kỳ quan thiên nhiên độc đáo, ngắm bình minh rất đẹp.',
     'Tuy An, Đắk Lắk', 'assets/images/places/ghenhdadia.jpg', 28, 2, 2, 'approved', 300),
(19, 'Bãi Sau Vũng Tàu',
     'Bãi biển gần Sài Gòn, phù hợp đi trong ngày, nhiều quán hải sản và cà phê ven biển.',
     'Vũng Tàu, TP. Hồ Chí Minh', 'assets/images/places/vungtau.jpg', 2, 1, 3, 'approved', 470);

-- =====================================================
-- 6. DU LIEU MAU: 13 DANH GIA (chi danh gia dia diem da duyet)
-- =====================================================

INSERT INTO reviews (place_id, user_id, rating, comment) VALUES
(1,  3, 5, 'Cảnh đẹp tuyệt vời, đi thuyền buổi sáng rất yên tĩnh.'),
(1,  4, 4, 'Đẹp nhưng cuối tuần khá đông khách.'),
(2,  5, 5, 'Buổi tối đèn lồng rất đẹp, đồ ăn ngon.'),
(2,  3, 4, 'Nên đi sớm để tránh đông đúc.'),
(3,  4, 5, 'Mùa lúa chín đẹp như tranh.'),
(5,  2, 5, 'Đi thuyền qua các hang rất thú vị.'),
(6,  4, 4, 'Cầu Vàng đẹp, vé hơi đắt nhưng đáng đi.'),
(8,  2, 5, 'Rất nhiều thứ để tìm hiểu về lịch sử triều Nguyễn.'),
(9,  5, 4, 'Dậy sớm đi chợ nổi rất đáng, hủ tiếu trên thuyền ngon.'),
(11, 2, 4, 'Biển đẹp, hải sản tươi.'),
(12, 3, 5, 'Hang động hoành tráng, hướng dẫn viên nhiệt tình.'),
(14, 5, 5, 'Cung đường tuyệt đẹp, nhớ đi cẩn thận.'),
(16, 2, 3, 'Thú vị nhưng hầm khá chật.');

-- =====================================================
-- 7. KIEM TRA NHANH (bo comment de chay thu)
-- =====================================================
-- SELECT COUNT(*) FROM provinces;   -- 34
-- SELECT COUNT(*) FROM categories;  -- 6
-- SELECT COUNT(*) FROM users;       -- 5
-- SELECT COUNT(*) FROM places;      -- 19
-- SELECT COUNT(*) FROM reviews;     -- 13
