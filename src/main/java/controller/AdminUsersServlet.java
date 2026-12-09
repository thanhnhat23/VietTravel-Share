package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.bean.User;
import model.bo.UserBO;
import model.utils.ValidationUtil;

import java.io.IOException;

// Trang quản trị người dùng: /admin/users
//   GET                  -> danh sách người dùng
//   GET ?edit=<id>       -> danh sách + form sửa người dùng đó
//   POST action=update|delete
@WebServlet("/admin/users")
public class AdminUsersServlet extends HttpServlet {

    private final UserBO userBO = new UserBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int editId = ValidationUtil.parseIntOrDefault(req.getParameter("edit"), 0);
        User editUser = null;
        try {
            if (editId > 0) {
                editUser = userBO.getUserById(editId);
            }
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải người dùng", e);
        }
        req.setAttribute("editUser", editUser);

        moveFlash(req);
        showPage(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        User currentAdmin = (User) session.getAttribute("user");

        String action = ValidationUtil.safeTrim(req.getParameter("action"));
        int userId = ValidationUtil.parseIntOrDefault(req.getParameter("user_id"), 0);
        String fullname = req.getParameter("fullname");
        String email = req.getParameter("email");
        String role = ValidationUtil.safeTrim(req.getParameter("role"));
        String status = ValidationUtil.safeTrim(req.getParameter("status"));

        String error;
        String success = null;
        try {
            switch (action) {
                case "update":
                    error = userBO.updateUserByAdmin(currentAdmin, userId, fullname, email, role, status);
                    success = "Đã cập nhật người dùng.";
                    // Admin tự sửa thông tin của mình thì cập nhật lại bản lưu trong session
                    if (error == null && currentAdmin != null && currentAdmin.getUserId() == userId) {
                        session.setAttribute("user", userBO.getUserById(userId));
                    }
                    break;
                case "delete":
                    error = userBO.deleteUserByAdmin(currentAdmin, userId);
                    success = "Đã xóa người dùng cùng các bài viết và đánh giá của họ.";
                    break;
                default:
                    error = "Thao tác không hợp lệ.";
            }
        } catch (Exception e) {
            throw new ServletException("Lỗi khi xử lý người dùng", e);
        }

        if (error == null) {
            session.setAttribute("adminMessage", success);
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            return;
        }

        if (!"update".equals(action)) {
            session.setAttribute("adminError", error);
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            return;
        }

        // Lỗi khi sửa: hiển thị lại form với dữ liệu vừa nhập
        try {
            User formData = userBO.getUserById(userId);
            if (formData != null) {
                formData.setFullname(ValidationUtil.safeTrim(fullname));
                formData.setEmail(ValidationUtil.safeTrim(email));
                formData.setRole(role);
                formData.setStatus(status);
            }
            req.setAttribute("editUser", formData);
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải người dùng", e);
        }
        req.setAttribute("error", error);
        showPage(req, resp);
    }

    private void showPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            req.setAttribute("users", userBO.getAllUsers());
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải danh sách người dùng", e);
        }
        req.getRequestDispatcher("/admin_users.jsp").forward(req, resp);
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
