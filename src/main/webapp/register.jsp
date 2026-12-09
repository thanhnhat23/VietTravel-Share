<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.utils.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Đăng ký tài khoản — VietTravel Share");
    request.setAttribute("activePage", "register");

    String ctxPath = request.getContextPath();
    String errorMsg = (String) request.getAttribute("error");

    String fullnameVal = request.getAttribute("fullname") != null
            ? String.valueOf(request.getAttribute("fullname"))
            : ValidationUtil.safeTrim(request.getParameter("fullname"));
    String usernameVal = request.getAttribute("username") != null
            ? String.valueOf(request.getAttribute("username"))
            : ValidationUtil.safeTrim(request.getParameter("username"));
    String emailVal = request.getAttribute("email") != null
            ? String.valueOf(request.getAttribute("email"))
            : ValidationUtil.safeTrim(request.getParameter("email"));
%>
<%@ include file="/includes/header.jsp" %>

<div class="container">
    <div class="auth-wrapper">
        <div class="auth-shell">
            <aside class="auth-aside">
                <div>
                    <span class="hero-eyebrow" style="margin-bottom: 0.5rem;">Tham gia cộng đồng</span>
                    <h2>Tạo tài khoản VietTravel Share</h2>
                    <p>Cùng đóng góp những điểm đến ấn tượng tại quê hương bạn và lưu giữ nhật ký hành trình trên khắp 34 tỉnh thành.</p>

                    <ul class="auth-highlights">
                        <li>&#10003; Miễn phí hoàn toàn cho mọi du khách</li>
                        <li>&#10003; Quản lý danh sách bài đăng cá nhân dễ dàng</li>
                        <li>&#10003; Đóng góp đánh giá sao đáng tin cậy</li>
                    </ul>
                </div>
                <p style="font-size: 0.82rem; opacity: 0.8;">
                    Tên đăng nhập từ 3 ký tự, mật khẩu tối thiểu 4 ký tự.
                </p>
            </aside>

            <section class="auth-panel" aria-labelledby="register-heading">
                <h1 id="register-heading">Đăng ký thành viên</h1>
                <p class="auth-panel-sub">Điền thông tin cơ bản bên dưới để bắt đầu.</p>

                <% if (!ValidationUtil.isBlank(errorMsg)) { %>
                    <div class="alert alert-error" role="alert">
                        <%= ValidationUtil.escapeHtml(errorMsg) %>
                    </div>
                <% } %>

                <div id="clientError" class="alert alert-error" role="alert" style="display: none;"></div>

                <form action="<%= ctxPath %>/register" method="post" id="registerForm">
                    <div class="form-group">
                        <label for="fullname" class="form-label">Họ và tên <span class="required-mark">*</span></label>
                        <input type="text"
                               id="fullname"
                               name="fullname"
                               class="form-control"
                               required
                               placeholder="Ví dụ: Nguyễn Minh Anh"
                               value="<%= ValidationUtil.escapeHtml(fullnameVal) %>">
                    </div>

                    <div class="form-row-2">
                        <div class="form-group">
                            <label for="username" class="form-label">Tên đăng nhập <span class="required-mark">*</span></label>
                            <input type="text"
                                   id="username"
                                   name="username"
                                   class="form-control"
                                   minlength="3"
                                   autocomplete="username"
                                   required
                                   placeholder="Tối thiểu 3 ký tự"
                                   value="<%= ValidationUtil.escapeHtml(usernameVal) %>">
                        </div>

                        <div class="form-group">
                            <label for="email" class="form-label">Email</label>
                            <input type="email"
                                   id="email"
                                   name="email"
                                   class="form-control"
                                   autocomplete="email"
                                   placeholder="ban@example.com"
                                   value="<%= ValidationUtil.escapeHtml(emailVal) %>">
                        </div>
                    </div>

                    <div class="form-row-2">
                        <div class="form-group">
                            <label for="password" class="form-label">Mật khẩu <span class="required-mark">*</span></label>
                            <input type="password"
                                   id="password"
                                   name="password"
                                   class="form-control"
                                   minlength="4"
                                   autocomplete="new-password"
                                   required
                                   placeholder="Tối thiểu 4 ký tự">
                        </div>

                        <div class="form-group">
                            <label for="confirmPassword" class="form-label">Nhập lại mật khẩu <span class="required-mark">*</span></label>
                            <input type="password"
                                   id="confirmPassword"
                                   name="confirmPassword"
                                   class="form-control"
                                   minlength="4"
                                   autocomplete="new-password"
                                   required
                                   placeholder="Nhập khớp mật khẩu">
                        </div>
                    </div>

                    <button type="submit" class="btn btn-primary btn-lg btn-block" style="margin-top: 0.5rem;">
                        Tạo tài khoản
                    </button>
                </form>

                <div class="auth-footer-note">
                    Đã có tài khoản?
                    <a href="<%= ctxPath %>/login" style="font-weight: 600;">Đăng nhập ngay</a>
                </div>
            </section>
        </div>
    </div>
</div>

<script>
    (function () {
        var form = document.getElementById("registerForm");
        var pwd = document.getElementById("password");
        var confirmPwd = document.getElementById("confirmPassword");
        var errBox = document.getElementById("clientError");

        if (form && pwd && confirmPwd && errBox) {
            form.addEventListener("submit", function (e) {
                if (pwd.value !== confirmPwd.value) {
                    e.preventDefault();
                    errBox.textContent = "Mật khẩu nhập lại chưa khớp. Vui lòng kiểm tra lại.";
                    errBox.style.display = "flex";
                    confirmPwd.focus();
                } else {
                    errBox.style.display = "none";
                }
            });
        }
    })();
</script>

<%@ include file="/includes/footer.jsp" %>
