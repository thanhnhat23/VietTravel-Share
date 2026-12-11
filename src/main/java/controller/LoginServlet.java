package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.bean.User;
import model.bo.UserBO;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UserBO userBO = new UserBO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("/login.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        try {
            User user = userBO.login(username, password);

            if (user == null) {
                String error = userBO.isLockedAccount(username, password)
                        ? "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên."
                        : "Tên đăng nhập hoặc mật khẩu không chính xác.";
                request.setAttribute("error", error);

                request.getRequestDispatcher("/login.jsp")
                       .forward(request, response);
                return;
            }

            HttpSession oldSession = request.getSession(false);

                if (oldSession != null) {
                    oldSession.invalidate();
                }

                HttpSession session = request.getSession(true);
                session.setAttribute("user", user);

            if (user.isAdmin()) {
                response.sendRedirect(
                        request.getContextPath() + "/admin/places"
                );
            } else {
                response.sendRedirect(
                        request.getContextPath() + "/home"
                );
            }

        } catch (SQLException e) {
            request.setAttribute("error", HomeServlet.formatDbError(e));
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}
