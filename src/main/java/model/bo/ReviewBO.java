package model.bo;

import model.bean.Review;
import model.dao.ReviewDAO;
import model.utils.ValidationUtil;

import java.sql.SQLException;
import java.util.List;

// Nghiệp vụ đánh giá: kiểm tra dữ liệu trước khi lưu
public class ReviewBO {

    public static final int MIN_RATING = 1;
    public static final int MAX_RATING = 5;
    public static final int MAX_COMMENT_LENGTH = 1000;

    private final ReviewDAO reviewDAO = new ReviewDAO();

    public List<Review> getReviewsByPlace(int placeId) throws SQLException {
        return reviewDAO.getReviewsByPlace(placeId);
    }

    // Kiểm tra và lưu đánh giá.
    // Trả về null nếu thành công, ngược lại trả về câu thông báo lỗi để hiển thị cho người dùng.
    public String addReview(int placeId, int userId, int rating, String comment) throws SQLException {
        if (placeId <= 0) {
            return "Địa điểm không hợp lệ.";
        }
        if (userId <= 0) {
            return "Bạn cần đăng nhập để gửi đánh giá.";
        }
        if (rating < MIN_RATING || rating > MAX_RATING) {
            return "Vui lòng chọn số sao từ 1 đến 5.";
        }
        if (ValidationUtil.isBlank(comment)) {
            return "Nội dung bình luận không được để trống.";
        }
        String text = ValidationUtil.safeTrim(comment);
        if (text.length() > MAX_COMMENT_LENGTH) {
            return "Bình luận tối đa " + MAX_COMMENT_LENGTH + " ký tự.";
        }

        Review review = new Review();
        review.setPlaceId(placeId);
        review.setUserId(userId);
        review.setRating(rating);
        review.setComment(text);

        if (!reviewDAO.addReview(review)) {
            return "Không thể lưu đánh giá, vui lòng thử lại.";
        }
        return null;
    }

    public boolean deleteReview(int reviewId) throws SQLException {
        if (reviewId <= 0) {
            return false;
        }
        return reviewDAO.deleteReview(reviewId);
    }
}
