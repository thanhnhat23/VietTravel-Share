<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.bean.Place" %>
<%@ page import="model.bean.Province" %>
<%@ page import="model.bean.Category" %>
<%@ page import="model.bean.User" %>
<%@ page import="model.utils.ValidationUtil" %>
<%
    Place place = (Place) request.getAttribute("place");
    boolean isEdit = (place != null && place.getPlaceId() > 0)
            || Boolean.TRUE.equals(request.getAttribute("isEdit"));

    request.setAttribute("pageTitle", (isEdit ? "Chỉnh sửa địa điểm" : "Đăng địa điểm mới") + " — VietTravel Share");
    request.setAttribute("activePage", isEdit ? "my-places" : "place-add");

    String ctxPath = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Province> provinces = (List<Province>) request.getAttribute("provinces");
    @SuppressWarnings("unchecked")
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    String errorMsg = (String) request.getAttribute("error");

    User formUser = (session != null) ? (User) session.getAttribute("user") : null;
    boolean isAdminUser = (formUser != null && formUser.isAdmin());

    String titleVal = (place != null && place.getTitle() != null)
            ? place.getTitle() : ValidationUtil.safeTrim(request.getParameter("title"));
    String addressVal = (place != null && place.getAddress() != null)
            ? place.getAddress() : ValidationUtil.safeTrim(request.getParameter("address"));
    String descVal = (place != null && place.getDescription() != null)
            ? place.getDescription() : ValidationUtil.safeTrim(request.getParameter("description"));
    int provinceVal = (place != null && place.getProvinceId() > 0)
            ? place.getProvinceId() : ValidationUtil.parseIntOrDefault(request.getParameter("province_id"), 0);
    int categoryVal = (place != null && place.getCategoryId() > 0)
            ? place.getCategoryId() : ValidationUtil.parseIntOrDefault(request.getParameter("category_id"), 0);
    String imageUrlVal = (place != null && !ValidationUtil.isBlank(place.getImageUrl()))
            ? place.getImageUrl()
            : (!ValidationUtil.isBlank(request.getParameter("image_url"))
                    ? request.getParameter("image_url")
                    : "assets/images/default.jpg");
    String statusVal = (place != null && !ValidationUtil.isBlank(place.getStatus()))
            ? place.getStatus()
            : (isAdminUser ? "approved" : "pending");

    String previewSrc = (imageUrlVal.startsWith("http://") || imageUrlVal.startsWith("https://") || imageUrlVal.startsWith("/"))
            ? imageUrlVal
            : (ctxPath + "/" + imageUrlVal);

    String[][] presets = {
        {"assets/images/beach.jpg", "Biển đảo"},
        {"assets/images/mountain.jpg", "Núi rừng"},
        {"assets/images/heritage.jpg", "Di sản văn hóa"},
        {"assets/images/food.jpg", "Ẩm thực"},
        {"assets/images/eco.jpg", "Sinh thái"},
        {"assets/images/resort.jpg", "Nghỉ dưỡng"},
        {"assets/images/default.jpg", "Mặc định"}
    };
%>
<%@ include file="/includes/header.jsp" %>

<div class="container">
    <div class="page-header-bar">
        <div>
            <h1><%= isEdit ? "Chỉnh sửa địa điểm" : "Đăng địa điểm du lịch mới" %></h1>
            <p>
                <%= isAdminUser
                        ? "Bài viết của quản trị viên có thể xuất bản trực tiếp hoặc chọn trạng thái duyệt."
                        : "Bài viết sau khi gửi sẽ ở trạng thái Chờ duyệt trước khi hiển thị công khai trên trang chủ." %>
            </p>
        </div>
        <a href="<%= ctxPath %>/<%= isAdminUser && isEdit ? "admin/places" : "my-places" %>" class="btn btn-outline">
            &larr; Quay lại
        </a>
    </div>

    <% if (!ValidationUtil.isBlank(errorMsg)) { %>
        <div class="alert alert-error" role="alert"><%= ValidationUtil.escapeHtml(errorMsg) %></div>
    <% } %>

    <form action="<%= ctxPath %>/<%= isEdit ? "place-edit" : "place-add" %>"
          method="post"
          enctype="multipart/form-data">
        <% if (isEdit && place != null) { %>
            <input type="hidden" name="place_id" value="<%= place.getPlaceId() %>">
        <% } %>

        <div class="place-form-layout">
            <div class="surface-card">
                <h2 style="margin: 0 0 1.25rem; font-size: 1.15rem;">Thông tin địa điểm</h2>

                <div class="form-group">
                    <label for="title" class="form-label">Tên địa điểm <span class="required-mark">*</span></label>
                    <input type="text"
                           id="title"
                           name="title"
                           class="form-control"
                           required
                           maxlength="200"
                           placeholder="Ví dụ: Vịnh Hạ Long, Phố cổ Hội An..."
                           value="<%= ValidationUtil.escapeHtml(titleVal) %>">
                </div>

                <div class="form-row-2">
                    <div class="form-group">
                        <label for="province_id" class="form-label">Tỉnh / Thành phố <span class="required-mark">*</span></label>
                        <select id="province_id" name="province_id" class="form-select" required>
                            <option value="">-- Chọn 1 trong 34 tỉnh/thành --</option>
                            <% if (provinces != null) {
                                for (Province pr : provinces) { %>
                            <option value="<%= pr.getProvinceId() %>" <%= pr.getProvinceId() == provinceVal ? "selected" : "" %>>
                                <%= ValidationUtil.escapeHtml(pr.getProvinceName()) %> (<%= ValidationUtil.escapeHtml(pr.getRegion()) %>)
                            </option>
                            <% } } %>
                        </select>
                    </div>

                    <div class="form-group">
                        <label for="category_id" class="form-label">Danh mục <span class="required-mark">*</span></label>
                        <select id="category_id" name="category_id" class="form-select" required>
                            <option value="">-- Chọn danh mục --</option>
                            <% if (categories != null) {
                                for (Category cat : categories) { %>
                            <option value="<%= cat.getCategoryId() %>" <%= cat.getCategoryId() == categoryVal ? "selected" : "" %>>
                                <%= ValidationUtil.escapeHtml(cat.getCategoryName()) %>
                            </option>
                            <% } } %>
                        </select>
                    </div>
                </div>

                <div class="form-group">
                    <label for="address" class="form-label">Địa chỉ cụ thể</label>
                    <input type="text"
                           id="address"
                           name="address"
                           class="form-control"
                           maxlength="255"
                           placeholder="Ví dụ: Phường Hội An, TP. Đà Nẵng"
                           value="<%= ValidationUtil.escapeHtml(addressVal) %>">
                </div>

                <div class="form-group">
                    <label for="description" class="form-label">Mô tả chi tiết &amp; Kinh nghiệm tham quan <span class="required-mark">*</span></label>
                    <textarea id="description"
                              name="description"
                              class="form-textarea"
                              style="min-height: 180px;"
                              required
                              placeholder="Giới thiệu nét nổi bật, thời điểm đi đẹp nhất, món ăn hoặc trải nghiệm không nên bỏ lỡ..."><%= ValidationUtil.escapeHtml(descVal) %></textarea>
                </div>

                <% if (isAdminUser) { %>
                <div class="form-group">
                    <label for="status" class="form-label">Trạng thái duyệt (Admin)</label>
                    <select id="status" name="status" class="form-select">
                        <option value="approved" <%= "approved".equals(statusVal) ? "selected" : "" %>>Đã duyệt (Hiển thị công khai)</option>
                        <option value="pending" <%= "pending".equals(statusVal) ? "selected" : "" %>>Chờ duyệt</option>
                        <option value="rejected" <%= "rejected".equals(statusVal) ? "selected" : "" %>>Từ chối</option>
                    </select>
                </div>
                <% } %>

                <div class="form-actions">
                    <a href="<%= ctxPath %>/<%= isAdminUser && isEdit ? "admin/places" : "my-places" %>" class="btn btn-outline">Hủy</a>
                    <button type="submit" class="btn btn-primary btn-lg">
                        <%= isEdit ? "Lưu thay đổi" : "Đăng địa điểm" %>
                    </button>
                </div>
            </div>

            <aside class="surface-card" aria-label="Hình ảnh địa điểm">
                <h2 style="margin: 0 0 1rem; font-size: 1.15rem;">Hình ảnh minh họa</h2>

                <div class="image-preview-box">
                    <img id="imagePreview" src="<%= ValidationUtil.escapeHtml(previewSrc) %>" alt="Xem trước ảnh địa điểm">
                </div>

                <div class="form-group">
                    <label for="imageFile" class="form-label">Tải ảnh từ máy tính</label>
                    <input type="file"
                           id="imageFile"
                           name="imageFile"
                           class="form-control"
                           accept="image/*">
                    <span class="form-hint">Hỗ trợ JPG, PNG, WebP. Ảnh tải lên sẽ lưu vào thư mục <code>uploads/</code> và chỉ lưu chuỗi đường dẫn vào CSDL.</span>
                </div>

                <div class="form-group" style="margin-top: 1.25rem;">
                    <span class="form-label">Hoặc chọn ảnh minh họa có sẵn</span>
                    <div class="preset-gallery">
                        <% for (String[] item : presets) {
                            boolean checked = item[0].equals(imageUrlVal);
                        %>
                        <label class="preset-option <%= checked ? "is-selected" : "" %>">
                            <input type="radio"
                                   name="image_url"
                                   value="<%= item[0] %>"
                                   data-preview-src="<%= ctxPath %>/<%= item[0] %>"
                                   <%= checked ? "checked" : "" %>>
                            <img src="<%= ctxPath %>/<%= item[0] %>" alt="<%= item[1] %>" loading="lazy">
                            <span><%= item[1] %></span>
                        </label>
                        <% } %>
                    </div>
                </div>
            </aside>
        </div>
    </form>
</div>

<script>
    (function () {
        var preview = document.getElementById("imagePreview");
        var fileInput = document.getElementById("imageFile");
        var presetRadios = document.querySelectorAll('input[name="image_url"]');

        presetRadios.forEach(function (radio) {
            radio.addEventListener("change", function () {
                document.querySelectorAll(".preset-option").forEach(function (el) {
                    el.classList.remove("is-selected");
                });
                if (radio.checked) {
                    radio.closest(".preset-option").classList.add("is-selected");
                    if (preview) {
                        preview.src = radio.getAttribute("data-preview-src");
                    }
                    if (fileInput) {
                        fileInput.value = "";
                    }
                }
            });
        });

        if (fileInput && preview) {
            fileInput.addEventListener("change", function () {
                var file = fileInput.files && fileInput.files[0];
                if (!file) return;
                var reader = new FileReader();
                reader.onload = function (ev) {
                    preview.src = ev.target.result;
                };
                reader.readAsDataURL(file);
            });
        }
    })();
</script>

<%@ include file="/includes/footer.jsp" %>
