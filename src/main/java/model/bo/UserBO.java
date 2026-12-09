package model.bo;

import model.bean.User;
import model.dao.UserDAO;
import model.utils.ValidationUtil;

import java.sql.SQLException;
import java.util.List;

public class UserBO {

    public static final String ROLE_USER = "user";
    public static final String ROLE_ADMIN = "admin";
    public static final String STATUS_ACTIVE = "active";
    public static final String STATUS_LOCKED = "locked";

    private final UserDAO userDAO = new UserDAO();

    public User login(String username, String password) throws SQLException {
        username = ValidationUtil.safeTrim(username);
        if (ValidationUtil.isBlank(username) || ValidationUtil.isBlank(password)) {
            return null;
        }
        User user = userDAO.findByUsername(username);
        if (user == null || user.getPassword() == null || !user.getPassword().equals(password)) {
            return null;
        }
        if (user.isLocked()) {
            return null;
        }
        return user;
    }

    public boolean isUsernameExists(String username) throws SQLException {
        if (ValidationUtil.isBlank(username)) {
            return false;
        }
        return userDAO.isUsernameExists(ValidationUtil.safeTrim(username));
    }

    public boolean isEmailExists(String email) throws SQLException {
        if (ValidationUtil.isBlank(email)) {
            return false;
        }
        return userDAO.isEmailExists(ValidationUtil.safeTrim(email));
    }

    public boolean register(String username, String password, String fullname, String email)
            throws SQLException {
        username = ValidationUtil.safeTrim(username);
        fullname = ValidationUtil.safeTrim(fullname);
        email = ValidationUtil.safeTrim(email);

        if (ValidationUtil.isBlank(username)
                || ValidationUtil.isBlank(password)
                || ValidationUtil.isBlank(fullname)) {
            return false;
        }
        if (username.length() < 3 || password.length() < 4) {
            return false;
        }
        if (username.length() > 50 || password.length() > 100
                || fullname.length() > 100 || email.length() > 100) {
            return false;
        }
        if (!email.isEmpty() && !ValidationUtil.isValidEmail(email)) {
            return false;
        }
        if (userDAO.isUsernameExists(username)) {
            return false;
        }
        if (!email.isEmpty() && userDAO.isEmailExists(email)) {
            return false;
        }

        User user = new User();
        user.setUsername(username);
        user.setPassword(password);
        user.setFullname(fullname);
        user.setEmail(email.isEmpty() ? null : email);
        user.setRole(ROLE_USER);
        user.setStatus(STATUS_ACTIVE);

        return userDAO.insertUser(user);
    }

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
