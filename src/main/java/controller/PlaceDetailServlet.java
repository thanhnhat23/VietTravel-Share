package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.bean.Place;
import model.bean.Review;
import model.bean.User;
import model.bo.PlaceBO;
import model.bo.ReviewBO;
import model.utils.ValidationUtil;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/place-detail")
public class PlaceDetailServlet extends HttpServlet {

    private final PlaceBO placeBO = new PlaceBO();
    private final ReviewBO reviewBO = new ReviewBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int placeId = ValidationUtil.parseIntOrDefault(req.getParameter("id"), 0);
        if (placeId <= 0) {
            resp.sendRedirect(req.getContextPath() + "/home");
            return;
        }

        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");

        try {
            Place place = placeBO.getPlaceById(placeId);
            if (place == null) {
                resp.sendRedirect(req.getContextPath() + "/home");
                return;
            }

            boolean canModify = (user != null) && placeBO.canModifyPlace(user, place);

            if (!place.isApproved() && !canModify) {
                resp.sendRedirect(req.getContextPath() + "/home");
                return;
            }

            placeBO.incrementViews(placeId);
            place.setViews(place.getViews() + 1);

            List<Review> reviews = reviewBO.getReviewsByPlace(placeId);

            req.setAttribute("place", place);
            req.setAttribute("reviews", reviews);
            req.setAttribute("canModify", canModify);

            req.setAttribute("canReview", user != null && place.isApproved());
        } catch (SQLException e) {
            req.setAttribute("error", HomeServlet.formatDbError(e));
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải chi tiết địa điểm", e);
        }

        if (session != null && session.getAttribute("reviewError") != null) {
            req.setAttribute("error", session.getAttribute("reviewError"));
            session.removeAttribute("reviewError");
        }
        if (session != null && session.getAttribute("reviewSuccess") != null) {
            req.setAttribute("success", session.getAttribute("reviewSuccess"));
            session.removeAttribute("reviewSuccess");
        }

        req.getRequestDispatcher("/place_detail.jsp").forward(req, resp);
    }
}
