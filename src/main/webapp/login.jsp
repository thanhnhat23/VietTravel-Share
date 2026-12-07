
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.bean.User" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser != null) {
        response.sendRedirect(request.getContextPath() + "/home");
        return;
    }

    String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập - VietTravel Share</title>
    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/assets/css/style.css">
</head>
<body>
    <main class="auth-container">
        <h1>VietTravel Share</h1>
        <h2>Đăng nhập</h2>

        <% if (error != null) { %>
            <p class="error"><%= error %></p>
        <% } %>

        <% if ("true".equals(request.getParameter("registered"))) { %>
            <p class="success">Đăng ký thành công! Hãy đăng nhập.</p>
        <% } %>

        <form action="<%= request.getContextPath() %>/login"
              method="post">

            <div class="form-group">
                <label for="username">Tên đăng nhập</label>
                <input type="text" id="username" name="username"
                       required maxlength="50">
            </div>

            <div class="form-group">
                <label for="password">Mật khẩu</label>
                <input type="password" id="password" name="password"
                       required>
            </div>

            <button type="submit">Đăng nhập</button>
        </form>

        <p>Chưa có tài khoản?
            <a href="<%= request.getContextPath() %>/register">
                Đăng ký ngay
            </a>
        </p>

        <a href="<%= request.getContextPath() %>/home">
            Quay về trang chủ
        </a>
    </main>
</body>
</html>
