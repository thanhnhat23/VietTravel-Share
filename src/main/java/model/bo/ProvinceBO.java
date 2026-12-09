package model.bo;

import model.bean.Province;
import model.dao.ProvinceDAO;

import java.sql.SQLException;
import java.util.List;

public class ProvinceBO {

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

    public List<String> getRegions() throws SQLException {
        return provinceDAO.getDistinctRegions();
    }

    public String normalizeRegion(String region) throws SQLException {
        if (region == null) {
            return "";
        }
        String r = region.trim();
        if (r.isEmpty()) {
            return "";
        }
        List<String> validRegions = provinceDAO.getDistinctRegions();
        return validRegions.contains(r) ? r : "";
    }
}
