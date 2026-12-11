package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.bo.UserBO;
import model.utils.ValidationUtil;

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
        String confirmPassword = request.getParameter("confirmPassword");

        try {
            String error = userBO.registerWithMessage(
                    username, password, confirmPassword, fullname, email
            );

            if (error == null) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/login?registered=true"
                );
            } else {
                request.setAttribute("error", error);
                // Giữ lại các ô đã nhập (trừ mật khẩu) để người dùng không phải gõ lại
                request.setAttribute("username", ValidationUtil.safeTrim(username));
                request.setAttribute("fullname", ValidationUtil.safeTrim(fullname));
                request.setAttribute("email", ValidationUtil.safeTrim(email));

                request.getRequestDispatcher("/register.jsp")
                       .forward(request, response);
            }

        } catch (SQLException e) {
            request.setAttribute("error", HomeServlet.formatDbError(e));
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }
}
