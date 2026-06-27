package com.dao;

import com.model.Appointment;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class AppointmentDAO {

    // =========================================================================
    // --- NEW REAL-TIME STAFF PORTAL METRICS & DATA COLLECTION QUERIES ---
    // =========================================================================
    // 1. Count how many total appointments are recorded for today's system date
    public int getTodayCount() {
        int count = 0;
        String sql = "SELECT COUNT(*) FROM Appointments WHERE AppDate = CURDATE()";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql); ResultSet rs = pst.executeQuery()) {
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return count;
    }

    // 2. Count active waiting list patients (Today's confirmed or rescheduled sessions)
    public int getWaitingCount() {
        int count = 0;
        String sql = "SELECT COUNT(*) FROM Appointments WHERE AppDate = CURDATE() AND Status IN ('Confirmed', 'Rescheduled')";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql); ResultSet rs = pst.executeQuery()) {
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return count;
    }

    // 3. Fetch all appointment records scheduled for the current calendar date
    public List<Appointment> getTodayAppointments() {
        List<Appointment> list = new ArrayList<>();
        String sql = "SELECT a.*, u.FullName FROM Appointments a "
                + "LEFT JOIN users u ON a.UserID = u.UserID "
                + "WHERE a.AppDate = CURDATE() ORDER BY a.AppTime ASC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql); ResultSet rs = pst.executeQuery()) {

            while (rs.next()) {
                Appointment appt = new Appointment();
                appt.setId(rs.getInt("ID"));
                appt.setStudentId(rs.getString("UserID"));
                appt.setStudentName(rs.getString("FullName"));

                extractDatabaseRows(rs, appt);
                list.add(appt);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // =========================================================================
    // --- EXISTING CLINIC BUSINESS OPERATIONAL LOGIC LAYER ---
    // =========================================================================
    // --- Fetches a single appointment detail by its unique ID ---
    public Appointment getAppointmentById(int appointmentId) {
        Appointment appt = null;
        String sql = "SELECT a.*, u.FullName FROM Appointments a "
                + "LEFT JOIN users u ON a.UserID = u.UserID WHERE a.ID = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setInt(1, appointmentId);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    appt = new Appointment();
                    appt.setId(rs.getInt("ID"));
                    appt.setStudentId(rs.getString("UserID"));
                    appt.setStudentName(rs.getString("FullName"));

                    extractDatabaseRows(rs, appt);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return appt;
    }

    // --- FOR STUDENT: Fetch only one student's appointments ---
    public List<Appointment> getStudentAppointments(String studentId) {
        List<Appointment> appointments = new ArrayList<>();
        String sql = "SELECT a.*, u.FullName FROM Appointments a "
                + "LEFT JOIN users u ON a.UserID = u.UserID WHERE a.UserID = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, studentId);
            try (ResultSet rs = pst.executeQuery()) {

                while (rs.next()) {
                    Appointment appt = new Appointment();
                    appt.setId(rs.getInt("ID"));
                    appt.setStudentId(rs.getString("UserID"));
                    appt.setStudentName(rs.getString("FullName"));

                    extractDatabaseRows(rs, appt);
                    appointments.add(appt);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return appointments;
    }

    // --- REQUIRED METHOD FOR FORM: Saves live bookings submitted by students ---
    public boolean bookAppointment(Appointment appt) {
        boolean isInserted = false;
        String sql = "INSERT INTO Appointments (UserID, Service, DoctorName, AppDate, AppTime, Status, Notes, Location) VALUES (?, ?, ?, ?, ?, 'Pending', ?, ?)";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, appt.getStudentId());
            pst.setString(2, appt.getService());
            pst.setString(3, appt.getDoctorName());
            pst.setString(4, appt.getDate());
            pst.setString(5, appt.getTime());
            pst.setString(6, appt.getNotes());
            pst.setString(7, appt.getLocation());

            isInserted = pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return isInserted;
    }

    // --- FOR DOCTOR PORTAL: Fetch appointments assigned to a specific doctor ---
    public List<Appointment> getAppointmentsByDoctor(String doctorId) {
        List<Appointment> appointments = new ArrayList<>();
        String sql = "SELECT a.*, u.FullName FROM Appointments a "
                + "LEFT JOIN users u ON a.UserID = u.UserID WHERE a.DoctorName = ? ORDER BY a.AppDate ASC, a.AppTime ASC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, doctorId);
            try (ResultSet rs = pst.executeQuery()) {

                while (rs.next()) {
                    Appointment appt = new Appointment();
                    appt.setId(rs.getInt("ID"));
                    appt.setStudentId(rs.getString("UserID"));
                    appt.setStudentName(rs.getString("FullName"));

                    extractDatabaseRows(rs, appt);
                    appointments.add(appt);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return appointments;
    }

    // --- FOR ADMINISTRATIVE STAFF: Insert fully established appointments manually ---
    public boolean addAppointment(Appointment appt) {
        boolean isInserted = false;
        String sql = "INSERT INTO Appointments (UserID, Service, DoctorName, AppDate, AppTime, Status, Notes, Location) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, appt.getStudentId());
            pst.setString(2, appt.getService());
            pst.setString(3, appt.getDoctorName());
            pst.setString(4, appt.getDate());
            pst.setString(5, appt.getTime());
            pst.setString(6, appt.getStatus());
            pst.setString(7, appt.getNotes());
            pst.setString(8, appt.getLocation());

            isInserted = pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return isInserted;
    }

    // --- FOR BLACKBOARD/ADMIN: Fetch EVERY single system appointment log ---
    public List<Appointment> getAllAppointments() {
        List<Appointment> list = new ArrayList<>();
        String sql = "SELECT a.*, u.FullName FROM Appointments a "
                + "LEFT JOIN users u ON a.UserID = u.UserID "
                + "ORDER BY a.AppDate ASC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql); ResultSet rs = pst.executeQuery()) {

            while (rs.next()) {
                Appointment appt = new Appointment();
                appt.setId(rs.getInt("ID"));
                appt.setStudentId(rs.getString("UserID"));
                appt.setStudentName(rs.getString("FullName"));

                extractDatabaseRows(rs, appt);
                list.add(appt);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // --- FOR DASHBOARD METRICS: Count global pending queue requests ---
    public int getPendingCount() {
        int count = 0;
        String sql = "SELECT COUNT(*) FROM Appointments WHERE Status = 'Pending'";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql); ResultSet rs = pst.executeQuery()) {

            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return count;
    }

    // --- UTILITY MANAGEMENT: Reschedule/Update execution block ---
    public boolean rescheduleAppointment(int id, String date, String time, String reason) {
        boolean rowUpdated = false;
        String sql = "UPDATE Appointments SET AppDate = ?, AppTime = ?, Notes = CONCAT(IFNULL(Notes,''), '\\nReschedule Reason: ', ?), Status = 'Rescheduled' WHERE ID = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, date);
            pst.setString(2, time);
            pst.setString(3, reason);
            pst.setInt(4, id);

            rowUpdated = pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return rowUpdated;
    }

    // --- Dynamically change appointment status string (e.g. to 'Cancelled') ---
    public boolean updateAppointmentStatus(int appointmentId, String status) {
        String sql = "UPDATE Appointments SET Status = ? WHERE ID = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, status);
            pst.setInt(2, appointmentId);

            return pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // --- FIXED NAMING MISMATCH: Changed method signature to map accurately to StudentController calls ---
    public boolean updateRescheduleCount(int appointmentId) {
        String sql = "UPDATE Appointments SET RescheduleCount = IFNULL(RescheduleCount, 0) + 1 WHERE ID = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setInt(1, appointmentId);

            return pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // --- NEW: COMPLETE RECORD UPDATE PATHWAY FROM THE EDIT CARD INTERFACE ---
    public boolean updateAppointment(Appointment appt) {
        String sql = "UPDATE Appointments SET Service = ?, DoctorName = ?, AppDate = ?, AppTime = ?, Status = ?, Notes = ?, Location = ? WHERE ID = ?";

        try (Connection conn = com.dao.DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, appt.getService());
            pst.setString(2, appt.getDoctorName());
            pst.setString(3, appt.getDate());
            pst.setString(4, appt.getTime());
            pst.setString(5, appt.getStatus());
            pst.setString(6, appt.getNotes());
            pst.setString(7, appt.getLocation());
            pst.setInt(8, appt.getId());

            return pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Typo Fixed from axtractDatabaseRows -> extractDatabaseRows cleanly
    private void extractDatabaseRows(ResultSet rs, Appointment appt) throws java.sql.SQLException {
        appt.setService(rs.getString("Service"));
        appt.setDoctorName(rs.getString("DoctorName"));
        appt.setDate(rs.getString("AppDate"));
        appt.setTime(rs.getString("AppTime"));
        appt.setStatus(rs.getString("Status"));
        appt.setNotes(rs.getString("Notes"));
        appt.setLocation(rs.getString("Location"));
        appt.setRescheduleCount(rs.getInt("RescheduleCount"));
    }
}
