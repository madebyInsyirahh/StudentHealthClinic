<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.model.Appointment" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>My Appointments - Health Clinic</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <style>
            * {
                box-sizing: border-box;
                margin: 0;
                padding: 0;
                font-family: 'Inter', system-ui, -apple-system, sans-serif;
            }

            body {
                background-color: #edf2f9;
                min-height: 100vh;
                display: flex;
                flex-direction: column;
            }

            .apt-navbar {
                background-color: #ffffff;
                width: 100%;
                padding: 12px 60px;
                display: flex;
                justify-content: space-between;
                align-items: center;
                border-bottom: 1px solid #e5e7eb;
                box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
            }

            .apt-nav-logo {
                display: flex;
                align-items: center;
                gap: 12px;
                font-weight: 700;
                font-size: 18px;
                color: #4f46e5;
            }

            .apt-logo-container {
                width: 38px;
                height: 38px;
                display: flex;
                justify-content: center;
                align-items: center;
                overflow: hidden;
            }

            .apt-logo-img {
                width: 100%;
                height: 100%;
                object-fit: contain;
            }

            .apt-nav-links {
                display: flex;
                align-items: center;
                gap: 25px;
            }

            .apt-nav-item {
                text-decoration: none;
                font-size: 14px;
                font-weight: 500;
                color: #4b5563;
                transition: color 0.2s ease;
            }

            .apt-nav-item:hover {
                color: #111827;
            }

            .apt-active-pill {
                background-color: #4f46e5;
                color: #ffffff !important;
                padding: 8px 18px;
                border-radius: 20px;
                font-weight: 600;
            }

            /* Unread Notification Styles */
            .apt-badge-container {
                position: relative;
                display: inline-flex;
                align-items: center;
            }

            .apt-notification-dot {
                position: absolute;
                top: -2px;
                right: -10px;
                width: 8px;
                height: 8px;
                background-color: #ef4444; /* Clean Red Dot */
                border-radius: 50%;
                box-shadow: 0 0 0 2px #ffffff; /* Isolation padding */
            }

            .dashboard-container {
                flex: 1;
                width: 100%;
                max-width: 1200px;
                margin: 0 auto;
                padding: 40px 20px;
            }

            .header-action-row {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 35px;
            }

            .page-heading h1 {
                font-size: 32px;
                font-weight: 700;
                color: #4f46e5;
                margin-bottom: 6px;
            }

            .page-heading p {
                font-size: 14px;
                color: #6b7280;
            }

            .btn-book-new {
                display: inline-flex;
                align-items: center;
                gap: 8px;
                padding: 14px 24px;
                border-radius: 14px;
                font-size: 14px;
                font-weight: 600;
                color: #ffffff;
                text-decoration: none;
                background: linear-gradient(135deg, #2563eb 0%, #d946ef 100%);
                box-shadow: 0 4px 15px rgba(37, 99, 235, 0.2);
                transition: transform 0.15s ease, opacity 0.2s ease;
            }

            .btn-book-new:hover {
                opacity: 0.95;
                transform: translateY(-1px);
            }

            .appointment-card {
                background: #ffffff;
                border-radius: 24px;
                padding: 30px;
                margin-bottom: 25px;
                box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.02), 0 8px 10px -6px rgba(0, 0, 0, 0.02);
                border: 1px solid rgba(229, 231, 235, 0.5);
            }

            .card-top-row {
                display: flex;
                align-items: center;
                justify-content: space-between;
                margin-bottom: 24px;
            }

            .service-title-group {
                display: flex;
                align-items: center;
                gap: 14px;
            }

            .service-title-group h2 {
                font-size: 22px;
                font-weight: 700;
                color: #1f2937;
            }

            .status-badge {
                font-size: 12px;
                font-weight: 700;
                padding: 6px 14px;
                border-radius: 12px;
                display: inline-block;
            }

            .status-confirmed {
                background-color: #ecfdf5;
                color: #10b981;
            }
            .status-completed {
                background-color: #f3f4f6;
                color: #6b7280;
            }
            .status-pending {
                background-color: #fff7ed;
                color: #f97316;
            }
            .status-rescheduled {
                background-color: #eff6ff;
                color: #3b82f6;
            }
            .status-cancelled {
                background-color: #f3f4f6;
                color: #9ca3af;
            }

            .meta-grid-matrix {
                display: grid;
                grid-template-columns: repeat(5, 1fr);
                gap: 14px;
            }

            .meta-item-box {
                display: flex;
                align-items: center;
                gap: 12px;
                padding: 16px;
                border-radius: 16px;
            }

            .bg-blue {
                background-color: #f0fdfa;
            }
            .bg-purple {
                background-color: #faf5ff;
            }
            .bg-green {
                background-color: #f0fdf4;
            }
            .bg-orange {
                background-color: #fff7ed;
            }
            .bg-pink {
                background-color: #fdf2f8;
            }

            .icon-wrapper {
                font-size: 18px;
                width: 40px;
                height: 40px;
                display: flex;
                align-items: center;
                justify-content: center;
                border-radius: 12px;
            }

            .icon-blue {
                background-color: #ccfbf1;
                color: #0d9488;
            }
            .icon-purple {
                background-color: #f3e8ff;
                color: #9333ea;
            }
            .icon-green {
                background-color: #dcfce7;
                color: #16a34a;
            }
            .icon-orange {
                background-color: #ffedd5;
                color: #ea580c;
            }
            .icon-pink {
                background-color: #fce7f3;
                color: #db2777;
            }

            .meta-text-block label {
                font-size: 11px;
                font-weight: 600;
                color: #9ca3af;
                text-transform: uppercase;
                display: block;
                margin-bottom: 2px;
            }

            .meta-text-block p {
                font-size: 14px;
                font-weight: 600;
                color: #374151;
            }

            .action-buttons-group {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .btn-action {
                border: none;
                padding: 12px 24px;
                border-radius: 12px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                text-decoration: none;
                transition: opacity 0.2s ease, transform 0.1s ease;
                display: inline-block;
                text-align: center;
            }

            .btn-action:hover {
                opacity: 0.9;
            }
            .btn-action:active {
                transform: scale(0.98);
            }
            .btn-reschedule {
                background: linear-gradient(135deg, #3b82f6 0%, #a855f7 100%);
                color: #ffffff;
            }

            .btn-reschedule-disabled {
                background: #e5e7eb !important;
                color: #9ca3af !important;
                cursor: not-allowed;
                pointer-events: none;
                box-shadow: none;
            }

            .btn-cancel {
                background-color: #ff2a7a;
                color: #ffffff;
            }
            .notes-block {
                margin-top: 18px;
                padding-top: 14px;
                border-top: 1px dashed #e5e7eb;
                font-size: 13px;
                color: #6b7280;
            }

            .no-data-card {
                background-color: #ffffff;
                border-radius: 20px;
                padding: 40px;
                text-align: center;
                color: #6b7280;
                border: 1px dashed #d1d5db;
            }
        </style>
    </head>
    <body>
        <header class="apt-navbar">
            <div class="apt-nav-logo">
                <div class="apt-logo-container">
                    <img src="Images/LogoUMT.png" alt="UMT Logo" class="apt-logo-img">
                </div>
                <span>Student Health Clinic</span>
            </div>
            <nav class="apt-nav-links">
                <a href="StudentController?view=booking" class="apt-nav-item">Booking</a>
                <a href="StudentController?view=viewAppointment" class="apt-nav-item apt-active-pill">My Appointments</a>
                <a href="StudentController?view=messages" class="apt-nav-item apt-badge-container">
                    Notifications 
                    <%
                        Boolean hasUnread = (Boolean) request.getAttribute("hasUnread");
                        if (hasUnread != null && hasUnread) {
                    %>
                    <span class="apt-notification-dot"></span>
                    <% } %>
                </a>
                <a href="LogoutServlet" class="apt-nav-item" style="color: red;">Logout</a>
            </nav>
        </header>

        <div class="dashboard-container">
            <div class="header-action-row">
                <div class="page-heading">
                    <h1>My Appointments</h1>
                    <p>View and manage your scheduled visits</p>
                </div>
                <a href="StudentController?view=booking" class="btn-book-new">➕ Book New Appointment</a>
            </div>

            <%
                List<Appointment> list = (List<Appointment>) request.getAttribute("Appointments");
                if (list != null && !list.isEmpty()) {
                    for (Appointment a : list) {
                        String statusStyle = "status-pending";
                        if ("Confirmed".equalsIgnoreCase(a.getStatus())) {
                            statusStyle = "status-confirmed";
                        }
                        if ("Completed".equalsIgnoreCase(a.getStatus())) {
                            statusStyle = "status-completed";
                        }
                        if ("Rescheduled".equalsIgnoreCase(a.getStatus())) {
                            statusStyle = "status-rescheduled";
                        }
                        if ("Cancelled".equalsIgnoreCase(a.getStatus())) {
                            statusStyle = "status-cancelled";
                        }
            %>
            <div class="appointment-card">

                <div class="card-top-row">
                    <div class="service-title-group">
                        <h2><%= a.getService()%></h2>
                        <span class="status-badge <%= statusStyle%>"><%= a.getStatus()%></span>
                    </div>

                    <%-- Hide action group entirely if appointment is Completed or Cancelled --%>
                    <% if (!"Completed".equalsIgnoreCase(a.getStatus()) && !"Cancelled".equalsIgnoreCase(a.getStatus())) { %>
                    <div class="action-buttons-group">

                        <%-- Enforce limit constraint condition layer --%>
                        <% if (a.getRescheduleCount() < 1) {%>
                        <a href="StudentController?action=rescheduleForm&id=<%= a.getId()%>" class="btn-action btn-reschedule">Reschedule</a>
                        <% } else { %>
                        <a href="#" class="btn-action btn-reschedule-disabled" title="You have reached the maximum limit of 1 reschedule for this appointment.">Rescheduled Once</a>
                        <% }%>

                        <a href="StudentController?action=cancelAppointment&id=<%= a.getId()%>" class="btn-action btn-cancel" onclick="return confirm('Are you sure you want to cancel this appointment?');">Cancel</a>
                    </div>
                    <% }%>
                </div>

                <div class="meta-grid-matrix">
                    <div class="meta-item-box bg-blue">
                        <div class="icon-wrapper icon-blue">🆔</div>
                        <div class="meta-text-block">
                            <label>Appointment ID</label>
                            <p>#<%= a.getId()%></p>
                        </div>
                    </div>
                    <div class="meta-item-box bg-purple">
                        <div class="icon-wrapper icon-purple">🩺</div>
                        <div class="meta-text-block">
                            <label>Assigned Staff</label>
                            <p><%= a.getDoctorName()%></p>
                        </div>
                    </div>
                    <div class="meta-item-box bg-green">
                        <div class="icon-wrapper icon-green">📅</div>
                        <div class="meta-text-block">
                            <label>Date</label>
                            <p><%= a.getDate()%></p>
                        </div>
                    </div>
                    <div class="meta-item-box bg-orange">
                        <div class="icon-wrapper icon-orange">🕒</div>
                        <div class="meta-text-block">
                            <label>Time Block</label>
                            <p><%= a.getTime()%></p>
                        </div>
                    </div>
                    <div class="meta-item-box bg-pink">
                        <div class="icon-wrapper icon-pink">📍</div>
                        <div class="meta-text-block">
                            <label>Location</label>
                            <p><%= (a.getLocation() != null && !a.getLocation().trim().isEmpty()) ? a.getLocation() : "TBD"%></p>
                        </div>
                    </div>
                </div>

                <% if (a.getNotes() != null && !a.getNotes().trim().isEmpty()) {%>
                <div class="notes-block">
                    <strong>Student Notes:</strong> <%= a.getNotes()%>
                </div>
                <% } %>
            </div>
            <%
                }
            } else {
            %>
            <div class="no-data-card">
                <p>No appointments found in your medical log file history.</p>
            </div>
            <% }%>
        </div>
    </body>
</html>