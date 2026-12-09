package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.bean.Category;
import model.bo.CategoryBO;
import model.utils.ValidationUtil;

import java.io.IOException;

// Trang quản trị danh mục: /admin/categories
//   GET                  -> danh sách + form thêm mới
//   GET ?edit=<id>       -> danh sách + form sửa danh mục đó
//   POST action=add|update|delete
@WebServlet("/admin/categories")
public class AdminCategoriesServlet extends HttpServlet {

    private final CategoryBO categoryBO = new CategoryBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int editId = ValidationUtil.parseIntOrDefault(req.getParameter("edit"), 0);
        Category editCategory = null;
        try {
            if (editId > 0) {
                editCategory = categoryBO.getCategoryById(editId);
            }
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải danh mục", e);
        }
        req.setAttribute("editCategory", editCategory);

        moveFlash(req);
        showPage(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = ValidationUtil.safeTrim(req.getParameter("action"));
        int categoryId = ValidationUtil.parseIntOrDefault(req.getParameter("category_id"), 0);
        String name = req.getParameter("category_name");
        String description = req.getParameter("description");

        String error;
        String success;
        try {
            switch (action) {
                case "add":
                    error = categoryBO.addCategory(name, description);
                    success = "Đã thêm danh mục mới.";
                    break;
                case "update":
                    error = categoryBO.updateCategory(categoryId, name, description);
                    success = "Đã cập nhật danh mục.";
                    break;
                case "delete":
                    error = categoryBO.deleteCategory(categoryId);
                    success = "Đã xóa danh mục.";
                    break;
                default:
                    error = "Thao tác không hợp lệ.";
                    success = null;
            }
        } catch (Exception e) {
            throw new ServletException("Lỗi khi xử lý danh mục", e);
        }

        HttpSession session = req.getSession();
        if (error == null) {
            // Thành công: Post/Redirect/Get
            session.setAttribute("adminMessage", success);
            resp.sendRedirect(req.getContextPath() + "/admin/categories");
            return;
        }

        if (!"add".equals(action) && !"update".equals(action)) {
            session.setAttribute("adminError", error);
            resp.sendRedirect(req.getContextPath() + "/admin/categories");
            return;
        }

        // Lỗi khi thêm/sửa: hiển thị lại form với dữ liệu vừa nhập để người dùng sửa tiếp
        Category formData = new Category();
        formData.setCategoryId(categoryId);
        formData.setCategoryName(ValidationUtil.safeTrim(name));
        formData.setDescription(ValidationUtil.safeTrim(description));
        req.setAttribute("editCategory", "update".equals(action) ? formData : null);
        req.setAttribute("formCategory", formData);
        req.setAttribute("error", error);
        showPage(req, resp);
    }

    private void showPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            req.setAttribute("categories", categoryBO.getAllCategories());
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải danh sách danh mục", e);
        }
        req.getRequestDispatcher("/admin_categories.jsp").forward(req, resp);
    }

    private void moveFlash(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return;
        }
        if (session.getAttribute("adminMessage") != null) {
            req.setAttribute("message", session.getAttribute("adminMessage"));
            session.removeAttribute("adminMessage");
        }
        if (session.getAttribute("adminError") != null) {
            req.setAttribute("error", session.getAttribute("adminError"));
            session.removeAttribute("adminError");
        }
    }
}
