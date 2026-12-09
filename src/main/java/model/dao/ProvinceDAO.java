package model.dao;

import model.bean.Province;
import model.utils.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ProvinceDAO {

    public List<Province> getAllProvinces() throws SQLException {
        List<Province> list = new ArrayList<>();
        String sql = "SELECT province_id, province_name, region, note FROM provinces ORDER BY province_id";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<String> getDistinctRegions() throws SQLException {
        List<String> list = new ArrayList<>();
        String sql = "SELECT DISTINCT region FROM provinces WHERE region IS NOT NULL AND region <> '' ORDER BY region";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(rs.getString("region"));
            }
        }
        return list;
    }

    public Province getProvinceById(int provinceId) throws SQLException {
        String sql = "SELECT province_id, province_name, region, note FROM provinces WHERE province_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, provinceId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    private Province mapRow(ResultSet rs) throws SQLException {
        Province p = new Province();
        p.setProvinceId(rs.getInt("province_id"));
        p.setProvinceName(rs.getString("province_name"));
        p.setRegion(rs.getString("region"));
        p.setNote(rs.getString("note"));
        return p;
    }
}
