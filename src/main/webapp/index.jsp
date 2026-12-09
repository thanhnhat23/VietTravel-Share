<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.nio.charset.StandardCharsets" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.bean.Place" %>
<%@ page import="model.bean.Province" %>
<%@ page import="model.bean.Category" %>
<%@ page import="model.utils.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Khám phá địa điểm du lịch — VietTravel Share");
    request.setAttribute("activePage", "home");

    String ctxPath = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Place> places = (List<Place>) request.getAttribute("places");
    @SuppressWarnings("unchecked")
    List<Province> provinces = (List<Province>) request.getAttribute("provinces");
    @SuppressWarnings("unchecked")
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    @SuppressWarnings("unchecked")
    List<String> regions = (List<String>) request.getAttribute("regions");

    String keyword = request.getAttribute("keyword") != null
            ? String.valueOf(request.getAttribute("keyword"))
            : ValidationUtil.safeTrim(request.getParameter("keyword"));
    String selectedRegion = request.getAttribute("region") != null
            ? String.valueOf(request.getAttribute("region"))
            : ValidationUtil.safeTrim(request.getParameter("region"));
    int selectedProvinceId = request.getAttribute("provinceId") != null
            ? ValidationUtil.parseIntOrDefault(String.valueOf(request.getAttribute("provinceId")), 0)
            : ValidationUtil.parseIntOrDefault(request.getParameter("province_id"), 0);
    int selectedCategoryId = request.getAttribute("categoryId") != null
            ? ValidationUtil.parseIntOrDefault(String.valueOf(request.getAttribute("categoryId")), 0)
            : ValidationUtil.parseIntOrDefault(request.getParameter("category_id"), 0);

    boolean hasActiveFilter = !ValidationUtil.isBlank(keyword)
            || selectedProvinceId > 0
            || selectedCategoryId > 0
            || !ValidationUtil.isBlank(selectedRegion);
    int totalResults = (places != null) ? places.size() : 0;
    String errorMsg = (String) request.getAttribute("error");
%>
<%@ include file="/includes/header.jsp" %>

<section class="hero-banner" aria-labelledby="hero-heading">
    <div class="container">
        <div class="hero-content">
            <span class="hero-eyebrow">VietTravel Share</span>
            <h1 id="hero-heading" class="hero-title">Khám phá những điểm đến đáng nhớ khắp Việt Nam</h1>
            <p class="hero-subtitle">
                Tìm kiếm theo tỉnh thành, vùng miền, danh mục trải nghiệm và xem đánh giá thực tế từ cộng đồng du khách trước mỗi chuyến đi.
            </p>
        </div>
    </div>
</section>

<div class="container">
    <section class="filter-card" aria-label="Tìm kiếm và lọc địa điểm">
        <form action="<%= ctxPath %>/home" method="get">
            <div class="filter-grid">
                <div class="form-group" style="margin-bottom: 0;">
                    <label for="keyword" class="form-label">Từ khóa</label>
                    <input type="text"
                           id="keyword"
                           name="keyword"
                           class="form-control"
                           placeholder="Ví dụ: Vịnh Hạ Long, Hội An, Sa Pa..."
                           value="<%= ValidationUtil.escapeHtml(keyword) %>">
                </div>

                <div class="form-group" style="margin-bottom: 0;">
                    <label for="province_id" class="form-label">Tỉnh / Thành phố</label>
                    <select id="province_id" name="province_id" class="form-select">
                        <option value="">Tất cả tỉnh/thành</option>
                        <% if (provinces != null) {
                            for (Province p : provinces) { %>
                        <option value="<%= p.getProvinceId() %>" <%= (p.getProvinceId() == selectedProvinceId) ? "selected" : "" %>>
                            <%= ValidationUtil.escapeHtml(p.getProvinceName()) %>
                        </option>
                        <% } } %>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 0;">
                    <label for="category_id" class="form-label">Danh mục</label>
                    <select id="category_id" name="category_id" class="form-select">
                        <option value="">Tất cả danh mục</option>
                        <% if (categories != null) {
                            for (Category c : categories) { %>
                        <option value="<%= c.getCategoryId() %>" <%= (c.getCategoryId() == selectedCategoryId) ? "selected" : "" %>>
                            <%= ValidationUtil.escapeHtml(c.getCategoryName()) %>
                        </option>
                        <% } } %>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 0;">
                    <label for="region" class="form-label">Vùng miền</label>
                    <select id="region" name="region" class="form-select">
                        <option value="">Tất cả vùng miền</option>
                        <% if (regions != null) {
                            for (String rg : regions) { %>
                        <option value="<%= ValidationUtil.escapeHtml(rg) %>" <%= rg.equals(selectedRegion) ? "selected" : "" %>>
                            <%= ValidationUtil.escapeHtml(rg) %>
                        </option>
                        <% } } %>
                    </select>
                </div>

                <div class="filter-submit" style="display: flex; gap: 0.5rem;">
                    <button type="submit" class="btn btn-primary">Tìm kiếm</button>
                    <% if (hasActiveFilter) { %>
                        <a href="<%= ctxPath %>/home" class="btn btn-outline">Đặt lại</a>
                    <% } %>
                </div>
            </div>
        </form>

        <% if (regions != null && !regions.isEmpty()) { %>
        <div class="region-pills" role="navigation" aria-label="Lọc nhanh theo vùng miền">
            <span class="region-pills-label">Lọc nhanh:</span>
            <a href="<%= ctxPath %>/home"
               class="pill-link <%= ValidationUtil.isBlank(selectedRegion) ? "active" : "" %>">Tất cả</a>
            <% for (String rg : regions) {
                String encodedRegion = URLEncoder.encode(rg, StandardCharsets.UTF_8);
            %>
            <a href="<%= ctxPath %>/home?region=<%= encodedRegion %>"
               class="pill-link <%= rg.equals(selectedRegion) ? "active" : "" %>"><%= ValidationUtil.escapeHtml(rg) %></a>
            <% } %>
        </div>
        <% } %>
    </section>

    <% if (!ValidationUtil.isBlank(errorMsg)) { %>
        <div class="alert alert-warning" role="alert" style="margin-top: 1.25rem;">
            <%= ValidationUtil.escapeHtml(errorMsg) %>
        </div>
    <% } %>

    <div class="section-header">
        <div>
            <h2 class="section-title">
                <%= hasActiveFilter ? "Kết quả tìm kiếm địa điểm" : "Địa điểm nổi bật đã được duyệt" %>
            </h2>
            <p class="section-meta">
                Hiển thị <strong><%= totalResults %></strong> địa điểm
                <% if (!ValidationUtil.isBlank(selectedRegion)) { %>
                    tại <strong><%= ValidationUtil.escapeHtml(selectedRegion) %></strong>
                <% } %>
                <% if (!ValidationUtil.isBlank(keyword)) { %>
                    cho từ khóa “<strong><%= ValidationUtil.escapeHtml(keyword) %></strong>”
                <% } %>
            </p>
        </div>
        <a href="<%= ctxPath %>/place-add" class="btn btn-accent">
            + Chia sẻ địa điểm
        </a>
    </div>

    <% if (places == null || places.isEmpty()) { %>
        <div class="empty-state" role="status">
            <div class="empty-state-icon" aria-hidden="true">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="11" cy="11" r="8"/>
                    <line x1="21" y1="21" x2="16.65" y2="16.65"/>
                </svg>
            </div>
            <h3>Chưa tìm thấy địa điểm phù hợp</h3>
            <p>Thử thay đổi từ khóa, chọn tỉnh thành khác hoặc xóa bộ lọc để xem toàn bộ danh sách địa điểm du lịch.</p>
            <% if (hasActiveFilter) { %>
                <a href="<%= ctxPath %>/home" class="btn btn-primary">Xem tất cả địa điểm</a>
            <% } else { %>
                <a href="<%= ctxPath %>/place-add" class="btn btn-primary">Đăng địa điểm đầu tiên</a>
            <% } %>
        </div>
    <% } else { %>
        <div class="places-grid">
            <% for (Place place : places) {
                String img = ValidationUtil.safeTrim(place.getImageUrl());
                boolean hasImg = !img.isEmpty();
                String imgSrc = hasImg
                        ? ((img.startsWith("http://") || img.startsWith("https://") || img.startsWith("/"))
                                ? img
                                : (ctxPath + "/" + img))
                        : "";
                String ratingText = place.getReviewCount() > 0
                        ? String.format(Locale.US, "%.1f", place.getAvgRating())
                        : "Mới";
            %>
            <article class="place-card">
                <a href="<%= ctxPath %>/place-detail?id=<%= place.getPlaceId() %>" class="place-card-media">
                    <% if (hasImg) { %>
                        <img src="<%= ValidationUtil.escapeHtml(imgSrc) %>"
                             alt="<%= ValidationUtil.escapeHtml(place.getTitle()) %>"
                             loading="lazy">
                    <% } else { %>
                        <span class="media-empty">Chưa có ảnh</span>
                    <% } %>
                    <% if (!ValidationUtil.isBlank(place.getCategoryName())) { %>
                        <span class="place-card-category"><%= ValidationUtil.escapeHtml(place.getCategoryName()) %></span>
                    <% } %>
                    <% if (!ValidationUtil.isBlank(place.getRegion())) { %>
                        <span class="place-card-region"><%= ValidationUtil.escapeHtml(place.getRegion()) %></span>
                    <% } %>
                </a>

                <div class="place-card-body">
                    <div class="place-card-location">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                            <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/>
                            <circle cx="12" cy="10" r="3"/>
                        </svg>
                        <span><%= ValidationUtil.escapeHtml(place.getProvinceName()) %></span>
                    </div>

                    <h3 class="place-card-title">
                        <a href="<%= ctxPath %>/place-detail?id=<%= place.getPlaceId() %>">
                            <%= ValidationUtil.escapeHtml(place.getTitle()) %>
                        </a>
                    </h3>

                    <p class="place-card-excerpt"><%= ValidationUtil.escapeHtml(place.getDescription()) %></p>

                    <div class="place-card-footer">
                        <span class="rating-inline" aria-label="Điểm đánh giá">
                            <span class="star-icon" aria-hidden="true">&#9733;</span>
                            <span><%= ratingText %></span>
                            <% if (place.getReviewCount() > 0) { %>
                                <span style="font-weight: 400; color: var(--ink-muted);">(<%= place.getReviewCount() %>)</span>
                            <% } %>
                        </span>
                        <span><%= place.getViews() %> lượt xem</span>
                    </div>
                </div>
            </article>
            <% } %>
        </div>
    <% } %>
</div>

<%@ include file="/includes/footer.jsp" %>
