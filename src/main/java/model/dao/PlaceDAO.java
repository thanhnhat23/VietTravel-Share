package model.dao;

import model.bean.Place;
import model.utils.DBConnection;
import model.utils.ValidationUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class PlaceDAO {

    private static final String BASE_SELECT =
            "SELECT p.place_id, p.title, p.description, p.address, p.image_url, "
            + "p.province_id, p.category_id, p.user_id, p.status, p.views, p.created_at, p.updated_at, "
            + "pr.province_name, pr.region, c.category_name, u.fullname AS author_name, "
            + "COALESCE(AVG(r.rating), 0) AS avg_rating, COUNT(r.review_id) AS review_count "
            + "FROM places p "
            + "JOIN provinces pr ON p.province_id = pr.province_id "
            + "JOIN categories c ON p.category_id = c.category_id "
            + "JOIN users u ON p.user_id = u.user_id "
            + "LEFT JOIN reviews r ON p.place_id = r.place_id ";

    private static final String GROUP_BY =
            "GROUP BY p.place_id, p.title, p.description, p.address, p.image_url, "
            + "p.province_id, p.category_id, p.user_id, p.status, p.views, p.created_at, p.updated_at, "
            + "pr.province_name, pr.region, c.category_name, u.fullname ";

    public List<Place> searchApprovedPlaces(String keyword, int provinceId, int categoryId, String region)
            throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT);
        sql.append("WHERE p.status = 'approved' ");
        List<Object> params = new ArrayList<>();

        if (!ValidationUtil.isBlank(keyword)) {
            sql.append("AND (p.title LIKE ? OR p.description LIKE ? OR p.address LIKE ?) ");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (provinceId > 0) {
            sql.append("AND p.province_id = ? ");
            params.add(provinceId);
        }
        if (categoryId > 0) {
            sql.append("AND p.category_id = ? ");
            params.add(categoryId);
        }
        if (!ValidationUtil.isBlank(region)) {
            sql.append("AND pr.region = ? ");
            params.add(region.trim());
        }

        sql.append(GROUP_BY);
        sql.append("ORDER BY p.views DESC, p.created_at DESC");

        return queryPlaces(sql.toString(), params);
    }

    public List<Place> getPlacesByUser(int userId) throws SQLException {
        String sql = BASE_SELECT + "WHERE p.user_id = ? " + GROUP_BY + "ORDER BY p.created_at DESC, p.place_id DESC";
        List<Object> params = new ArrayList<>();
        params.add(userId);
        return queryPlaces(sql, params);
    }

    public List<Place> getAllPlacesForAdmin(String keyword, String status) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT);
        sql.append("WHERE 1=1 ");
        List<Object> params = new ArrayList<>();

        if (!ValidationUtil.isBlank(keyword)) {
            sql.append("AND (p.title LIKE ? OR u.fullname LIKE ? OR pr.province_name LIKE ?) ");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (!ValidationUtil.isBlank(status)) {
            sql.append("AND p.status = ? ");
            params.add(status.trim());
        }

        sql.append(GROUP_BY);
        sql.append("ORDER BY FIELD(p.status, 'pending', 'approved', 'rejected'), p.created_at DESC, p.place_id DESC");

        return queryPlaces(sql.toString(), params);
    }

    public Place getPlaceById(int placeId) throws SQLException {
        String sql = BASE_SELECT + "WHERE p.place_id = ? " + GROUP_BY;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, placeId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapPlace(rs);
                }
            }
        }
        return null;
    }

    public void incrementViews(int placeId) throws SQLException {
        String sql = "UPDATE places SET views = views + 1 WHERE place_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, placeId);
            ps.executeUpdate();
        }
    }

    public boolean addPlace(Place place) throws SQLException {
        String sql = "INSERT INTO places (title, description, address, image_url, province_id, category_id, user_id, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, place.getTitle());
            ps.setString(2, place.getDescription());
            ps.setString(3, place.getAddress());
            ps.setString(4, place.getImageUrl());
            ps.setInt(5, place.getProvinceId());
            ps.setInt(6, place.getCategoryId());
            ps.setInt(7, place.getUserId());
            ps.setString(8, place.getStatus());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updatePlace(Place place) throws SQLException {
        String sql = "UPDATE places SET title = ?, description = ?, address = ?, image_url = ?, "
                + "province_id = ?, category_id = ?, status = ? WHERE place_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, place.getTitle());
            ps.setString(2, place.getDescription());
            ps.setString(3, place.getAddress());
            ps.setString(4, place.getImageUrl());
            ps.setInt(5, place.getProvinceId());
            ps.setInt(6, place.getCategoryId());
            ps.setString(7, place.getStatus());
            ps.setInt(8, place.getPlaceId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updatePlaceStatus(int placeId, String status) throws SQLException {
        String sql = "UPDATE places SET status = ? WHERE place_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, placeId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deletePlace(int placeId) throws SQLException {
        String sql = "DELETE FROM places WHERE place_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, placeId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countByStatus(String status) throws SQLException {
        boolean filterStatus = !ValidationUtil.isBlank(status);
        String sql = filterStatus
                ? "SELECT COUNT(*) FROM places WHERE status = ?"
                : "SELECT COUNT(*) FROM places";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (filterStatus) {
                ps.setString(1, status.trim());
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    private List<Place> queryPlaces(String sql, List<Object> params) throws SQLException {
        List<Place> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapPlace(rs));
                }
            }
        }
        return list;
    }

    private Place mapPlace(ResultSet rs) throws SQLException {
        Place p = new Place();
        p.setPlaceId(rs.getInt("place_id"));
        p.setTitle(rs.getString("title"));
        p.setDescription(rs.getString("description"));
        p.setAddress(rs.getString("address"));
        p.setImageUrl(rs.getString("image_url"));
        p.setProvinceId(rs.getInt("province_id"));
        p.setCategoryId(rs.getInt("category_id"));
        p.setUserId(rs.getInt("user_id"));
        p.setStatus(rs.getString("status"));
        p.setViews(rs.getInt("views"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setUpdatedAt(rs.getTimestamp("updated_at"));
        p.setProvinceName(rs.getString("province_name"));
        p.setRegion(rs.getString("region"));
        p.setCategoryName(rs.getString("category_name"));
        p.setAuthorName(rs.getString("author_name"));
        p.setAvgRating(rs.getDouble("avg_rating"));
        p.setReviewCount(rs.getInt("review_count"));
        return p;
    }
}
