package com.model;

public class User {

    private int id;          // Database Auto-Increment Primary Key
    private String userId;   // Alphanumeric ID (e.g., "S74821", "D101", "ST99")
    private String password;
    private String role;
    private String fullName; // Added for displaying real user names instead of IDs

    public User() {
    }

    // Overloaded constructor with fullName included
    public User(int id, String userId, String password, String role, String fullName) {
        this.id = id;
        this.userId = userId;
        this.password = password;
        this.role = role;
        this.fullName = fullName;
    }

    // Database Internal ID (Primary Key)
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    // Public User ID (The one used in Login and Appointments)
    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    // Full Name Display Property
    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }
}
