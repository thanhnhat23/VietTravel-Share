package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.bo.UserBO;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final UserBO userBO = new UserBO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("/register.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String fullname = request.getParameter("fullname");
        String email = request.getParameter("email");

        try {
            boolean success = userBO.register(
                    username, password, fullname, email
            );

            if (success) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/login?registered=true"
                );
            } else {
                request.setAttribute("error",
                        "Thông tin không hợp lệ hoặc tài khoản đã tồn tại.");

                request.getRequestDispatcher("/register.jsp")
                       .forward(request, response);
            }

        } catch (SQLException e) {
            request.setAttribute("error", HomeServlet.formatDbError(e));
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }
}
