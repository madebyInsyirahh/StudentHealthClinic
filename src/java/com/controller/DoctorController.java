package com.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.dao.AppointmentDAO;
import com.dao.PatientDAO;
import com.dao.PrescriptionDAO;
import com.dao.MessageDAO;

import com.model.Appointment;
import com.model.Patient;
import com.model.Prescription;
import com.model.Message;
import com.model.User;

public class DoctorController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private AppointmentDAO appointmentDAO = new AppointmentDAO();
    private PatientDAO patientDAO = new PatientDAO();
    private PrescriptionDAO prescriptionDAO = new PrescriptionDAO();
    private MessageDAO messageDAO = new MessageDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User currentUser = (User) session.getAttribute("user");
        String doctorId = currentUser.getUserId();
        String displayDoctorName = (currentUser.getFullName() != null) ? currentUser.getFullName().trim() : "Dr. Ahmad Razak";

        String view = request.getParameter("view");
        String action = request.getParameter("action");

        boolean unreadNotificationsExist = messageDAO.hasUnreadNotifications(doctorId);
        request.setAttribute("hasUnread", unreadNotificationsExist);

        if ("viewPatient".equals(action)) {
            try {
                String userId = request.getParameter("id");
                if (userId != null && !userId.trim().isEmpty()) {
                    userId = userId.trim();

                    Patient patient = null;
                    List<Patient> allPatients = patientDAO.getAllPatients();
                    for (Patient p : allPatients) {
                        if (userId.equalsIgnoreCase(p.getStudentId())) {
                            patient = p;
                            break;
                        }
                    }

                    if (patient == null) {
                        patient = new Patient();
                        patient.setStudentId(userId);
                        patient.setName("Patient Profile");
                        patient.setContact(userId + "@ocean.umt.edu.my<br>N/A");
                        patient.setLastVisit("Never Visited");
                    }

                    List<Appointment> visitHistory = appointmentDAO.getStudentAppointments(userId);

                    request.setAttribute("patient", patient);
                    request.setAttribute("visitHistory", visitHistory);
                    request.setAttribute("totalVisVisits", visitHistory.size());

                    request.getRequestDispatcher("/Doctor/patientDetails.jsp").forward(request, response);
                    return;
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            response.sendRedirect("DoctorController?view=records");
            return;
        }

        if (view == null) {
            view = "appointments";
        }

        try {
            switch (view.toLowerCase()) {

                case "appointments":
                    String calBaseDate = request.getParameter("calBaseDate");
                    if (calBaseDate != null && !calBaseDate.trim().isEmpty()) {
                        request.setAttribute("calBaseDate", calBaseDate.trim());
                    }

                    List<Appointment> todayAppts = appointmentDAO.getAppointmentsByDoctor(displayDoctorName);
                    request.setAttribute("doctorAppointmentsList", todayAppts);
                    request.getRequestDispatcher("/Doctor/doctorAppointments.jsp").forward(request, response);
                    return;

                case "records":
                    List<Patient> patients = patientDAO.getAllPatients();
                    request.setAttribute("patientList", patients);
                    request.getRequestDispatcher("/Doctor/patientRecords.jsp").forward(request, response);
                    return;

                case "prescriptions":
                    List<Prescription> history = prescriptionDAO.getPrescriptionsByDoctor(displayDoctorName);
                    request.setAttribute("prescriptionsList", history);
                    request.getRequestDispatcher("/Doctor/medicalPrescriptions.jsp").forward(request, response);
                    return;

                case "messages":
                    String tabFolder = request.getParameter("tab");
                    if (tabFolder == null || tabFolder.trim().isEmpty()) {
                        tabFolder = "inbox";
                    }
                    request.setAttribute("tab", tabFolder.trim());

                    List<Message> doctorMessages = new ArrayList<>();
                    String selectMessagesSql;

                    if ("sent".equalsIgnoreCase(tabFolder)) {
                        selectMessagesSql = "SELECT ID, ReceiverID, SenderID, Subject, Content, ReceivedAt, IsRead FROM messages WHERE SenderID = ? ORDER BY ID DESC";
                    } else if ("archive".equalsIgnoreCase(tabFolder)) {
                        selectMessagesSql = "SELECT ID, ReceiverID, SenderID, Subject, Content, ReceivedAt, IsRead FROM messages WHERE ReceiverID = ? AND (Subject LIKE '%Confirmed%' OR Subject LIKE '%Booking%') ORDER BY ID DESC";
                    } else {
                        selectMessagesSql = "SELECT ID, ReceiverID, SenderID, Subject, Content, ReceivedAt, IsRead FROM messages WHERE ReceiverID = ? AND Subject NOT LIKE 'Re:%' ORDER BY ID DESC";
                    }

                    try (Connection conn = com.dao.DBConnection.getConnection(); PreparedStatement psMsg = conn.prepareStatement(selectMessagesSql)) {

                        psMsg.setString(1, doctorId);
                        try (ResultSet rsMsg = psMsg.executeQuery()) {
                            while (rsMsg.next()) {
                                Message m = new Message();
                                m.setId(rsMsg.getInt("ID"));
                                m.setReceiverId(rsMsg.getString("ReceiverID"));
                                m.setSenderId(rsMsg.getString("SenderID"));
                                m.setSubject(rsMsg.getString("Subject"));
                                m.setContent(rsMsg.getString("Content"));
                                m.setReceivedAt(rsMsg.getString("ReceivedAt"));
                                m.setIsRead(rsMsg.getInt("IsRead"));
                                doctorMessages.add(m);
                            }
                        }
                    } catch (Exception ex) {
                        ex.printStackTrace();
                    }

                    request.setAttribute("doctorMessages", doctorMessages);
                    request.getRequestDispatcher("/Doctor/doctorMessage.jsp").forward(request, response);
                    return;

                default:
                    response.sendRedirect("DoctorController?view=appointments");
                    return;
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error rendering core Portal modules.");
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

        User currentUser = (User) session.getAttribute("user");
        String doctorId = currentUser.getUserId();
        String displayDoctorName = (currentUser.getFullName() != null) ? currentUser.getFullName().trim() : "Dr. Ahmad Razak";
        String action = request.getParameter("action");

        if ("sendMessage".equals(action)) {
            try {
                String recipientUserId = request.getParameter("recipientUserId");
                String subject = request.getParameter("subject");
                String content = request.getParameter("content");

                if (recipientUserId != null && !recipientUserId.trim().isEmpty()
                        && content != null && !content.trim().isEmpty()) {

                    String filteredSubject = (subject != null && !subject.trim().isEmpty()) ? subject.trim() : "Medical Follow-up";
                    if (!filteredSubject.toLowerCase().startsWith("re:")) {
                        filteredSubject = "Re: " + filteredSubject;
                    }

                    Message m = new Message();
                    m.setReceiverId(recipientUserId.trim());
                    m.setSenderId(doctorId);
                    m.setSubject(filteredSubject);
                    m.setContent(content.trim());

                    messageDAO.sendMessage(m);
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            response.sendRedirect("DoctorController?view=messages&tab=sent");
            return;
        }

        if ("markAsRead".equals(action)) {
            String messageIdStr = request.getParameter("messageId");
            if (messageIdStr != null && !messageIdStr.trim().isEmpty()) {
                try {
                    int messageId = Integer.parseInt(messageIdStr.trim());
                    messageDAO.markAsRead(messageId);
                    response.setStatus(HttpServletResponse.SC_OK);
                    return;
                } catch (Exception e) {
                    e.printStackTrace();
                    response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                    return;
                }
            }
        }

        // ==========================================================================
        // ACTION ROUTER: SUBMIT NEW PRESCRIPTION (POST)
        // ==========================================================================
        if ("submitNewPrescription".equals(action)) {
            try {
                String fullDropdownSelection = request.getParameter("patientName");
                String medicationName = request.getParameter("medicationName");
                String dosage = request.getParameter("dosage");
                String duration = request.getParameter("duration");
                String appointmentIdStr = request.getParameter("appointmentId");

                if (fullDropdownSelection != null && !fullDropdownSelection.trim().isEmpty()) {
                    String patientNameWithId = fullDropdownSelection.trim();
                    String todayString = java.time.LocalDate.now().toString();

                    // FIXED: Changed DoctorName to DoctorID to match your precise db schema columns
                    String insertRxSql = "INSERT INTO prescriptions (DoctorID, PatientName, Medication, Dosage, Duration, DateIssued, Status) VALUES (?, ?, ?, ?, ?, ?, ?)";
                    String updateAppointmentSql = "UPDATE appointments SET Status = 'Completed' WHERE AppointmentID = ?";

                    try (Connection conn = com.dao.DBConnection.getConnection()) {
                        conn.setAutoCommit(false);

                        try (PreparedStatement psRx = conn.prepareStatement(insertRxSql); PreparedStatement psAppt = conn.prepareStatement(updateAppointmentSql)) {

                            psRx.setString(1, displayDoctorName);
                            psRx.setString(2, patientNameWithId);
                            psRx.setString(3, medicationName);
                            psRx.setString(4, dosage);
                            psRx.setString(5, duration);
                            psRx.setString(6, todayString);
                            psRx.setString(7, "Active");
                            psRx.executeUpdate();

                            if (appointmentIdStr != null && !appointmentIdStr.trim().isEmpty()) {
                                int apptId = Integer.parseInt(appointmentIdStr.trim());
                                psAppt.setInt(1, apptId);
                                psAppt.executeUpdate();
                            }

                            conn.commit();
                        } catch (Exception ex) {
                            conn.rollback();
                            throw ex;
                        } finally {
                            conn.setAutoCommit(true);
                        }
                    }
                }

                response.sendRedirect("DoctorController?view=prescriptions");
                return;

            } catch (Exception e) {
                e.printStackTrace();
                response.setContentType("text/html");
                response.getWriter().println("<h2>Database Execution Error Encountered!</h2>");
                response.getWriter().println("<pre>");
                e.printStackTrace(response.getWriter());
                response.getWriter().println("</pre>");
                return;
            }
        }

        doGet(request, response);
    }
}
