<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="model.bean.Place" %>
<%@ page import="model.utils.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Bài viết của tôi — VietTravel Share");
    request.setAttribute("activePage", "my-places");

    String ctxPath = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Place> myPlaces = (List<Place>) request.getAttribute("places");

    String successMsg = (String) request.getAttribute("success");
    String errorMsg = (String) request.getAttribute("error");
    String msgParam = request.getParameter("msg");
    if (ValidationUtil.isBlank(successMsg) && !ValidationUtil.isBlank(msgParam)) {
        if ("added".equals(msgParam)) successMsg = "Đăng địa điểm thành công! Bài viết đang chờ quản trị viên duyệt.";
        else if ("updated".equals(msgParam)) successMsg = "Cập nhật địa điểm thành công.";
        else if ("deleted".equals(msgParam)) successMsg = "Đã xóa địa điểm.";
    }

    int totalCount = 0;
    int approvedCount = 0;
    int pendingCount = 0;
    int rejectedCount = 0;
    if (myPlaces != null) {
        totalCount = myPlaces.size();
        for (Place p : myPlaces) {
            if (p.isApproved()) approvedCount++;
            else if (p.isRejected()) rejectedCount++;
            else pendingCount++;
        }
    }
    SimpleDateFormat df = new SimpleDateFormat("dd/MM/yyyy");
%>
<%@ include file="/includes/header.jsp" %>

<div class="container">
    <div class="page-header-bar">
        <div>
            <h1>Bài viết của tôi</h1>
            <p>Quản lý các địa điểm du lịch bạn đã đóng góp và theo dõi trạng thái phê duyệt.</p>
        </div>
        <a href="<%= ctxPath %>/place-add" class="btn btn-primary">+ Đăng địa điểm mới</a>
    </div>

    <% if (!ValidationUtil.isBlank(successMsg)) { %>
        <div class="alert alert-success" role="status"><%= ValidationUtil.escapeHtml(successMsg) %></div>
    <% } %>
    <% if (!ValidationUtil.isBlank(errorMsg)) { %>
        <div class="alert alert-error" role="alert"><%= ValidationUtil.escapeHtml(errorMsg) %></div>
    <% } %>

    <section class="stats-grid" aria-label="Thống kê bài viết cá nhân">
        <div class="stat-card">
            <div class="stat-label">Tổng bài viết</div>
            <div class="stat-value is-brand"><%= totalCount %></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Đã duyệt</div>
            <div class="stat-value is-approved"><%= approvedCount %></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Chờ duyệt</div>
            <div class="stat-value is-pending"><%= pendingCount %></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Từ chối</div>
            <div class="stat-value is-accent"><%= rejectedCount %></div>
        </div>
    </section>

    <% if (myPlaces == null || myPlaces.isEmpty()) { %>
        <div class="empty-state" role="status">
            <div class="empty-state-icon" aria-hidden="true">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M12 5v14M5 12h14"/>
                </svg>
            </div>
            <h3>Bạn chưa đăng địa điểm nào</h3>
            <p>Hãy chia sẻ điểm đến yêu thích của bạn để giới thiệu tới cộng đồng du lịch Việt Nam.</p>
            <a href="<%= ctxPath %>/place-add" class="btn btn-primary">Đăng địa điểm đầu tiên</a>
        </div>
    <% } else { %>
        <div class="table-card">
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Địa điểm</th>
                            <th>Tỉnh / Thành</th>
                            <th>Danh mục</th>
                            <th>Trạng thái</th>
                            <th>Lượt xem</th>
                            <th>Ngày đăng</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Place p : myPlaces) {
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
                                        <% if (!ValidationUtil.isBlank(p.getAddress())) { %>
                                            <span class="table-sub"><%= ValidationUtil.escapeHtml(p.getAddress()) %></span>
                                        <% } %>
                                    </div>
                                </div>
                            </td>
                            <td><%= ValidationUtil.escapeHtml(p.getProvinceName()) %></td>
                            <td><%= ValidationUtil.escapeHtml(p.getCategoryName()) %></td>
                            <td><span class="badge <%= badgeClass %>"><%= badgeLabel %></span></td>
                            <td><%= p.getViews() %></td>
                            <td><%= p.getCreatedAt() != null ? df.format(p.getCreatedAt()) : "—" %></td>
                            <td>
                                <div class="action-group">
                                    <a href="<%= ctxPath %>/place-detail?id=<%= p.getPlaceId() %>" class="btn btn-outline btn-sm">Xem</a>
                                    <a href="<%= ctxPath %>/place-edit?id=<%= p.getPlaceId() %>" class="btn btn-outline btn-sm">Sửa</a>
                                    <form action="<%= ctxPath %>/place-delete" method="post" class="inline-form"
                                          onsubmit="return confirm('Bạn có chắc muốn xóa địa điểm này?');">
                                        <input type="hidden" name="id" value="<%= p.getPlaceId() %>">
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
