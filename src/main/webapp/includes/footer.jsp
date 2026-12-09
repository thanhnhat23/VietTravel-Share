<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String footerCtx = request.getContextPath();
%>
</main>

<footer class="site-footer">
    <div class="container">
        <div class="footer-grid">
            <div>
                <a href="<%= footerCtx %>/home" class="brand-link" style="margin-bottom: 0.65rem;">
                    <span class="brand-mark" aria-hidden="true">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M12 22s-7-5.6-7-12a7 7 0 1 1 14 0c0 6.4-7 12-7 12z"/>
                            <circle cx="12" cy="10" r="2.6"/>
                        </svg>
                    </span>
                    <span>VietTravel Share</span>
                </a>
                <p style="margin: 0.5rem 0 0; max-width: 360px;">
                    Cộng đồng chia sẻ địa điểm du lịch, trải nghiệm thực tế và đánh giá từ du khách trên khắp 34 tỉnh, thành phố Việt Nam.
                </p>
            </div>

            <div>
                <h2 class="footer-heading">Khám phá theo miền</h2>
                <ul class="footer-links">
                    <li><a href="<%= footerCtx %>/home?region=Mi%E1%BB%81n%20B%E1%BA%AFc">Miền Bắc</a></li>
                    <li><a href="<%= footerCtx %>/home?region=Mi%E1%BB%81n%20Trung">Miền Trung</a></li>
                    <li><a href="<%= footerCtx %>/home?region=Mi%E1%BB%81n%20Nam">Miền Nam</a></li>
                    <li><a href="<%= footerCtx %>/home">Tất cả địa điểm</a></li>
                </ul>
            </div>

            <div>
                <h2 class="footer-heading">Tài khoản</h2>
                <ul class="footer-links">
                    <li><a href="<%= footerCtx %>/login">Đăng nhập</a></li>
                    <li><a href="<%= footerCtx %>/register">Đăng ký thành viên</a></li>
                    <li><a href="<%= footerCtx %>/my-places">Bài viết của tôi</a></li>
                    <li><a href="<%= footerCtx %>/place-add">Chia sẻ địa điểm mới</a></li>
                </ul>
            </div>
        </div>

        <div class="footer-bottom">
            <span>&copy; 2026 VietTravel Share. Xây dựng với Java JSP / Servlet MVC.</span>
            <span>Dữ liệu hành chính cập nhật 34 tỉnh, thành phố Việt Nam.</span>
        </div>
    </div>
</footer>

<script>
    (function () {
        var toggle = document.getElementById("navToggle");
        var nav = document.getElementById("siteNav");
        if (toggle && nav) {
            toggle.addEventListener("click", function () {
                var expanded = toggle.getAttribute("aria-expanded") === "true";
                toggle.setAttribute("aria-expanded", String(!expanded));
                nav.classList.toggle("is-open", !expanded);
            });
        }
    })();
</script>
</body>
</html>
