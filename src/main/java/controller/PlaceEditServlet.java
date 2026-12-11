package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.bean.Place;
import model.bean.User;
import model.bo.CategoryBO;
import model.bo.PlaceBO;
import model.bo.ProvinceBO;
import model.utils.ValidationUtil;

import java.io.IOException;

@WebServlet("/place-edit")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 10 * 1024 * 1024
)
public class PlaceEditServlet extends HttpServlet {

    private final PlaceBO placeBO = new PlaceBO();
    private final ProvinceBO provinceBO = new ProvinceBO();
    private final CategoryBO categoryBO = new CategoryBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int placeId = ValidationUtil.parseIntOrDefault(req.getParameter("id"), 0);
        try {
            Place existing = placeBO.getPlaceById(placeId);
            if (existing == null || !placeBO.canModifyPlace(user, existing)) {
                resp.sendRedirect(req.getContextPath() + "/my-places");
                return;
            }

            req.setAttribute("place", existing);
            req.setAttribute("isEdit", Boolean.TRUE);
            loadFormLookups(req);
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải thông tin địa điểm cần sửa", e);
        }

        req.getRequestDispatcher("/place_form.jsp").forward(req, resp);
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
        if (placeId <= 0) {
            // Khi ảnh quá lớn, dữ liệu form bị bỏ hết; id vẫn còn trên URL (place-edit?id=...)
            placeId = ValidationUtil.parseIntOrDefault(req.getParameter("id"), 0);
        }
        try {
            Place existing = placeBO.getPlaceById(placeId);
            if (existing == null || !placeBO.canModifyPlace(user, existing)) {
                resp.sendRedirect(req.getContextPath() + "/my-places");
                return;
            }

            if (PlaceAddServlet.isUploadTooLarge(req)) {
                req.setAttribute("error", PlaceAddServlet.IMAGE_TOO_LARGE_MSG);
                req.setAttribute("place", existing);
                req.setAttribute("isEdit", Boolean.TRUE);
                loadFormLookups(req);
                req.getRequestDispatcher("/place_form.jsp").forward(req, resp);
                return;
            }

            Place updated = new Place();
            updated.setPlaceId(existing.getPlaceId());
            updated.setTitle(ValidationUtil.safeTrim(req.getParameter("title")));
            updated.setAddress(ValidationUtil.safeTrim(req.getParameter("address")));
            updated.setDescription(ValidationUtil.safeTrim(req.getParameter("description")));
            updated.setProvinceId(ValidationUtil.parseIntOrDefault(req.getParameter("province_id"), 0));
            updated.setCategoryId(ValidationUtil.parseIntOrDefault(req.getParameter("category_id"), 0));
            updated.setStatus(ValidationUtil.safeTrim(req.getParameter("status")));

            String selectedPreset = ValidationUtil.safeTrim(req.getParameter("image_url"));
            updated.setImageUrl(selectedPreset);

            String uploadedPath = PlaceAddServlet.saveUploadedImage(req);
            if (uploadedPath != null) {
                updated.setImageUrl(uploadedPath);
            }

            String error = placeBO.updatePlace(updated, existing, user);
            if (error != null) {
                if (ValidationUtil.isBlank(updated.getImageUrl())) {
                    updated.setImageUrl(existing.getImageUrl());
                }
                req.setAttribute("error", error);
                req.setAttribute("place", updated);
                req.setAttribute("isEdit", Boolean.TRUE);
                loadFormLookups(req);
                req.getRequestDispatcher("/place_form.jsp").forward(req, resp);
                return;
            }

            if (user.isAdmin()) {
                resp.sendRedirect(req.getContextPath() + "/admin/places");
            } else {
                resp.sendRedirect(req.getContextPath() + "/my-places?msg=updated");
            }
        } catch (IllegalArgumentException ex) {
            Place fallback = new Place();
            fallback.setPlaceId(placeId);
            fallback.setTitle(ValidationUtil.safeTrim(req.getParameter("title")));
            fallback.setAddress(ValidationUtil.safeTrim(req.getParameter("address")));
            fallback.setDescription(ValidationUtil.safeTrim(req.getParameter("description")));
            fallback.setProvinceId(ValidationUtil.parseIntOrDefault(req.getParameter("province_id"), 0));
            fallback.setCategoryId(ValidationUtil.parseIntOrDefault(req.getParameter("category_id"), 0));
            fallback.setImageUrl(ValidationUtil.safeTrim(req.getParameter("image_url")));
            req.setAttribute("error", ex.getMessage());
            req.setAttribute("place", fallback);
            req.setAttribute("isEdit", Boolean.TRUE);
            try {
                loadFormLookups(req);
            } catch (Exception e) {
                throw new ServletException("Lỗi khi tải dữ liệu biểu mẫu", e);
            }
            req.getRequestDispatcher("/place_form.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi khi cập nhật địa điểm", e);
        }
    }

    private void loadFormLookups(HttpServletRequest req) throws Exception {
        req.setAttribute("provinces", provinceBO.getAllProvinces());
        req.setAttribute("categories", categoryBO.getAllCategories());
    }
}
