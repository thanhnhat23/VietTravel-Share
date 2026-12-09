<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.bean.User" %>
<%@ page import="model.utils.ValidationUtil" %>
<%
    String ctx = request.getContextPath();
    String pageTitle = (String) request.getAttribute("pageTitle");
    if (ValidationUtil.isBlank(pageTitle)) {
        pageTitle = "VietTravel Share — Chia sẻ địa điểm du lịch Việt Nam";
    }
    String activePage = (String) request.getAttribute("activePage");
    if (activePage == null) {
        activePage = "";
    }
    User currentUser = (session != null) ? (User) session.getAttribute("user") : null;
    String userDisplayName = "";
    String userInitial = "U";
    if (currentUser != null) {
        userDisplayName = !ValidationUtil.isBlank(currentUser.getFullname())
                ? currentUser.getFullname()
                : currentUser.getUsername();
        if (!ValidationUtil.isBlank(userDisplayName)) {
            userInitial = userDisplayName.trim().substring(0, 1).toUpperCase();
        }
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= ValidationUtil.escapeHtml(pageTitle) %></title>
    <link rel="stylesheet" href="<%= ctx %>/assets/css/style.css">
</head>
<body>
<a class="skip-link" href="#main-content">Chuyển tới nội dung chính</a>

<header class="site-header">
    <div class="container header-inner">
        <a href="<%= ctx %>/home" class="brand-link" aria-label="Trang chủ VietTravel Share">
            <span class="brand-mark" aria-hidden="true">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 22s-7-5.6-7-12a7 7 0 1 1 14 0c0 6.4-7 12-7 12z"/>
                    <circle cx="12" cy="10" r="2.6"/>
                </svg>
            </span>
            <span>
                VietTravel Share
                <span class="brand-tagline">34 tỉnh, thành phố Việt Nam</span>
            </span>
        </a>

        <button type="button"
                class="nav-toggle"
                id="navToggle"
                aria-expanded="false"
                aria-controls="siteNav"
                aria-label="Mở menu điều hướng">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                <line x1="3" y1="6" x2="21" y2="6"/>
                <line x1="3" y1="12" x2="21" y2="12"/>
                <line x1="3" y1="18" x2="21" y2="18"/>
            </svg>
        </button>

        <nav class="site-nav" id="siteNav" aria-label="Điều hướng chính">
            <ul class="nav-links">
                <li>
                    <a href="<%= ctx %>/home"
                       class="nav-link <%= "home".equals(activePage) ? "active" : "" %>">
                        Khám phá
                    </a>
                </li>
                <% if (currentUser != null) { %>
                <li>
                    <a href="<%= ctx %>/my-places"
                       class="nav-link <%= "my-places".equals(activePage) ? "active" : "" %>">
                        Bài viết của tôi
                    </a>
                </li>
                <li>
                    <a href="<%= ctx %>/place-add"
                       class="nav-link <%= "place-add".equals(activePage) ? "active" : "" %>">
                        Đăng địa điểm
                    </a>
                </li>
                <% } %>
                <% if (currentUser != null && currentUser.isAdmin()) { %>
                <li>
                    <a href="<%= ctx %>/admin/places"
                       class="nav-link <%= "admin".equals(activePage) ? "active" : "" %>">
                        Quản trị
                    </a>
                </li>
                <% } %>
            </ul>

            <div class="nav-actions">
                <% if (currentUser == null) { %>
                    <a href="<%= ctx %>/login"
                       class="btn btn-outline btn-sm <%= "login".equals(activePage) ? "active" : "" %>">
                        Đăng nhập
                    </a>
                    <a href="<%= ctx %>/register" class="btn btn-primary btn-sm">
                        Đăng ký
                    </a>
                <% } else { %>
                    <span class="user-pill">
                        <span class="user-avatar" aria-hidden="true"><%= ValidationUtil.escapeHtml(userInitial) %></span>
                        <span><%= ValidationUtil.escapeHtml(userDisplayName) %></span>
                        <% if (currentUser.isAdmin()) { %>
                            <span class="role-tag">Admin</span>
                        <% } %>
                    </span>
                    <a href="<%= ctx %>/logout" class="btn btn-outline btn-sm">
                        Đăng xuất
                    </a>
                <% } %>
            </div>
        </nav>
    </div>
</header>

<main id="main-content" class="page-main">
