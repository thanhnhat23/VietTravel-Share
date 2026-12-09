# KẾ HOẠCH TRIỂN KHAI & DANH SÁCH CÔNG VIỆC
## Dự án: Website Chia Sẻ Địa Điểm Du Lịch

Tài liệu này dùng để **phân chia nhiệm vụ cho team xây dựng lại từ đầu** theo đúng kiến trúc MVC và đặc tả trong `SPEC.md`.

---

## 1. Phân chia

| Thành viên | Phụ trách chính | Module / File sở hữu |
| :--- | :--- | :--- |
| **TV1 — Database & Core Model** | Thiết kế MySQL, seed 34 tỉnh thành, cấu trúc dự án, Bean, Utils, Filter | `travel_share.sql`, `pom.xml`, `model/bean/*`, `model/utils/*`, `middleware/*` |
| **TV2 — Auth & Khám phá (Public)** | Đăng nhập, Đăng ký, Đăng xuất, Trang chủ tìm kiếm/lọc, Trang chi tiết + Đánh giá | `UserDAO/BO`, `ProvinceDAO/BO`, `ReviewDAO/BO`, `HomeServlet`, `PlaceDetailServlet`, `Login/Register/LogoutServlet`, `ReviewAddServlet`, `index.jsp`, `place_detail.jsp`, `login.jsp`, `register.jsp` |
| **TV3 — CRUD Thành viên (User)** | Quản lý bài viết của tôi, Thêm/Sửa/Xóa địa điểm, Upload ảnh cục bộ | `PlaceDAO/BO`, `MyPlacesServlet`, `PlaceAddServlet`, `PlaceEditServlet`, `PlaceDeleteServlet`, `my_places.jsp`, `place_form.jsp` |
| **TV4 — Quản trị (Admin) & UI/QA** | Duyệt bài, CRUD Danh mục, Quản lý Người dùng, CSS giao diện chung, Kiểm thử tích hợp | `CategoryDAO/BO`, `AdminPlacesServlet`, `AdminCategoriesServlet`, `AdminUsersServlet`, `admin_*.jsp`, `includes/*`, `assets/css/style.css`, `assets/images/*` |

*(Nếu team 2–3 người có thể gộp TV1 + TV4 hoặc TV2 + TV3.)*

---

## 2. Lộ trình triển khai (Plan theo 6 giai đoạn)

### Giai đoạn 1: Khởi tạo dự án & Cơ sở dữ liệu
- Tạo thư mục dự án theo chuẩn Maven Webapp (`src/main/java`, `src/main/webapp`, `database/`).
- Cấu hình `pom.xml` (Jakarta EE Web API 10.0.0 + MySQL Connector/J 8.4.0) và thêm `mysql-connector-j-8.4.0.jar` vào `WEB-INF/lib/`.
- Viết file `database/travel_share.sql` gồm 5 bảng (`users`, `provinces`, `categories`, `places`, `reviews`) và seed dữ liệu đầy đủ **34 tỉnh thành sau sáp nhập 2025**, 6 danh mục, 5 tài khoản, 19 địa điểm mẫu, 13 bình luận mẫu.
- Import vào MySQL và kiểm tra các khóa ngoại.

### Giai đoạn 2: Xây dựng tầng Core Model & Middleware
- Tạo `DBConnection.java` (kết nối trực tiếp `DriverManager.getConnection(...)` tới `travel_share`) và `ValidationUtil.java` (kiểm tra rỗng, email cơ bản, parse int, escape HTML).
- Tạo 5 lớp Entity (POJO) trong `model/bean/`: `User`, `Province`, `Category`, `Place`, `Review`.
- Tạo 3 Filter trong `middleware/`:
  - `EncodingFilter` (`/*` → UTF-8).
  - `AuthFilter` (chặn Guest truy cập `/my-places`, `/place-add`, `/place-edit`, `/place-delete`, `/review-add`).
  - `AdminFilter` (chặn non-admin truy cập `/admin/*`).

### Giai đoạn 3: Xây dựng luồng Khách & Xác thực (Guest + Auth)
- Viết `UserDAO`, `UserBO`, `ProvinceDAO`, `ProvinceBO`, `ReviewDAO`, `ReviewBO`.
- Viết `LoginServlet`, `RegisterServlet`, `LogoutServlet` + `login.jsp`, `register.jsp`.
  - Lưu ý: so sánh mật khẩu trực tiếp trong SQL, không dùng SHA; kiểm tra trạng thái `locked`.
- Viết `HomeServlet` + `index.jsp`: hiển thị danh sách địa điểm `approved`, bộ lọc từ khóa + 34 tỉnh/thành + danh mục + vùng miền (Bắc/Trung/Nam).
- Viết `PlaceDetailServlet`, `ReviewAddServlet` + `place_detail.jsp`: hiển thị chi tiết, tăng lượt xem, hiển thị và gửi đánh giá 1–5 sao.

### Giai đoạn 4: Xây dựng luồng CRUD Thành viên (User)
- Viết `PlaceDAO` & `PlaceBO` (đầy đủ hàm tìm kiếm, lọc theo user, lọc cho admin, thêm/sửa/xóa, cập nhật trạng thái, kiểm tra quyền `canModifyPlace`).
- Viết `MyPlacesServlet` + `my_places.jsp` (xem bài của tôi + badge trạng thái `Chờ duyệt` / `Đã duyệt` / `Từ chối`).
- Viết `PlaceAddServlet`, `PlaceEditServlet` + `place_form.jsp`:
  - Form dùng chung cho Thêm & Sửa.
  - Dropdown 34 tỉnh/thành + danh mục.
  - Hỗ trợ upload file ảnh vào thư mục `uploads/` hoặc chọn ảnh SVG nội bộ có sẵn.
- Viết `PlaceDeleteServlet`: chỉ cho phép chủ bài viết hoặc Admin xóa.

### Giai đoạn 5: Xây dựng luồng Quản trị viên (Admin) & Giao diện chung
- Viết `CategoryDAO`, `CategoryBO`.
- Viết `AdminPlacesServlet` + `admin_places.jsp`: thống kê tổng quan + tìm kiếm/lọc theo trạng thái + nút Duyệt / Từ chối / Sửa / Xóa.
- Viết `AdminCategoriesServlet` + `admin_categories.jsp`: thêm, sửa, xóa danh mục (báo lỗi nếu danh mục đang được địa điểm sử dụng).
- Viết `AdminUsersServlet` + `admin_users.jsp`: xem danh sách, sửa họ tên/email/vai trò (`user`/`admin`)/trạng thái (`active`/`locked`), xóa tài khoản (không cho tự xóa chính mình).
- Hoàn thiện `includes/header.jsp`, `includes/footer.jsp`, `assets/css/style.css` và 7 ảnh SVG nội bộ.

### Giai đoạn 6: Biên dịch, Triển khai Tomcat & Kiểm thử nghiệm thu
- Biên dịch toàn bộ mã nguồn Java (`javac --release 17`).
- Deploy lên Apache Tomcat 10.1 (`webapps/ChiaSeDiaDiemDuLich`).
- Kiểm thử toàn bộ các kịch bản theo bảng Checklist bên dưới.

---

## 3. Danh sách công việc chi tiết (TODO Checklist)

### A. Cơ sở dữ liệu & Seed data (34 tỉnh thành)
- [x] Tạo database `travel_share` chuẩn `utf8mb4_unicode_ci`
- [x] Tạo bảng `users`, `provinces`, `categories`, `places`, `reviews` kèm khóa ngoại đầy đủ
- [x] Seed đủ **34 tỉnh, thành phố sau sáp nhập 2025**:
  - [x] 6 TP trực thuộc TW: TP. Hà Nội, TP. Hồ Chí Minh, TP. Hải Phòng, TP. Đà Nẵng, TP. Cần Thơ, TP. Huế
  - [x] 13 tỉnh Miền Bắc: Tuyên Quang, Cao Bằng, Lào Cai, Thái Nguyên, Lai Châu, Điện Biên, Sơn La, Lạng Sơn, Phú Thọ, Bắc Ninh, Quảng Ninh, Hưng Yên, Ninh Bình
  - [x] 9 tỉnh Miền Trung: Thanh Hóa, Nghệ An, Hà Tĩnh, Quảng Trị, Quảng Ngãi, Gia Lai, Khánh Hòa, Lâm Đồng, Đắk Lắk
  - [x] 6 tỉnh Miền Nam: Đồng Nai, Tây Ninh, Vĩnh Long, Đồng Tháp, An Giang, Cà Mau
- [x] Seed 6 danh mục du lịch mặc định
- [x] Seed 5 tài khoản mẫu (`admin` + 4 `user`)
- [x] Seed tối thiểu 15–19 địa điểm mẫu đủ 3 trạng thái (`approved`, `pending`, `rejected`)
- [x] Seed bình luận & đánh giá mẫu

### B. Tầng Model & Middleware
- [x] `model/utils/DBConnection.java` — kết nối JDBC MySQL (`root` / `luongthanhnhat23`)
- [x] `model/utils/ValidationUtil.java` — `isBlank`, `safeTrim`, `isValidEmail`, `parseIntOrDefault`, `escapeHtml`
- [x] `model/bean/`: `User.java`, `Province.java`, `Category.java`, `Place.java`, `Review.java`
- [ ] `model/dao/`: `UserDAO.java`, `ProvinceDAO.java`, `CategoryDAO.java`, `PlaceDAO.java`, `ReviewDAO.java` *(đã xong `UserDAO`, `ProvinceDAO`, `PlaceDAO`, `ReviewDAO`; `CategoryDAO` mới có `getAllCategories`, chờ CRUD TV4)*
- [ ] `model/bo/`: `UserBO.java`, `ProvinceBO.java`, `CategoryBO.java`, `PlaceBO.java`, `ReviewBO.java` *(đã xong `UserBO`, `ProvinceBO`, `PlaceBO`, `ReviewBO`; `CategoryBO` mới có `getAllCategories`, chờ CRUD TV4)*
- [x] `middleware/`: `EncodingFilter.java`, `AuthFilter.java`, `AdminFilter.java`

### C. Tầng Controller (Servlets)
- [x] `HomeServlet` (`/`, `/home`)
- [x] `PlaceDetailServlet` (`/place-detail`)
- [x] `LoginServlet` (`/login`), `RegisterServlet` (`/register`), `LogoutServlet` (`/logout`)
- [x] `MyPlacesServlet` (`/my-places`)
- [x] `PlaceAddServlet` (`/place-add`), `PlaceEditServlet` (`/place-edit`), `PlaceDeleteServlet` (`/place-delete`)
- [x] `ReviewAddServlet` (`/review-add`)
- [ ] `AdminPlacesServlet` (`/admin/places`), `AdminCategoriesServlet` (`/admin/categories`), `AdminUsersServlet` (`/admin/users`)

### D. Tầng View (JSP & Assets)
- [x] `includes/header.jsp`, `includes/footer.jsp`
- [x] `assets/css/style.css` (responsive trên desktop & mobile)
- [x] `assets/images/*.jpg` (7 ảnh mẫu danh mục + 19 ảnh địa điểm riêng `assets/images/places/*.jpg`, hỗ trợ user upload vào `uploads/`)
- [x] `index.jsp`, `place_detail.jsp`
- [x] `login.jsp`, `register.jsp`
- [x] `my_places.jsp`, `place_form.jsp`
- [x] `admin_places.jsp`, `admin_categories.jsp`, `admin_users.jsp`

### E. Checklist kiểm thử nghiệm thu (QA)
- [ ] **Guest**: Mở `/home` thấy danh sách địa điểm `approved`; lọc theo từng tỉnh trong 34 tỉnh, theo danh mục, theo vùng miền và từ khóa hoạt động đúng.
- [ ] **Guest**: Bấm vào địa điểm xem `/place-detail`, lượt xem tăng +1; không thấy nút sửa/xóa; vào `/place-add` hoặc `/admin/places` bị chuyển về `/login`.
- [ ] **Auth**: Đăng ký tài khoản mới → đăng nhập thành công; thử đăng nhập sai mật khẩu báo lỗi; thử tài khoản bị khóa (`locked`) báo lỗi.
- [ ] **User**: Thêm địa điểm mới (thử cả upload ảnh và ảnh mặc định) → xuất hiện ở `/my-places` với trạng thái `Chờ duyệt`, chưa hiện ở `/home`.
- [ ] **User**: Sửa và xóa địa điểm của chính mình thành công; không thể sửa/xóa địa điểm của người khác.
- [ ] **User**: Gửi đánh giá 1–5 sao & bình luận → hiển thị ngay tại `/place-detail` và cập nhật điểm trung bình.
- [ ] **Admin**: Vào `/admin/places` duyệt bài `pending` → bài xuất hiện ngay trên `/home`; từ chối bài → bài ẩn khỏi `/home`.
- [ ] **Admin**: Thêm/Sửa/Xóa danh mục tại `/admin/categories`; xóa danh mục đang có bài báo lỗi an toàn.
- [ ] **Admin**: Nâng/hạ quyền `user`/`admin`, khóa/mở khóa tài khoản tại `/admin/users`; không cho tự xóa chính mình.
