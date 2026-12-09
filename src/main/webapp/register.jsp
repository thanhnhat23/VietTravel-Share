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
        <div class="auth-shell auth-shell-wide">
            <section class="auth-panel" aria-labelledby="register-heading">
                <h1 id="register-heading">Đăng ký</h1>

                <% if (!ValidationUtil.isBlank(errorMsg)) { %>
                    <div class="alert alert-error" role="alert">
                        <%= ValidationUtil.escapeHtml(errorMsg) %>
                    </div>
                <% } %>

                <div id="clientError" class="alert alert-error" role="alert" style="display: none;"></div>

                <form action="<%= ctxPath %>/register" method="post" id="registerForm" style="margin-top: 1.25rem;">
                    <div class="form-group">
                        <label for="fullname" class="form-label">Họ và tên <span class="required-mark">*</span></label>
                        <input type="text"
                               id="fullname"
                               name="fullname"
                               class="form-control"
                               required
                               placeholder="Nhập họ và tên"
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

                    <button type="submit" class="btn btn-primary btn-lg btn-block" style="margin-top: 0.75rem;">
                        Đăng ký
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
