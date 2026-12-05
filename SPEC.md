# ĐẶC TẢ HỆ THỐNG (SPECIFICATION)
## Website Chia Sẻ Địa Điểm Du Lịch — VietTravel Share (JSP / Servlet MVC)

---

## 1. Tổng quan & Mục tiêu
**VietTravel Share** là ứng dụng web chia sẻ địa điểm du lịch tại Việt Nam, xây dựng bằng **Java JSP / Servlet** theo kiến trúc **MVC** và cơ sở dữ liệu **MySQL**.

### Nguyên tắc triển khai
- **Xác thực & phân quyền đơn giản**: so sánh trực tiếp `username` và `password` với cơ sở dữ liệu (không dùng băm mật khẩu SHA/BCrypt).
- **Kiểm tra dữ liệu gọn nhẹ**: kiểm tra rỗng, độ dài tối thiểu, so sánh chuỗi trực tiếp — hạn chế tối đa biểu thức chính quy phức tạp (như `[0-9]{10}`).
- **Cập nhật đầy đủ 34 tỉnh, thành phố Việt Nam sau sáp nhập hành chính (2025)**.

---

## 2. Phân tích Actor & Use Case

| Actor | Kế thừa | Chức năng (Use Case) |
| :--- | :--- | :--- |
| **Guest (Khách)** | — | - Xem danh sách địa điểm (đã duyệt)<br>- Tìm kiếm địa điểm theo từ khóa, 34 tỉnh/thành, danh mục, vùng miền<br>- Xem chi tiết địa điểm & xem đánh giá/bình luận<br>- Đăng ký tài khoản mới |
| **User (Thành viên)** | Guest | - Đăng nhập / Đăng xuất<br>- Thêm địa điểm mới (mặc định trạng thái `pending` chờ Admin duyệt)<br>- Xem danh sách bài viết của mình (`my-places`)<br>- Cập nhật địa điểm của mình<br>- Xóa địa điểm của mình<br>- Gửi đánh giá (1–5 sao) & bình luận cho địa điểm |
| **Admin (Quản trị viên)** | User | - Xem thống kê tổng quan (tổng địa điểm, chờ duyệt, đã duyệt, người dùng, danh mục)<br>- Quản lý tất cả địa điểm: Duyệt (`approved`), Từ chối (`rejected`), Sửa, Xóa<br>- Quản lý Danh mục (Thêm, Sửa, Xóa)<br>- Quản lý Người dùng (Sửa thông tin, phân quyền `user`/`admin`, khóa/mở khóa `active`/`locked`, Xóa) |

---

## 3. Kiến trúc MVC

```text
VietTravel-Share/
├── SPEC.md
├── PLAN_TODO.md
├── database/
│   └── travel_share.sql
└── src/main/
    ├── java/
    │   ├── controller/
    │   │   ├── HomeServlet.java
    │   │   ├── PlaceDetailServlet.java
    │   │   ├── LoginServlet.java
    │   │   ├── RegisterServlet.java
    │   │   ├── LogoutServlet.java
    │   │   ├── MyPlacesServlet.java
    │   │   ├── PlaceAddServlet.java
    │   │   ├── PlaceEditServlet.java
    │   │   ├── PlaceDeleteServlet.java
    │   │   ├── ReviewAddServlet.java
    │   │   ├── AdminPlacesServlet.java
    │   │   ├── AdminCategoriesServlet.java
    │   │   └── AdminUsersServlet.java
    │   ├── model/
    │   │   ├── bean/
    │   │   │   ├── User.java
    │   │   │   ├── Province.java
    │   │   │   ├── Category.java
    │   │   │   ├── Place.java
    │   │   │   └── Review.java
    │   │   ├── dao/
    │   │   │   ├── UserDAO.java
    │   │   │   ├── ProvinceDAO.java
    │   │   │   ├── CategoryDAO.java
    │   │   │   ├── PlaceDAO.java
    │   │   │   └── ReviewDAO.java
    │   │   ├── bo/
    │   │   │   ├── UserBO.java
    │   │   │   ├── ProvinceBO.java
    │   │   │   ├── CategoryBO.java
    │   │   │   ├── PlaceBO.java
    │   │   │   └── ReviewBO.java
    │   │   └── utils/
    │   │       ├── DBConnection.java
    │   │       └── ValidationUtil.java
    │   └── middleware/
    │       ├── EncodingFilter.java
    │       ├── AuthFilter.java
    │       └── AdminFilter.java
    └── webapp/
        ├── WEB-INF/lib/mysql-connector-j-8.4.0.jar
        ├── assets/
        │   ├── css/style.css
        │   └── images/
        │       ├── beach.svg
        │       ├── mountain.svg
        │       ├── heritage.svg
        │       ├── food.svg
        │       ├── eco.svg
        │       ├── resort.svg
        │       └── default.svg
        ├── includes/
        │   ├── header.jsp
        │   └── footer.jsp
        ├── index.jsp
        ├── place_detail.jsp
        ├── login.jsp
        ├── register.jsp
        ├── my_places.jsp
        ├── place_form.jsp
        ├── admin_places.jsp
        ├── admin_categories.jsp
        └── admin_users.jsp
```

---

## 4. Thiết kế Cơ sở dữ liệu (MySQL)

- **Tên CSDL**: `travel_share` (Charset `utf8mb4`, Collation `utf8mb4_unicode_ci`)
- **File SQL**: `database/travel_share.sql`
- **Thông số kết nối mặc định** (`DBConnection.java`):
  - URL: `jdbc:mysql://localhost:3306/travel_share`
  - User: `root`
  - Password: ``

### Sơ đồ quan hệ (ERD)

```mermaid
erDiagram
    USERS ||--o{ PLACES : "dang_bai"
    USERS ||--o{ REVIEWS : "danh_gia"
    PROVINCES ||--o{ PLACES : "thuoc_tinh"
    CATEGORIES ||--o{ PLACES : "thuoc_danh_muc"
    PLACES ||--o{ REVIEWS : "co_binh_luan"

    USERS {
        int user_id PK
        varchar username UK
        varchar password
        varchar fullname
        varchar email
        varchar role
        varchar status
        timestamp created_at
    }
    PROVINCES {
        int province_id PK
        varchar province_name UK
        varchar region
        varchar note
    }
    CATEGORIES {
        int category_id PK
        varchar category_name UK
        varchar description
    }
    PLACES {
        int place_id PK
        varchar title
        text description
        varchar address
        varchar image_url
        int province_id FK
        int category_id FK
        int user_id FK
        varchar status
        int views
        timestamp created_at
        timestamp updated_at
    }
    REVIEWS {
        int review_id PK
        int place_id FK
        int user_id FK
        int rating
        text comment
        timestamp created_at
    }
```

### Chi tiết các bảng
1. **`users`**: lưu tài khoản thành viên và quản trị viên (`role`: `'user'` | `'admin'`, `status`: `'active'` | `'locked'`).
2. **`provinces`**: lưu đủ **34 tỉnh, thành phố** sau sáp nhập, phân loại theo 3 vùng (`Miền Bắc`, `Miền Trung`, `Miền Nam`) kèm ghi chú hợp nhất.
3. **`categories`**: lưu 6 danh mục du lịch mặc định (Admin có thể thêm/sửa/xóa).
4. **`places`**: lưu thông tin địa điểm du lịch, liên kết `province_id`, `category_id`, `user_id`, có trạng thái duyệt (`pending`, `approved`, `rejected`) và `views`.
5. **`reviews`**: lưu đánh giá 1–5 sao và bình luận của thành viên theo `place_id`.

---

## 5. Danh sách đầy đủ 34 Tỉnh, Thành phố Việt Nam sau sáp nhập (2025)

Theo Nghị quyết sắp xếp đơn vị hành chính cấp tỉnh năm 2025, cả nước gồm **6 thành phố trực thuộc Trung ương** và **28 tỉnh** (tổng **34 đơn vị**):

| ID | Tên Tỉnh / Thành phố | Vùng miền | Ghi chú sáp nhập / giữ nguyên |
| :---: | :--- | :--- | :--- |
| 1 | TP. Hà Nội | Miền Bắc | Giữ nguyên |
| 2 | TP. Hồ Chí Minh | Miền Nam | Hợp nhất TP. Hồ Chí Minh, Bình Dương và Bà Rịa - Vũng Tàu |
| 3 | TP. Hải Phòng | Miền Bắc | Hợp nhất TP. Hải Phòng và Hải Dương |
| 4 | TP. Đà Nẵng | Miền Trung | Hợp nhất TP. Đà Nẵng và Quảng Nam |
| 5 | TP. Cần Thơ | Miền Nam | Hợp nhất TP. Cần Thơ, Sóc Trăng và Hậu Giang |
| 6 | TP. Huế | Miền Trung | Giữ nguyên |
| 7 | Tuyên Quang | Miền Bắc | Hợp nhất Hà Giang và Tuyên Quang |
| 8 | Cao Bằng | Miền Bắc | Giữ nguyên |
| 9 | Lào Cai | Miền Bắc | Hợp nhất Lào Cai và Yên Bái |
| 10 | Thái Nguyên | Miền Bắc | Hợp nhất Bắc Kạn và Thái Nguyên |
| 11 | Lai Châu | Miền Bắc | Giữ nguyên |
| 12 | Điện Biên | Miền Bắc | Giữ nguyên |
| 13 | Sơn La | Miền Bắc | Giữ nguyên |
| 14 | Lạng Sơn | Miền Bắc | Giữ nguyên |
| 15 | Phú Thọ | Miền Bắc | Hợp nhất Vĩnh Phúc, Hòa Bình và Phú Thọ |
| 16 | Bắc Ninh | Miền Bắc | Hợp nhất Bắc Giang và Bắc Ninh |
| 17 | Quảng Ninh | Miền Bắc | Giữ nguyên |
| 18 | Hưng Yên | Miền Bắc | Hợp nhất Thái Bình và Hưng Yên |
| 19 | Ninh Bình | Miền Bắc | Hợp nhất Hà Nam, Nam Định và Ninh Bình |
| 20 | Thanh Hóa | Miền Trung | Giữ nguyên |
| 21 | Nghệ An | Miền Trung | Giữ nguyên |
| 22 | Hà Tĩnh | Miền Trung | Giữ nguyên |
| 23 | Quảng Trị | Miền Trung | Hợp nhất Quảng Bình và Quảng Trị |
| 24 | Quảng Ngãi | Miền Trung | Hợp nhất Kon Tum và Quảng Ngãi |
| 25 | Gia Lai | Miền Trung | Hợp nhất Bình Định và Gia Lai |
| 26 | Khánh Hòa | Miền Trung | Hợp nhất Ninh Thuận và Khánh Hòa |
| 27 | Lâm Đồng | Miền Trung | Hợp nhất Đắk Nông, Bình Thuận và Lâm Đồng |
| 28 | Đắk Lắk | Miền Trung | Hợp nhất Phú Yên và Đắk Lắk |
| 29 | Đồng Nai | Miền Nam | Hợp nhất Bình Phước và Đồng Nai |
| 30 | Tây Ninh | Miền Nam | Hợp nhất Long An và Tây Ninh |
| 31 | Vĩnh Long | Miền Nam | Hợp nhất Bến Tre, Trà Vinh và Vĩnh Long |
| 32 | Đồng Tháp | Miền Nam | Hợp nhất Tiền Giang và Đồng Tháp |
| 33 | An Giang | Miền Nam | Hợp nhất Kiên Giang và An Giang |
| 34 | Cà Mau | Miền Nam | Hợp nhất Bạc Liêu và Cà Mau |

---

## 6. Bảng định tuyến (Routes) & Phân quyền

| URL Pattern | Method | Servlet | Quyền truy cập | Chức năng |
| :--- | :---: | :--- | :--- | :--- |
| `/`, `/home` | GET | `HomeServlet` | Guest / User / Admin | Danh sách địa điểm đã duyệt + tìm kiếm, lọc theo 34 tỉnh, danh mục, vùng |
| `/place-detail` | GET | `PlaceDetailServlet` | Guest / User / Admin | Xem chi tiết địa điểm, tăng lượt xem, hiển thị bình luận & điểm sao |
| `/login` | GET, POST | `LoginServlet` | Guest | Form đăng nhập & so sánh trực tiếp `username`/`password` trong DB |
| `/register` | GET, POST | `RegisterServlet` | Guest | Form đăng ký tài khoản mới (`role = 'user'`) |
| `/logout` | GET | `LogoutServlet` | User / Admin | Hủy session và quay về trang chủ |
| `/my-places` | GET | `MyPlacesServlet` | User / Admin (`AuthFilter`) | Xem danh sách địa điểm do chính mình đăng và trạng thái duyệt |
| `/place-add` | GET, POST | `PlaceAddServlet` | User / Admin (`AuthFilter`) | Thêm địa điểm mới (hỗ trợ upload ảnh nội bộ hoặc chọn ảnh sẵn) |
| `/place-edit` | GET, POST | `PlaceEditServlet` | Chủ bài / Admin (`AuthFilter`) | Cập nhật địa điểm (kiểm tra `canModifyPlace`) |
| `/place-delete` | POST | `PlaceDeleteServlet` | Chủ bài / Admin (`AuthFilter`) | Xóa địa điểm (kiểm tra `canModifyPlace`) |
| `/review-add` | POST | `ReviewAddServlet` | User / Admin (`AuthFilter`) | Thêm đánh giá sao & bình luận vào địa điểm |
| `/admin/places` | GET, POST | `AdminPlacesServlet` | Admin (`AdminFilter`) | Thống kê + lọc + duyệt / từ chối / xóa tất cả địa điểm |
| `/admin/categories` | GET, POST | `AdminCategoriesServlet` | Admin (`AdminFilter`) | Thêm / Sửa / Xóa danh mục du lịch |
| `/admin/users` | GET, POST | `AdminUsersServlet` | Admin (`AdminFilter`) | Xem danh sách, sửa vai trò/trạng thái, xóa người dùng |

---

## 7. Quy tắc nghiệp vụ & Kiểm tra dữ liệu
- **Đăng nhập**: `SELECT * FROM users WHERE username = ? AND password = ?`. Nếu `status = 'locked'`, từ chối đăng nhập và báo tài khoản bị khóa.
- **Đăng ký**:
  - `username`, `password`, `fullname` không được rỗng.
  - `username.length() >= 3`, `password.length() >= 4`, `password.equals(confirmPassword)`.
  - Email (nếu nhập): kiểm tra cơ bản có ký tự `@` và `.` phía sau (`ValidationUtil.isValidEmail`), không dùng regex phức tạp.
  - Không trùng `username` trong bảng `users`.
- **Duyệt bài**:
  - Thành viên (`user`) thêm hoặc sửa bài → trạng thái tự động là `pending` (chờ duyệt).
  - Quản trị viên (`admin`) thêm bài → tự động `approved`; khi sửa có thể chọn trực tiếp trạng thái.
  - Chỉ bài có trạng thái `approved` mới hiển thị ở trang chủ `/home`.
- **An toàn hiển thị**: mọi dữ liệu người dùng nhập khi in ra JSP đều đi qua `ValidationUtil.escapeHtml(...)` để tránh lỗi vỡ HTML/XSS cơ bản.

---

## 8. Tài khoản mẫu cần seed trong `travel_share.sql`

| Username | Password | Vai trò | Ghi chú |
| :--- | :--- | :---: | :--- |
| `admin` | `123456` | `admin` | Toàn quyền quản trị hệ thống |
| `minhanh` | `123456` | `user` | Thành viên có sẵn nhiều bài đăng |
| `hoangnam` | `123456` | `user` | Thành viên có sẵn bài `approved` & `pending` |
| `thuytrang` | `123456` | `user` | Thành viên có sẵn bài `approved` & `rejected` |
| `quocbao` | `123456` | `user` | Thành viên có sẵn bài `approved` & `pending` |

---

## 9. Mô tả nhiệm vụ chi tiết từng file trong thư mục dự án

### 9.1. Thư mục `database/`
| File | Nhiệm vụ cụ thể |
| :--- | :--- |
| `database/travel_share.sql` | Chứa toàn bộ câu lệnh SQL thuần: tạo database `travel_share` (`utf8mb4`), tạo 5 bảng (`users`, `provinces`, `categories`, `places`, `reviews`) với đầy đủ khóa chính/khóa ngoại, và `INSERT` dữ liệu mẫu (5 tài khoản, 34 tỉnh thành sau sáp nhập 2025, 6 danh mục, 15–19 địa điểm đủ 3 trạng thái, 10–15 bình luận đánh giá). |

### 9.2. Thư mục `src/main/java/model/bean/` (Entity / POJO)
| File | Nhiệm vụ cụ thể |
| :--- | :--- |
| `User.java` | Lớp POJO ánh xạ bảng `users` (`userId`, `username`, `password`, `fullname`, `email`, `role`, `status`, `createdAt`) kèm getter/setter và hàm tiện ích `isAdmin()`. |
| `Province.java` | Lớp POJO ánh xạ bảng `provinces` (`provinceId`, `provinceName`, `region`, `note`) đại diện cho 34 tỉnh/thành phố. |
| `Category.java` | Lớp POJO ánh xạ bảng `categories` (`categoryId`, `categoryName`, `description`). |
| `Place.java` | Lớp POJO ánh xạ bảng `places` kèm các trường join hiển thị (`provinceName`, `region`, `categoryName`, `authorName`, `avgRating`, `reviewCount`). |
| `Review.java` | Lớp POJO ánh xạ bảng `reviews` (`reviewId`, `placeId`, `userId`, `authorName`, `rating`, `comment`, `createdAt`). |

### 9.3. Thư mục `src/main/java/model/utils/` (Tiện ích dùng chung)
| File | Nhiệm vụ cụ thể |
| :--- | :--- |
| `DBConnection.java` | Cung cấp hàm tĩnh `getConnection()` nạp driver `com.mysql.cj.jdbc.Driver` và kết nối trực tiếp tới MySQL `travel_share` qua `DriverManager.getConnection(...)`. |
| `ValidationUtil.java` | Cung cấp các hàm kiểm tra/xử lý chuỗi đơn giản không dùng regex phức tạp: `isBlank()`, `safeTrim()`, `isValidEmail()`, `parseIntOrDefault()`, `escapeHtml()`. |

### 9.4. Thư mục `src/main/java/model/dao/` (Truy cập cơ sở dữ liệu)
| File | Nhiệm vụ cụ thể |
| :--- | :--- |
| `UserDAO.java` | Truy vấn bảng `users`: `checkLogin` (so sánh mật khẩu trực tiếp), `isUsernameExist`, `registerUser`, `getAllUsers`, `getUserById`, `updateUser`, `deleteUser`, `countUsers`. |
| `ProvinceDAO.java` | Truy vấn bảng `provinces`: `getAllProvinces()` lấy đầy đủ 34 tỉnh/thành phố phục vụ dropdown tìm kiếm và form thêm/sửa địa điểm. |
| `CategoryDAO.java` | CRUD bảng `categories`: `getAllCategories`, `getCategoryById`, `addCategory`, `updateCategory`, `deleteCategory`, `countCategories`. |
| `PlaceDAO.java` | Truy vấn và CRUD bảng `places` (có JOIN `provinces`, `categories`, `users` và tính điểm trung bình `reviews`): `searchApprovedPlaces`, `getPlacesByUser`, `getAllPlacesForAdmin`, `getPlaceById`, `incrementViews`, `addPlace`, `updatePlace`, `updatePlaceStatus`, `deletePlace`, `countByStatus`. |
| `ReviewDAO.java` | Truy vấn bảng `reviews`: `getReviewsByPlace`, `addReview`, `deleteReview`. |

### 9.5. Thư mục `src/main/java/model/bo/` (Logic nghiệp vụ)
| File | Nhiệm vụ cụ thể |
| :--- | :--- |
| `UserBO.java` | Xử lý nghiệp vụ tài khoản: đăng nhập (kiểm tra khóa tài khoản `locked`), validate & đăng ký tài khoản mới, cập nhật vai trò/trạng thái và xóa người dùng. |
| `ProvinceBO.java` | Gọi `ProvinceDAO` trả về danh sách 34 tỉnh/thành phố cho các Servlet. |
| `CategoryBO.java` | Kiểm tra tên danh mục không rỗng và điều phối thêm/sửa/xóa/đếm danh mục qua `CategoryDAO`. |
| `PlaceBO.java` | Validate dữ liệu địa điểm, gán ảnh mặc định theo danh mục nếu chưa có ảnh, phân biệt trạng thái khi tạo/sửa (`user` → `pending`, `admin` → `approved`), kiểm tra quyền sở hữu `canModifyPlace()`, điều phối duyệt/từ chối/xóa bài. |
| `ReviewBO.java` | Kiểm tra nội dung bình luận không rỗng, giới hạn điểm `rating` trong khoảng 1–5 và lưu đánh giá qua `ReviewDAO`. |

### 9.6. Thư mục `src/main/java/middleware/` (Servlet Filter)
| File | Nhiệm vụ cụ thể |
| :--- | :--- |
| `EncodingFilter.java` | Filter áp dụng cho `/*`, thiết lập `UTF-8` cho toàn bộ request và response để hiển thị tiếng Việt không bị lỗi font. |
| `AuthFilter.java` | Filter chặn các URL dành cho thành viên (`/my-places`, `/place-add`, `/place-edit`, `/place-delete`, `/review-add`); nếu chưa có `user` trong session thì chuyển hướng về `/login`. |
| `AdminFilter.java` | Filter chặn toàn bộ `/admin/*`; kiểm tra đã đăng nhập và `user.isAdmin()` phải đúng, nếu không thì chuyển hướng về `/login` hoặc `/home`. |

### 9.7. Thư mục `src/main/java/controller/` (Servlets)
| File | Nhiệm vụ cụ thể |
| :--- | :--- |
| `HomeServlet.java` | Mapping `/` và `/home`. Nhận tham số lọc (`keyword`, `province_id`, `category_id`, `region`), gọi `PlaceBO`, `ProvinceBO`, `CategoryBO` rồi forward sang `index.jsp`. |
| `PlaceDetailServlet.java` | Mapping `/place-detail`. Kiểm tra quyền xem (bài chưa duyệt chỉ chủ bài hoặc Admin xem được), tăng `views`, lấy danh sách đánh giá và forward sang `place_detail.jsp`. |
| `LoginServlet.java` | Mapping `/login`. GET hiển thị `login.jsp`; POST kiểm tra khóa tài khoản và đăng nhập qua `UserBO`, lưu `user` vào session, chuyển hướng Admin sang `/admin/places`, User sang `/home`. |
| `RegisterServlet.java` | Mapping `/register`. GET hiển thị `register.jsp`; POST gọi `UserBO.register()`, nếu thành công chuyển về `/login?registered=1`, nếu lỗi trả thông báo về form. |
| `LogoutServlet.java` | Mapping `/logout`. Hủy `HttpSession` hiện tại và chuyển hướng về `/home`. |
| `MyPlacesServlet.java` | Mapping `/my-places`. Lấy danh sách địa điểm do thành viên đang đăng nhập tạo và forward sang `my_places.jsp`. |
| `PlaceAddServlet.java` | Mapping `/place-add` (có `@MultipartConfig`). GET nạp 34 tỉnh & danh mục mở `place_form.jsp`; POST xử lý upload ảnh nội bộ vào `/uploads` (nếu có), validate và lưu địa điểm mới. |
| `PlaceEditServlet.java` | Mapping `/place-edit` (có `@MultipartConfig`). Kiểm tra `canModifyPlace()`, GET nạp dữ liệu địa điểm vào `place_form.jsp`; POST cập nhật thông tin và chuyển hướng về `/my-places` hoặc `/admin/places`. |
| `PlaceDeleteServlet.java` | Mapping `/place-delete`. Xử lý POST xóa địa điểm sau khi xác minh quyền `canModifyPlace()`. |
| `ReviewAddServlet.java` | Mapping `/review-add`. Nhận `place_id`, `rating`, `comment` từ thành viên đang đăng nhập, lưu đánh giá qua `ReviewBO` và chuyển hướng về trang chi tiết địa điểm. |
| `AdminPlacesServlet.java` | Mapping `/admin/places`. GET hiển thị thống kê tổng quan và bảng lọc tất cả địa điểm; POST xử lý các hành động `approve`, `reject`, `pending`, `delete`. |
| `AdminCategoriesServlet.java` | Mapping `/admin/categories`. GET hiển thị danh sách & form sửa danh mục; POST xử lý `add`, `update`, `delete` (báo lỗi nếu danh mục đang có địa điểm sử dụng). |
| `AdminUsersServlet.java` | Mapping `/admin/users`. GET hiển thị danh sách & form sửa người dùng; POST xử lý cập nhật họ tên/email/vai trò/trạng thái và xóa người dùng (chặn tự xóa tài khoản Admin đang đăng nhập). |

### 9.8. Thư mục `src/main/webapp/` (View JSP & Tài nguyên tĩnh)
| File | Nhiệm vụ cụ thể |
| :--- | :--- |
| `includes/header.jsp` | Thanh điều hướng (navbar) dùng chung cho mọi trang: hiển thị menu phù hợp theo vai trò Guest / User / Admin và nút Đăng nhập / Đăng ký / Đăng xuất. |
| `includes/footer.jsp` | Phần chân trang dùng chung cho toàn bộ website. |
| `index.jsp` | Trang chủ: banner tìm kiếm, bộ lọc từ khóa + 34 tỉnh/thành + danh mục + vùng miền, và lưới thẻ địa điểm đã duyệt. |
| `place_detail.jsp` | Trang chi tiết địa điểm: ảnh lớn, thông tin tỉnh/danh mục/địa chỉ/lượt xem/điểm sao, nút sửa/xóa (nếu có quyền), danh sách bình luận và form gửi đánh giá. |
| `login.jsp` | Giao diện đăng nhập, hiển thị thông báo lỗi hoặc thông báo đăng ký thành công. |
| `register.jsp` | Giao diện đăng ký tài khoản thành viên mới, giữ lại giá trị đã nhập khi báo lỗi. |
| `my_places.jsp` | Bảng quản lý các địa điểm do thành viên đăng kèm nhãn trạng thái (`Chờ duyệt`, `Đã duyệt`, `Từ chối`) và nút Sửa / Xóa. |
| `place_form.jsp` | Biểu mẫu dùng chung cho Thêm mới & Chỉnh sửa địa điểm (chọn 34 tỉnh thành, danh mục, upload ảnh hoặc chọn ảnh minh họa sẵn, Admin có thêm mục chọn trạng thái). |
| `admin_places.jsp` | Trang quản trị địa điểm: thanh tab điều hướng Admin, 4 thẻ thống kê, bộ lọc tìm kiếm/trạng thái và bảng thao tác Duyệt / Từ chối / Sửa / Xóa. |
| `admin_categories.jsp` | Trang quản trị danh mục: form Thêm / Sửa danh mục ở trên và bảng danh sách kèm nút Sửa / Xóa bên dưới. |
| `admin_users.jsp` | Trang quản trị người dùng: form sửa thông tin/vai trò/trạng thái khi bấm Sửa và bảng danh sách toàn bộ tài khoản. |
| `assets/css/style.css` | Toàn bộ CSS định dạng giao diện responsive cho navbar, hero, filter bar, card địa điểm, bảng quản trị, form, badge trạng thái và thông báo. |
| `assets/images/*.svg` | 7 file ảnh minh họa SVG nội bộ (`beach.svg`, `mountain.svg`, `heritage.svg`, `food.svg`, `eco.svg`, `resort.svg`, `default.svg`) giúp web hiển thị đẹp mà không cần tải ảnh từ API/link ngoài. |
| `WEB-INF/lib/mysql-connector-j-8.4.0.jar` | Thư viện JDBC Driver của MySQL để ứng dụng kết nối được với CSDL MySQL khi chạy trên Tomcat. |
