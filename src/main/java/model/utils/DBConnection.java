package model.utils;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    // Thông số mặc định theo SPEC.md (XAMPP: root, mật khẩu để trống).
    // Nếu MySQL trên máy bạn có mật khẩu thì sửa biến PASSWORD bên dưới.
    private static final String URL =
            "jdbc:mysql://localhost:3306/travel_share?useUnicode=true&characterEncoding=UTF-8&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Ho_Chi_Minh";
    private static final String USER = "root";
    private static final String PASSWORD = "luongthanhnhat23";

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("Không tìm thấy MySQL Driver. Hãy kiểm tra file mysql-connector-j-8.4.0.jar trong WEB-INF/lib", e);
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
