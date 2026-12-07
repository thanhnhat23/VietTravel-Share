<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng ký - VietTravel-Share</title>
</head>
<body>
    <h1>Đăng ký tài khoản VietTravel-Share</h1>

    <% 
        String error = (String) request.getAttribute("error");
        if (error != null) {
    %>
        <p style="color: red;"><%= error %></p>
    <% } %>

    <form method="post" action="${pageContext.request.contextPath}/register">
        <p>
            <label for="username">Tên đăng nhập:</label><br>
            <input type="text" id="username" name="username"
                   maxlength="50" required>
        </p>

        <p>
            <label for="password">Mật khẩu:</label><br>
            <input type="password" id="password" name="password"
                   maxlength="100" required>
        </p>

        <p>
            <label for="fullname">Họ và tên:</label><br>
            <input type="text" id="fullname" name="fullname"
                   maxlength="100" required>
        </p>

        <p>
            <label for="email">Email:</label><br>
            <input type="email" id="email" name="email"
                   maxlength="100">
        </p>

        <button type="submit">Đăng ký</button>
    </form>

    <p>
        Đã có tài khoản?
        <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
    </p>

    <p>
        <a href="${pageContext.request.contextPath}/home">Về trang chủ</a>
    </p>
</body>
</html>