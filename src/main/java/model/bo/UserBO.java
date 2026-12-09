package model.bo;

import model.bean.User;
import model.dao.UserDAO;
import model.utils.ValidationUtil;

import java.sql.SQLException;

public class UserBO {

    private final UserDAO userDAO = new UserDAO();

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

        if (user.getPassword() == null
        || !user.getPassword().equals(password)) {
    return null;
}

        if (user.isLocked()) {
            return null;
        }

        return user;
    }

    public boolean isUsernameExists(String username)
            throws SQLException {

        if (ValidationUtil.isBlank(username)) {
            return false;
        }

        return userDAO.isUsernameExists(
                ValidationUtil.safeTrim(username)
        );
    }

    public boolean isEmailExists(String email)
            throws SQLException {

        if (ValidationUtil.isBlank(email)) {
            return false;
        }

        return userDAO.isEmailExists(
                ValidationUtil.safeTrim(email)
        );
    }

    public boolean register(String username, String password,
                            String fullname, String email)
            throws SQLException {

        username = ValidationUtil.safeTrim(username);
        fullname = ValidationUtil.safeTrim(fullname);
        email = ValidationUtil.safeTrim(email);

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

        if (!email.isEmpty()
                && !ValidationUtil.isValidEmail(email)) {
            return false;
        }

        if (userDAO.isUsernameExists(username)) {
            return false;
        }

        if (!email.isEmpty()
                && userDAO.isEmailExists(email)) {
            return false;
        }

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
