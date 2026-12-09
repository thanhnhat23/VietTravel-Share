package model.dao;

import model.bean.Review;
import model.utils.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

// Truy vấn bảng reviews (đánh giá 1-5 sao và bình luận)
public class ReviewDAO {

    // Lấy các đánh giá của một địa điểm, kèm họ tên người viết, mới nhất lên đầu
    public List<Review> getReviewsByPlace(int placeId) throws SQLException {
        List<Review> list = new ArrayList<>();
        String sql = "SELECT r.review_id, r.place_id, r.user_id, r.rating, r.comment, r.created_at, "
                   + "       u.fullname AS author_name "
                   + "FROM reviews r "
                   + "JOIN users u ON r.user_id = u.user_id "
                   + "WHERE r.place_id = ? "
                   + "ORDER BY r.created_at DESC, r.review_id DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, placeId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("review_id"));
                    r.setPlaceId(rs.getInt("place_id"));
                    r.setUserId(rs.getInt("user_id"));
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getString("comment"));
                    r.setCreatedAt(rs.getTimestamp("created_at"));
                    r.setAuthorName(rs.getString("author_name"));
                    list.add(r);
                }
            }
        }
        return list;
    }

    // Thêm một đánh giá mới, trả về true nếu lưu thành công
    public boolean addReview(Review review) throws SQLException {
        String sql = "INSERT INTO reviews (place_id, user_id, rating, comment) VALUES (?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, review.getPlaceId());
            ps.setInt(2, review.getUserId());
            ps.setInt(3, review.getRating());
            ps.setString(4, review.getComment());
            return ps.executeUpdate() > 0;
        }
    }

    // Xóa một đánh giá theo id, trả về true nếu có dòng bị xóa
    public boolean deleteReview(int reviewId) throws SQLException {
        String sql = "DELETE FROM reviews WHERE review_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reviewId);
            return ps.executeUpdate() > 0;
        }
    }
}
