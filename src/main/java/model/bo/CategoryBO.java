package model.bo;

import model.bean.Category;
import model.dao.CategoryDAO;
import model.utils.ValidationUtil;

import java.sql.SQLException;
import java.util.List;

public class CategoryBO {

    public static final int MAX_NAME_LENGTH = 100;
    public static final int MAX_DESCRIPTION_LENGTH = 255;

    private final CategoryDAO categoryDAO = new CategoryDAO();

    public List<Category> getAllCategories() throws SQLException {
        return categoryDAO.getAllCategories();
    }

    public Category getCategoryById(int categoryId) throws SQLException {
        if (categoryId <= 0) {
            return null;
        }
        return categoryDAO.getCategoryById(categoryId);
    }

    public int countCategories() throws SQLException {
        return categoryDAO.countCategories();
    }

    public String addCategory(String name, String description) throws SQLException {
        String error = validate(name, description, 0);
        if (error != null) {
            return error;
        }
        Category c = new Category();
        c.setCategoryName(ValidationUtil.safeTrim(name));
        c.setDescription(ValidationUtil.safeTrim(description));
        return categoryDAO.addCategory(c) ? null : "Không thể thêm danh mục, vui lòng thử lại.";
    }

    public String updateCategory(int categoryId, String name, String description) throws SQLException {
        if (getCategoryById(categoryId) == null) {
            return "Danh mục không tồn tại.";
        }
        String error = validate(name, description, categoryId);
        if (error != null) {
            return error;
        }
        Category c = new Category();
        c.setCategoryId(categoryId);
        c.setCategoryName(ValidationUtil.safeTrim(name));
        c.setDescription(ValidationUtil.safeTrim(description));
        return categoryDAO.updateCategory(c) ? null : "Không thể cập nhật danh mục, vui lòng thử lại.";
    }

    public String deleteCategory(int categoryId) throws SQLException {
        if (getCategoryById(categoryId) == null) {
            return "Danh mục không tồn tại.";
        }
        int used = categoryDAO.countPlacesUsingCategory(categoryId);
        if (used > 0) {
            return "Danh mục đang có " + used + " địa điểm sử dụng, không thể xóa.";
        }
        return categoryDAO.deleteCategory(categoryId) ? null : "Không thể xóa danh mục, vui lòng thử lại.";
    }

    private String validate(String name, String description, int excludeId) throws SQLException {
        if (ValidationUtil.isBlank(name)) {
            return "Tên danh mục không được để trống.";
        }
        String n = ValidationUtil.safeTrim(name);
        if (n.length() > MAX_NAME_LENGTH) {
            return "Tên danh mục tối đa " + MAX_NAME_LENGTH + " ký tự.";
        }
        if (ValidationUtil.safeTrim(description).length() > MAX_DESCRIPTION_LENGTH) {
            return "Mô tả tối đa " + MAX_DESCRIPTION_LENGTH + " ký tự.";
        }
        if (categoryDAO.isCategoryNameExist(n, excludeId)) {
            return "Tên danh mục \"" + n + "\" đã tồn tại.";
        }
        return null;
    }
}
