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

@WebServlet(urlPatterns = {"", "/home"})
public class HomeServlet extends HttpServlet {

    private final PlaceBO placeBO = new PlaceBO();
    private final ProvinceBO provinceBO = new ProvinceBO();
    private final CategoryBO categoryBO = new CategoryBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String keyword = ValidationUtil.safeTrim(req.getParameter("keyword"));
        int provinceId = ValidationUtil.parseIntOrDefault(req.getParameter("province_id"), 0);
        int categoryId = ValidationUtil.parseIntOrDefault(req.getParameter("category_id"), 0);

        try {
            List<String> regions = provinceBO.getRegions();
            String regionParam = ValidationUtil.safeTrim(req.getParameter("region"));
            String region = regions.contains(regionParam) ? regionParam : "";

            List<Place> places = placeBO.searchApprovedPlaces(keyword, provinceId, categoryId, region);
            List<Province> provinces = provinceBO.getAllProvinces();
            List<Category> categories = categoryBO.getAllCategories();

            req.setAttribute("places", places);
            req.setAttribute("provinces", provinces);
            req.setAttribute("categories", categories);
            req.setAttribute("regions", regions);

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
