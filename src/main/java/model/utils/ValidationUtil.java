package model.utils;

public class ValidationUtil {

    // Chuỗi null hoặc chỉ có khoảng trắng thì coi là rỗng
    public static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }

    // Cắt khoảng trắng hai đầu, null thì trả về chuỗi rỗng
    public static String safeTrim(String s) {
        return s == null ? "" : s.trim();
    }

    // Kiểm tra email cơ bản: có '@' và có dấu '.' phía sau '@'
    public static boolean isValidEmail(String email) {
        if (isBlank(email)) {
            return false;
        }
        email = email.trim();
        int at = email.indexOf('@');
        int dot = email.lastIndexOf('.');
        return at > 0 && dot > at + 1 && dot < email.length() - 1;
    }

    // Đổi chuỗi sang số nguyên, lỗi thì trả về giá trị mặc định
    public static int parseIntOrDefault(String s, int defaultValue) {
        try {
            return Integer.parseInt(s.trim());
        } catch (Exception e) {
            return defaultValue;
        }
    }

    // Thay các ký tự đặc biệt của HTML để tránh vỡ giao diện / XSS cơ bản
    public static String escapeHtml(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
}
