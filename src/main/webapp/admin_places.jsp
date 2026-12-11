<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.bean.Place" %>
<%@ page import="model.utils.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Quản trị Địa điểm — VietTravel Share");
    request.setAttribute("activePage", "admin");

    String ctxPath = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Place> places = (List<Place>) request.getAttribute("places");

    String keyword = request.getAttribute("keyword") != null
            ? String.valueOf(request.getAttribute("keyword"))
            : ValidationUtil.safeTrim(request.getParameter("keyword"));
    String statusFilter = request.getAttribute("status") != null
            ? String.valueOf(request.getAttribute("status"))
            : ValidationUtil.safeTrim(request.getParameter("status"));

    String successMsg = (String) request.getAttribute("message");
    if (ValidationUtil.isBlank(successMsg)) {
        successMsg = (String) request.getAttribute("success");
    }
    String errorMsg = (String) request.getAttribute("error");

    int totalPlaces = request.getAttribute("totalPlaces") != null
            ? ValidationUtil.parseIntOrDefault(String.valueOf(request.getAttribute("totalPlaces")), 0)
            : (places != null ? places.size() : 0);
    int pendingCount = request.getAttribute("pendingCount") != null
            ? ValidationUtil.parseIntOrDefault(String.valueOf(request.getAttribute("pendingCount")), 0) : 0;
    int approvedCount = request.getAttribute("approvedCount") != null
            ? ValidationUtil.parseIntOrDefault(String.valueOf(request.getAttribute("approvedCount")), 0) : 0;
    int totalUsers = request.getAttribute("userCount") != null
            ? ValidationUtil.parseIntOrDefault(String.valueOf(request.getAttribute("userCount")), 0)
            : (request.getAttribute("totalUsers") != null
                    ? ValidationUtil.parseIntOrDefault(String.valueOf(request.getAttribute("totalUsers")), 0) : 0);

    if (request.getAttribute("pendingCount") == null && places != null) {
        for (Place p : places) {
            if (p.isPending()) pendingCount++;
            else if (p.isApproved()) approvedCount++;
        }
    }
%>
<%@ include file="/includes/header.jsp" %>

<div class="container">
    <div class="page-header-bar">
        <div>
            <h1>Bảng điều khiển Quản trị</h1>
            <p>Duyệt bài viết địa điểm, quản lý danh mục du lịch và tài khoản thành viên.</p>
        </div>
        <a href="<%= ctxPath %>/place-add" class="btn btn-primary">+ Thêm địa điểm</a>
    </div>

    <nav class="admin-tabs" aria-label="Điều hướng quản trị">
        <a href="<%= ctxPath %>/admin/places" class="admin-tab active" aria-current="page">Địa điểm</a>
        <a href="<%= ctxPath %>/admin/categories" class="admin-tab">Danh mục</a>
        <a href="<%= ctxPath %>/admin/users" class="admin-tab">Người dùng</a>
    </nav>

    <% if (!ValidationUtil.isBlank(successMsg)) { %>
        <div class="alert alert-success" role="status"><%= ValidationUtil.escapeHtml(successMsg) %></div>
    <% } %>
    <% if (!ValidationUtil.isBlank(errorMsg)) { %>
        <div class="alert alert-error" role="alert"><%= ValidationUtil.escapeHtml(errorMsg) %></div>
    <% } %>

    <section class="stats-grid" aria-label="Thống kê tổng quan">
        <div class="stat-card">
            <div class="stat-label">Tổng địa điểm</div>
            <div class="stat-value is-brand"><%= totalPlaces %></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Đang chờ duyệt</div>
            <div class="stat-value is-pending"><%= pendingCount %></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Đã duyệt hiển thị</div>
            <div class="stat-value is-approved"><%= approvedCount %></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Tổng người dùng</div>
            <div class="stat-value is-accent"><%= totalUsers %></div>
        </div>
    </section>

    <section class="toolbar-card" aria-label="Lọc danh sách địa điểm">
        <form action="<%= ctxPath %>/admin/places" method="get" class="toolbar-row">
            <div class="form-group">
                <label for="adminKeyword" class="form-label">Tìm theo tiêu đề / tác giả</label>
                <input type="text"
                       id="adminKeyword"
                       name="keyword"
                       class="form-control"
                       placeholder="Nhập từ khóa tìm kiếm..."
                       value="<%= ValidationUtil.escapeHtml(keyword) %>">
            </div>

            <div class="form-group" style="max-width: 240px;">
                <label for="adminStatus" class="form-label">Trạng thái duyệt</label>
                <select id="adminStatus" name="status" class="form-select">
                    <option value="">Tất cả trạng thái</option>
                    <option value="pending" <%= "pending".equals(statusFilter) ? "selected" : "" %>>Chờ duyệt</option>
                    <option value="approved" <%= "approved".equals(statusFilter) ? "selected" : "" %>>Đã duyệt</option>
                    <option value="rejected" <%= "rejected".equals(statusFilter) ? "selected" : "" %>>Từ chối</option>
                </select>
            </div>

            <div style="display: flex; gap: 0.5rem;">
                <button type="submit" class="btn btn-primary">Lọc</button>
                <% if (!ValidationUtil.isBlank(keyword) || !ValidationUtil.isBlank(statusFilter)) { %>
                    <a href="<%= ctxPath %>/admin/places" class="btn btn-outline">Đặt lại</a>
                <% } %>
            </div>
        </form>
    </section>

    <% if (places == null || places.isEmpty()) { %>
        <div class="empty-state" role="status">
            <h3>Không có địa điểm nào khớp bộ lọc</h3>
            <p>Thử thay đổi trạng thái hoặc xóa từ khóa tìm kiếm để xem toàn bộ bài đăng.</p>
            <a href="<%= ctxPath %>/admin/places" class="btn btn-outline">Xem tất cả</a>
        </div>
    <% } else { %>
        <div class="table-card">
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Địa điểm</th>
                            <th>Tỉnh / Danh mục</th>
                            <th>Tác giả</th>
                            <th>Trạng thái</th>
                            <th>Lượt xem</th>
                            <th>Thao tác duyệt &amp; quản lý</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Place p : places) {
                            String img = ValidationUtil.safeTrim(p.getImageUrl());
                            boolean hasImg = !img.isEmpty();
                            String imgSrc = hasImg
                                    ? ((img.startsWith("http://") || img.startsWith("https://") || img.startsWith("/"))
                                            ? img
                                            : (ctxPath + "/" + img))
                                    : "";
                            String badgeClass = p.isApproved() ? "badge-approved"
                                    : (p.isRejected() ? "badge-rejected" : "badge-pending");
                            String badgeLabel = p.isApproved() ? "Đã duyệt"
                                    : (p.isRejected() ? "Từ chối" : "Chờ duyệt");
                        %>
                        <tr>
                            <td>
                                <div class="table-place-cell">
                                    <% if (hasImg) { %>
                                        <img src="<%= ValidationUtil.escapeHtml(imgSrc) %>"
                                             alt="<%= ValidationUtil.escapeHtml(p.getTitle()) %>"
                                             class="table-thumb">
                                    <% } else { %>
                                        <span class="table-thumb thumb-empty">Ảnh</span>
                                    <% } %>
                                    <div>
                                        <a href="<%= ctxPath %>/place-detail?id=<%= p.getPlaceId() %>" class="table-title">
                                            <%= ValidationUtil.escapeHtml(p.getTitle()) %>
                                        </a>
                                        <span class="table-sub">#<%= p.getPlaceId() %></span>
                                    </div>
                                </div>
                            </td>
                            <td>
                                <span class="table-title" style="font-weight: 500;"><%= ValidationUtil.escapeHtml(p.getProvinceName()) %></span>
                                <span class="table-sub"><%= ValidationUtil.escapeHtml(p.getCategoryName()) %></span>
                            </td>
                            <td><%= ValidationUtil.escapeHtml(p.getAuthorName()) %></td>
                            <td><span class="badge <%= badgeClass %>"><%= badgeLabel %></span></td>
                            <td><%= p.getViews() %></td>
                            <td>
                                <div class="action-group">
                                    <% if (!p.isApproved()) { %>
                                        <form action="<%= ctxPath %>/admin/places" method="post" class="inline-form">
                                            <input type="hidden" name="action" value="approve">
                                            <input type="hidden" name="place_id" value="<%= p.getPlaceId() %>">
                                            <input type="hidden" name="keyword" value="<%= ValidationUtil.escapeHtml(keyword) %>">
                                            <input type="hidden" name="status" value="<%= ValidationUtil.escapeHtml(statusFilter) %>">
                                            <button type="submit" class="btn btn-success btn-sm">Duyệt</button>
                                        </form>
                                    <% } %>
                                    <% if (!p.isRejected()) { %>
                                        <form action="<%= ctxPath %>/admin/places" method="post" class="inline-form">
                                            <input type="hidden" name="action" value="reject">
                                            <input type="hidden" name="place_id" value="<%= p.getPlaceId() %>">
                                            <input type="hidden" name="keyword" value="<%= ValidationUtil.escapeHtml(keyword) %>">
                                            <input type="hidden" name="status" value="<%= ValidationUtil.escapeHtml(statusFilter) %>">
                                            <button type="submit" class="btn btn-warning btn-sm">Từ chối</button>
                                        </form>
                                    <% } %>
                                    <a href="<%= ctxPath %>/place-edit?id=<%= p.getPlaceId() %>" class="btn btn-outline btn-sm">Sửa</a>
                                    <form action="<%= ctxPath %>/admin/places" method="post" class="inline-form"
                                          onsubmit="return confirm('Xóa vĩnh viễn địa điểm này và các bình luận liên quan?');">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="place_id" value="<%= p.getPlaceId() %>">
                                        <input type="hidden" name="keyword" value="<%= ValidationUtil.escapeHtml(keyword) %>">
                                        <input type="hidden" name="status" value="<%= ValidationUtil.escapeHtml(statusFilter) %>">
                                        <button type="submit" class="btn btn-danger btn-sm">Xóa</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    <% } %>
</div>

<%@ include file="/includes/footer.jsp" %>
