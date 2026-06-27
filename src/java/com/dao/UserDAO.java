package com.dao;

import com.model.User;
import java.sql.*;

public class UserDAO {

    private final String url = "jdbc:mysql://localhost:3307/studenthealthclinic_db";
    private final String username = "root";
    private final String password = "";

    public User validateUser(String userId, String pass, String role) {
        User user = null;
        String sql = "SELECT * FROM users WHERE UserID = ? AND Password = ? AND Role = ?";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(url, username, password); PreparedStatement pst = conn.prepareStatement(sql)) {

                pst.setString(1, userId);
                pst.setString(2, pass);
                pst.setString(3, role);

                try (ResultSet rs = pst.executeQuery()) {
                    if (rs.next()) {
                        user = new User();
                        user.setUserId(rs.getString("UserID"));

                        String dbRole = rs.getString("Role");
                        if (dbRole == null) {
                            dbRole = rs.getString("role");
                        }
                        user.setRole(dbRole != null ? dbRole.trim() : role);

                        String dbFullName = rs.getString("FullName");
                        if (dbFullName == null) {
                            dbFullName = rs.getString("fullname");
                        }
                        user.setFullName((dbFullName != null && !dbFullName.trim().isEmpty()) ? dbFullName.trim() : rs.getString("UserID"));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new RuntimeException("SQL Verification failed: " + e.getMessage(), e);
        }
        return user;
    }

    public boolean checkUserExists(String userId, String role) {
        boolean exists = false;
        String sql = "SELECT COUNT(*) FROM users WHERE UserID = ? AND Role = ?";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(url, username, password); PreparedStatement pst = conn.prepareStatement(sql)) {

                pst.setString(1, userId);
                pst.setString(2, role);

                try (ResultSet rs = pst.executeQuery()) {
                    if (rs.next()) {
                        exists = rs.getInt(1) > 0;
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new RuntimeException("User verification failed: " + e.getMessage(), e);
        }
        return exists;
    }

    public void updatePassword(String userId, String role, String newPassword) {
        String sql = "UPDATE users SET Password = ? WHERE UserID = ? AND Role = ?";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(url, username, password); PreparedStatement pst = conn.prepareStatement(sql)) {

                pst.setString(1, newPassword);
                pst.setString(2, userId);
                pst.setString(3, role);

                pst.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new RuntimeException("Password update failed: " + e.getMessage(), e);
        }
    }
}
