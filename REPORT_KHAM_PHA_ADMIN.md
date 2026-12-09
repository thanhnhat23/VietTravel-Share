# BÁO CÁO TIẾN ĐỘ — KHÁM PHÁ (Public) & QUẢN TRỊ (Admin)
**Dự án:** VietTravel Share · **Người thực hiện:** Lê Xuân Nam · **Cập nhật:** 09/12/2026
**Phạm vi:** Tầng nghiệp vụ (DAO, BO, Servlet) của phần Khám phá (TV2) và phần Quản trị (TV4).
Không bao gồm giao diện (JSP, CSS, `includes/*`).

---

## 1. Tóm tắt

| Phần | File | Số dòng | Trạng thái |
| :--- | :--- | :---: | :--- |
| Khám phá | `ProvinceDAO/BO`, `ReviewDAO/BO`, `HomeServlet`, `PlaceDetailServlet`, `ReviewAddServlet` | 440 | ✅ Xong |
| Quản trị | `CategoryDAO/BO`, `UserDAO/BO` (phần Admin), `AdminPlacesServlet`, `AdminCategoriesServlet`, `AdminUsersServlet` | 819 | ✅ Xong |

- Toàn bộ 14 file biên dịch thành công với Java 17 (`--release 17`).
- Các luật kiểm tra không cần database (sao 1–5, bình luận, vùng miền, id không hợp lệ) đã chạy thử đúng.
- **Chưa chạy thử trên Tomcat + MySQL** vì còn chờ `PlaceBO` (TV3).

## 2. Danh sách file và hàm

### 2.1. Khám phá

| File | Hàm | Chức năng |
| :--- | :--- | :--- |
| `ProvinceDAO` | `getAllProvinces()`, `getProvinceById(id)` | Lấy 34 tỉnh / 1 tỉnh |
| `ProvinceBO` | `getAllProvinces()`, `getProvinceById(id)` | Gọi DAO |
| | `getRegions()`, `normalizeRegion(region)` | 3 vùng hợp lệ; giá trị lạ trả `""` (không lọc) |
| `ReviewDAO` | `getReviewsByPlace(placeId)` | JOIN `users` lấy họ tên người viết, mới nhất lên đầu |
| | `addReview(review)`, `deleteReview(id)` | INSERT / DELETE |
| `ReviewBO` | `addReview(placeId, userId, rating, comment)` | Kiểm tra rồi lưu; trả `null` nếu OK, ngược lại trả câu báo lỗi |
| `HomeServlet` | `doGet` — `""`, `/home` | Lọc theo từ khóa, tỉnh, danh mục, vùng → `index.jsp` |
| `PlaceDetailServlet` | `doGet` — `/place-detail?id=` | Kiểm tra quyền xem, tăng lượt xem, lấy review → `place_detail.jsp` |
| `ReviewAddServlet` | `doPost` — `/review-add` | Chỉ cho đánh giá bài `approved`, lưu xong redirect về trang chi tiết |

### 2.2. Quản trị

| File | Hàm | Chức năng |
| :--- | :--- | :--- |
| `CategoryDAO` | `getAllCategories`, `getCategoryById`, `addCategory`, `updateCategory`, `deleteCategory`, `countCategories` | CRUD bảng `categories` |
| | `isCategoryNameExist(name, excludeId)` | Kiểm tra trùng tên (bỏ qua chính danh mục đang sửa) |
| | `countPlacesUsingCategory(id)` | Đếm địa điểm đang dùng danh mục |
| `CategoryBO` | `addCategory`, `updateCategory`, `deleteCategory` | Kiểm tra rồi lưu; trả `null` nếu OK, ngược lại trả câu báo lỗi |
| | `getAllCategories`, `getCategoryById`, `countCategories` | Gọi DAO (cũng dùng cho trang chủ) |
| `UserDAO` (phần Admin) | `getAllUsers`, `getUserById`, `updateUser`, `deleteUser`, `countUsers` | Truy vấn bảng `users` |
| `UserBO` (phần Admin) | `updateUserByAdmin(admin, id, fullname, email, role, status)` | Kiểm tra rồi cập nhật |
| | `deleteUserByAdmin(admin, id)` | Kiểm tra rồi xóa |
| | `getAllUsers`, `getUserById`, `countUsers` | Gọi DAO |
| `AdminPlacesServlet` | `doGet` — `/admin/places` | Thống kê + lọc theo từ khóa, trạng thái → `admin_places.jsp` |
| | `doPost` — `action=approve\|reject\|pending\|delete` | Đổi trạng thái / xóa bài, quay lại đúng bộ lọc |
| `AdminCategoriesServlet` | `doGet` — `/admin/categories[?edit=id]` | Danh sách + form thêm / sửa → `admin_categories.jsp` |
| | `doPost` — `action=add\|update\|delete` | Thêm / sửa / xóa danh mục |
| `AdminUsersServlet` | `doGet` — `/admin/users[?edit=id]` | Danh sách + form sửa → `admin_users.jsp` |
| | `doPost` — `action=update\|delete` | Sửa / xóa người dùng |

`UserDAO` và `UserBO` có để sẵn khu vực đánh dấu **"PHẦN AUTH"** cho người làm Đăng nhập / Đăng ký viết tiếp (`checkLogin`, `isUsernameExist`, `registerUser`, `login`, `register`).

## 3. Luật nghiệp vụ đã cài đặt

| Chức năng | Luật |
| :--- | :--- |
| Đánh giá | Sao 1–5; bình luận không rỗng, tối đa 1000 ký tự; chỉ đánh giá bài `approved` |
| Xem chi tiết | Bài `pending` / `rejected` chỉ chủ bài hoặc Admin xem được |
| Danh mục | Tên không rỗng, tối đa 100 ký tự, không trùng; mô tả tối đa 255 ký tự; **không xóa được danh mục còn địa điểm** |
| Người dùng | Họ tên không rỗng; email (nếu nhập) phải hợp lệ; vai trò chỉ `user`/`admin`; trạng thái chỉ `active`/`locked` |
| | Admin **không tự xóa, tự khóa, tự hạ quyền** chính mình |
| | Xóa người dùng sẽ xóa luôn bài viết và đánh giá của họ (`ON DELETE CASCADE` trong DB) |
| | Admin tự sửa thông tin của mình thì session được cập nhật lại |
| Duyệt bài | Trạng thái chỉ nhận `pending` / `approved` / `rejected`; tham số lạ bị bỏ qua |

## 4. Kỹ thuật áp dụng

| Kỹ thuật | Vị trí | Mục đích |
| :--- | :--- | :--- |
| JDBC + `PreparedStatement` | Các DAO | Chống SQL Injection |
| try-with-resources | Các DAO | Tự đóng Connection / ResultSet, tránh rò rỉ kết nối |
| `@WebServlet` (Jakarta Servlet 6) | Các Servlet | Khai báo URL trong code, không cần `web.xml` |
| Mapping `""` thay cho `"/"` | `HomeServlet` | `"/"` sẽ chặn cả file CSS/SVG tĩnh |
| Post/Redirect/Get | Các thao tác POST thành công | F5 không gửi lại form |
| Flash message qua session | `reviewError/Success`, `adminMessage/Error` | Thông báo hiện 1 lần, không đưa lên URL |
| Hiển thị lại form khi lỗi | Thêm / sửa danh mục, sửa người dùng | Người dùng không phải nhập lại từ đầu |
| Whitelist tham số | Vùng, trạng thái, vai trò, `action` | Tham số sai không gây lỗi 500 hay ghi dữ liệu bậy |
| `URLEncoder` (UTF-8) | `AdminPlacesServlet` | Giữ từ khóa tiếng Việt khi redirect về bộ lọc |

## 5. Giao kèo với các thành viên khác

### 5.1. Hàm cần TV3 cung cấp trong `PlaceBO`
```java
List<Place> searchApprovedPlaces(String keyword, int provinceId, int categoryId, String region) // 0 hoặc "" = không lọc
List<Place> getAllPlacesForAdmin(String keyword, String status)                               // "" = tất cả trạng thái
Place   getPlaceById(int placeId)                  // không có thì trả null
void    incrementViews(int placeId)
boolean canModifyPlace(User user, Place place)     // chủ bài hoặc admin
boolean updatePlaceStatus(int placeId, String status)
boolean deletePlace(int placeId)
int     countByStatus(String status)               // "" = đếm tất cả
```
Bean `Place` trả về cần có sẵn: `provinceName`, `region`, `categoryName`, `authorName`, `avgRating`, `reviewCount`.
Lọc theo vùng cần JOIN `provinces.region` (bảng `places` không có cột vùng).
Nút **Sửa** ở trang Admin dẫn sang `/place-edit?id=...` của TV3.

### 5.2. Attribute gửi sang JSP (cho người làm giao diện)

| Trang | Attribute |
| :--- | :--- |
| `index.jsp` | `places`, `provinces`, `categories`, `regions`, `keyword`, `provinceId`, `categoryId`, `region` |
| `place_detail.jsp` | `place`, `reviews`, `canModify`, `canReview`, `error`, `success` |
| `admin_places.jsp` | `places`, `totalPlaces`, `pendingCount`, `approvedCount`, `rejectedCount`, `userCount`, `categoryCount`, `keyword`, `status`, `message`, `error` |
| `admin_categories.jsp` | `categories`, `editCategory` (null = form thêm mới), `formCategory` (dữ liệu vừa nhập khi lỗi), `message`, `error` |
| `admin_users.jsp` | `users`, `editUser` (null = không hiện form sửa), `message`, `error` |

### 5.3. Tên trường của các form POST

| URL | Trường |
| :--- | :--- |
| `/review-add` | `place_id`, `rating`, `comment` |
| `/admin/places` | `action`, `place_id`, cùng 2 ô ẩn `keyword`, `status` để giữ bộ lọc |
| `/admin/categories` | `action`, `category_id`, `category_name`, `description` |
| `/admin/users` | `action`, `user_id`, `fullname`, `email`, `role`, `status` |

Dữ liệu người dùng nhập (tiêu đề, bình luận, tên danh mục, họ tên...) khi in ra JSP phải qua `ValidationUtil.escapeHtml(...)`.
Nút Xóa (địa điểm, danh mục, người dùng) nên có hộp xác nhận, vì xóa người dùng sẽ xóa luôn bài viết của họ.

## 6. Kế hoạch kiểm thử (khi đủ code TV3 và giao diện)

**Khám phá**
- [ ] `/home` chỉ hiện bài `approved`; lọc theo tỉnh, danh mục, vùng, từ khóa đúng (lọc Lâm Đồng ra 0 bài).
- [ ] `/place-detail?id=1` lượt xem +1; `id` sai hoặc không tồn tại chuyển về `/home`.
- [ ] Khách mở bài pending (#4, #7, #13) hoặc rejected (#10) bị chặn; chủ bài và `admin` xem được.
- [ ] Gửi đánh giá hợp lệ hiện ngay; bỏ trống bình luận hoặc sao ngoài 1–5 hiện lỗi; khách bị chuyển về `/login`.

**Quản trị** (đăng nhập `admin` / `123456`)
- [ ] Thẻ thống kê ban đầu: 19 địa điểm, 3 chờ duyệt, 15 đã duyệt, 1 từ chối, 5 người dùng, 6 danh mục.
- [ ] Duyệt bài #4 → hiện trên `/home`; từ chối → ẩn khỏi `/home`; lọc trạng thái + từ khóa còn giữ sau thao tác.
- [ ] Thêm danh mục mới, sửa tên, thêm trùng tên báo lỗi; xóa danh mục "Biển đảo" báo lỗi (đang có địa điểm); xóa danh mục mới tạo thành công.
- [ ] Khóa `quocbao` → tài khoản này không đăng nhập được; mở khóa lại được.
- [ ] Admin tự xóa / tự khóa / tự hạ quyền bị báo lỗi.
- [ ] User thường vào `/admin/*` bị chuyển về `/home`; khách bị chuyển về `/login`.

## 7. Việc còn lại
- [ ] Commit lên branch `feature/tv2-auth-public`.
- [ ] Chờ TV3 hoàn thành `PlaceDAO/BO` để chạy thử tích hợp.
- [ ] Xác định người làm giao diện Admin (`admin_*.jsp`, `includes/*`, `style.css`) và phần Auth (Đăng nhập / Đăng ký).
