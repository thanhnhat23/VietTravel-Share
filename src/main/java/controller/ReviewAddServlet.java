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
import model.bo.ReviewBO;
import model.utils.ValidationUtil;

import java.io.IOException;

@WebServlet("/review-add")
public class ReviewAddServlet extends HttpServlet {

    private final PlaceBO placeBO = new PlaceBO();
    private final ReviewBO reviewBO = new ReviewBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/home");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int placeId = ValidationUtil.parseIntOrDefault(req.getParameter("place_id"), 0);
        int rating = ValidationUtil.parseIntOrDefault(req.getParameter("rating"), 0);
        String comment = req.getParameter("comment");

        try {

            Place place = (placeId > 0) ? placeBO.getPlaceById(placeId) : null;
            if (place == null || !place.isApproved()) {
                resp.sendRedirect(req.getContextPath() + "/home");
                return;
            }

            String error = reviewBO.addReview(placeId, user.getUserId(), rating, comment);
            if (error != null) {
                session.setAttribute("reviewError", error);
            } else {
                session.setAttribute("reviewSuccess", "Cảm ơn bạn đã gửi đánh giá!");
            }
        } catch (Exception e) {
            throw new ServletException("Lỗi khi lưu đánh giá", e);
        }

        resp.sendRedirect(req.getContextPath() + "/place-detail?id=" + placeId + "#reviews");
    }
}
