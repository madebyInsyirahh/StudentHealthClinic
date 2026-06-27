package com.controller;

import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import com.model.User;
import com.model.Appointment;
import com.model.Message;
import com.dao.AppointmentDAO;
import com.dao.MessageDAO;
import com.util.EmailUtility; // Integrated clean email module utility

public class StudentController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private AppointmentDAO apptDAO = new AppointmentDAO();
    private MessageDAO msgDAO = new MessageDAO();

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
        User user = (User) session.getAttribute("user");

        // ==========================================================================
        // 🔍 LIVE TIME SLOT CROSS-REFERENCE API (FOR REAL-TIME UI FILTERING)
        // ==========================================================================
        if ("checkTakenSlots".equals(action)) {
            String checkDoctor = request.getParameter("doctor");
            String checkDate = request.getParameter("date");
            StringBuilder jsonResponseArray = new StringBuilder("[");

            if (checkDoctor != null && checkDate != null) {
                String verifySql = "SELECT Time FROM appointments WHERE DoctorName = ? AND Date = ? AND Status != 'Cancelled'";
                try (java.sql.Connection conn = com.dao.DBConnection.getConnection(); java.sql.PreparedStatement ps = conn.prepareStatement(verifySql)) {

                    ps.setString(1, checkDoctor.trim());
                    ps.setString(2, checkDate.trim());

                    try (java.sql.ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            if (jsonResponseArray.length() > 1) {
                                jsonResponseArray.append(",");
                            }
                            jsonResponseArray.append("\"").append(rs.getString("Time").trim()).append("\"");
                        }
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
            jsonResponseArray.append("]");
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write(jsonResponseArray.toString());
            return; // Terminate response loop early to skip full HTML view generation
        }

        // --- GLOBAL HELPER: Check for unread alerts for the current session user only ---
        boolean hasUnreadNotifications = msgDAO.hasUnreadNotifications(user.getUserId());
        request.setAttribute("hasUnread", hasUnreadNotifications);

        // --- ACTION: CANCEL APPOINTMENT ---
        if ("cancelAppointment".equals(action)) {
            try {
                String idParam = request.getParameter("id");
                if (idParam != null && !idParam.trim().isEmpty()) {
                    int appointmentId = Integer.parseInt(idParam);

                    Appointment appt = apptDAO.getAppointmentById(appointmentId);
                    if (appt != null && user.getUserId().equals(appt.getStudentId())) {

                        boolean isCancelled = apptDAO.updateAppointmentStatus(appointmentId, "Cancelled");

                        if (isCancelled) {
                            String msgTitle = "Booking Cancelled";
                            String msgContent = "Your appointment for " + appt.getService() + " has been successfully cancelled.";

                            // 1. Create notification inside database ledger
                            msgDAO.createNotification(user.getUserId(), msgTitle, msgContent);

                            // 2. DISPATCH BACKGROUND EMAIL NOTIFICATION DIRECTLY TO PATIENT RECORD
                            String targetEmail = resolveRealStudentEmail(user.getUserId());
                            String emailBody = String.format("Hello %s,\n\n%s\n\nThank you,\nUMT Student Health Clinic", user.getFullName(), msgContent);

                            new Thread(() -> EmailUtility.sendEmail(targetEmail, "UMT Student Health Clinic - " + msgTitle, emailBody)).start();
                        }
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            response.sendRedirect("StudentController?view=viewAppointment");
            return;

        } else if ("rescheduleForm".equals(action)) {
            String idParam = request.getParameter("id");
            if (idParam != null && !idParam.trim().isEmpty()) {
                int appointmentId = Integer.parseInt(idParam);
                Appointment appointment = apptDAO.getAppointmentById(appointmentId);

                if (appointment != null) {
                    if ("Cancelled".equalsIgnoreCase(appointment.getStatus()) || appointment.getRescheduleCount() >= 1) {
                        response.sendRedirect("StudentController?view=viewAppointment");
                        return;
                    }
                    request.setAttribute("appointment", appointment);
                    request.getRequestDispatcher("/Student/studentReschedule.jsp").forward(request, response);
                    return;
                }
            }
            response.sendRedirect("StudentController?view=viewAppointment");

        } else if ("viewAppointment".equals(view)) {
            request.setAttribute("Appointments", apptDAO.getStudentAppointments(user.getUserId()));
            request.getRequestDispatcher("/Student/viewAppointment.jsp").forward(request, response);

        } else if ("messages".equals(view)) {
            List<Appointment> studentAppts = apptDAO.getStudentAppointments(user.getUserId());

            LocalDate tomorrow = LocalDate.now().plusDays(1);
            String tomorrowDash = tomorrow.toString();
            String tomorrowSlash = tomorrow.format(DateTimeFormatter.ofPattern("dd/MM/yyyy"));

            // Fetch user's persistent messages directly from the database ledger records
            List<Message> systemInboxList = msgDAO.getStudentMessages(user.getUserId());

            for (Appointment appt : studentAppts) {
                String apptDate = appt.getDate();
                if (apptDate != null) {
                    apptDate = apptDate.trim();
                    if ((apptDate.equals(tomorrowDash) || apptDate.equals(tomorrowSlash))
                            && !"Cancelled".equalsIgnoreCase(appt.getStatus())) {

                        String reminderContent = "Your appointment for " + appt.getService() + " with " + appt.getDoctorName() + " is tomorrow at " + appt.getTime() + ".";
                        request.setAttribute("tomorrowReminder", reminderContent);

                        // ==========================================================================
                        // ⏰ FIX: INJECT TOMORROW'S REMINDER DYNAMICALLY WITH CURRENT TIMESTAMP
                        // ==========================================================================
                        Message dynamicReminderMsg = new Message();
                        dynamicReminderMsg.setSubject("Upcoming Appointment Reminder");
                        dynamicReminderMsg.setContent(reminderContent);
                        dynamicReminderMsg.setIsRead(0); // 0 = Unread, displaying a persistent notification highlight
                        dynamicReminderMsg.setSenderId("SYSTEM");

                        // Generates current live time to populate the card header row cleanly
                        String todayTimestamp = java.time.LocalDateTime.now().format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
                        dynamicReminderMsg.setReceivedAt(todayTimestamp);

                        // Fallback handling to ensure model matching (use actual layout data fields if present)
                        try {
                            dynamicReminderMsg.getClass().getMethod("setSenderLabel", String.class).invoke(dynamicReminderMsg, "Clinic System");
                        } catch (Exception ignored) {
                        }

                        // Add to the top index position of the array so it presents above stale inbox history
                        systemInboxList.add(0, dynamicReminderMsg);
                        break;
                    }
                }
            }

            // Bind the unified list into the lowercase request attribute "messages"
            request.setAttribute("messages", systemInboxList);
            request.getRequestDispatcher("/Student/studentMessage.jsp").forward(request, response);

        } else if ("markAllRead".equals(action)) {
            // Mark as read strictly for this student ID
            msgDAO.markAllAsRead(user.getUserId());
            response.sendRedirect("StudentController?view=messages");

        } else {
            List<Message> messages = msgDAO.getStudentMessages(user.getUserId());
            request.setAttribute("messages", messages);
            request.getRequestDispatcher("/Student/studentAppointment.jsp").forward(request, response);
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

        User user = (User) session.getAttribute("user");
        String action = request.getParameter("action");

        // --- GLOBAL POST HELPER: Check unread alerts for the current session user ---
        boolean hasUnreadNotifications = msgDAO.hasUnreadNotifications(user.getUserId());
        request.setAttribute("hasUnread", hasUnreadNotifications);

        // ==========================================================================
        // ✉️ ACTION: SEND MESSAGE DIRECTLY TO SELECTED REGISTERED DOCTOR
        // ==========================================================================
        if ("sendMessageToDoctor".equals(action)) {
            try {
                String recipientDoctorId = request.getParameter("recipientDoctorId");
                String subject = request.getParameter("subject");
                String content = request.getParameter("content");

                if (recipientDoctorId != null && !recipientDoctorId.trim().isEmpty()
                        && content != null && !content.trim().isEmpty()) {

                    String currentTimestamp = java.time.LocalDateTime.now().format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
                    String contextualSubject = "[" + user.getFullName() + "] " + subject.trim();

                    String sql = "INSERT INTO messages (ReceiverID, SenderID, Subject, Content, ReceivedAt, IsRead) VALUES (?, ?, ?, ?, ?, ?)";
                    try (java.sql.Connection conn = com.dao.DBConnection.getConnection(); java.sql.PreparedStatement ps = conn.prepareStatement(sql)) {

                        ps.setString(1, recipientDoctorId.trim()); // The Target Doctor (Recipient UserID)
                        ps.setString(2, user.getUserId().trim());  // Configures Current Logged-in Student as SenderID
                        ps.setString(3, contextualSubject);
                        ps.setString(4, content.trim());
                        ps.setString(5, currentTimestamp);
                        ps.setInt(6, 0);                           // Set message status to 0 (Unread)

                        ps.executeUpdate();
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            response.sendRedirect("StudentController?view=messages");
            return;

            // --- ACTION: BOOK NEW APPOINTMENT ---
        } else if ("bookNow".equals(action)) {
            String service = request.getParameter("service");
            String doctor = request.getParameter("doctor");
            String date = request.getParameter("date");
            String time = request.getParameter("time");
            String notes = request.getParameter("notes");

            if (service == null || date == null || time == null || service.trim().isEmpty()) {
                request.setAttribute("error", "Please fill in all required fields.");
                request.setAttribute("messages", msgDAO.getStudentMessages(user.getUserId()));
                request.getRequestDispatcher("/Student/studentAppointment.jsp").forward(request, response);
                return;
            }

            // --- BACKEND PROTECTIVE CHECK: BOOKING DATE REJECTION ---
            LocalDate chosenDate;
            try {
                chosenDate = LocalDate.parse(date);
                LocalDate todayLocal = LocalDate.now();

                if (chosenDate.isBefore(todayLocal)) {
                    request.setAttribute("error", "Selected date is unavailable. You cannot book an appointment in the past.");
                    request.setAttribute("messages", msgDAO.getStudentMessages(user.getUserId()));
                    request.getRequestDispatcher("/Student/studentAppointment.jsp").forward(request, response);
                    return;
                }
            } catch (Exception e) {
                request.setAttribute("error", "Invalid date format submitted.");
                request.setAttribute("messages", msgDAO.getStudentMessages(user.getUserId()));
                request.getRequestDispatcher("/Student/studentAppointment.jsp").forward(request, response);
                return;
            }

            // --- PROTECTIVE CHECK: PREVENT SELECTION OF PAST 30-MIN TIME SLOTS FOR TODAY ---
            if (chosenDate.equals(LocalDate.now())) {
                try {
                    DateTimeFormatter timeParser = DateTimeFormatter.ofPattern("hh:mm a");
                    LocalTime selectedSlotTime = LocalTime.parse(time.trim(), timeParser);
                    LocalTime currentSystemTime = LocalTime.now();

                    if (selectedSlotTime.isBefore(currentSystemTime)) {
                        request.setAttribute("error", "The time slot (" + time + ") has already passed for today. Please pick a later time slot.");
                        request.setAttribute("messages", msgDAO.getStudentMessages(user.getUserId()));
                        request.getRequestDispatcher("/Student/studentAppointment.jsp").forward(request, response);
                        return;
                    }
                } catch (Exception e) {
                    System.err.println("[TIME VALIDATION ERROR] Parsing issue checking 30-min string value formatting.");
                    e.printStackTrace();
                }
            }

            String selectedDoctor = (doctor != null) ? doctor : "Any available doctor";

            // --- SECURITY CHECK: PREVENT DUPLICATE TIME/DOCTOR SLOTS ---
            boolean isSlotTaken = false;
            String checkSql = "SELECT COUNT(*) FROM appointments WHERE DoctorName = ? AND Date = ? AND Time = ? AND Status != 'Cancelled'";
            try (java.sql.Connection conn = com.dao.DBConnection.getConnection(); java.sql.PreparedStatement ps = conn.prepareStatement(checkSql)) {

                ps.setString(1, selectedDoctor.trim());
                ps.setString(2, date.trim());
                ps.setString(3, time.trim());

                try (java.sql.ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        isSlotTaken = true;
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            if (isSlotTaken) {
                request.setAttribute("error", "The selected time slot (" + time + ") for " + selectedDoctor + " on " + date + " was just booked by another student. Please select a different time or doctor.");
                request.setAttribute("messages", msgDAO.getStudentMessages(user.getUserId()));
                request.getRequestDispatcher("/Student/studentAppointment.jsp").forward(request, response);
                return;
            }

            String allocatedRoom = "TBD";
            switch (selectedDoctor) {
                case "Dr. Sarah Rahman":
                case "Dr. Sarah Johnson":
                case "Dr. Alex Wong":
                    allocatedRoom = "Room 101";
                    break;
                case "Dr. John Doe":
                case "Dr. Jane Smith":
                    allocatedRoom = "Room 102";
                    break;
                case "Dr. David Lee":
                case "Dr. Siti Aminah":
                    allocatedRoom = "Room 103";
                    break;
                case "Dr. Michael Chang":
                case "Dr. Priya Nair":
                    allocatedRoom = "Room 104";
                    break;
                case "Dr. Ahmad Razak":
                case "Dr. Emily Watson":
                    allocatedRoom = "Room 105";
                    break;
                default:
                    allocatedRoom = "TBD";
                    break;
            }

            Appointment newAppt = new Appointment();
            newAppt.setStudentId(user.getUserId());
            newAppt.setService(service);
            newAppt.setDoctorName(selectedDoctor);
            newAppt.setLocation(allocatedRoom);
            newAppt.setDate(date);
            newAppt.setTime(time);
            newAppt.setNotes(notes);

            boolean isSuccess = apptDAO.bookAppointment(newAppt);

            if (isSuccess) {
                String msgTitle = "Booking Confirmed";
                String msgContent = "Your appointment for " + service + " on " + date + " at " + time + " has been booked.";

                // 1. Create notification inside database
                msgDAO.createNotification(user.getUserId(), msgTitle, msgContent);

                // 2. DISPATCH BACKGROUND EMAIL NOTIFICATION DIRECTLY TO PATIENT RECORD
                String targetEmail = resolveRealStudentEmail(user.getUserId());
                String emailBody = String.format(
                        "Hello %s,\n\nYour appointment booking request has been approved.\n\n• Service: %s\n• Doctor : %s\n• Date   : %s\n• Time   : %s\n\nBest regards,\nUMT Student Health Clinic",
                        user.getFullName(), service, selectedDoctor, date, time
                );

                new Thread(() -> EmailUtility.sendEmail(targetEmail, "UMT Student Health Clinic - " + msgTitle, emailBody)).start();

                response.sendRedirect("StudentController?view=viewAppointment");
            } else {
                request.setAttribute("error", "Database connection issue. Failed to register appointment.");
                request.setAttribute("messages", msgDAO.getStudentMessages(user.getUserId()));
                request.getRequestDispatcher("/Student/studentAppointment.jsp").forward(request, response);
            }

            // --- ACTION: UPDATE RESCHEDULE ---
        } else if ("updateReschedule".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            String newDate = request.getParameter("newDate");
            String newTime = request.getParameter("newTime");
            String reason = request.getParameter("rescheduleReason");

            Appointment existingAppt = apptDAO.getAppointmentById(id);

            // LIMIT PROTECTION BLOCK
            if (existingAppt != null && (existingAppt.getRescheduleCount() >= 1 || "Cancelled".equalsIgnoreCase(existingAppt.getStatus()))) {
                response.sendRedirect("StudentController?view=viewAppointment");
                return;
            }

            // --- BACKEND PROTECTIVE CHECK: RESCHEDULE DATE REJECTION ---
            LocalDate chosenRescheduleDate;
            try {
                chosenRescheduleDate = LocalDate.parse(newDate);
                LocalDate todayLocal = LocalDate.now();

                if (chosenRescheduleDate.isBefore(todayLocal)) {
                    Appointment appointment = apptDAO.getAppointmentById(id);
                    request.setAttribute("appointment", appointment);
                    request.setAttribute("error", "Selected date is unavailable. Reschedule date cannot be in the past.");
                    request.getRequestDispatcher("/Student/studentReschedule.jsp").forward(request, response);
                    return;
                }
            } catch (Exception e) {
                Appointment appointment = apptDAO.getAppointmentById(id);
                request.setAttribute("appointment", appointment);
                request.setAttribute("error", "Invalid reschedule date format submitted.");
                request.getRequestDispatcher("/Student/studentReschedule.jsp").forward(request, response);
                return;
            }

            // --- PROTECTIVE CHECK: PREVENT SELECTION OF PAST TIME SLOTS FOR TODAY DURING RESCHEDULE ---
            if (chosenRescheduleDate.equals(LocalDate.now())) {
                try {
                    DateTimeFormatter timeParser = DateTimeFormatter.ofPattern("hh:mm a");
                    LocalTime selectedSlotTime = LocalTime.parse(newTime.trim(), timeParser);
                    LocalTime currentSystemTime = LocalTime.now();

                    if (selectedSlotTime.isBefore(currentSystemTime)) {
                        Appointment appointment = apptDAO.getAppointmentById(id);
                        request.setAttribute("appointment", appointment);
                        request.setAttribute("error", "The time slot (" + newTime + ") has already passed for today. Please pick a later time slot.");
                        request.getRequestDispatcher("/Student/studentReschedule.jsp").forward(request, response);
                        return;
                    }
                } catch (Exception e) {
                    System.err.println("[TIME VALIDATION ERROR] Parsing issue checking reschedule past time.");
                    e.printStackTrace();
                }
            }

            // ==========================================================================
            // 🔒 SECURITY CHECK: PREVENT DUPLICATE DOCTOR/DATE/TIME DURING RESCHEDULE
            // ==========================================================================
            boolean isSlotTaken = false;
            String checkRescheduleSql = "SELECT COUNT(*) FROM appointments WHERE DoctorName = ? AND Date = ? AND Time = ? AND Status != 'Cancelled' AND ID != ?";
            try (java.sql.Connection conn = com.dao.DBConnection.getConnection(); java.sql.PreparedStatement ps = conn.prepareStatement(checkRescheduleSql)) {

                ps.setString(1, existingAppt.getDoctorName().trim());
                ps.setString(2, newDate.trim());
                ps.setString(3, newTime.trim());
                ps.setInt(4, id); // Excludes current record ID to prevent flagging itself

                try (java.sql.ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        isSlotTaken = true;
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            if (isSlotTaken) {
                Appointment appointment = apptDAO.getAppointmentById(id);
                request.setAttribute("appointment", appointment);
                request.setAttribute("error", "The selected time slot (" + newTime + ") on " + newDate + " for " + existingAppt.getDoctorName() + " has already been reserved by another patient. Please choose a different selection parameters.");
                request.getRequestDispatcher("/Student/studentReschedule.jsp").forward(request, response);
                return;
            }

            boolean isUpdated = apptDAO.rescheduleAppointment(id, newDate, newTime, reason);

            if (isUpdated && existingAppt != null) {
                apptDAO.updateRescheduleCount(id);

                String msgTitle = "Booking Rescheduled";
                String msgContent = "Your appointment for " + existingAppt.getService() + " has been updated to " + newDate + " at " + newTime;

                // 1. Create notification inside database
                msgDAO.createNotification(user.getUserId(), msgTitle, msgContent);

                // 2. DISPATCH BACKGROUND EMAIL NOTIFICATION DIRECTLY TO PATIENT RECORD
                String targetEmail = resolveRealStudentEmail(user.getUserId());
                String emailBody = String.format(
                        "Hello %s,\n\nYour clinical appointment has been rescheduled.\n\n• Service : %s\n• New Date: %s\n• New Time: %s\n\nThank you,\nUMT Student Health Clinic",
                        user.getFullName(), existingAppt.getService(), newDate, newTime
                );

                new Thread(() -> EmailUtility.sendEmail(targetEmail, "UMT Student Health Clinic - " + msgTitle, emailBody)).start();

                response.sendRedirect("StudentController?view=viewAppointment");
            } else {
                Appointment appointment = apptDAO.getAppointmentById(id);
                request.setAttribute("appointment", appointment);
                request.setAttribute("error", "Failed to update reschedule details. Try again.");
                request.getRequestDispatcher("/Student/studentReschedule.jsp").forward(request, response);
            }

        } else {
            doGet(request, response);
        }
    }

    private String resolveRealStudentEmail(String studentId) {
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
}
