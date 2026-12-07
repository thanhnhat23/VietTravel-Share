
package model.bo;

import model.bean.User;
import model.dao.UserDAO;
import model.utils.ValidationUtil;

import java.sql.SQLException;

public class UserBO {

    private final UserDAO userDAO = new UserDAO();

    // Xử lý đăng nhập
    public User login(String username, String password)
            throws SQLException {

        username = ValidationUtil.safeTrim(username);

        if (ValidationUtil.isBlank(username)
                || ValidationUtil.isBlank(password)) {
            return null;
        }

        User user = userDAO.findByUsername(username);

        if (user == null) {
            return null;
        }

        // Kiểm tra mật khẩu
        if (user.getPassword() == null
        || !user.getPassword().equals(password)) {
    return null;
}

        // Không cho tài khoản bị khóa đăng nhập
        if (user.isLocked()) {
            return null;
        }

        return user;
    }

    // Kiểm tra username đã tồn tại
    public boolean isUsernameExists(String username)
            throws SQLException {

        if (ValidationUtil.isBlank(username)) {
            return false;
        }

        return userDAO.isUsernameExists(
                ValidationUtil.safeTrim(username)
        );
    }

    // Kiểm tra email đã tồn tại
    public boolean isEmailExists(String email)
            throws SQLException {

        if (ValidationUtil.isBlank(email)) {
            return false;
        }

        return userDAO.isEmailExists(
                ValidationUtil.safeTrim(email)
        );
    }

    // Xử lý đăng ký tài khoản
    public boolean register(String username, String password,
                            String fullname, String email)
            throws SQLException {

        username = ValidationUtil.safeTrim(username);
        fullname = ValidationUtil.safeTrim(fullname);
        email = ValidationUtil.safeTrim(email);

        // Kiểm tra dữ liệu bắt buộc
        if (ValidationUtil.isBlank(username)
                || ValidationUtil.isBlank(password)
                || ValidationUtil.isBlank(fullname)) {
            return false;
        }

                if (username.length() > 50
                || password.length() > 100
                || fullname.length() > 100
                || email.length() > 100) {
            return false;
        }

        // Kiểm tra email nếu người dùng có nhập
        if (!email.isEmpty()
                && !ValidationUtil.isValidEmail(email)) {
            return false;
        }

        // Kiểm tra tài khoản trùng
        if (userDAO.isUsernameExists(username)) {
            return false;
        }

        // Kiểm tra email trùng nếu có nhập
        if (!email.isEmpty()
                && userDAO.isEmailExists(email)) {
            return false;
        }

        // Tạo đối tượng User mới
        User user = new User();
        user.setUsername(username);
        user.setPassword(password);
        user.setFullname(fullname);
        user.setEmail(email.isEmpty() ? null : email);
        user.setRole("user");
        user.setStatus("active");

        return userDAO.insertUser(user);
    }
}
