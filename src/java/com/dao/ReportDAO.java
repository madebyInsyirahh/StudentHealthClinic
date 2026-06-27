package com.dao;

import com.model.Report;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ReportDAO {

    // --- 1. READ OPERATION: FETCH ALL REPORTS MATCHING EXACT DATABASE COLUMNS ---
    public List<Report> getAllReports() {
        List<Report> reports = new ArrayList<>();
        // FIXED: Replaced DownloadLink with PDFFile in the SQL query
        String sql = "SELECT ID, ReportName, Type, Period, GeneratedDate, PDFFile FROM reports ORDER BY GeneratedDate DESC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql); ResultSet rs = pst.executeQuery()) {

            while (rs.next()) {
                Report r = new Report();
                r.setId(rs.getInt("ID"));                       // Maps to column 'ID'
                r.setReportType(rs.getString("ReportName"));     // Maps to column 'ReportName'
                r.setGeneratedBy(rs.getString("Type"));          // Maps to column 'Type'
                r.setContent(rs.getString("Period"));            // Maps to column 'Period'
                r.setDateCreated(rs.getString("GeneratedDate")); // Maps to column 'GeneratedDate'

                // FIXED: Populates the model using the updated PDFFile dataset
                r.setPdfFile(rs.getString("PDFFile"));

                reports.add(r);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return reports;
    }

    // --- 2. WRITE OPERATION: INSERT GENERATED REPORTS INTO EXACT DATABASE COLUMNS ---
    public boolean addGeneratedReport(String reportName, String type, String period, String generatedDate, String pdfFile) {
        // FIXED: Updated target database insertion attribute parameter column structure
        String sql = "INSERT INTO reports (ReportName, Type, Period, GeneratedDate, PDFFile) VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, reportName);
            pst.setString(2, type);
            pst.setString(3, period);
            pst.setString(4, generatedDate);
            pst.setString(5, pdfFile);

            return pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // --- 3. DASHBOARD METRIC: TOTAL LIVE APPOINTMENTS FOR CURRENT CALENDAR MONTH ---
    public int getMonthAppointmentCount() {
        String sql = "SELECT COUNT(*) FROM appointments "
                + "WHERE YEAR(STR_TO_DATE(AppDate, '%Y-%m-%d')) = YEAR(CURDATE()) "
                + "AND MONTH(STR_TO_DATE(AppDate, '%Y-%m-%d')) = MONTH(CURDATE())";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql); ResultSet rs = pst.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // --- 4. DASHBOARD METRIC: COMPUTE LIVE CLINIC CANCELLATION RATE PERCENTAGE ---
    public int getCancellationRate() {
        String totalSql = "SELECT COUNT(*) FROM appointments";
        String cancelledSql = "SELECT COUNT(*) FROM appointments WHERE LOWER(Status) = 'cancelled'";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstTotal = conn.prepareStatement(totalSql); PreparedStatement pstCancel = conn.prepareStatement(cancelledSql)) {

            int total = 0;
            int cancelled = 0;

            try (ResultSet rs = pstTotal.executeQuery()) {
                if (rs.next()) {
                    total = rs.getInt(1);
                }
            }
            try (ResultSet rs = pstCancel.executeQuery()) {
                if (rs.next()) {
                    cancelled = rs.getInt(1);
                }
            }

            if (total > 0) {
                return (int) Math.round(((double) cancelled / total) * 100);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
}
