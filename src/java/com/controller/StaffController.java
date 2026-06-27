package com.controller;

import java.io.IOException;
import java.io.File;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

// Core Model and DAO Imports
import com.dao.PatientDAO;
import com.dao.AppointmentDAO;
import com.dao.ReportDAO;
import com.model.Appointment;
import com.model.Patient;
import com.model.Report;
import com.util.EmailUtility; // Integrated clean email module utility

// OpenPDF Framework Imports
import com.lowagie.text.Document;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.Element;
import com.lowagie.text.Phrase;
import com.lowagie.text.Image;
import com.lowagie.text.pdf.PdfWriter;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfPCell;

public class StaffController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private PatientDAO patientDAO = new PatientDAO();
    private AppointmentDAO apptDAO = new AppointmentDAO();
    private ReportDAO reportDAO = new ReportDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String view = request.getParameter("view");
        String action = request.getParameter("action");

        // ==========================================================================
        // DYNAMIC ENDPOINT: BI-DIRECTIONAL LIVE PATIENT DATA AUTOFILL RECONCILIATION
        // ==========================================================================
        if ("findPatientData".equals(action)) {
            String type = request.getParameter("type");
            String value = request.getParameter("value");

            String foundId = "";
            String foundName = "";
            boolean success = false;

            if (value != null && !value.trim().isEmpty()) {
                String lookupSql = "";
                if ("id".equalsIgnoreCase(type)) {
                    lookupSql = "SELECT UserID, FullName FROM users WHERE Role = 'student' AND UserID = ?";
                } else {
                    lookupSql = "SELECT UserID, FullName FROM users WHERE Role = 'student' AND FullName = ?";
                }

                try (Connection conn = com.dao.DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(lookupSql)) {

                    ps.setString(1, value.trim());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            foundId = rs.getString("UserID");
                            foundName = rs.getString("FullName");
                            success = true;
                        }
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");

            String jsonResponse = String.format(
                    "{\"success\":%b,\"patientId\":\"%s\",\"patientName\":\"%s\"}",
                    success, foundId, foundName
            );

            response.getWriter().write(jsonResponse);
            return;
        }

        if ("walkInForm".equals(action)) {
            request.getRequestDispatcher("/Staff/createAppointment.jsp").forward(request, response);
            return;
        }

        // --- ACTION: VIEW PATIENT HISTORICAL DOSSIER ---
        if ("viewPatient".equals(action)) {
            try {
                String userId = request.getParameter("id");
                if (userId != null && !userId.trim().isEmpty()) {

                    Patient patient = null;
                    List<Patient> allPatients = patientDAO.getAllPatients();
                    for (Patient p : allPatients) {
                        if (userId.trim().equalsIgnoreCase(p.getStudentId())) {
                            patient = p;
                            break;
                        }
                    }

                    if (patient == null) {
                        patient = new Patient();
                        patient.setStudentId(userId.trim());
                        patient.setName("Patient Profile");
                        patient.setContact(userId.trim() + "@ocean.umt.edu.my<br>N/A");
                        patient.setLastVisit("Never Visited");
                    }

                    List<Appointment> visitHistory = apptDAO.getStudentAppointments(userId.trim());

                    request.setAttribute("patient", patient);
                    request.setAttribute("visitHistory", visitHistory);
                    request.setAttribute("totalVisVisits", visitHistory.size());

                    request.getRequestDispatcher("/Staff/studentDetails.jsp").forward(request, response);
                    return;
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            response.sendRedirect("StaffController?view=patients");
            return;
        }

        // --- DYNAMIC SEPARATED CLINICAL MANAGEMENT PDF REPORT GENERATOR ---
        if ("downloadReport".equals(action)) {
            String reportId = request.getParameter("id");
            if (reportId == null || reportId.trim().isEmpty()) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing report identification token.");
                return;
            }

            String sql = "SELECT ReportName, Type, Period, GeneratedDate FROM reports WHERE ID = ?";
            try (Connection conn = com.dao.DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

                pst.setInt(1, Integer.parseInt(reportId.trim()));
                try (ResultSet rs = pst.executeQuery()) {
                    if (rs.next()) {
                        String reportName = rs.getString("ReportName");
                        String type = rs.getString("Type");
                        String period = rs.getString("Period");
                        String generatedDate = rs.getString("GeneratedDate");

                        String safeFileName = reportName.trim().replace(" ", "_") + "_" + generatedDate + ".pdf";

                        response.setContentType("application/pdf");
                        response.setHeader("Content-Disposition", "inline; filename=\"" + safeFileName + "\"");

                        Document document = new Document();
                        PdfWriter.getInstance(document, response.getOutputStream());
                        document.open();

                        try {
                            String relativeImagePath = "/Images/LogoUMT.png";
                            String absoluteImagePath = getServletContext().getRealPath(relativeImagePath);

                            if (absoluteImagePath != null && new File(absoluteImagePath).exists()) {
                                Image logoImg = Image.getInstance(absoluteImagePath);
                                logoImg.scaleToFit(80f, 80f);
                                logoImg.setAlignment(Element.ALIGN_CENTER);
                                document.add(logoImg);
                            }
                        } catch (Exception imgEx) {
                            document.add(new Paragraph("[UMT STUDENT HEALTH CLINIC OPERATIONS AUDIT]"));
                        }

                        document.add(new Paragraph("\n"));

                        Font fontTitle = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 15, new java.awt.Color(0, 51, 102));
                        Font fontSubTitle = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10, new java.awt.Color(100, 116, 139));
                        Font fontSectionHeader = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, new java.awt.Color(0, 135, 68));
                        Font fontTableHeader = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10, java.awt.Color.WHITE);
                        Font fontTableCell = FontFactory.getFont(FontFactory.HELVETICA, 9, new java.awt.Color(30, 41, 59));
                        Font fontItalicFooter = FontFactory.getFont(FontFactory.HELVETICA, 8, Font.ITALIC);

                        Paragraph pTitle = new Paragraph("UNIVERSITI MALAYSIA TERENGGANU", fontTitle);
                        pTitle.setAlignment(Element.ALIGN_CENTER);
                        document.add(pTitle);

                        Paragraph pSubTitle = new Paragraph("STUDENT HEALTH CLINIC OPERATIONS AUDIT LEDGER\n\n", fontSubTitle);
                        pSubTitle.setAlignment(Element.ALIGN_CENTER);
                        document.add(pSubTitle);

                        document.add(new Paragraph("REPORT METADATA PARAMETERS:", fontSectionHeader));
                        document.add(new Paragraph("  • Document ID        : " + reportId.trim(), fontTableCell));
                        document.add(new Paragraph("  • Compiled Profile   : " + reportName, fontTableCell));
                        document.add(new Paragraph("  • Categorization     : " + type, fontTableCell));
                        document.add(new Paragraph("  • Operational Period : " + period, fontTableCell));
                        document.add(new Paragraph("  • Generated On       : " + generatedDate, fontTableCell));
                        document.add(new Paragraph("  • Status Context     : VERIFIED CLINICAL AUDIT RECONCILIATION DATA", fontTableCell));
                        document.add(new Paragraph("\n"));

                        if ("Appointments".equalsIgnoreCase(type)) {
                            document.add(new Paragraph("SECTION A: APPOINTMENT VISITS & CONSULTATION PROFILES", fontSectionHeader));
                            document.add(new Paragraph("Comprehensive operational history registry logs of all patient clinical interactions recorded across the target timeline parameters:\n\n", fontTableCell));

                            PdfPTable tableAppt = new PdfPTable(5);
                            tableAppt.setWidths(new float[]{1.5f, 2.5f, 2.0f, 1.8f, 1.5f});
                            tableAppt.setWidthPercentage(100);

                            String[] headersAppt = {"Student ID", "Student Name", "Service Rendered", "Assigned Doctor", "Status"};
                            for (String h : headersAppt) {
                                PdfPCell cell = new PdfPCell(new Phrase(h, fontTableHeader));
                                cell.setBackgroundColor(new java.awt.Color(0, 135, 68));
                                cell.setPadding(6f);
                                cell.setHorizontalAlignment(Element.ALIGN_LEFT);
                                tableAppt.addCell(cell);
                            }

                            List<Appointment> appts = apptDAO.getAllAppointments();
                            if (appts != null && !appts.isEmpty()) {
                                for (Appointment a : appts) {
                                    tableAppt.addCell(new PdfPCell(new Phrase(a.getStudentId(), fontTableCell)));
                                    tableAppt.addCell(new PdfPCell(new Phrase(a.getStudentName(), fontTableCell)));
                                    tableAppt.addCell(new PdfPCell(new Phrase(a.getService(), fontTableCell)));
                                    tableAppt.addCell(new PdfPCell(new Phrase(a.getDoctorName(), fontTableCell)));
                                    tableAppt.addCell(new PdfPCell(new Phrase(a.getStatus(), fontTableCell)));
                                }
                            } else {
                                PdfPCell emptyCell = new PdfPCell(new Phrase("No clinical active consultation logs registered in database.", fontTableCell));
                                emptyCell.setColspan(5);
                                emptyCell.setHorizontalAlignment(Element.ALIGN_CENTER);
                                emptyCell.setPadding(8f);
                                tableAppt.addCell(emptyCell);
                            }
                            document.add(tableAppt);

                        } else if ("Statistics".equalsIgnoreCase(type)) {
                            document.add(new Paragraph("SECTION B: ACTIVE CLINICAL PATIENT DOSSIER FILE INDEX", fontSectionHeader));
                            document.add(new Paragraph("Validated operational record matrix tracking unique student clinical medical histories synchronized with active authentication status metrics:\n\n", fontTableCell));

                            PdfPTable tablePatients = new PdfPTable(3);
                            tablePatients.setWidths(new float[]{2.0f, 4.0f, 2.5f});
                            tablePatients.setWidthPercentage(100);

                            String[] headersPat = {"Student ID", "Full Name Profile", "Last Checked Clinical Visit"};
                            for (String h : headersPat) {
                                PdfPCell cell = new PdfPCell(new Phrase(h, fontTableHeader));
                                cell.setBackgroundColor(new java.awt.Color(0, 51, 102));
                                cell.setPadding(6f);
                                tablePatients.addCell(cell);
                            }

                            List<Patient> patients = patientDAO.getAllPatients();
                            if (patients != null && !patients.isEmpty()) {
                                for (Patient p : patients) {
                                    tablePatients.addCell(new PdfPCell(new Phrase(p.getStudentId(), fontTableCell)));
                                    tablePatients.addCell(new PdfPCell(new Phrase(p.getName(), fontTableCell)));
                                    String rawLastVisit = p.getLastVisit() != null ? p.getLastVisit().replaceAll("<br>", " / ") : "Never Visited";
                                    tablePatients.addCell(new PdfPCell(new Phrase(rawLastVisit, fontTableCell)));
                                }
                            } else {
                                PdfPCell emptyCell = new PdfPCell(new Phrase("No active patient files recorded in database registers.", fontTableCell));
                                emptyCell.setColspan(3);
                                emptyCell.setHorizontalAlignment(Element.ALIGN_CENTER);
                                emptyCell.setPadding(8f);
                                tablePatients.addCell(emptyCell);
                            }
                            document.add(tablePatients);

                        } else if ("Service".equalsIgnoreCase(type)) {
                            document.add(new Paragraph("SECTION C: DISTRIBUTION UTILIZATION OF CLINICAL SERVICES", fontSectionHeader));
                            document.add(new Paragraph("Compiled distribution indices outlining healthcare specialization engagement parameters across the active clinic staff network:\n\n", fontTableCell));

                            PdfPTable tableServices = new PdfPTable(2);
                            tableServices.setWidths(new float[]{5.0f, 3.5f});
                            tableServices.setWidthPercentage(100);

                            String[] headersSer = {"Healthcare Specialization / Service Allocation Channel", "Current Operational Capacity Track"};
                            for (String h : headersSer) {
                                PdfPCell cell = new PdfPCell(new Phrase(h, fontTableHeader));
                                cell.setBackgroundColor(new java.awt.Color(100, 116, 139));
                                cell.setPadding(6f);
                                tableServices.addCell(cell);
                            }

                            List<Appointment> allAppts = apptDAO.getAllAppointments();
                            int treatmentCount = 0, checkupCount = 0, emergencyCount = 0;
                            if (allAppts != null) {
                                for (Appointment a : allAppts) {
                                    if (a.getService() != null) {
                                        String s = a.getService().toLowerCase();
                                        if (s.contains("treatment") || s.contains("therapy")) {
                                            treatmentCount++;
                                        } else if (s.contains("checkup") || s.contains("consultation") || s.contains("examination")) {
                                            checkupCount++;
                                        } else {
                                            emergencyCount++;
                                        }
                                    }
                                }
                            }

                            tableServices.addCell(new PdfPCell(new Phrase("General Medical Checkups & Consultations", fontTableCell)));
                            tableServices.addCell(new PdfPCell(new Phrase(checkupCount + " Cases processed", fontTableCell)));
                            tableServices.addCell(new PdfPCell(new Phrase("Outpatient Treatment & Minor Procedures", fontTableCell)));
                            tableServices.addCell(new PdfPCell(new Phrase(treatmentCount + " Procedures executed", fontTableCell)));
                            tableServices.addCell(new PdfPCell(new Phrase("Emergency Response & Specialized Referrals", fontTableCell)));
                            tableServices.addCell(new PdfPCell(new Phrase(emergencyCount + " Urgent interactions", fontTableCell)));
                            document.add(tableServices);
                        }

                        document.add(new Paragraph("\n\n------------------------------------------------------------------------------------------------------------------------"));
                        Paragraph footer = new Paragraph("This administrative dossier acts as a legally verified operational file extract. Compiled via Universiti Malaysia Terengganu Central Clinic Portal Node.", fontItalicFooter);
                        footer.setAlignment(Element.ALIGN_CENTER);
                        document.add(footer);

                        document.close();
                        return;
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            response.sendRedirect("StaffController?view=reports");
            return;
        }

        if ("edit".equals(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                Appointment appt = apptDAO.getAppointmentById(id);

                if (appt != null) {
                    request.setAttribute("appointment", appt);
                    request.getRequestDispatcher("/Staff/editAppointment.jsp").forward(request, response);
                } else {
                    response.sendRedirect("StaffController?view=appointments");
                }
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("StaffController?view=appointments");
            }
            return;
        }

        request.setAttribute("currentView", view != null ? view : "dashboard");

        if ("patients".equals(view) || "students".equals(view)) {
            request.setAttribute("patientList", patientDAO.getAllPatients());
            request.getRequestDispatcher("/Staff/manageStudents.jsp").forward(request, response);

        } else if ("appointments".equals(view)) {
            request.setAttribute("allAppointments", apptDAO.getAllAppointments());
            request.getRequestDispatcher("/Staff/manageAppointments.jsp").forward(request, response);

        } else if ("reports".equals(view)) {
            request.setAttribute("reportsList", reportDAO.getAllReports());
            request.setAttribute("totalPatients", patientDAO.getAllPatients().size());
            request.setAttribute("monthAppointmentCount", reportDAO.getMonthAppointmentCount());
            request.setAttribute("cancellationRate", reportDAO.getCancellationRate());
            request.getRequestDispatcher("/Staff/clinicReports.jsp").forward(request, response);

        } else {
            try {
                int liveTodayCount = apptDAO.getTodayCount();
                int liveWaitingCount = apptDAO.getWaitingCount();
                int livePendingCount = apptDAO.getPendingCount();
                List<Appointment> liveRealTimeAppointments = apptDAO.getTodayAppointments();

                request.setAttribute("todayCount", liveTodayCount);
                request.setAttribute("waitingCount", liveWaitingCount);
                request.setAttribute("pendingCount", livePendingCount);
                request.setAttribute("notifCount", 0);
                request.setAttribute("todayAppointments", liveRealTimeAppointments);
            } catch (Exception e) {
                e.printStackTrace();
                request.setAttribute("todayCount", 0);
                request.setAttribute("waitingCount", 0);
                request.setAttribute("pendingCount", 0);
                request.setAttribute("notifCount", 0);
                request.setAttribute("todayAppointments", new ArrayList<Appointment>());
            }

            request.getRequestDispatcher("/Staff/staffDashboard.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");

        // --- STAFF WALK-IN FORM ACTIONS ---
        if ("submitWalkIn".equals(action)) {
            String patientId = request.getParameter("patientId");
            String patientName = request.getParameter("patientName");
            String serviceType = request.getParameter("serviceType");
            String assignDoctor = request.getParameter("assignDoctor");
            String apptDate = request.getParameter("apptDate");
            String apptTime = request.getParameter("apptTime");
            String notes = request.getParameter("notes");

            if (patientId == null || patientName == null || serviceType == null || apptDate == null || apptTime == null || patientId.trim().isEmpty()) {
                request.setAttribute("error", "Please fill in all required fields.");
                request.getRequestDispatcher("/Staff/createAppointment.jsp").forward(request, response);
                return;
            }

            try {
                LocalDate chosenDate = LocalDate.parse(apptDate);
                LocalDate todayLocal = LocalDate.now();

                if (chosenDate.isBefore(todayLocal)) {
                    request.setAttribute("error", "Selected date is unavailable. You cannot book an appointment in the past.");
                    request.getRequestDispatcher("/Staff/createAppointment.jsp").forward(request, response);
                    return;
                }
            } catch (Exception e) {
                request.setAttribute("error", "Invalid date format submitted.");
                request.getRequestDispatcher("/Staff/createAppointment.jsp").forward(request, response);
                return;
            }

            String selectedDoctor = (assignDoctor != null) ? assignDoctor : "Any available doctor";

            // ==========================================================================
            // 🔒 SECURITY CHECK: PREVENT DUPLICATE TIME/DOCTOR SLOTS FOR WALK-INS
            // ==========================================================================
            boolean isSlotTaken = false;
            String checkSql = "SELECT COUNT(*) FROM appointments WHERE DoctorName = ? AND Date = ? AND Time = ? AND Status != 'Cancelled'";
            try (Connection conn = com.dao.DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(checkSql)) {

                ps.setString(1, selectedDoctor.trim());
                ps.setString(2, apptDate.trim());
                ps.setString(3, apptTime.trim());

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        isSlotTaken = true;
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            if (isSlotTaken) {
                request.setAttribute("error", "The selected time slot (" + apptTime + ") for " + selectedDoctor + " on " + apptDate + " is already booked by another student. Please select a different time.");
                request.getRequestDispatcher("/Staff/createAppointment.jsp").forward(request, response);
                return;
            }
            // ==========================================================================

            String allocatedRoom = determineRoomForDoctor(selectedDoctor);

            Appointment walkInAppt = new Appointment();
            walkInAppt.setStudentId(patientId);
            walkInAppt.setStudentName(patientName);
            walkInAppt.setService(serviceType);
            walkInAppt.setDoctorName(selectedDoctor);
            walkInAppt.setLocation(allocatedRoom);
            walkInAppt.setDate(apptDate);
            walkInAppt.setTime(apptTime);
            walkInAppt.setNotes(notes);
            walkInAppt.setStatus("Confirmed");

            boolean isSaved = apptDAO.addAppointment(walkInAppt);

            if (isSaved) {
                // DISPATCH BACKGROUND EMAIL NOTIFICATION
                String targetEmail = resolveRealStudentEmail(patientId);
                String emailSubject = "UMT Student Health Clinic - Walk-In Booking Confirmed";
                String emailBody = String.format(
                        "Hello %s,\n\nA new walk-in appointment has been registered for you by the clinic staff.\n\n"
                        + "• Service Type : %s\n"
                        + "• Doctor       : %s\n"
                        + "• Location     : %s\n"
                        + "• Date         : %s\n"
                        + "• Time Slots   : %s\n\n"
                        + "Thank you,\nUMT Student Health Clinic",
                        patientName, serviceType, selectedDoctor, allocatedRoom, apptDate, apptTime
                );

                new Thread(() -> {
                    System.out.println("[STAFF PORTAL] Initiating secure mail delivery stream for: " + targetEmail);
                    EmailUtility.sendEmail(targetEmail, emailSubject, emailBody);
                }).start();

                response.sendRedirect("StaffController?view=appointments");
            } else {
                request.setAttribute("error", "Database connection issue. Failed to register appointment.");
                request.getRequestDispatcher("/Staff/createAppointment.jsp").forward(request, response);
            }

        } else if ("updatePatientDetails".equals(action)) {
            String userId = request.getParameter("userId");
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String phoneNo = request.getParameter("phoneNo");

            if (userId == null || userId.trim().isEmpty() || fullName == null || fullName.trim().isEmpty()) {
                response.sendRedirect("StaffController?view=patients");
                return;
            }

            userId = userId.trim();
            fullName = fullName.trim();
            email = (email != null) ? email.trim() : "";
            phoneNo = (phoneNo != null) ? phoneNo.trim() : "";

            String updatePatientSql = "UPDATE patientdetails SET FullName = ?, Email = ?, PhoneNo = ? WHERE UserID = ?";
            String updateUserSql = "UPDATE users SET FullName = ? WHERE UserID = ?";

            try (java.sql.Connection conn = com.dao.DBConnection.getConnection()) {
                conn.setAutoCommit(false);

                try (java.sql.PreparedStatement pStmt = conn.prepareStatement(updatePatientSql); java.sql.PreparedStatement uStmt = conn.prepareStatement(updateUserSql)) {

                    pStmt.setString(1, fullName);
                    pStmt.setString(2, email);
                    pStmt.setString(3, phoneNo);
                    pStmt.setString(4, userId);
                    pStmt.executeUpdate();

                    uStmt.setString(1, fullName);
                    uStmt.setString(2, userId);
                    uStmt.executeUpdate();

                    conn.commit();
                    request.getSession().setAttribute("editSuccessMsg", "Student profile details updated successfully!");
                } catch (Exception ex) {
                    conn.rollback();
                    ex.printStackTrace();
                } finally {
                    conn.setAutoCommit(true);
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            response.sendRedirect("StaffController?action=viewPatient&id=" + userId);
            return;

        } else if ("generateReportSubmit".equals(action)) {
            String reportType = request.getParameter("reportType");
            String startDate = request.getParameter("startDate");
            String endDate = request.getParameter("endDate");

            if (startDate == null || endDate == null || startDate.isEmpty() || endDate.isEmpty()) {
                request.getSession().setAttribute("errorMsg", "Please verify that the target date criteria inputs are valid.");
                response.sendRedirect("StaffController?view=reports");
                return;
            }

            String reportName = "Monthly " + reportType;
            String typeClassification = reportType.contains("Summary") ? "Appointments" : (reportType.contains("Statistics") ? "Statistics" : "Service");
            String periodLabel = startDate + " to " + endDate;
            String todayString = java.time.LocalDate.now().toString();

            String dynamicDownloadLinkStub = "StaffController?action=downloadReport";

            boolean isSaved = reportDAO.addGeneratedReport(reportName, typeClassification, periodLabel, todayString, dynamicDownloadLinkStub);

            if (isSaved) {
                request.getSession().setAttribute("successMsg", "New report entry generated and saved into server database rows!");
            } else {
                request.getSession().setAttribute("errorMsg", "Failed to write report rows down into server configuration log tables.");
            }

            response.sendRedirect("StaffController?view=reports");
            return;

        } else if ("updateAppointment".equals(action) || "update".equals(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                String serviceType = request.getParameter("serviceType");
                String assignDoctor = request.getParameter("assignDoctor");
                String apptDate = request.getParameter("apptDate");
                String apptTime = request.getParameter("apptTime");
                String status = request.getParameter("status");
                String notes = request.getParameter("notes");

                Appointment appt = apptDAO.getAppointmentById(id);
                if (appt != null) {

                    String selectedDoctor = (assignDoctor != null) ? assignDoctor : appt.getDoctorName();

                    // ==========================================================================
                    // 🔒 SECURITY CHECK: PREVENT DUPLICATE TIME/DOCTOR SLOTS DURING STAFF EDIT
                    // ==========================================================================
                    boolean isSlotTaken = false;
                    String checkEditSql = "SELECT COUNT(*) FROM appointments WHERE DoctorName = ? AND Date = ? AND Time = ? AND Status != 'Cancelled' AND ID != ?";
                    try (Connection conn = com.dao.DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(checkEditSql)) {

                        ps.setString(1, selectedDoctor.trim());
                        ps.setString(2, apptDate.trim());
                        ps.setString(3, apptTime.trim());
                        ps.setInt(4, id); // Exclude the appointment currently being modified

                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next() && rs.getInt(1) > 0) {
                                isSlotTaken = true;
                            }
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }

                    if (isSlotTaken) {
                        request.setAttribute("error", "Cannot update. The time slot (" + apptTime + ") for " + selectedDoctor + " on " + apptDate + " is already reserved by another patient.");
                        request.setAttribute("appointment", appt);
                        request.getRequestDispatcher("/Staff/editAppointment.jsp").forward(request, response);
                        return;
                    }
                    // ==========================================================================

                    appt.setService(serviceType);
                    appt.setDoctorName(selectedDoctor);
                    appt.setDate(apptDate);
                    appt.setTime(apptTime);
                    appt.setStatus(status != null ? status : appt.getStatus());
                    appt.setNotes(notes);
                    appt.setLocation(determineRoomForDoctor(selectedDoctor));

                    boolean isUpdated = apptDAO.updateAppointment(appt);

                    if (isUpdated) {
                        if ("Completed".equalsIgnoreCase(status)) {
                            patientDAO.syncAppointmentToPatientRecords(appt);
                        }
                        response.sendRedirect("StaffController?view=appointments");
                    } else {
                        request.setAttribute("error", "Failed to commit modifications to the database.");
                        request.setAttribute("appointment", appt);
                        request.getRequestDispatcher("/Staff/editAppointment.jsp").forward(request, response);
                    }
                } else {
                    response.sendRedirect("StaffController?view=appointments");
                }
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("StaffController?view=appointments");
            }
        } else {
            doGet(request, response);
        }
    }

    // ==========================================================================
    // PRIVATE INTERNAL HELPER: DYNAMIC CONTACT RECIPIENT RECONCILIATION
    // ==========================================================================
    private String resolveRealStudentEmail(String studentId) {
        // Default fallback if database extraction fails completely
        String resolvedEmail = studentId.trim().toLowerCase() + "@ocean.umt.edu.my";

        String sql = "SELECT Email FROM patientdetails WHERE UserID = ?";
        try (java.sql.Connection conn = com.dao.DBConnection.getConnection(); java.sql.PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, studentId.trim());
            try (java.sql.ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String dbEmail = rs.getString("Email");
                    if (dbEmail != null && !dbEmail.trim().isEmpty()) {
                        resolvedEmail = dbEmail.trim();
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return resolvedEmail;
    }

    private String determineRoomForDoctor(String doctorName) {
        if (doctorName == null) {
            return "TBD";
        }
        switch (doctorName) {
            case "Dr. Sarah Rahman":
            case "Dr. Sarah Johnson":
            case "Dr. Alex Wong":
                return "Room 101";
            case "Dr. John Doe":
            case "Dr. Jane Smith":
                return "Room 102";
            case "Dr. David Lee":
            case "Dr. Siti Aminah":
                return "Room 103";
            case "Dr. Michael Chang":
            case "Dr. Priya Nair":
                return "Room 104";
            case "Dr. Ahmad Razak":
            case "Dr. Emily Watson":
                return "Room 105";
            default:
                return "TBD";
        }
    }
}
