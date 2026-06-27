<%@ page import="java.util.List, com.model.Appointment, com.model.User, java.sql.Connection, java.sql.PreparedStatement, java.sql.ResultSet, java.time.LocalDate, java.time.YearMonth, java.time.format.DateTimeFormatter" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Student Health Clinic - Doctor Portal</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
        <style>
            :root {
                --doctor-purple: #7c3aed;
                --doctor-purple-hover: #6d28d9;
                --doctor-purple-light: #f5f3ff;
                --bg-primary: #f8fafc;
                --text-main: #1e293b;
                --text-muted: #64748b;
                --border-color: #e2e8f0;
                --shadow-sm: 0 1px 3px rgba(0,0,0,0.05);

                /* Status Badge Colors */
                --status-confirmed-bg: #ecfdf5;
                --status-confirmed-text: #10b981;
                --status-scheduled-bg: #fef3c7;
                --status-scheduled-text: #d97706;
                --status-pending-bg: #fff7ed;
                --status-pending-text: #ea580c;
            }

            * {
                box-sizing: border-box;
                margin: 0;
                padding: 0;
                font-family: 'Inter', sans-serif;
            }

            body {
                background: var(--bg-primary);
                color: var(--text-main);
                min-height: 100vh;
            }

            /* UNIFIED TOP NAVIGATION */
            nav {
                display: flex;
                justify-content: space-between;
                align-items: center;
                padding: 0 5%;
                height: 72px;
                background: #ffffff;
                border-bottom: 1px solid var(--border-color);
                position: sticky;
                top: 0;
                z-index: 1000;
            }

            .nav-brand-container {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .nav-logo-frame img {
                height: 32px;
                width: auto;
            }

            .nav-brand-title {
                font-size: 18px;
                font-weight: 700;
                color: var(--text-main);
            }

            .nav-links {
                display: flex;
                align-items: center;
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
            }

            .nav-links a:hover {
                color: var(--doctor-purple);
                background: var(--doctor-purple-light);
            }

            .nav-links a.active {
                color: var(--doctor-purple) !important;
                background: var(--doctor-purple-light);
                font-weight: 600 !important;
                border-bottom: 2px solid var(--doctor-purple);
                border-radius: 0;
            }

            .logout-link {
                color: #ef4444 !important;
                margin-left: 12px;
            }

            /* PAGE CONTENT STRUCTURE */
            .container {
                max-width: 1200px;
                margin: 40px auto;
                padding: 0 24px;
            }

            /* PROFILE HEADER */
            .profile-header {
                display: flex;
                justify-content: space-between;
                align-items: flex-start;
                margin-bottom: 32px;
            }

            .doctor-info h1 {
                font-size: 22px;
                font-weight: 700;
                color: #000000;
                margin-bottom: 4px;
            }

            .doctor-info p {
                font-size: 14px;
                color: var(--text-muted);
            }

            .date-display {
                text-align: right;
            }

            .date-label {
                font-size: 11px;
                color: var(--text-muted);
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }

            .date-value {
                font-size: 16px;
                font-weight: 600;
                color: var(--text-main);
                margin-top: 2px;
            }

            /* METRICS ROW PANELS */
            .metrics-row {
                display: grid;
                grid-template-columns: repeat(3, 1fr);
                gap: 24px;
                margin-bottom: 32px;
            }

            .metric-card {
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                padding: 24px;
                box-shadow: var(--shadow-sm);
            }

            .metric-title {
                font-size: 14px;
                color: #64748b;
                font-weight: 500;
                margin-bottom: 8px;
            }

            .metric-value {
                font-size: 48px;
                font-weight: 400;
                color: #000000;
                line-height: 1;
            }

            /* SECTION CARD CONTAINER */
            .section-card {
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                box-shadow: var(--shadow-sm);
                overflow: hidden;
            }

            .section-header {
                padding: 24px;
                border-bottom: 1px solid var(--border-color);
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            .section-title {
                font-size: 18px;
                font-weight: 600;
                color: #000000;
            }

            .view-calendar-btn {
                background: #ffffff;
                border: 1px solid var(--border-color);
                padding: 8px 16px;
                border-radius: 6px;
                font-size: 14px;
                font-weight: 500;
                color: var(--text-main);
                text-decoration: none;
                cursor: pointer;
                transition: background 0.2s;
            }

            .view-calendar-btn:hover {
                background: #fafafa;
            }

            /* TABLE STYLING */
            table {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
                table-layout: fixed;
            }

            th {
                padding: 16px 20px;
                background: #fafafa;
                color: var(--text-main);
                font-size: 13px;
                font-weight: 700;
                border-bottom: 1px solid var(--border-color);
            }

            td {
                padding: 18px 20px;
                border-bottom: 1px solid var(--border-color);
                font-size: 14px;
                color: var(--text-main);
                vertical-align: middle;
                word-wrap: break-word;
            }

            /* FIXED: RecALIBRATED column percentage values to ensure full Actions visibility */
            .col-time   {
                width: 12%;
                min-width: 105px;
            }
            .col-id     {
                width: 10%;
                min-width: 85px;
            }
            .col-name   {
                width: 22%;
                min-width: 160px;
            }
            .col-srv    {
                width: 17%;
                min-width: 130px;
            }
            .col-notes  {
                width: 18%;
                min-width: 140px;
            }
            .col-badge  {
                width: 11%;
                min-width: 95px;
            }
            .col-action {
                width: 10%;
                min-width: 85px;
            }

            tr:last-child td {
                border-bottom: none;
            }

            .time-text {
                font-weight: 600;
            }
            .student-id {
                color: var(--text-muted);
            }

            .status-badge {
                display: inline-flex;
                align-items: center;
                padding: 4px 12px;
                border-radius: 50px;
                font-size: 12px;
                font-weight: 600;
                white-space: nowrap;
            }

            .status-confirmed {
                background: var(--status-confirmed-bg);
                color: var(--status-confirmed-text);
            }
            .status-scheduled {
                background: var(--status-scheduled-bg);
                color: var(--status-scheduled-text);
            }
            .status-pending {
                background: var(--status-pending-bg);
                color: var(--status-pending-text);
            }

            .action-link-btn {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 36px;
                height: 36px;
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 8px;
                color: var(--doctor-purple);
                text-decoration: none;
                transition: background-color 0.2s;
            }

            .action-link-btn:hover {
                background-color: var(--doctor-purple-light);
            }

            /* EMPTY DATA STATE STYLING */
            .empty-state-container {
                padding: 100px 24px;
                text-align: center;
                color: #64748b;
                font-size: 15px;
                font-weight: 400;
                background: #ffffff;
            }

            /* WEEKLY CALENDAR MODAL DESIGN STYLE RULES */
            .calendar-modal-backdrop {
                display: none;
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background-color: rgba(15, 23, 42, 0.4);
                backdrop-filter: blur(4px);
                z-index: 2000;
                justify-content: center;
                align-items: center;
            }

            .calendar-modal-box {
                background-color: #ffffff;
                width: 95%;
                max-width: 1250px;
                height: 90vh;
                border-radius: 16px;
                box-shadow: 0 20px 25px -5px rgba(0,0,0,0.1);
                display: flex;
                flex-direction: column;
                overflow: hidden;
                border: 1px solid var(--border-color);
            }

            .calendar-modal-header {
                padding: 16px 28px;
                background-color: #ffffff;
                border-bottom: 1px solid var(--border-color);
                display: flex;
                justify-content: space-between;
                align-items: center;
                gap: 16px;
            }

            .calendar-modal-title {
                font-size: 18px;
                font-weight: 700;
                color: #0f172a;
                display: flex;
                align-items: center;
                gap: 10px;
                white-space: nowrap;
            }

            .calendar-navigation-panel {
                display: flex;
                align-items: center;
                gap: 20px;
            }

            .step-navigation-container {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .step-arrow-btn {
                background: #ffffff;
                border: 1px solid var(--border-color);
                width: 34px;
                height: 34px;
                border-radius: 8px;
                color: #475569;
                cursor: pointer;
                display: flex;
                align-items: center;
                justify-content: center;
                transition: all 0.2s;
            }
            .step-arrow-btn:hover {
                background-color: #f8fafc;
                border-color: #cbd5e1;
                color: #0f172a;
            }

            .timeline-range-label {
                font-size: 14px;
                font-weight: 600;
                color: #1e293b;
                min-width: 180px;
                text-align: center;
            }

            .quick-jump-selectors {
                display: flex;
                align-items: center;
                gap: 6px;
                background: #f1f5f9;
                padding: 4px;
                border-radius: 10px;
            }

            .jump-select-input {
                padding: 6px 12px;
                font-size: 13px;
                font-weight: 600;
                color: #334155;
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 6px;
                outline: none;
                cursor: pointer;
            }
            .jump-select-input:focus {
                border-color: var(--doctor-purple);
            }

            .calendar-close-btn {
                background: none;
                border: none;
                font-size: 18px;
                color: var(--text-muted);
                cursor: pointer;
                padding: 6px;
                border-radius: 8px;
            }
            .calendar-close-btn:hover {
                background-color: #f1f5f9;
                color: #0f172a;
            }

            .calendar-modal-body-scroll {
                flex: 1;
                overflow-y: auto;
                padding: 24px;
                background-color: #f8fafc;
            }

            .calendar-view-grid {
                display: grid;
                grid-template-columns: 100px repeat(5, 1fr);
                background-color: #ffffff;
                border-radius: 12px;
                border: 1px solid var(--border-color);
                overflow: hidden;
                box-shadow: var(--shadow-sm);
            }

            .calendar-grid-header-cell {
                padding: 14px;
                background-color: #ffffff;
                font-size: 13px;
                font-weight: 700;
                color: #1e293b;
                text-align: center;
                border-bottom: 2px solid var(--border-color);
                border-right: 1px solid var(--border-color);
            }
            .calendar-grid-header-cell:last-child {
                border-right: none;
            }
            .calendar-grid-header-cell span {
                display: block;
                font-size: 11px;
                color: var(--text-muted);
                font-weight: 500;
                margin-top: 2px;
            }

            .calendar-time-axis-label {
                padding: 16px 12px;
                font-size: 12px;
                font-weight: 600;
                color: #475569;
                text-align: center;
                background-color: #ffffff;
                border-bottom: 1px solid #f1f5f9;
                border-right: 1px solid var(--border-color);
                display: flex;
                align-items: center;
                justify-content: center;
            }

            .calendar-grid-day-slot-cell {
                background-color: #ffffff;
                border-bottom: 1px solid #f1f5f9;
                border-right: 1px solid var(--border-color);
                min-height: 85px;
                padding: 6px;
                position: relative;
                display: flex;
                flex-direction: column;
                gap: 4px;
            }
            .calendar-grid-day-slot-cell:last-child {
                border-right: none;
            }

            .calendar-appointment-card {
                background-color: #f5f3ff;
                border-left: 4px solid #7c3aed;
                border-radius: 6px;
                padding: 6px 8px;
                font-size: 11px;
                box-shadow: 0 1px 2px rgba(0,0,0,0.05);
                display: flex;
                flex-direction: column;
                gap: 2px;
            }
            .calendar-appointment-card .appt-student {
                font-weight: 700;
                color: #4c1d95;
            }
            .calendar-appointment-card .appt-name {
                font-weight: 600;
                color: #1e293b;
                white-space: nowrap;
                overflow: hidden;
                text-overflow: ellipsis;
            }
            .calendar-appointment-card .appt-service {
                color: #6d28d9;
                font-weight: 500;
                white-space: nowrap;
                overflow: hidden;
                text-overflow: ellipsis;
            }
            .calendar-appointment-card .appt-status-dot {
                font-size: 10px;
                font-weight: 600;
                text-transform: uppercase;
                padding: 1px 4px;
                border-radius: 4px;
                width: max-content;
                margin-top: 2px;
            }
            .dot-confirmed {
                background-color: #ecfdf5;
                color: #10b981;
            }
            .dot-pending {
                background-color: #fff7ed;
                color: #ea580c;
            }
            .dot-scheduled {
                background-color: #fef3c7;
                color: #d97706;
            }
        </style>
    </head>
    <body>
        <%
            User currentUser = (User) session.getAttribute("user");
            String displayDoctorName = (currentUser != null && currentUser.getFullName() != null) ? currentUser.getFullName() : "Dr. Sarah Johnson";

            java.time.format.DateTimeFormatter dtf = java.time.format.DateTimeFormatter.ofPattern("MMMM dd, yyyy");
            String todayFormattedStr = java.time.LocalDate.now().format(dtf);

            // Fetch dynamic URL query parameters directly from local page requests 
            String baseDateParam = request.getParameter("calBaseDate");
            LocalDate parsedBaseDate = LocalDate.now();

            if (baseDateParam != null && !baseDateParam.trim().isEmpty()) {
                try {
                    parsedBaseDate = LocalDate.parse(baseDateParam.trim());
                } catch (Exception e) {
                    parsedBaseDate = LocalDate.now();
                }
            }

            int countTodayTotal = 0;
            int countPendingReviews = 0;
            int countCompletedActions = 0;

            List<Appointment> appts = (List<Appointment>) request.getAttribute("doctorAppointmentsList");
            if (appts != null) {
                countTodayTotal = appts.size();
                for (Appointment a : appts) {
                    if (a.getStatus() != null) {
                        if ("Pending".equalsIgnoreCase(a.getStatus())) {
                            countPendingReviews++;
                        } else if ("Completed".equalsIgnoreCase(a.getStatus())) {
                            countCompletedActions++;
                        }
                    }
                }
            }
        %>

        <nav>
            <div class="nav-brand-container">
                <div class="nav-logo-frame"><img src="Images/LogoUMT.png" alt="UMT Clinic Logo"></div>
                <span class="nav-brand-title">Doctor Portal</span>
            </div>
            <div class="nav-links">
                <a href="DoctorController?view=appointments" class="active">My Schedule</a>
                <a href="DoctorController?view=records">Patient Records</a>
                <a href="DoctorController?view=prescriptions">Prescriptions</a>
                <a href="DoctorController?view=messages">Messages</a>
                <a href="LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>

        <div class="container">
            <div class="profile-header">
                <div class="doctor-info">
                    <h1><%= displayDoctorName%></h1>
                    <p>General Medicine Specialty Node</p>
                </div>
                <div class="date-display">
                    <div class="date-label">Today's Date</div>
                    <div class="date-value"><%= todayFormattedStr%></div>
                </div>
            </div>

            <div class="metrics-row">
                <div class="metric-card">
                    <div class="metric-title">Total Patients</div>
                    <div class="metric-value"><%= countTodayTotal%></div>
                </div>
                <div class="metric-card">
                    <div class="metric-title">Pending Reviews</div>
                    <div class="metric-value"><%= countPendingReviews%></div>
                </div>
                <div class="metric-card">
                    <div class="metric-title">Completed Cases</div>
                    <div class="metric-value"><%= countCompletedActions%></div>
                </div>
            </div>

            <div class="section-card">
                <div class="section-header">
                    <div class="section-title">My Appointments</div>
                    <button class="view-calendar-btn" onclick="openCalendarModal()">View Calendar</button>
                </div>

                <% if (appts != null && !appts.isEmpty()) { %>
                <table>
                    <thead>
                        <tr>
                            <th class="col-time">Time Slot</th>
                            <th class="col-id">Student ID</th>
                            <th class="col-name">Patient Name</th>
                            <th class="col-srv">Service Type</th>
                            <th class="col-notes">Reason / Medical Notes</th>
                            <th class="col-badge">Status Badge</th>
                            <th class="col-action">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            for (Appointment a : appts) {
                                String statusCls = "status-pending";
                                if ("Confirmed".equalsIgnoreCase(a.getStatus())) {
                                    statusCls = "status-confirmed";
                                } else if ("Scheduled".equalsIgnoreCase(a.getStatus())) {
                                    statusCls = "status-scheduled";
                                } else if ("Completed".equalsIgnoreCase(a.getStatus())) {
                                    statusCls = "status-confirmed";
                                }
                        %>
                        <tr>
                            <td class="time-text"><%= a.getTime()%></td>
                            <td class="student-id"><strong><%= a.getStudentId()%></strong></td>
                            <td><span style="font-weight: 500;"><%= a.getStudentName() != null ? a.getStudentName() : "N/A"%></span></td>
                            <td><strong><%= a.getService()%></strong></td>
                            <td><%= a.getNotes() != null ? a.getNotes() : "No diagnostic clinical remarks compiled."%></td>
                            <td><span class="status-badge <%= statusCls%>"><%= a.getStatus()%></span></td>
                            <td>
                                <a href="DoctorController?action=viewPatient&id=<%= a.getStudentId()%>" class="action-link-btn" title="View Patient Dossier File">
                                    <i class="fas fa-user-md"></i>
                                </a>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
                <% } else { %>
                <div class="empty-state-container">
                    <i class="far fa-calendar-times" style="font-size: 28px; display: block; margin-bottom: 12px; color: var(--text-muted);"></i>
                    No clinical patient appointments scheduled on the server ledger for today.
                </div>
                <% }%>
            </div>
        </div>

        <div id="calendarModalOverlay" class="calendar-modal-backdrop" onclick="closeCalendarModalOnBackdrop(event)">
            <div class="calendar-modal-box">
                <div class="calendar-modal-header">
                    <div class="calendar-modal-title">
                        <i class="far fa-calendar-alt" style="color: var(--doctor-purple);"></i>
                        <span>Weekly Calendar Matrix</span>
                    </div>

                    <div class="calendar-navigation-panel">
                        <div class="step-navigation-container">
                            <button class="step-arrow-btn" onclick="navigateCalendarWeeks(-1)" title="Previous Week">
                                <i class="fas fa-chevron-left"></i>
                            </button>

                            <%
                                LocalDate loopDate = parsedBaseDate;
                                while (loopDate.getDayOfWeek() != java.time.DayOfWeek.SUNDAY) {
                                    loopDate = loopDate.minusDays(1);
                                }
                                LocalDate weekEndDate = loopDate.plusDays(4);

                                DateTimeFormatter labelFmt = DateTimeFormatter.ofPattern("MMMM dd");
                                String weekRangeLabelText = "Week of " + loopDate.format(labelFmt) + " - " + weekEndDate.format(labelFmt);
                            %>
                            <span class="timeline-range-label"><%= weekRangeLabelText%></span>

                            <button class="step-arrow-btn" onclick="navigateCalendarWeeks(1)" title="Next Week">
                                <i class="fas fa-chevron-right"></i>
                            </button>
                        </div>

                        <div class="quick-jump-selectors">
                            <select id="calJumpMonth" class="jump-select-input" onchange="jumpToCustomTimeline()">
                                <%
                                    String[] monthsNames = {"January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"};
                                    int activeMonthVal = parsedBaseDate.getMonthValue();
                                    for (int m = 1; m <= 12; m++) {
                                %>
                                <option value="<%= m%>" <%= m == activeMonthVal ? "selected" : ""%>><%= monthsNames[m - 1]%></option>
                                <% } %>
                            </select>

                            <select id="calJumpYear" class="jump-select-input" onchange="jumpToCustomTimeline()">
                                <%
                                    int currentYear = LocalDate.now().getYear();
                                    int activeYearVal = parsedBaseDate.getYear();
                                    for (int y = currentYear - 2; y <= currentYear + 2; y++) {
                                %>
                                <option value="<%= y%>" <%= y == activeYearVal ? "selected" : ""%>><%= y%></option>
                                <% } %>
                            </select>
                        </div>
                    </div>

                    <button class="calendar-close-btn" onclick="closeCalendarModal()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>

                <div class="calendar-modal-body-scroll">
                    <div class="calendar-view-grid">
                        <%
                            String[] calendarDatesArr = new String[5];
                            String[] headerLabelsArr = new String[5];
                            DateTimeFormatter queryDbFormat = DateTimeFormatter.ofPattern("yyyy-MM-dd");
                            DateTimeFormatter dayDisplayFormat = DateTimeFormatter.ofPattern("dd/MM");

                            for (int i = 0; i < 5; i++) {
                                calendarDatesArr[i] = loopDate.plusDays(i).format(queryDbFormat);
                                headerLabelsArr[i] = loopDate.plusDays(i).format(dayDisplayFormat);
                            }
                        %>

                        <div class="calendar-grid-header-cell">Time</div>
                        <div class="calendar-grid-header-cell">Sunday <span><%= headerLabelsArr[0]%></span></div>
                        <div class="calendar-grid-header-cell">Monday <span><%= headerLabelsArr[1]%></span></div>
                        <div class="calendar-grid-header-cell">Tuesday <span><%= headerLabelsArr[2]%></span></div>
                        <div class="calendar-grid-header-cell">Wednesday <span><%= headerLabelsArr[3]%></span></div>
                        <div class="calendar-grid-header-cell">Thursday <span><%= headerLabelsArr[4]%></span></div>

                        <%
                            String[] timeSlotsArr = {
                                "09:00 AM", "09:30 AM", "10:00 AM", "10:30 AM", "11:00 AM", "11:30 AM",
                                "12:00 PM", "12:30 PM", "02:00 PM", "02:30 PM", "03:00 PM", "03:30 PM", "04:00 PM", "04:30 PM"
                            };

                            for (String slotTime : timeSlotsArr) {
                        %>
                        <div class="calendar-time-axis-label"><%= slotTime%></div>

                        <%
                            for (int d = 0; d < 5; d++) {
                                String targetColDate = calendarDatesArr[d];
                        %>
                        <div class="calendar-grid-day-slot-cell">
                            <%
                                // SAFE INTERNALLY MANAGED DATA LAYER: Queries connection explicitly right from page instance variables
                                String calSql = "SELECT a.UserID, u.FullName, a.Service, a.Status, a.AppTime "
                                        + "FROM appointments a "
                                        + "LEFT JOIN users u ON a.UserID = u.UserID "
                                        + "WHERE a.DoctorName = ? AND a.AppDate = ? AND (a.AppTime = ? OR a.AppTime = ?)";

                                try (Connection conn = com.dao.DBConnection.getConnection(); PreparedStatement psCal = conn.prepareStatement(calSql)) {

                                    String normalizedSlotTime = slotTime.trim().toUpperCase();
                                    String altSlotTime = normalizedSlotTime.startsWith("0") ? normalizedSlotTime.substring(1) : "0" + normalizedSlotTime;

                                    psCal.setString(1, displayDoctorName);
                                    psCal.setString(2, targetColDate);
                                    psCal.setString(3, normalizedSlotTime);
                                    psCal.setString(4, altSlotTime);

                                    try (ResultSet rsCal = psCal.executeQuery()) {
                                        while (rsCal.next()) {
                                            String studentId = rsCal.getString("UserID");
                                            String studentName = rsCal.getString("FullName");
                                            String serviceType = rsCal.getString("Service");
                                            String statusStr = rsCal.getString("Status");

                                            if ("Cancelled".equalsIgnoreCase(statusStr)) {
                                                continue;
                                            }

                                            String dotCls = "dot-confirmed";
                                            if ("Pending".equalsIgnoreCase(statusStr)) {
                                                dotCls = "dot-pending";
                                            } else if ("Scheduled".equalsIgnoreCase(statusStr)) {
                                                dotCls = "dot-scheduled";
                                            }
                            %>
                            <div class="calendar-appointment-card" title="Patient Name: <%= studentName%>">
                                <span class="appt-student"><i class="fas fa-user"></i> <%= studentId%></span>
                                <span class="appt-name"><%= studentName != null ? studentName : "N/A"%></span>
                                <span class="appt-service"><%= serviceType%></span>
                                <span class="appt-status-dot <%= dotCls%>"><%= statusStr%></span>
                            </div>
                            <%
                                        }
                                    }
                                } catch (Exception ex) {
                                    // Fail-safe block
                                }
                            %>
                        </div>
                        <%  } %>
                        <% }%>
                    </div>
                </div>
            </div>
        </div>

        <script>
            let currentAnchorDateStr = "<%= parsedBaseDate.toString()%>";

            window.addEventListener('DOMContentLoaded', () => {
                const urlParams = new URLSearchParams(window.location.search);
                if (urlParams.has('calBaseDate')) {
                    openCalendarModal();
                }
            });

            function navigateCalendarWeeks(weekOffsetAmount) {
                let trackingDate = new Date(currentAnchorDateStr);
                trackingDate.setDate(trackingDate.getDate() + (weekOffsetAmount * 7));
                reloadWithTargetDate(trackingDate);
            }

            function jumpToCustomTimeline() {
                const selectedMonth = parseInt(document.getElementById("calJumpMonth").value, 10);
                const selectedYear = parseInt(document.getElementById("calJumpYear").value, 10);

                let targetDate = new Date(selectedYear, selectedMonth - 1, 1);
                reloadWithTargetDate(targetDate);
            }

            // Fixed redirection link to point directly back onto your customized page parameter routing structure
            function reloadWithTargetDate(dateObj) {
                let year = dateObj.getFullYear();
                let month = String(dateObj.getMonth() + 1).padStart(2, '0');
                let day = String(dateObj.getDate()).padStart(2, '0');

                let formattedIsoStr = `${year}-${month}-${day}`;

                        window.location.href = "DoctorController?view=appointments&calBaseDate=" + formattedIsoStr;
                    }

                    function openCalendarModal() {
                        document.getElementById('calendarModalOverlay').style.display = 'flex';
                        document.body.style.overflow = 'hidden';
                    }

                    // Fixed body layout scroll parameters trigger on close event toggle
                    function closeCalendarModal() {
                        document.getElementById('calendarModalOverlay').style.display = 'none';
                        document.body.style.overflow = '';
                    }

                    function closeCalendarModalOnBackdrop(event) {
                        if (event.target === document.getElementById('calendarModalOverlay')) {
                            closeCalendarModal();
                        }
                    }
        </script>
    </body>
</html>