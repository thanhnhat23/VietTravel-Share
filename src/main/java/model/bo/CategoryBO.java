package model.bo;

import model.bean.Category;
import model.dao.CategoryDAO;

import java.sql.SQLException;
import java.util.List;

public class CategoryBO {

    private final CategoryDAO categoryDAO = new CategoryDAO();

    public List<Category> getAllCategories() throws SQLException {
        return categoryDAO.getAllCategories();
    }
}
