package model.bo;

import model.bean.Category;
import model.dao.CategoryDAO;
import model.utils.ValidationUtil;

import java.sql.SQLException;
import java.util.List;

// Nghiệp vụ danh mục: kiểm tra dữ liệu và điều phối thêm / sửa / xóa.
// Các hàm add/update/delete trả về null nếu thành công, ngược lại trả về câu báo lỗi.
public class CategoryBO {

    public static final int MAX_NAME_LENGTH = 100;        // khớp VARCHAR(100) trong DB
    public static final int MAX_DESCRIPTION_LENGTH = 255; // khớp VARCHAR(255) trong DB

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

    // Không cho xóa danh mục còn địa điểm sử dụng (DB cũng chặn bằng khóa ngoại)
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

    // excludeId: id của danh mục đang sửa (0 khi thêm mới) để không tự báo trùng tên với chính nó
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
