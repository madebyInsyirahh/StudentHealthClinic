<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.Appointment" %>
<%
    // Safely extract the appointment bean forwarded directly from the controller channel
    Appointment appt = (Appointment) request.getAttribute("appointment");
    if (appt == null) {
        response.sendRedirect("StaffController?view=appointments");
        return;
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Edit Appointment - Staff Portal</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
        <style>
            :root {
                --staff-green: #008744;
                --staff-green-hover: #006e37;
                --staff-green-light: #e6f3ec;
                --bg-gradient-start: #f4faf7;
                --bg-gradient-end: #eaf5f0;
                --text-main: #1e293b;
                --text-muted: #64748b;
                --border-color: #e2e8f0;
                --shadow-sm: 0 1px 3px rgba(0,0,0,0.05);
                --shadow-card: 0 10px 25px -5px rgba(0,0,0,0.05), 0 8px 16px -8px rgba(0,0,0,0.05);
            }

            * {
                box-sizing: border-box;
                margin: 0;
                padding: 0;
                font-family: 'Inter', sans-serif;
            }

            body {
                background: linear-gradient(135deg, var(--bg-gradient-start) 0%, var(--bg-gradient-end) 100%);
                color: var(--text-main);
                min-height: 100vh;
                display: flex;
                flex-direction: column;
            }

            /* --- NAVIGATION BAR FROM MANAGEAPPOINTMENTS.JSP --- */
            nav {
                display: flex;
                justify-content: space-between;
                align-items: center;
                padding: 0 5%;
                height: 72px;
                background: #ffffff;
                border-bottom: 1px solid var(--border-color);
                box-shadow: var(--shadow-sm);
                position: fixed;
                top: 0;
                left: 0;
                z-index: 1000;
                width: 100%;
            }

            .nav-brand-container {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .nav-logo-frame {
                height: 40px;
                width: 40px;
                display: flex;
                align-items: center;
                justify-content: center;
                overflow: hidden;
            }

            .nav-logo-frame img {
                height: 100%;
                width: 100%;
                object-fit: contain;
            }

            .nav-brand-title {
                font-size: 18px;
                font-weight: 700;
                color: var(--text-main);
            }

            .nav-links {
                display: flex;
                align-items: center;
                height: 100%;
                gap: 8px;
            }

            .nav-links a {
                text-decoration: none;
                color: var(--text-muted);
                font-size: 14px;
                font-weight: 500;
                padding: 8px 16px;
                border-radius: 8px;
                transition: all 0.2s ease;
                display: flex;
                align-items: center;
                height: 40px;
            }

            .nav-links a:hover {
                color: var(--staff-green);
                background: var(--staff-green-light);
            }

            .active {
                color: var(--staff-green) !important;
                background: var(--staff-green-light);
                font-weight: 600 !important;
            }

            .logout-link {
                color: #ef4444 !important;
                margin-left: 12px;
            }

            /* --- RESTORED CSS CONTENT WRAPPER FRAME LAYOUTS --- */
            .page-content-wrapper {
                flex: 1;
                width: 100%;
                margin-top: 72px;
                padding: 40px 0;
                display: flex;
                justify-content: center;
                align-items: flex-start;
            }

            .page-wrapper {
                max-width: 820px;
                width: 100%;
                padding: 0 24px;
                display: flex;
                flex-direction: column;
                gap: 20px;
            }

            .back-nav-link {
                text-decoration: none;
                color: var(--text-muted);
                font-size: 13px;
                font-weight: 500;
                display: inline-flex;
                align-items: center;
                gap: 6px;
                transition: color 0.2s ease;
                width: fit-content;
            }

            .back-nav-link:hover {
                color: var(--text-main);
            }

            .branding-header-container {
                display: flex;
                align-items: center;
                gap: 16px;
                margin-bottom: 8px;
            }

            .icon-badge-box {
                background: #00a86b;
                color: #ffffff;
                height: 48px;
                width: 48px;
                border-radius: 12px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 20px;
                box-shadow: 0 4px 12px rgba(0, 168, 107, 0.25);
            }

            .header-text-layout {
                display: flex;
                flex-direction: column;
                gap: 2px;
            }

            .header-text-layout h2 {
                font-size: 26px;
                font-weight: 700;
                color: #0c9460;
                letter-spacing: -0.02em;
            }

            .header-text-layout p {
                font-size: 13px;
                color: var(--text-muted);
            }

            /* --- RESTORED ENLARGED GREEN BRAND FORM CONTAINER CARD --- */
            .edit-container {
                background: #ffffff;
                border-radius: 16px;
                box-shadow: var(--shadow-card);
                padding: 40px;
                border: 1px solid rgba(226, 232, 240, 0.8);
                width: 100%;
            }

            .form-section {
                display: flex;
                flex-direction: column;
                gap: 10px;
                margin-bottom: 28px;
            }

            .form-row-split {
                display: flex;
                gap: 24px;
                margin-bottom: 28px;
            }

            .split-input {
                display: flex;
                flex-direction: column;
                gap: 10px;
                flex: 1;
            }

            label {
                font-size: 13px;
                font-weight: 600;
                display: inline-flex;
                align-items: center;
                gap: 8px;
            }

            /* Restored Previous Colorful Label System Settings */
            .patient-label {
                color: #2563eb;
            }
            .service-label {
                color: #c026d3;
            }
            .doctor-label {
                color: #0d9488;
            }
            .date-label {
                color: #ea580c;
            }
            .time-label {
                color: #2563eb;
            }
            .status-label {
                color: #2563eb;
            }
            .notes-label {
                color: #64748b;
            }

            .input-display {
                width: 100%;
                padding: 14px 18px;
                border: 1px solid #dbeafe;
                border-radius: 10px;
                font-size: 15px;
                background: #f8fafc;
                color: #1e293b;
                font-weight: 600;
                outline: none;
                cursor: not-allowed;
            }

            .select-control, .date-control, .time-control {
                width: 100%;
                padding: 14px 18px;
                border: 1px solid var(--border-color);
                border-radius: 10px;
                font-size: 15px;
                background: #ffffff;
                color: var(--text-main);
                outline: none;
                transition: border-color 0.2s, box-shadow 0.2s;
                height: 52px;
            }

            .select-control:focus, .date-control:focus, .time-control:focus {
                border-color: #00a86b;
                box-shadow: 0 0 0 3px rgba(0, 168, 107, 0.1);
            }

            .form-actions-block {
                display: flex;
                gap: 16px;
                margin-top: 36px;
                border-top: 1px solid var(--border-color);
                padding-top: 24px;
            }

            .btn-submit-save {
                flex: 3;
                background: #00a86b;
                color: #ffffff;
                border: none;
                padding: 16px 20px;
                border-radius: 10px;
                font-size: 15px;
                font-weight: 600;
                cursor: pointer;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                gap: 8px;
                transition: background 0.2s ease;
            }

            .btn-submit-save:hover {
                background: #008755;
            }

            .btn-cancel-return {
                flex: 1;
                background: #ffffff;
                color: var(--text-main);
                border: 1px solid var(--border-color);
                padding: 16px 20px;
                border-radius: 10px;
                font-size: 15px;
                font-weight: 500;
                cursor: pointer;
                transition: background 0.2s;
                text-align: center;
            }

            .btn-cancel-return:hover {
                background: #f8fafc;
            }
        </style>
    </head>
    <body>

        <nav>
            <div class="nav-brand-container">
                <div class="nav-logo-frame">
                    <img src="Images/LogoUMT.png" alt="UMT Clinic Logo">
                </div>
                <span class="nav-brand-title">Staff Portal</span>
            </div>
            <div class="nav-links">
                <a href="StaffController?view=dashboard">Dashboard</a>
                <a href="StaffController?view=appointments" class="active">Appointments</a>
                <a href="StaffController?view=patients">Patients</a>
                <a href="StaffController?view=reports">Reports</a>
                <a href="LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>

        <div class="page-content-wrapper">
            <div class="page-wrapper">

                <a href="StaffController?view=appointments" class="back-nav-link">
                    <i class="fas fa-arrow-left"></i> Back to Appointments
                </a>

                <div class="branding-header-container">
                    <div class="icon-badge-box">
                        <i class="fas fa-pen"></i>
                    </div>
                    <div class="header-text-layout">
                        <h2>Edit Appointment</h2>
                        <p>Update appointment details</p>
                    </div>
                </div>

                <div class="edit-container">
                    <form action="StaffController?action=update" method="POST">
                        <input type="hidden" name="id" value="<%= appt.getId()%>">

                        <div class="form-section">
                            <label class="patient-label"><i class="fas fa-user"></i> Patient Information</label>
                            <input type="text" class="input-display" readonly 
                                   value="<%= appt.getStudentName() != null ? appt.getStudentName() : "Walk-in Patient"%> (<%= appt.getStudentId()%>)">
                        </div>

                        <div class="form-section">
                            <label class="service-label"><i class="fas fa-briefcase-medical"></i> Service Type</label>
                            <select name="serviceType" class="select-control">
                                <option value="General Consultation" <%= "General Consultation".equals(appt.getService()) ? "selected" : ""%>>General Consultation</option>
                                <option value="Mental Health Counseling" <%= "Mental Health Counseling".equals(appt.getService()) ? "selected" : ""%>>Mental Health Counseling</option>
                                <option value="Vaccination" <%= "Vaccination".equals(appt.getService()) ? "selected" : ""%>>Vaccination</option>
                                <option value="Physical Exam" <%= "Physical Exam".equals(appt.getService()) ? "selected" : ""%>>Physical Exam</option>
                                <option value="Lab Tests" <%= "Lab Tests".equals(appt.getService()) ? "selected" : ""%>>Lab Tests</option>
                                <option value="Prescription Refill" <%= "Prescription Refill".equals(appt.getService()) ? "selected" : ""%>>Prescription Refill</option>
                            </select>
                        </div>

                        <div class="form-section">
                            <label class="doctor-label"><i class="fas fa-user-md"></i> Assign Doctor</label>
                            <select name="assignDoctor" class="select-control">
                                <option value="Dr. Sarah Rahman" <%= "Dr. Sarah Rahman".equals(appt.getDoctorName()) ? "selected" : ""%>>Dr. Sarah Rahman</option>
                                <option value="Dr. Alex Wong" <%= "Dr. Alex Wong".equals(appt.getDoctorName()) ? "selected" : ""%>>Dr. Alex Wong</option>
                                <option value="Dr. John Doe" <%= "Dr. John Doe".equals(appt.getDoctorName()) ? "selected" : ""%>>Dr. John Doe</option>
                                <option value="Dr. Jane Smith" <%= "Dr. Jane Smith".equals(appt.getDoctorName()) ? "selected" : ""%>>Dr. Jane Smith</option>
                                <option value="Dr. David Lee" <%= "Dr. David Lee".equals(appt.getDoctorName()) ? "selected" : ""%>>Dr. David Lee</option>
                                <option value="Dr. Siti Aminah" <%= "Dr. Siti Aminah".equals(appt.getDoctorName()) ? "selected" : ""%>>Dr. Siti Aminah</option>
                                <option value="Dr. Michael Chang" <%= "Dr. Michael Chang".equals(appt.getDoctorName()) ? "selected" : ""%>>Dr. Michael Chang</option>
                                <option value="Dr. Priya Nair" <%= "Dr. Priya Nair".equals(appt.getDoctorName()) ? "selected" : ""%>>Dr. Priya Nair</option>
                                <option value="Dr. Ahmad Razak" <%= "Dr. Ahmad Razak".equals(appt.getDoctorName()) ? "selected" : ""%>>Dr. Ahmad Razak</option>
                                <option value="Dr. Emily Watson" <%= "Dr. Emily Watson".equals(appt.getDoctorName()) ? "selected" : ""%>>Dr. Emily Watson</option>
                            </select>
                        </div>

                        <div class="form-row-split">
                            <div class="split-input">
                                <label class="date-label"><i class="fas fa-calendar-alt"></i> Date</label>
                                <input type="date" id="appointmentDate" name="apptDate" value="<%= appt.getDate()%>" class="date-control" required>
                            </div>
                            <div class="split-input">
                                <label class="time-label"><i class="fas fa-clock"></i> Time</label>
                                <select id="apptTime" name="apptTime" class="time-control" required>
                                    <option value="09:00 AM" <%= "09:00 AM".equalsIgnoreCase(appt.getTime()) ? "selected" : ""%>>09:00 AM</option>
                                    <option value="10:00 AM" <%= "10:00 AM".equalsIgnoreCase(appt.getTime()) ? "selected" : ""%>>10:00 AM</option>
                                    <option value="11:00 AM" <%= "11:00 AM".equalsIgnoreCase(appt.getTime()) ? "selected" : ""%>>11:00 AM</option>
                                    <option value="12:00 PM" <%= "12:00 PM".equalsIgnoreCase(appt.getTime()) ? "selected" : ""%>>12:00 PM</option>
                                    <option value="02:00 PM" <%= "02:00 PM".equalsIgnoreCase(appt.getTime()) ? "selected" : ""%>>02:00 PM</option>
                                    <option value="03:00 PM" <%= "03:00 PM".equalsIgnoreCase(appt.getTime()) ? "selected" : ""%>>03:00 PM</option>
                                    <option value="04:00 PM" <%= "04:00 PM".equalsIgnoreCase(appt.getTime()) ? "selected" : ""%>>04:00 PM</option>
                                </select>
                            </div>
                        </div>

                        <div class="form-section">
                            <label class="status-label"><i class="fas fa-star-of-life"></i> Appointment Status</label>
                            <select name="status" class="select-control">
                                <option value="Pending" <%= "Pending".equalsIgnoreCase(appt.getStatus()) ? "selected" : ""%>>Pending</option>
                                <option value="Confirmed" <%= "Confirmed".equalsIgnoreCase(appt.getStatus()) ? "selected" : ""%>>Confirmed</option>
                                <option value="Scheduled" <%= "Scheduled".equalsIgnoreCase(appt.getStatus()) ? "selected" : ""%>>Scheduled</option>
                                <option value="Completed" <%= "Completed".equalsIgnoreCase(appt.getStatus()) ? "selected" : ""%>>Completed</option>
                                <option value="Cancelled" <%= "Cancelled".equalsIgnoreCase(appt.getStatus()) ? "selected" : ""%>>Cancelled</option>
                            </select>
                        </div>

                        <div class="form-section">
                            <label class="notes-label"><i class="fas fa-notes-medical"></i> Consultation Notes</label>
                            <input type="text" name="notes" value="<%= appt.getNotes() != null ? appt.getNotes() : ""%>" class="time-control" placeholder="Add diagnosis, treatment details or comments...">
                        </div>

                        <div class="form-actions-block">
                            <button type="submit" class="btn-submit-save"><i class="fas fa-save"></i> Save Changes</button>
                            <button type="button" class="btn-cancel-return" onclick="location.href = 'StaffController?view=appointments'">Cancel</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <script>
            const today = new Date();
            const yyyy = today.getFullYear();
            let mm = today.getMonth() + 1;
            let dd = today.getDate();

            if (mm < 10)
                mm = '0' + mm;
            if (dd < 10)
                dd = '0' + dd;

            const strictMinDate = yyyy + '-' + mm + '-' + dd;
            document.getElementById('appointmentDate').setAttribute('min', strictMinDate);
        </script>
    </body>
</html>