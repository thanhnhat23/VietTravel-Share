<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.bean.Category" %>
<%@ page import="model.utils.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Quản trị Danh mục — VietTravel Share");
    request.setAttribute("activePage", "admin");

    String ctxPath = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    Category editCategory = (Category) request.getAttribute("editCategory");
    Category formCategory = (Category) request.getAttribute("formCategory");
    boolean isEditing = (editCategory != null && editCategory.getCategoryId() > 0);
    Category activeCat = (formCategory != null) ? formCategory : editCategory;

    String successMsg = (String) request.getAttribute("message");
    if (ValidationUtil.isBlank(successMsg)) {
        successMsg = (String) request.getAttribute("success");
    }
    String errorMsg = (String) request.getAttribute("error");
%>
<%@ include file="/includes/header.jsp" %>

<div class="container">
    <div class="page-header-bar">
        <div>
            <h1>Quản trị Danh mục du lịch</h1>
            <p>Thêm mới, cập nhật hoặc xóa danh mục phân loại địa điểm trên hệ thống.</p>
        </div>
    </div>

    <nav class="admin-tabs" aria-label="Điều hướng quản trị">
        <a href="<%= ctxPath %>/admin/places" class="admin-tab">Địa điểm</a>
        <a href="<%= ctxPath %>/admin/categories" class="admin-tab active" aria-current="page">Danh mục</a>
        <a href="<%= ctxPath %>/admin/users" class="admin-tab">Người dùng</a>
    </nav>

    <% if (!ValidationUtil.isBlank(successMsg)) { %>
        <div class="alert alert-success" role="status"><%= ValidationUtil.escapeHtml(successMsg) %></div>
    <% } %>
    <% if (!ValidationUtil.isBlank(errorMsg)) { %>
        <div class="alert alert-error" role="alert"><%= ValidationUtil.escapeHtml(errorMsg) %></div>
    <% } %>

    <section class="surface-card" style="margin-bottom: 1.5rem;" aria-labelledby="cat-form-heading">
        <h2 id="cat-form-heading" style="margin: 0 0 1rem; font-size: 1.1rem;">
            <%= isEditing ? "Chỉnh sửa danh mục #" + editCategory.getCategoryId() : "Thêm danh mục mới" %>
        </h2>

        <form action="<%= ctxPath %>/admin/categories" method="post">
            <input type="hidden" name="action" value="<%= isEditing ? "update" : "add" %>">
            <% if (isEditing) { %>
                <input type="hidden" name="category_id" value="<%= editCategory.getCategoryId() %>">
            <% } %>

            <div class="form-row-2">
                <div class="form-group">
                    <label for="category_name" class="form-label">Tên danh mục <span class="required-mark">*</span></label>
                    <input type="text"
                           id="category_name"
                           name="category_name"
                           class="form-control"
                           required
                           maxlength="100"
                           placeholder="Ví dụ: Biển đảo, Du lịch tâm linh..."
                           value="<%= activeCat != null ? ValidationUtil.escapeHtml(activeCat.getCategoryName()) : "" %>">
                </div>

                <div class="form-group">
                    <label for="description" class="form-label">Mô tả ngắn</label>
                    <input type="text"
                           id="description"
                           name="description"
                           class="form-control"
                           maxlength="255"
                           placeholder="Mô tả ngắn gọn về nhóm địa điểm này"
                           value="<%= activeCat != null ? ValidationUtil.escapeHtml(activeCat.getDescription()) : "" %>">
                </div>
            </div>

            <div class="form-actions" style="margin-top: 1rem; padding-top: 1rem;">
                <% if (isEditing) { %>
                    <a href="<%= ctxPath %>/admin/categories" class="btn btn-outline">Hủy sửa</a>
                <% } %>
                <button type="submit" class="btn btn-primary">
                    <%= isEditing ? "Cập nhật danh mục" : "+ Thêm danh mục" %>
                </button>
            </div>
        </form>
    </section>

    <% if (categories == null || categories.isEmpty()) { %>
        <div class="empty-state" role="status">
            <h3>Chưa có danh mục nào</h3>
            <p>Sử dụng biểu mẫu phía trên để tạo danh mục du lịch đầu tiên.</p>
        </div>
    <% } else { %>
        <div class="table-card">
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th style="width: 72px;">ID</th>
                            <th>Tên danh mục</th>
                            <th>Mô tả</th>
                            <th style="width: 170px;">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Category c : categories) { %>
                        <tr>
                            <td>#<%= c.getCategoryId() %></td>
                            <td><strong><%= ValidationUtil.escapeHtml(c.getCategoryName()) %></strong></td>
                            <td><%= !ValidationUtil.isBlank(c.getDescription()) ? ValidationUtil.escapeHtml(c.getDescription()) : "—" %></td>
                            <td>
                                <div class="action-group">
                                    <a href="<%= ctxPath %>/admin/categories?edit=<%= c.getCategoryId() %>" class="btn btn-outline btn-sm">Sửa</a>
                                    <form action="<%= ctxPath %>/admin/categories" method="post" class="inline-form"
                                          onsubmit="return confirm('Xóa danh mục này? Nếu đang có địa điểm sử dụng, hệ thống sẽ báo lỗi an toàn.');">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="category_id" value="<%= c.getCategoryId() %>">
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
