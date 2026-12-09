<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.utils.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Đăng nhập — VietTravel Share");
    request.setAttribute("activePage", "login");

    String ctxPath = request.getContextPath();
    String errorMsg = (String) request.getAttribute("error");
    String registeredParam = request.getParameter("registered");
    boolean justRegistered = "1".equals(registeredParam) || "true".equalsIgnoreCase(registeredParam);

    String usernameVal = request.getAttribute("username") != null
            ? String.valueOf(request.getAttribute("username"))
            : ValidationUtil.safeTrim(request.getParameter("username"));
%>
<%@ include file="/includes/header.jsp" %>

<div class="container">
    <div class="auth-wrapper">
        <div class="auth-shell">
            <aside class="auth-aside">
                <div>
                    <span class="hero-eyebrow" style="margin-bottom: 0.5rem;">VietTravel Share</span>
                    <h2>Chào mừng trở lại hành trình khám phá</h2>
                    <p>Đăng nhập để chia sẻ những tọa độ du lịch yêu thích và gửi đánh giá thực tế cùng cộng đồng.</p>

                    <ul class="auth-highlights">
                        <li>&#10003; Đăng bài viết kèm hình ảnh địa điểm</li>
                        <li>&#10003; Theo dõi trạng thái duyệt bài minh bạch</li>
                        <li>&#10003; Chấm sao và bình luận trải nghiệm thực tế</li>
                    </ul>
                </div>
                <p style="font-size: 0.82rem; opacity: 0.8;">
                    Cập nhật đầy đủ 34 tỉnh, thành phố Việt Nam.
                </p>
            </aside>

            <section class="auth-panel" aria-labelledby="login-heading">
                <h1 id="login-heading">Đăng nhập</h1>
                <p class="auth-panel-sub">Nhập tài khoản thành viên hoặc quản trị viên của bạn.</p>

                <% if (justRegistered) { %>
                    <div class="alert alert-success" role="status">
                        Đăng ký tài khoản thành công! Vui lòng đăng nhập để tiếp tục.
                    </div>
                <% } %>

                <% if (!ValidationUtil.isBlank(errorMsg)) { %>
                    <div class="alert alert-error" role="alert">
                        <%= ValidationUtil.escapeHtml(errorMsg) %>
                    </div>
                <% } %>

                <form action="<%= ctxPath %>/login" method="post">
                    <div class="form-group">
                        <label for="username" class="form-label">Tên đăng nhập <span class="required-mark">*</span></label>
                        <input type="text"
                               id="username"
                               name="username"
                               class="form-control"
                               autocomplete="username"
                               required
                               autofocus
                               placeholder="Nhập tên đăng nhập"
                               value="<%= ValidationUtil.escapeHtml(usernameVal) %>">
                    </div>

                    <div class="form-group">
                        <label for="password" class="form-label">Mật khẩu <span class="required-mark">*</span></label>
                        <div class="input-password-wrap">
                            <input type="password"
                                   id="password"
                                   name="password"
                                   class="form-control"
                                   autocomplete="current-password"
                                   required
                                   placeholder="Nhập mật khẩu">
                            <button type="button" class="password-toggle" data-toggle-password="password">Hiện</button>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-primary btn-lg btn-block" style="margin-top: 0.5rem;">
                        Đăng nhập
                    </button>
                </form>

                <div class="auth-footer-note">
                    Chưa có tài khoản?
                    <a href="<%= ctxPath %>/register" style="font-weight: 600;">Đăng ký ngay</a>
                </div>
            </section>
        </div>
    </div>
</div>

<script>
    (function () {
        document.querySelectorAll("[data-toggle-password]").forEach(function (btn) {
            btn.addEventListener("click", function () {
                var input = document.getElementById(btn.getAttribute("data-toggle-password"));
                if (!input) return;
                var isPwd = input.type === "password";
                input.type = isPwd ? "text" : "password";
                btn.textContent = isPwd ? "Ẩn" : "Hiện";
            });
        });
    })();
</script>

<%@ include file="/includes/footer.jsp" %>
