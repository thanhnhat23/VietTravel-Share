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
import java.util.List;

// Trang chi tiết địa điểm: /place-detail?id=...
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

            // Chủ bài hoặc Admin mới được sửa/xóa
            boolean canModify = (user != null) && placeBO.canModifyPlace(user, place);

            // Bài chưa duyệt (pending/rejected): chỉ chủ bài hoặc Admin được xem
            if (!place.isApproved() && !canModify) {
                resp.sendRedirect(req.getContextPath() + "/home");
                return;
            }

            // Tăng lượt xem trong DB và cập nhật luôn số đang hiển thị
            placeBO.incrementViews(placeId);
            place.setViews(place.getViews() + 1);

            List<Review> reviews = reviewBO.getReviewsByPlace(placeId);

            req.setAttribute("place", place);
            req.setAttribute("reviews", reviews);
            req.setAttribute("canModify", canModify);
            // Chỉ bài đã duyệt mới cho gửi đánh giá
            req.setAttribute("canReview", user != null && place.isApproved());
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải chi tiết địa điểm", e);
        }

        // Lấy thông báo lỗi gửi đánh giá (nếu có) do ReviewAddServlet để lại, hiển thị 1 lần rồi xóa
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
