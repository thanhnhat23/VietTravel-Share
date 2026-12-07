package model.bean;

import java.sql.Timestamp;

public class User {
    private int userId;
    private String username;
    private String password;
    private String fullname;
    private String email;
    private String role;      // "user" hoặc "admin"
    private String status;    // "active" hoặc "locked"
    private Timestamp createdAt;

    public User() {
    }

    public boolean isAdmin() {
        return "admin".equals(role);
    }

    public boolean isLocked() {
        return "locked".equals(status);
    }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getFullname() { return fullname; }
    public void setFullname(String fullname) { this.fullname = fullname; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
