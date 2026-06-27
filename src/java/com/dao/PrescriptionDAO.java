package com.dao;

import com.model.Prescription;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class PrescriptionDAO {

    public boolean addPrescription(Prescription p) {
        boolean success = false;
        // FIXED: Using database's correct field targets (DoctorID, Medication, DateIssued)
        String sql = "INSERT INTO prescriptions (DoctorID, PatientName, Medication, Dosage, Duration, DateIssued, Status) VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, p.getDoctorId());
            ps.setString(2, p.getPatientName());
            ps.setString(3, p.getMedicationName());
            ps.setString(4, p.getDosage());
            ps.setString(5, p.getDuration());
            ps.setString(6, p.getDatePrescribed());
            ps.setString(7, p.getStatus());

            success = ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return success;
    }

    public List<Prescription> getPrescriptionsByDoctor(String doctorName) {
        List<Prescription> prescriptions = new ArrayList<>();
        // FIXED: Changed DoctorName to DoctorID to match your database schema
        String sql = "SELECT * FROM prescriptions WHERE DoctorID = ? ORDER BY ID DESC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, doctorName);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Prescription p = new Prescription();
                    p.setId(rs.getInt("ID"));
                    // FIXED: Changed "DoctorName" to "DoctorID"
                    p.setDoctorId(rs.getString("DoctorID"));
                    p.setPatientName(rs.getString("PatientName"));
                    p.setMedicationName(rs.getString("Medication"));
                    p.setDosage(rs.getString("Dosage"));
                    p.setDuration(rs.getString("Duration"));
                    p.setDatePrescribed(rs.getString("DateIssued"));
                    p.setStatus(rs.getString("Status"));

                    prescriptions.add(p);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return prescriptions;
    }

    public Prescription getPrescriptionById(int id) {
        Prescription p = null;
        String sql = "SELECT * FROM prescriptions WHERE ID = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    p = new Prescription();
                    p.setId(rs.getInt("ID"));
                    // FIXED: Changed "DoctorName" to "DoctorID"
                    p.setDoctorId(rs.getString("DoctorID"));
                    p.setPatientName(rs.getString("PatientName"));
                    p.setMedicationName(rs.getString("Medication"));
                    p.setDosage(rs.getString("Dosage"));
                    p.setDuration(rs.getString("Duration"));
                    p.setDatePrescribed(rs.getString("DateIssued"));
                    p.setStatus(rs.getString("Status"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return p;
    }

    public boolean updateStatus(int id, String status) {
        boolean success = false;
        String sql = "UPDATE prescriptions SET Status = ? WHERE ID = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, id);
            success = ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return success;
    }

    public boolean deletePrescription(int id) {
        boolean success = false;
        String sql = "DELETE FROM prescriptions WHERE ID = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            success = ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return success;
    }
}
