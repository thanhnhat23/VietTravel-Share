package model.bo;

import model.bean.Province;
import model.dao.ProvinceDAO;

import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;

public class ProvinceBO {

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

    public List<String> getRegions() {
        return REGIONS;
    }

    public String normalizeRegion(String region) {
        if (region == null) {
            return "";
        }
        String r = region.trim();
        return REGIONS.contains(r) ? r : "";
    }
}
