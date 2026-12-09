package model.bo;

import model.bean.User;
import model.dao.UserDAO;
import model.utils.ValidationUtil;

import java.sql.SQLException;
import java.util.List;

// Nghiệp vụ tài khoản người dùng
public class UserBO {

    public static final String ROLE_USER = "user";
    public static final String ROLE_ADMIN = "admin";
    public static final String STATUS_ACTIVE = "active";
    public static final String STATUS_LOCKED = "locked";

    private final UserDAO userDAO = new UserDAO();

    // =====================================================
    // PHẦN AUTH (Đăng nhập / Đăng ký) - người làm Auth viết tiếp ở đây:
    //   login(username, password): sai thông tin hoặc tài khoản "locked" thì báo lỗi
    //   register(...): rỗng, username >= 3, password >= 4, xác nhận mật khẩu, email, trùng username
    // =====================================================


    // =====================================================
    // PHẦN QUẢN TRỊ NGƯỜI DÙNG (Admin)
    // Các hàm update/delete trả về null nếu thành công, ngược lại trả về câu báo lỗi.
    // =====================================================

    public List<User> getAllUsers() throws SQLException {
        return userDAO.getAllUsers();
    }

    public User getUserById(int userId) throws SQLException {
        if (userId <= 0) {
            return null;
        }
        return userDAO.getUserById(userId);
    }

    public int countUsers() throws SQLException {
        return userDAO.countUsers();
    }

    // currentAdmin: tài khoản Admin đang đăng nhập (lấy từ session)
    public String updateUserByAdmin(User currentAdmin, int userId, String fullname, String email,
                                    String role, String status) throws SQLException {
        User target = getUserById(userId);
        if (target == null) {
            return "Người dùng không tồn tại.";
        }
        if (ValidationUtil.isBlank(fullname)) {
            return "Họ tên không được để trống.";
        }
        String name = ValidationUtil.safeTrim(fullname);
        if (name.length() > 100) {
            return "Họ tên tối đa 100 ký tự.";
        }
        String mail = ValidationUtil.safeTrim(email);
        if (!mail.isEmpty() && !ValidationUtil.isValidEmail(mail)) {
            return "Email không hợp lệ.";
        }
        if (mail.length() > 100) {
            return "Email tối đa 100 ký tự.";
        }
        if (!ROLE_USER.equals(role) && !ROLE_ADMIN.equals(role)) {
            return "Vai trò không hợp lệ.";
        }
        if (!STATUS_ACTIVE.equals(status) && !STATUS_LOCKED.equals(status)) {
            return "Trạng thái không hợp lệ.";
        }

        // Admin không được tự hạ quyền hoặc tự khóa mình, tránh mất quyền truy cập trang quản trị
        if (isSelf(currentAdmin, userId)) {
            if (!ROLE_ADMIN.equals(role)) {
                return "Bạn không thể tự hạ quyền tài khoản của chính mình.";
            }
            if (STATUS_LOCKED.equals(status)) {
                return "Bạn không thể tự khóa tài khoản của chính mình.";
            }
        }

        target.setFullname(name);
        target.setEmail(mail.isEmpty() ? null : mail);
        target.setRole(role);
        target.setStatus(status);
        return userDAO.updateUser(target) ? null : "Không thể cập nhật người dùng, vui lòng thử lại.";
    }

    public String deleteUserByAdmin(User currentAdmin, int userId) throws SQLException {
        if (getUserById(userId) == null) {
            return "Người dùng không tồn tại.";
        }
        if (isSelf(currentAdmin, userId)) {
            return "Bạn không thể tự xóa tài khoản đang đăng nhập.";
        }
        return userDAO.deleteUser(userId) ? null : "Không thể xóa người dùng, vui lòng thử lại.";
    }

    private boolean isSelf(User currentAdmin, int userId) {
        return currentAdmin != null && currentAdmin.getUserId() == userId;
    }
}
