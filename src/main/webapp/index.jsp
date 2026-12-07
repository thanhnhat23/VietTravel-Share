<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.bean.User" %>
<%@ page import="model.utils.ValidationUtil" %>

<%
    User currentUser = (User) session.getAttribute("user");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>VietTravel-Share</title>
</head>
<body>

<header>
    <h1>VietTravel-Share</h1>

    <nav>
        <a href="${pageContext.request.contextPath}/home">Trang chủ</a>

        <% if (currentUser == null) { %>
            <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
            <a href="${pageContext.request.contextPath}/register">Đăng ký</a>
        <% } else { %>
            <span>
                Xin chào,
                <%= ValidationUtil.escapeHtml(currentUser.getFullname()) %>
            </span>

            <form method="post"
                  action="${pageContext.request.contextPath}/logout">
                <button type="submit">Đăng xuất</button>
            </form>
        <% } %>
    </nav>
</header>

<main>
    <section>
        <h2>Khám phá những địa điểm du lịch</h2>
        <p>Chia sẻ trải nghiệm và khám phá những địa điểm thú vị cùng VietTravel-Share.</p>
    </section>

    <section>
        <h2>Địa điểm du lịch</h2>

        <!-- TODO: Tích hợp danh sách địa điểm khi TV3 hoàn thiện PlaceBO. -->
        <p>Danh sách địa điểm sẽ được cập nhật.</p>
    </section>
</main>

<footer>
    <p>VietTravel-Share</p>
</footer>

</body>
</html>