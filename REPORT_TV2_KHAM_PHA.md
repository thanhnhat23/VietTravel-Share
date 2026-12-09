# BÁO CÁO TIẾN ĐỘ — TV2: KHÁM PHÁ (Public)
**Dự án:** VietTravel Share · **Người thực hiện:** Lê Xuân Nam · **Ngày:** 09/12/2026
**Phạm vi:** Tầng nghiệp vụ (DAO, BO, Servlet) của phần Khám phá. Không bao gồm giao diện JSP.

---

## 1. Tóm tắt
- Đã hoàn thành **7 file / 440 dòng**: `ProvinceDAO`, `ProvinceBO`, `ReviewDAO`, `ReviewBO`, `HomeServlet`, `PlaceDetailServlet`, `ReviewAddServlet`.
- Biên dịch thành công với Java 17 (`--release 17`). Các luật kiểm tra đánh giá và vùng miền đã chạy thử đúng.
- **Chưa chạy thử trên Tomcat + MySQL** vì còn chờ `PlaceBO` (TV3) và `CategoryBO` (TV4).

## 2. Danh sách file và hàm

| File | Hàm | Chức năng |
| :--- | :--- | :--- |
| `model/dao/ProvinceDAO.java` | `getAllProvinces()` | Lấy 34 tỉnh/thành theo thứ tự id |
| | `getProvinceById(id)` | Lấy 1 tỉnh, không có thì trả `null` |
| `model/bo/ProvinceBO.java` | `getAllProvinces()`, `getProvinceById(id)` | Gọi DAO (id ≤ 0 trả `null`) |
| | `getRegions()` | Trả 3 vùng: Miền Bắc, Miền Trung, Miền Nam |
| | `normalizeRegion(region)` | Chỉ nhận 3 vùng hợp lệ; giá trị khác trả `""` (không lọc) |
| `model/dao/ReviewDAO.java` | `getReviewsByPlace(placeId)` | JOIN `users` lấy họ tên người viết, mới nhất lên đầu |
| | `addReview(review)`, `deleteReview(id)` | INSERT / DELETE, trả `true` nếu thành công |
| `model/bo/ReviewBO.java` | `addReview(placeId, userId, rating, comment)` | Kiểm tra rồi lưu; trả `null` nếu OK, ngược lại trả câu báo lỗi |
| | `getReviewsByPlace`, `deleteReview` | Gọi DAO |
| `controller/HomeServlet.java` | `doGet` — URL `""`, `/home` | Đọc tham số lọc → gọi BO → forward `index.jsp` |
| `controller/PlaceDetailServlet.java` | `doGet` — URL `/place-detail?id=` | Kiểm tra quyền xem, tăng lượt xem, lấy review → forward `place_detail.jsp` |
| `controller/ReviewAddServlet.java` | `doPost` — URL `/review-add` | Chỉ cho đánh giá bài `approved`, lưu xong redirect về trang chi tiết |

**Luật nghiệp vụ đánh giá:** số sao 1–5; bình luận không rỗng, tối đa 1000 ký tự, được cắt khoảng trắng hai đầu.
**Luật xem chi tiết:** bài `pending` / `rejected` chỉ chủ bài hoặc Admin xem được; người khác bị chuyển về `/home`.

## 3. Kỹ thuật áp dụng

| Kỹ thuật | Vị trí | Mục đích |
| :--- | :--- | :--- |
| JDBC + `PreparedStatement` | Các DAO | Chống SQL Injection |
| try-with-resources | Các DAO | Tự đóng Connection / ResultSet, tránh rò rỉ kết nối |
| `@WebServlet` (Jakarta Servlet 6) | Các Servlet | Khai báo URL trong code, không cần `web.xml` |
| Mapping `""` thay cho `"/"` | `HomeServlet` | `"/"` sẽ chặn cả file CSS/SVG tĩnh; `""` chỉ khớp trang gốc |
| Post/Redirect/Get | `ReviewAddServlet` | F5 không gửi trùng đánh giá |
| Flash message qua session | `reviewError`, `reviewSuccess` | Thông báo hiện 1 lần, không đưa lỗi lên URL |
| Whitelist tham số | `normalizeRegion`, `parseIntOrDefault` | Tham số sai không gây lỗi 500 |

## 4. Giao kèo với các thành viên khác

### 4.1. Hàm cần TV3 (`PlaceBO`) và TV4 (`CategoryBO`) cung cấp
```java
// PlaceBO — TV3
List<Place> searchApprovedPlaces(String keyword, int provinceId, int categoryId, String region) // 0 hoặc "" = không lọc
Place   getPlaceById(int placeId)                 // không có thì trả null
void    incrementViews(int placeId)
boolean canModifyPlace(User user, Place place)    // chủ bài hoặc admin

// CategoryBO — TV4
List<Category> getAllCategories()
```
Bean `Place` trả về cần có sẵn: `provinceName`, `region`, `categoryName`, `authorName`, `avgRating`, `reviewCount`.
Lọc theo vùng cần JOIN `provinces.region` (bảng `places` không có cột vùng).

### 4.2. Attribute gửi sang JSP (cho người làm UI)

| Trang | Attribute |
| :--- | :--- |
| `index.jsp` | `places`, `provinces`, `categories`, `regions`, `keyword`, `provinceId`, `categoryId`, `region` |
| `place_detail.jsp` | `place`, `reviews`, `canModify`, `canReview`, `error`, `success` |
| Form đánh giá | POST `/review-add` với `place_id`, `rating`, `comment` |

Dữ liệu người dùng nhập (tiêu đề, bình luận...) khi in ra JSP phải qua `ValidationUtil.escapeHtml(...)`.

## 5. Kế hoạch kiểm thử (khi đủ code TV3, TV4)
- [ ] `/home` chỉ hiện bài `approved`; lọc theo tỉnh, danh mục, vùng, từ khóa đúng (vd. lọc Lâm Đồng ra 0 bài).
- [ ] `/place-detail?id=1` lượt xem +1; `id` sai hoặc không tồn tại chuyển về `/home`.
- [ ] Khách mở bài pending (#4, #7, #13) hoặc rejected (#10) bị chặn; chủ bài và `admin` xem được.
- [ ] Gửi đánh giá hợp lệ hiện ngay ở trang chi tiết; bỏ trống bình luận hoặc sao ngoài 1–5 hiện lỗi.
- [ ] Khách gửi đánh giá bị chuyển về `/login` (do `AuthFilter`).

## 6. Việc còn lại
- [ ] Commit lên branch `feature/tv2-auth-public`.
- [ ] Chờ TV3, TV4 xong để chạy thử tích hợp.
- [ ] (Nếu được giao) Phần Auth: `UserDAO/BO`, `LoginServlet`, `RegisterServlet`, `LogoutServlet`.
