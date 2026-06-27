package com.dao;

import com.model.Patient;
import com.model.Appointment;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

public class PatientDAO {

    // --- HELPER METHOD: GENERATES A RANDOM 6-CHARACTER ACCESSIBLE PASSWORD ---
    private String generateRandomPassword() {
        String chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        StringBuilder sb = new StringBuilder();
        Random random = new Random();
        for (int i = 0; i < 6; i++) {
            sb.append(chars.charAt(random.nextInt(chars.length())));
        }
        return sb.toString();
    }

    // --- 1. READ OPERATION: FETCHES ALL ROWS FROM 'patientdetails' ---
    public List<Patient> getAllPatients() {
        List<Patient> patients = new ArrayList<>();
        String sql = "SELECT * FROM patientdetails";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql); ResultSet rs = pst.executeQuery()) {

            while (rs.next()) {
                Patient p = new Patient();
                p.setStudentId(rs.getString("UserID"));
                p.setName(rs.getString("FullName"));
                p.setContact(rs.getString("Email") + "<br>" + rs.getString("PhoneNo"));
                p.setLastVisit(rs.getString("LastVisit"));
                patients.add(p);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return patients;
    }

    // --- 2. WRITE OPERATION: REGISTERS NEW PATIENTS SAFELY ENFORCING 'student' ROLE ---
    public String addPatientWithRandomPassword(Patient p) {
        String checkUserSql = "SELECT Role FROM users WHERE UserID = ?";
        String insertUserSql = "INSERT INTO users (UserID, Password, Role, FullName) VALUES (?, ?, 'student', ?)";
        String insertPatientSql = "INSERT INTO patientdetails (UserID, FullName, Email, PhoneNo, LastVisit) VALUES (?, ?, ?, ?, ?)";

        String rawContact = p.getContact() != null ? p.getContact() : "";
        String email = "";
        String phone = "";

        // FIXED: Added array look-ahead protection checks to avoid index length boundary crashes
        if (rawContact.contains("<br>")) {
            String[] split = rawContact.split("<br>", 2);
            email = (split[0] != null) ? split[0].trim() : "";
            if (split.length > 1 && split[1] != null) {
                phone = split[1].trim();
            } else {
                phone = ""; // Graceful placeholder if no phone number was provided
            }
        } else {
            email = rawContact.trim();
            phone = "";
        }

        String generatedPassword = generateRandomPassword();

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false); // Initialize transaction protection to execute queries cleanly

            try {
                // Check if UserID is already taken in the master users log and read its role
                String existingRole = null;
                try (PreparedStatement checkPst = conn.prepareStatement(checkUserSql)) {
                    checkPst.setString(1, p.getStudentId());
                    try (ResultSet rs = checkPst.executeQuery()) {
                        if (rs.next()) {
                            existingRole = rs.getString("Role");
                        }
                    }
                }

                if (existingRole != null) {
                    // CRITICAL ROLE VALIDATION: Reject the operation if the user is a doctor or staff member
                    if (!"student".equalsIgnoreCase(existingRole)) {
                        conn.rollback();
                        return "INVALID_ROLE";
                    }

                    // Double-check 'patientdetails' table to prevent primary key crashes
                    String checkPatientSql = "SELECT COUNT(*) FROM patientdetails WHERE UserID = ?";
                    try (PreparedStatement cpPst = conn.prepareStatement(checkPatientSql)) {
                        cpPst.setString(1, p.getStudentId());
                        try (ResultSet rs = cpPst.executeQuery()) {
                            if (rs.next() && rs.getInt(1) > 0) {
                                conn.rollback();
                                return "EXISTS";
                            }
                        }
                    }
                } else {
                    // A) If the user does not exist anywhere, auto-create their login profile forced to 'student'
                    try (PreparedStatement addUserPst = conn.prepareStatement(insertUserSql)) {
                        addUserPst.setString(1, p.getStudentId());   // UserID
                        addUserPst.setString(2, generatedPassword);   // Password
                        addUserPst.setString(3, p.getName());         // FullName
                        addUserPst.executeUpdate();
                    }
                }

                // B) Insert medical contact profile card row into 'patientdetails'
                try (PreparedStatement addPatientPst = conn.prepareStatement(insertPatientSql)) {
                    addPatientPst.setString(1, p.getStudentId()); // UserID
                    addPatientPst.setString(2, p.getName());      // FullName
                    addPatientPst.setString(3, email);            // Email
                    addPatientPst.setString(4, phone);            // PhoneNo
                    addPatientPst.setString(5, p.getLastVisit()); // LastVisit
                    addPatientPst.executeUpdate();
                }

                conn.commit(); // Save transaction block completely
                return existingRole != null ? "EXISTING_STUDENT" : generatedPassword;

            } catch (Exception innerEx) {
                conn.rollback(); // Roll back database states immediately if an exception is encountered
                innerEx.printStackTrace();
                throw innerEx; // Pass exception up to let StaffController handle it visibly
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // Backward compatibility wrapper mapping shortcut
    public boolean addPatient(Patient p) {
        String result = addPatientWithRandomPassword(p);
        return result != null && !result.equals("EXISTS") && !result.equals("INVALID_ROLE");
    }

    // --- 3. BACKGROUND SYNC LAYER: RUNS AUTOMATICALLY WHEN AN APPOINTMENT IS SET TO 'Completed' ---
    public void syncAppointmentToPatientRecords(Appointment appt) {
        String checkPatientSql = "SELECT COUNT(*) FROM patientdetails WHERE UserID = ?";
        String checkUserSql = "SELECT Role FROM users WHERE UserID = ?";

        String insertUserSql = "INSERT INTO users (UserID, Password, Role, FullName) VALUES (?, ?, 'student', ?)";
        String insertPatientSql = "INSERT INTO patientdetails (UserID, FullName, Email, PhoneNo, LastVisit) VALUES (?, ?, ?, ?, ?)";
        String updatePatientSql = "UPDATE patientdetails SET LastVisit = ? WHERE UserID = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            try {
                // A) Verify profile baseline records presence and role alignment in primary 'users' table
                String userRole = null;
                try (PreparedStatement checkUserPst = conn.prepareStatement(checkUserSql)) {
                    checkUserPst.setString(1, appt.getStudentId()); // Pulls UserID value from appointments schema
                    try (ResultSet rs = checkUserPst.executeQuery()) {
                        if (rs.next()) {
                            userRole = rs.getString("Role");
                        }
                    }
                }

                // CRITICAL VISITATION FILTER: If user exists but is NOT a student, reject sync processing immediately
                if (userRole != null && !"student".equalsIgnoreCase(userRole)) {
                    conn.rollback();
                    return;
                }

                // If no user account matches at all, auto-provision it with a random password forced to 'student'
                if (userRole == null) {
                    String generatedPass = generateRandomPassword();
                    try (PreparedStatement addUserPst = conn.prepareStatement(insertUserSql)) {
                        addUserPst.setString(1, appt.getStudentId()); // UserID
                        addUserPst.setString(2, generatedPass);       // Password
                        addUserPst.setString(3, appt.getStudentName() != null ? appt.getStudentName() : "Walk-in Student"); // FullName
                        addUserPst.executeUpdate();
                    }
                }

                // B) Verify records presence in clinic profile database 'patientdetails'
                boolean patientExists = false;
                try (PreparedStatement checkPatientPst = conn.prepareStatement(checkPatientSql)) {
                    checkPatientPst.setString(1, appt.getStudentId());
                    try (ResultSet rs = checkPatientPst.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            patientExists = true;
                        }
                    }
                }

                if (!patientExists) {
                    // Create a completely new medical history file card row for them
                    try (PreparedStatement insertPatientPst = conn.prepareStatement(insertPatientSql)) {
                        insertPatientPst.setString(1, appt.getStudentId()); // UserID
                        insertPatientPst.setString(2, appt.getStudentName() != null ? appt.getStudentName() : "Walk-in Student"); // FullName
                        insertPatientPst.setString(3, appt.getStudentId() + "@ocean.umt.edu.my");
                        insertPatientPst.setString(4, "N/A");
                        insertPatientPst.setString(5, appt.getDate()); // LastVisit updates from appointment 'AppDate' column
                        insertPatientPst.executeUpdate();
                    }
                } else {
                    // If the patient profile already exists, just update their existing LastVisit timestamp field
                    try (PreparedStatement updatePatientPst = conn.prepareStatement(updatePatientSql)) {
                        updatePatientPst.setString(1, appt.getDate());      // LastVisit locks onto completed appointment 'AppDate'
                        updatePatientPst.setString(2, appt.getStudentId()); // Targets row with specific matching UserID
                        updatePatientPst.executeUpdate();
                    }
                }

                conn.commit(); // Complete operations transaction unit block successfully
            } catch (Exception innerEx) {
                conn.rollback();
                innerEx.printStackTrace();
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
