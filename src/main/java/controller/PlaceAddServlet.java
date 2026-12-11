package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import model.bean.Place;
import model.bean.User;
import model.bo.CategoryBO;
import model.bo.PlaceBO;
import model.bo.ProvinceBO;
import model.utils.ValidationUtil;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;

@WebServlet("/place-add")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 10 * 1024 * 1024
)
public class PlaceAddServlet extends HttpServlet {

    static final String IMAGE_TOO_LARGE_MSG = "Ảnh tải lên quá lớn. Vui lòng chọn ảnh tối đa 5 MB.";

    private final PlaceBO placeBO = new PlaceBO();
    private final ProvinceBO provinceBO = new ProvinceBO();
    private final CategoryBO categoryBO = new CategoryBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            loadFormLookups(req);
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải dữ liệu biểu mẫu", e);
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

        // Ảnh quá 5 MB: Tomcat không đọc được form, nên báo lỗi và mở lại form thay vì lỗi 500
        if (isUploadTooLarge(req)) {
            req.setAttribute("error", IMAGE_TOO_LARGE_MSG);
            try {
                loadFormLookups(req);
            } catch (Exception e) {
                throw new ServletException("Lỗi khi tải dữ liệu biểu mẫu", e);
            }
            req.getRequestDispatcher("/place_form.jsp").forward(req, resp);
            return;
        }

        Place place = new Place();
        place.setTitle(ValidationUtil.safeTrim(req.getParameter("title")));
        place.setAddress(ValidationUtil.safeTrim(req.getParameter("address")));
        place.setDescription(ValidationUtil.safeTrim(req.getParameter("description")));
        place.setProvinceId(ValidationUtil.parseIntOrDefault(req.getParameter("province_id"), 0));
        place.setCategoryId(ValidationUtil.parseIntOrDefault(req.getParameter("category_id"), 0));
        place.setStatus(ValidationUtil.safeTrim(req.getParameter("status")));

        String selectedPreset = ValidationUtil.safeTrim(req.getParameter("image_url"));
        place.setImageUrl(selectedPreset);

        try {
            String uploadedPath = saveUploadedImage(req);
            if (uploadedPath != null) {
                place.setImageUrl(uploadedPath);
            }

            String error = placeBO.addPlace(place, user);
            if (error != null) {
                req.setAttribute("error", error);
                req.setAttribute("place", place);
                loadFormLookups(req);
                req.getRequestDispatcher("/place_form.jsp").forward(req, resp);
                return;
            }

            resp.sendRedirect(req.getContextPath() + "/my-places?msg=added");
        } catch (IllegalArgumentException ex) {
            req.setAttribute("error", ex.getMessage());
            req.setAttribute("place", place);
            try {
                loadFormLookups(req);
            } catch (Exception e) {
                throw new ServletException("Lỗi khi tải dữ liệu biểu mẫu", e);
            }
            req.getRequestDispatcher("/place_form.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi khi thêm địa điểm mới", e);
        }
    }

    private void loadFormLookups(HttpServletRequest req) throws Exception {
        req.setAttribute("provinces", provinceBO.getAllProvinces());
        req.setAttribute("categories", categoryBO.getAllCategories());
    }

    // Khi file vượt maxFileSize / maxRequestSize, Tomcat ném IllegalStateException ở getPart(s)
    // và bỏ toàn bộ dữ liệu form (getParameter trả về null).
    static boolean isUploadTooLarge(HttpServletRequest req) throws IOException, ServletException {
        try {
            req.getParts();
            return false;
        } catch (IllegalStateException e) {
            return true;
        }
    }

    static String saveUploadedImage(HttpServletRequest req) throws IOException, ServletException {
        Part filePart = req.getPart("imageFile");
        if (filePart == null || filePart.getSize() <= 0) {
            return null;
        }

        String submitted = filePart.getSubmittedFileName();
        if (ValidationUtil.isBlank(submitted)) {
            return null;
        }

        String originalName = Paths.get(submitted).getFileName().toString();
        int dot = originalName.lastIndexOf('.');
        String ext = (dot >= 0) ? originalName.substring(dot).toLowerCase() : "";
        if (!(".jpg".equals(ext) || ".jpeg".equals(ext) || ".png".equals(ext)
                || ".webp".equals(ext) || ".gif".equals(ext))) {
            throw new IllegalArgumentException("Chỉ hỗ trợ file ảnh định dạng JPG, JPEG, PNG, WebP hoặc GIF.");
        }

        String baseName = (dot > 0) ? originalName.substring(0, dot) : "image";
        String safeBase = baseName.replaceAll("[^a-zA-Z0-9_-]", "_");
        if (safeBase.length() > 40) {
            safeBase = safeBase.substring(0, 40);
        }
        String fileName = System.currentTimeMillis() + "_" + safeBase + ext;

        String uploadRealPath = req.getServletContext().getRealPath("/uploads");
        if (uploadRealPath == null) {
            throw new IOException("Không xác định được thư mục uploads trên máy chủ.");
        }
        File uploadDir = new File(uploadRealPath);
        if (!uploadDir.exists() && !uploadDir.mkdirs()) {
            throw new IOException("Không thể tạo thư mục uploads.");
        }

        Path target = uploadDir.toPath().resolve(fileName);
        try (InputStream in = filePart.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        }

        return "uploads/" + fileName;
    }
}
