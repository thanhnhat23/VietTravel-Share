package model.dao;

import model.bean.Province;
import model.utils.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

// Truy vấn bảng provinces (34 tỉnh/thành phố sau sáp nhập 2025)
public class ProvinceDAO {

    // Lấy toàn bộ 34 tỉnh/thành, dùng cho dropdown lọc ở trang chủ và form thêm/sửa địa điểm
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

    // Lấy một tỉnh theo id, không có thì trả về null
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

    // Chuyển một dòng ResultSet thành đối tượng Province
    private Province mapRow(ResultSet rs) throws SQLException {
        Province p = new Province();
        p.setProvinceId(rs.getInt("province_id"));
        p.setProvinceName(rs.getString("province_name"));
        p.setRegion(rs.getString("region"));
        p.setNote(rs.getString("note"));
        return p;
    }
}
