<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="model.bean.User" %>
<%@ page import="model.utils.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Quản trị Người dùng — VietTravel Share");
    request.setAttribute("activePage", "admin");

    String ctxPath = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<User> users = (List<User>) request.getAttribute("users");
    User editUser = (User) request.getAttribute("editUser");
    User adminUser = (session != null) ? (User) session.getAttribute("user") : null;
    int adminId = (adminUser != null) ? adminUser.getUserId() : -1;

    String successMsg = (String) request.getAttribute("message");
    if (ValidationUtil.isBlank(successMsg)) {
        successMsg = (String) request.getAttribute("success");
    }
    String errorMsg = (String) request.getAttribute("error");
    SimpleDateFormat df = new SimpleDateFormat("dd/MM/yyyy");
%>
<%@ include file="/includes/header.jsp" %>

<div class="container">
    <div class="page-header-bar">
        <div>
            <h1>Quản trị Người dùng</h1>
            <p>Cập nhật thông tin tài khoản, phân quyền Quản trị / Thành viên và khóa hoặc mở khóa truy cập.</p>
        </div>
    </div>

    <nav class="admin-tabs" aria-label="Điều hướng quản trị">
        <a href="<%= ctxPath %>/admin/places" class="admin-tab">Địa điểm</a>
        <a href="<%= ctxPath %>/admin/categories" class="admin-tab">Danh mục</a>
        <a href="<%= ctxPath %>/admin/users" class="admin-tab active" aria-current="page">Người dùng</a>
    </nav>

    <% if (!ValidationUtil.isBlank(successMsg)) { %>
        <div class="alert alert-success" role="status"><%= ValidationUtil.escapeHtml(successMsg) %></div>
    <% } %>
    <% if (!ValidationUtil.isBlank(errorMsg)) { %>
        <div class="alert alert-error" role="alert"><%= ValidationUtil.escapeHtml(errorMsg) %></div>
    <% } %>

    <% if (editUser != null && editUser.getUserId() > 0) { %>
    <section class="surface-card" style="margin-bottom: 1.5rem;" aria-labelledby="edit-user-heading">
        <h2 id="edit-user-heading" style="margin: 0 0 1rem; font-size: 1.1rem;">
            Cập nhật tài khoản: <code><%= ValidationUtil.escapeHtml(editUser.getUsername()) %></code>
        </h2>

        <form action="<%= ctxPath %>/admin/users" method="post">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="user_id" value="<%= editUser.getUserId() %>">

            <div class="form-row-2">
                <div class="form-group">
                    <label for="edit_fullname" class="form-label">Họ và tên <span class="required-mark">*</span></label>
                    <input type="text"
                           id="edit_fullname"
                           name="fullname"
                           class="form-control"
                           required
                           value="<%= ValidationUtil.escapeHtml(editUser.getFullname()) %>">
                </div>

                <div class="form-group">
                    <label for="edit_email" class="form-label">Email</label>
                    <input type="email"
                           id="edit_email"
                           name="email"
                           class="form-control"
                           value="<%= ValidationUtil.escapeHtml(editUser.getEmail()) %>">
                </div>
            </div>

            <div class="form-row-2">
                <div class="form-group">
                    <label for="edit_role" class="form-label">Vai trò</label>
                    <select id="edit_role" name="role" class="form-select">
                        <option value="user" <%= !"admin".equals(editUser.getRole()) ? "selected" : "" %>>Thành viên (user)</option>
                        <option value="admin" <%= "admin".equals(editUser.getRole()) ? "selected" : "" %>>Quản trị viên (admin)</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="edit_status" class="form-label">Trạng thái tài khoản</label>
                    <select id="edit_status" name="status" class="form-select">
                        <option value="active" <%= !"locked".equals(editUser.getStatus()) ? "selected" : "" %>>Đang hoạt động (active)</option>
                        <option value="locked" <%= "locked".equals(editUser.getStatus()) ? "selected" : "" %>>Đã khóa (locked)</option>
                    </select>
                </div>
            </div>

            <div class="form-actions" style="margin-top: 1rem; padding-top: 1rem;">
                <a href="<%= ctxPath %>/admin/users" class="btn btn-outline">Hủy</a>
                <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
            </div>
        </form>
    </section>
    <% } %>

    <% if (users == null || users.isEmpty()) { %>
        <div class="empty-state" role="status">
            <h3>Chưa có tài khoản người dùng nào</h3>
            <p>Danh sách thành viên sẽ hiển thị tại đây sau khi có người đăng ký.</p>
        </div>
    <% } else { %>
        <div class="table-card">
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Tài khoản</th>
                            <th>Họ và tên</th>
                            <th>Email</th>
                            <th>Vai trò</th>
                            <th>Trạng thái</th>
                            <th>Ngày tạo</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (User u : users) {
                            boolean isSelf = (u.getUserId() == adminId);
                        %>
                        <tr>
                            <td>#<%= u.getUserId() %></td>
                            <td>
                                <strong><%= ValidationUtil.escapeHtml(u.getUsername()) %></strong>
                                <% if (isSelf) { %>
                                    <span class="table-sub">(Tài khoản hiện tại)</span>
                                <% } %>
                            </td>
                            <td><%= ValidationUtil.escapeHtml(u.getFullname()) %></td>
                            <td><%= !ValidationUtil.isBlank(u.getEmail()) ? ValidationUtil.escapeHtml(u.getEmail()) : "—" %></td>
                            <td>
                                <span class="badge <%= u.isAdmin() ? "badge-admin" : "badge-user" %>">
                                    <%= u.isAdmin() ? "Admin" : "Thành viên" %>
                                </span>
                            </td>
                            <td>
                                <span class="badge <%= u.isLocked() ? "badge-locked" : "badge-active" %>">
                                    <%= u.isLocked() ? "Đã khóa" : "Hoạt động" %>
                                </span>
                            </td>
                            <td><%= u.getCreatedAt() != null ? df.format(u.getCreatedAt()) : "—" %></td>
                            <td>
                                <div class="action-group">
                                    <a href="<%= ctxPath %>/admin/users?edit=<%= u.getUserId() %>" class="btn btn-outline btn-sm">Sửa</a>
                                    <% if (isSelf) { %>
                                        <button type="button" class="btn btn-danger btn-sm" disabled title="Không thể tự xóa tài khoản đang đăng nhập">
                                            Xóa
                                        </button>
                                    <% } else { %>
                                        <form action="<%= ctxPath %>/admin/users" method="post" class="inline-form"
                                              onsubmit="return confirm('Xóa tài khoản này sẽ xóa toàn bộ bài viết và bình luận của họ. Tiếp tục?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="user_id" value="<%= u.getUserId() %>">
                                            <button type="submit" class="btn btn-danger btn-sm">Xóa</button>
                                        </form>
                                    <% } %>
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
