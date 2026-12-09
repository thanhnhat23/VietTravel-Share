<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="model.bean.Place" %>
<%@ page import="model.bean.Review" %>
<%@ page import="model.bean.User" %>
<%@ page import="model.utils.ValidationUtil" %>
<%
    Place place = (Place) request.getAttribute("place");
    @SuppressWarnings("unchecked")
    List<Review> reviews = (List<Review>) request.getAttribute("reviews");

    String ctxPath = request.getContextPath();
    String detailTitle = (place != null && !ValidationUtil.isBlank(place.getTitle()))
            ? place.getTitle() + " — VietTravel Share"
            : "Chi tiết địa điểm — VietTravel Share";
    request.setAttribute("pageTitle", detailTitle);
    request.setAttribute("activePage", "home");

    User loginUser = (session != null) ? (User) session.getAttribute("user") : null;
    Boolean canModifyAttr = (Boolean) request.getAttribute("canModify");
    boolean canModify = (canModifyAttr != null)
            ? canModifyAttr
            : (place != null && loginUser != null && (loginUser.isAdmin() || loginUser.getUserId() == place.getUserId()));

    String errorMsg = (String) request.getAttribute("error");
    String successMsg = (String) request.getAttribute("success");
    if (ValidationUtil.isBlank(successMsg) && "1".equals(request.getParameter("reviewed"))) {
        successMsg = "Cảm ơn bạn! Đánh giá của bạn đã được ghi nhận.";
    }
    SimpleDateFormat df = new SimpleDateFormat("dd/MM/yyyy HH:mm");
%>
<%@ include file="/includes/header.jsp" %>

<div class="container">
    <nav class="breadcrumb" aria-label="Đường dẫn">
        <a href="<%= ctxPath %>/home">Trang chủ</a>
        <span aria-hidden="true">/</span>
        <% if (place != null && !ValidationUtil.isBlank(place.getProvinceName())) { %>
            <a href="<%= ctxPath %>/home?province_id=<%= place.getProvinceId() %>"><%= ValidationUtil.escapeHtml(place.getProvinceName()) %></a>
            <span aria-hidden="true">/</span>
        <% } %>
        <span aria-current="page"><%= place != null ? ValidationUtil.escapeHtml(place.getTitle()) : "Chi tiết địa điểm" %></span>
    </nav>

    <% if (!ValidationUtil.isBlank(errorMsg)) { %>
        <div class="alert alert-error" role="alert"><%= ValidationUtil.escapeHtml(errorMsg) %></div>
    <% } %>
    <% if (!ValidationUtil.isBlank(successMsg)) { %>
        <div class="alert alert-success" role="status"><%= ValidationUtil.escapeHtml(successMsg) %></div>
    <% } %>

    <% if (place == null) { %>
        <div class="empty-state" role="status">
            <h3>Không tìm thấy địa điểm</h3>
            <p>Địa điểm này không tồn tại, đã bị xóa hoặc đang ở trạng thái chờ duyệt.</p>
            <a href="<%= ctxPath %>/home" class="btn btn-primary">Quay lại trang chủ</a>
        </div>
    <% } else {
        String img = ValidationUtil.safeTrim(place.getImageUrl());
        boolean hasImg = !img.isEmpty();
        String imgSrc = hasImg
                ? ((img.startsWith("http://") || img.startsWith("https://") || img.startsWith("/"))
                        ? img
                        : (ctxPath + "/" + img))
                : "";
        String statusClass = place.isApproved() ? "badge-approved"
                : (place.isRejected() ? "badge-rejected" : "badge-pending");
        String statusLabel = place.isApproved() ? "Đã duyệt"
                : (place.isRejected() ? "Từ chối" : "Chờ duyệt");
        int reviewCount = (reviews != null) ? reviews.size() : place.getReviewCount();
    %>
        <div class="detail-layout">
            <div>
                <article class="detail-card">
                    <div class="detail-cover">
                        <% if (hasImg) { %>
                            <img src="<%= ValidationUtil.escapeHtml(imgSrc) %>"
                                 alt="<%= ValidationUtil.escapeHtml(place.getTitle()) %>">
                        <% } else { %>
                            <div class="media-empty">Chưa có ảnh minh họa</div>
                        <% } %>
                    </div>

                    <div class="detail-badges">
                        <% if (!ValidationUtil.isBlank(place.getCategoryName())) { %>
                            <span class="chip"><%= ValidationUtil.escapeHtml(place.getCategoryName()) %></span>
                        <% } %>
                        <% if (!ValidationUtil.isBlank(place.getRegion())) { %>
                            <span class="badge badge-user"><%= ValidationUtil.escapeHtml(place.getRegion()) %></span>
                        <% } %>
                        <% if (!place.isApproved() || canModify) { %>
                            <span class="badge <%= statusClass %>"><%= statusLabel %></span>
                        <% } %>
                    </div>

                    <h1 class="detail-title"><%= ValidationUtil.escapeHtml(place.getTitle()) %></h1>

                    <ul class="detail-meta-list">
                        <li>
                            <strong>Tỉnh/Thành:</strong>
                            <span><%= ValidationUtil.escapeHtml(place.getProvinceName()) %></span>
                        </li>
                        <li>
                            <strong>Người đăng:</strong>
                            <span><%= ValidationUtil.escapeHtml(place.getAuthorName()) %></span>
                        </li>
                        <li>
                            <strong>Lượt xem:</strong>
                            <span><%= place.getViews() %></span>
                        </li>
                        <li>
                            <strong>Đánh giá:</strong>
                            <span class="rating-inline">
                                <span class="star-icon" aria-hidden="true">&#9733;</span>
                                <%= reviewCount > 0 ? String.format(Locale.US, "%.1f / 5", place.getAvgRating()) : "Chưa có" %>
                            </span>
                        </li>
                    </ul>

                    <div class="detail-description"><%= ValidationUtil.escapeHtml(place.getDescription()) %></div>
                </article>

                <section class="surface-card reviews-section" id="reviews" aria-labelledby="reviews-heading">
                    <h2 id="reviews-heading" class="section-title" style="margin-bottom: 1rem;">
                        Đánh giá &amp; Bình luận (<%= reviewCount %>)
                    </h2>

                    <div class="review-summary">
                        <div class="review-score-big">
                            <%= reviewCount > 0 ? String.format(Locale.US, "%.1f", place.getAvgRating()) : "—" %>
                        </div>
                        <div>
                            <div style="font-weight: 700; color: var(--ink-primary);">
                                <%= reviewCount > 0 ? "Điểm trung bình từ cộng đồng" : "Chưa có đánh giá nào" %>
                            </div>
                            <div class="form-hint">
                                <%= reviewCount > 0
                                        ? "Dựa trên " + reviewCount + " nhận xét thực tế của thành viên."
                                        : "Hãy là người đầu tiên chia sẻ trải nghiệm về địa điểm này." %>
                            </div>
                        </div>
                    </div>

                    <%
                        Boolean canReviewAttr = (Boolean) request.getAttribute("canReview");
                        boolean canReview = (canReviewAttr != null) ? canReviewAttr : (loginUser != null && place.isApproved());
                        if (canReview) {
                    %>
                        <form action="<%= ctxPath %>/review-add" method="post" style="margin-bottom: 1.5rem;">
                            <input type="hidden" name="place_id" value="<%= place.getPlaceId() %>">

                            <div class="form-group">
                                <span class="form-label">Chọn số sao của bạn <span class="required-mark">*</span></span>
                                <div class="star-rating-picker" role="radiogroup" aria-label="Chọn điểm từ 1 đến 5 sao">
                                    <input type="radio" id="star5" name="rating" value="5" checked>
                                    <label for="star5" title="5 sao — Tuyệt vời">&#9733;</label>
                                    <input type="radio" id="star4" name="rating" value="4">
                                    <label for="star4" title="4 sao — Rất tốt">&#9733;</label>
                                    <input type="radio" id="star3" name="rating" value="3">
                                    <label for="star3" title="3 sao — Khá ổn">&#9733;</label>
                                    <input type="radio" id="star2" name="rating" value="2">
                                    <label for="star2" title="2 sao — Tạm được">&#9733;</label>
                                    <input type="radio" id="star1" name="rating" value="1">
                                    <label for="star1" title="1 sao — Chưa hài lòng">&#9733;</label>
                                </div>
                            </div>

                            <div class="form-group">
                                <label for="comment" class="form-label">Nhận xét của bạn <span class="required-mark">*</span></label>
                                <textarea id="comment"
                                          name="comment"
                                          class="form-textarea"
                                          style="min-height: 96px;"
                                          required
                                          placeholder="Chia sẻ trải nghiệm, thời điểm đẹp nhất hoặc lưu ý khi đến đây..."></textarea>
                            </div>

                            <button type="submit" class="btn btn-primary">Gửi đánh giá</button>
                        </form>
                    <% } else { %>
                        <div class="alert alert-info">
                            <div>
                                <strong>Muốn chia sẻ đánh giá của bạn?</strong>
                                <a href="<%= ctxPath %>/login" style="text-decoration: underline; font-weight: 600;">Đăng nhập</a>
                                hoặc
                                <a href="<%= ctxPath %>/register" style="text-decoration: underline; font-weight: 600;">đăng ký tài khoản</a>
                                để viết bình luận và chấm sao.
                            </div>
                        </div>
                    <% } %>

                    <% if (reviews == null || reviews.isEmpty()) { %>
                        <p class="form-hint" style="margin: 0;">Chưa có bình luận nào cho địa điểm này.</p>
                    <% } else { %>
                        <ul class="review-list">
                            <% for (Review rv : reviews) { %>
                            <li class="review-item">
                                <div class="review-item-header">
                                    <span class="review-author">
                                        <span><%= ValidationUtil.escapeHtml(rv.getAuthorName()) %></span>
                                        <span class="rating-inline" aria-label="<%= rv.getRating() %> trên 5 sao">
                                            <% for (int i = 1; i <= 5; i++) { %>
                                                <span style="color: <%= i <= rv.getRating() ? "#D98A1A" : "#D6D0C6" %>;" aria-hidden="true">&#9733;</span>
                                            <% } %>
                                        </span>
                                    </span>
                                    <% if (rv.getCreatedAt() != null) { %>
                                        <time class="review-date"><%= df.format(rv.getCreatedAt()) %></time>
                                    <% } %>
                                </div>
                                <p class="review-comment"><%= ValidationUtil.escapeHtml(rv.getComment()) %></p>
                            </li>
                            <% } %>
                        </ul>
                    <% } %>
                </section>
            </div>

            <aside class="detail-sidebar" aria-label="Thông tin địa điểm">
                <div class="surface-card">
                    <h2 style="margin: 0 0 1rem; font-size: 1.05rem;">Thông tin nhanh</h2>
                    <dl class="info-kv">
                        <div class="info-kv-row">
                            <dt>Tỉnh / Thành phố</dt>
                            <dd><%= ValidationUtil.escapeHtml(place.getProvinceName()) %></dd>
                        </div>
                        <div class="info-kv-row">
                            <dt>Vùng miền</dt>
                            <dd><%= ValidationUtil.escapeHtml(place.getRegion()) %></dd>
                        </div>
                        <div class="info-kv-row">
                            <dt>Địa chỉ cụ thể</dt>
                            <dd><%= !ValidationUtil.isBlank(place.getAddress()) ? ValidationUtil.escapeHtml(place.getAddress()) : "Đang cập nhật" %></dd>
                        </div>
                        <div class="info-kv-row">
                            <dt>Danh mục</dt>
                            <dd><%= ValidationUtil.escapeHtml(place.getCategoryName()) %></dd>
                        </div>
                        <% if (place.getCreatedAt() != null) { %>
                        <div class="info-kv-row">
                            <dt>Ngày đăng</dt>
                            <dd><%= df.format(place.getCreatedAt()) %></dd>
                        </div>
                        <% } %>
                    </dl>

                    <% if (canModify) { %>
                        <div class="owner-actions">
                            <a href="<%= ctxPath %>/place-edit?id=<%= place.getPlaceId() %>" class="btn btn-outline btn-sm" style="flex: 1;">
                                Chỉnh sửa
                            </a>
                            <form action="<%= ctxPath %>/place-delete" method="post" class="inline-form" style="flex: 1;"
                                  onsubmit="return confirm('Bạn có chắc chắn muốn xóa địa điểm này?');">
                                <input type="hidden" name="id" value="<%= place.getPlaceId() %>">
                                <button type="submit" class="btn btn-danger btn-sm btn-block">Xóa bài</button>
                            </form>
                        </div>
                    <% } %>
                </div>

                <div class="surface-card">
                    <h2 style="margin: 0 0 0.5rem; font-size: 1.05rem;">Khám phá thêm</h2>
                    <p class="form-hint" style="margin: 0 0 1rem;">
                        Xem thêm các địa điểm du lịch khác tại <%= ValidationUtil.escapeHtml(place.getProvinceName()) %> hoặc quay lại danh sách.
                    </p>
                    <a href="<%= ctxPath %>/home?province_id=<%= place.getProvinceId() %>" class="btn btn-outline btn-block btn-sm" style="margin-bottom: 0.5rem;">
                        Địa điểm cùng tỉnh
                    </a>
                    <a href="<%= ctxPath %>/home" class="btn btn-ghost btn-block btn-sm">
                        &larr; Quay lại trang chủ
                    </a>
                </div>
            </aside>
        </div>
    <% } %>
</div>

<%@ include file="/includes/footer.jsp" %>
