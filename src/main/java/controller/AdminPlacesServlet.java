package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.bean.Place;
import model.bo.CategoryBO;
import model.bo.PlaceBO;
import model.bo.UserBO;
import model.utils.ValidationUtil;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

// Trang quản trị địa điểm: thống kê + lọc + duyệt / từ chối / chuyển về chờ duyệt / xóa.
// AdminFilter đã chặn người không phải Admin trước khi vào đây.
@WebServlet("/admin/places")
public class AdminPlacesServlet extends HttpServlet {

    private final PlaceBO placeBO = new PlaceBO();
    private final UserBO userBO = new UserBO();
    private final CategoryBO categoryBO = new CategoryBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String keyword = ValidationUtil.safeTrim(req.getParameter("keyword"));
        String status = normalizeStatus(req.getParameter("status")); // "" = tất cả trạng thái

        try {
            List<Place> places = placeBO.getAllPlacesForAdmin(keyword, status);
            req.setAttribute("places", places);

            // Thống kê tổng quan
            req.setAttribute("totalPlaces", placeBO.countByStatus(""));
            req.setAttribute("pendingCount", placeBO.countByStatus("pending"));
            req.setAttribute("approvedCount", placeBO.countByStatus("approved"));
            req.setAttribute("rejectedCount", placeBO.countByStatus("rejected"));
            req.setAttribute("userCount", userBO.countUsers());
            req.setAttribute("categoryCount", categoryBO.countCategories());

            // Giữ lại bộ lọc đang chọn
            req.setAttribute("keyword", keyword);
            req.setAttribute("status", status);
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải trang quản trị địa điểm", e);
        }

        moveFlash(req);
        req.getRequestDispatcher("/admin_places.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        String action = ValidationUtil.safeTrim(req.getParameter("action"));
        int placeId = ValidationUtil.parseIntOrDefault(req.getParameter("place_id"), 0);

        try {
            Place place = (placeId > 0) ? placeBO.getPlaceById(placeId) : null;
            if (place == null) {
                session.setAttribute("adminError", "Địa điểm không tồn tại.");
            } else {
                switch (action) {
                    case "approve":
                        placeBO.updatePlaceStatus(placeId, "approved");
                        session.setAttribute("adminMessage", "Đã duyệt \"" + place.getTitle() + "\".");
                        break;
                    case "reject":
                        placeBO.updatePlaceStatus(placeId, "rejected");
                        session.setAttribute("adminMessage", "Đã từ chối \"" + place.getTitle() + "\".");
                        break;
                    case "pending":
                        placeBO.updatePlaceStatus(placeId, "pending");
                        session.setAttribute("adminMessage", "Đã chuyển \"" + place.getTitle() + "\" về chờ duyệt.");
                        break;
                    case "delete":
                        placeBO.deletePlace(placeId);
                        session.setAttribute("adminMessage", "Đã xóa \"" + place.getTitle() + "\".");
                        break;
                    default:
                        session.setAttribute("adminError", "Thao tác không hợp lệ.");
                }
            }
        } catch (Exception e) {
            throw new ServletException("Lỗi khi xử lý thao tác quản trị địa điểm", e);
        }

        // Quay lại đúng bộ lọc trước đó (form gửi kèm 2 ô ẩn keyword, status)
        resp.sendRedirect(req.getContextPath() + "/admin/places" + buildFilterQuery(req));
    }

    // Chỉ chấp nhận 3 trạng thái hợp lệ, còn lại coi như không lọc
    private String normalizeStatus(String s) {
        String v = ValidationUtil.safeTrim(s);
        if ("pending".equals(v) || "approved".equals(v) || "rejected".equals(v)) {
            return v;
        }
        return "";
    }

    private String buildFilterQuery(HttpServletRequest req) {
        String keyword = ValidationUtil.safeTrim(req.getParameter("keyword"));
        String status = normalizeStatus(req.getParameter("status"));
        StringBuilder q = new StringBuilder();
        if (!status.isEmpty()) {
            q.append("status=").append(status);
        }
        if (!keyword.isEmpty()) {
            if (q.length() > 0) {
                q.append('&');
            }
            q.append("keyword=").append(URLEncoder.encode(keyword, StandardCharsets.UTF_8));
        }
        return q.length() == 0 ? "" : "?" + q;
    }

    // Chuyển thông báo từ session sang request để JSP hiển thị 1 lần
    private void moveFlash(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return;
        }
        if (session.getAttribute("adminMessage") != null) {
            req.setAttribute("message", session.getAttribute("adminMessage"));
            session.removeAttribute("adminMessage");
        }
        if (session.getAttribute("adminError") != null) {
            req.setAttribute("error", session.getAttribute("adminError"));
            session.removeAttribute("adminError");
        }
    }
}
