package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.bean.Place;
import model.bean.User;
import model.bo.PlaceBO;

import java.io.IOException;
import java.util.List;

// Trang quản lý bài viết của thành viên đang đăng nhập (AuthFilter đã chặn khách)
@WebServlet("/my-places")
public class MyPlacesServlet extends HttpServlet {

    private final PlaceBO placeBO = new PlaceBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            List<Place> places = placeBO.getPlacesByUser(user.getUserId());
            req.setAttribute("places", places);
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải danh sách bài viết của bạn", e);
        }

        req.getRequestDispatcher("/my_places.jsp").forward(req, resp);
    }
}
