package model.dao;

import model.bean.User;
import model.utils.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

// Truy vấn bảng users
public class UserDAO {

    // =====================================================
    // PHẦN AUTH (Đăng nhập / Đăng ký) - người làm Auth viết tiếp ở đây:
    //   checkLogin(username, password), isUsernameExist(username), registerUser(user)
    // =====================================================


    // =====================================================
    // PHẦN QUẢN TRỊ NGƯỜI DÙNG (Admin)
    // =====================================================

    public List<User> getAllUsers() throws SQLException {
        List<User> list = new ArrayList<>();
        String sql = "SELECT user_id, username, password, fullname, email, role, status, created_at "
                   + "FROM users ORDER BY user_id";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public User getUserById(int userId) throws SQLException {
        String sql = "SELECT user_id, username, password, fullname, email, role, status, created_at "
                   + "FROM users WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    // Admin cập nhật họ tên, email, vai trò, trạng thái (không đổi username / mật khẩu)
    public boolean updateUser(User u) throws SQLException {
        String sql = "UPDATE users SET fullname = ?, email = ?, role = ?, status = ? WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, u.getFullname());
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getRole());
            ps.setString(4, u.getStatus());
            ps.setInt(5, u.getUserId());
            return ps.executeUpdate() > 0;
        }
    }

    // Xóa người dùng. DB đã khai báo ON DELETE CASCADE nên bài viết và đánh giá của họ cũng bị xóa theo.
    public boolean deleteUser(int userId) throws SQLException {
        String sql = "DELETE FROM users WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countUsers() throws SQLException {
        String sql = "SELECT COUNT(*) FROM users";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    // Chuyển một dòng ResultSet thành User (người làm Auth dùng chung hàm này)
    protected User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserId(rs.getInt("user_id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));
        u.setFullname(rs.getString("fullname"));
        u.setEmail(rs.getString("email"));
        u.setRole(rs.getString("role"));
        u.setStatus(rs.getString("status"));
        u.setCreatedAt(rs.getTimestamp("created_at"));
        return u;
    }
}
