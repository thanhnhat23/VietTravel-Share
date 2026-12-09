package model.bo;

import model.bean.Province;
import model.dao.ProvinceDAO;

import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;

// Nghiệp vụ liên quan đến tỉnh/thành và vùng miền
public class ProvinceBO {

    // 3 vùng miền hợp lệ, phải khớp đúng giá trị cột provinces.region trong database
    public static final List<String> REGIONS = Arrays.asList("Miền Bắc", "Miền Trung", "Miền Nam");

    private final ProvinceDAO provinceDAO = new ProvinceDAO();

    public List<Province> getAllProvinces() throws SQLException {
        return provinceDAO.getAllProvinces();
    }

    public Province getProvinceById(int provinceId) throws SQLException {
        if (provinceId <= 0) {
            return null;
        }
        return provinceDAO.getProvinceById(provinceId);
    }

    // Danh sách vùng miền cho dropdown lọc
    public List<String> getRegions() {
        return REGIONS;
    }

    // Chỉ chấp nhận 1 trong 3 vùng; giá trị lạ hoặc rỗng thì trả về "" (nghĩa là không lọc theo vùng)
    public String normalizeRegion(String region) {
        if (region == null) {
            return "";
        }
        String r = region.trim();
        return REGIONS.contains(r) ? r : "";
    }
}
