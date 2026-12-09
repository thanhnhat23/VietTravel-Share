package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.bean.Category;
import model.bean.Place;
import model.bean.Province;
import model.bo.CategoryBO;
import model.bo.PlaceBO;
import model.bo.ProvinceBO;
import model.utils.ValidationUtil;

import java.io.IOException;
import java.util.List;

// Trang chủ: danh sách địa điểm đã duyệt + tìm kiếm / lọc theo tỉnh, danh mục, vùng miền.
// Dùng "" (đúng trang gốc của web) thay vì "/" : nếu map "/" thì servlet này sẽ "nuốt"
// luôn các file tĩnh như assets/css/style.css và ảnh SVG, làm web mất giao diện.
@WebServlet(urlPatterns = {"", "/home"})
public class HomeServlet extends HttpServlet {

    private final PlaceBO placeBO = new PlaceBO();
    private final ProvinceBO provinceBO = new ProvinceBO();
    private final CategoryBO categoryBO = new CategoryBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // 1. Đọc tham số lọc (0 hoặc "" nghĩa là không lọc theo tiêu chí đó)
        String keyword = ValidationUtil.safeTrim(req.getParameter("keyword"));
        int provinceId = ValidationUtil.parseIntOrDefault(req.getParameter("province_id"), 0);
        int categoryId = ValidationUtil.parseIntOrDefault(req.getParameter("category_id"), 0);
        String region = provinceBO.normalizeRegion(req.getParameter("region"));

        try {
            // 2. Gọi tầng BO lấy dữ liệu
            List<Place> places = placeBO.searchApprovedPlaces(keyword, provinceId, categoryId, region);
            List<Province> provinces = provinceBO.getAllProvinces();
            List<Category> categories = categoryBO.getAllCategories();

            // 3. Đưa dữ liệu sang JSP
            req.setAttribute("places", places);
            req.setAttribute("provinces", provinces);
            req.setAttribute("categories", categories);
            req.setAttribute("regions", provinceBO.getRegions());

            // Giữ lại giá trị đã chọn để form lọc hiển thị đúng
            req.setAttribute("keyword", keyword);
            req.setAttribute("provinceId", provinceId);
            req.setAttribute("categoryId", categoryId);
            req.setAttribute("region", region);
        } catch (Exception e) {
            throw new ServletException("Lỗi khi tải danh sách địa điểm", e);
        }

        req.getRequestDispatcher("/index.jsp").forward(req, resp);
    }
}
