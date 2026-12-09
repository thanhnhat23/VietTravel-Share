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
import java.sql.SQLException;
import java.util.Collections;
import java.util.List;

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
        } catch (SQLException e) {
            req.setAttribute("places", Collections.emptyList());
            req.setAttribute("error", HomeServlet.formatDbError(e));
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải danh sách bài viết của bạn", e);
        }

        req.getRequestDispatcher("/my_places.jsp").forward(req, resp);
    }
}
