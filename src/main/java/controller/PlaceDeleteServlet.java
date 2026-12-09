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
import model.utils.ValidationUtil;

import java.io.IOException;

// Xóa địa điểm qua POST (chỉ chủ bài hoặc Admin mới có quyền)
@WebServlet("/place-delete")
public class PlaceDeleteServlet extends HttpServlet {

    private final PlaceBO placeBO = new PlaceBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/my-places");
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

        int placeId = ValidationUtil.parseIntOrDefault(req.getParameter("id"), 0);
        if (placeId <= 0) {
            placeId = ValidationUtil.parseIntOrDefault(req.getParameter("place_id"), 0);
        }

        try {
            Place existing = placeBO.getPlaceById(placeId);
            if (existing != null && placeBO.canModifyPlace(user, existing)) {
                placeBO.deletePlace(placeId);
            }
        } catch (Exception e) {
            throw new ServletException("Lỗi khi xóa địa điểm", e);
        }

        resp.sendRedirect(req.getContextPath() + "/my-places?msg=deleted");
    }
}
