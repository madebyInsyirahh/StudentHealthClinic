<%@ page import="java.util.List, com.model.Patient, com.model.Appointment, com.model.User" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    HttpSession currentSession = request.getSession(false);
    if (currentSession == null || currentSession.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    User user = (User) currentSession.getAttribute("user");
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Student Folder View - Doctor Portal</title>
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
                --shadow-sm: 0 4px 6px -1px rgba(0,0,0,0.05);
                --shadow-card: 0 10px 25px -5px rgba(0,0,0,0.05);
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
                display: flex;
                flex-direction: column;
            }

            /* NAV STYLES - DOCTOR PURPLE THEME */
            nav {
                display: flex;
                justify-content: space-between;
                align-items: center;
                padding: 0 5%;
                height: 72px;
                background: #ffffff;
                border-bottom: 1px solid var(--border-color);
                box-shadow: 0 1px 3px rgba(0,0,0,0.05);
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
            .nav-brand-title {
                font-size: 18px;
                font-weight: 700;
                color: var(--text-main);
            }
            .nav-logo-frame {
                height: 40px;
                width: 40px;
                display: flex;
                align-items: center;
            }
            .nav-logo-frame img {
                height: 32px;
                width: auto;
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
                transition: all 0.2s;
            }
            .nav-links a:hover {
                color: var(--doctor-purple);
                background: var(--doctor-purple-light);
            }
            .active {
                color: var(--doctor-purple) !important;
                background: var(--doctor-purple-light);
                font-weight: 600 !important;
            }
            .logout-link {
                color: #ef4444 !important;
                margin-left: 12px;
                font-weight: 500;
                font-size: 14px;
                text-decoration: none;
            }

            /* CONTENT FLOW STYLE */
            .page-content-wrapper {
                flex: 1;
                width: 100%;
                margin-top: 72px;
                padding: 40px 0;
                display: flex;
                justify-content: center;
            }
            .container {
                max-width: 900px;
                width: 100%;
                padding: 0 20px;
                display: flex;
                flex-direction: column;
                gap: 24px;
            }
            .back-nav-link {
                text-decoration: none;
                color: var(--text-muted);
                font-size: 14px;
                font-weight: 500;
                display: inline-flex;
                align-items: center;
                gap: 6px;
                margin-bottom: 4px;
                transition: color 0.2s;
            }
            .back-nav-link:hover {
                color: var(--text-main);
            }

            /* PROFILE METRICS DOSSIER CARD */
            .profile-dossier-card {
                background: #ffffff;
                border-radius: 20px;
                border: 1px solid var(--border-color);
                box-shadow: var(--shadow-card);
                padding: 32px;
                display: flex;
                flex-direction: column;
                gap: 24px;
                position: relative;
            }
            .profile-meta-row {
                display: flex;
                justify-content: space-between;
                align-items: flex-start;
            }
            .user-identity-block {
                display: flex;
                align-items: center;
                gap: 20px;
            }

            .avatar-image-frame {
                height: 72px;
                width: 72px;
                border-radius: 16px;
                background: #f1f5f9;
                border: 1px solid var(--border-color);
                display: flex;
                align-items: center;
                justify-content: center;
                overflow: hidden;
                box-shadow: var(--shadow-sm);
            }
            .avatar-image-frame i {
                font-size: 32px;
                color: #94a3b8;
            }

            .meta-text h2 {
                font-size: 24px;
                font-weight: 700;
                color: var(--text-main);
                margin-bottom: 4px;
                letter-spacing: -0.02em;
            }
            .meta-text p {
                font-size: 14px;
                color: var(--text-muted);
                margin-bottom: 8px;
            }
            .badge-count {
                display: inline-flex;
                background: #e0f2fe;
                color: #0369a1;
                padding: 4px 12px;
                border-radius: 20px;
                font-size: 12px;
                font-weight: 600;
            }

            .contact-grid-metrics {
                display: grid;
                grid-template-columns: repeat(3, 1fr);
                gap: 16px;
            }
            .metric-item-card {
                border: 1px solid var(--border-color);
                border-radius: 12px;
                padding: 16px;
                display: flex;
                align-items: center;
                gap: 12px;
                min-width: 0;
                background: #fff;
                box-shadow: var(--shadow-sm);
            }
            .metric-icon-wrap {
                height: 40px;
                width: 40px;
                border-radius: 8px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 16px;
                flex-shrink: 0;
            }
            .metric-icon-wrap.email {
                background: #eff6ff;
                color: #3b82f6;
            }
            .metric-icon-wrap.phone {
                background: #faf5ff;
                color: #a855f7;
            }
            .metric-icon-wrap.visit {
                background: #fff7ed;
                color: #f97316;
            }

            .metric-label-layout {
                display: flex;
                flex-direction: column;
                gap: 2px;
                overflow: hidden;
            }
            .metric-label-layout span {
                font-size: 11px;
                font-weight: 600;
                color: var(--text-muted);
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }
            .metric-label-layout p {
                font-size: 13px;
                font-weight: 500;
                color: var(--text-main);
                text-overflow: ellipsis;
                overflow: hidden;
                white-space: nowrap;
            }

            .section-header-row {
                display: flex;
                align-items: center;
                gap: 10px;
                font-size: 18px;
                font-weight: 700;
                margin-top: 12px;
            }
            .section-header-row i {
                color: var(--doctor-purple);
            }

            /* TIMELINE CONTAINER PATTERN */
            .timeline-container-flow {
                display: flex;
                flex-direction: column;
                gap: 16px;
            }
            .timeline-card-entry {
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 16px;
                padding: 24px;
                box-shadow: 0 2px 4px rgba(0,0,0,0.02);
                display: flex;
                flex-direction: column;
                gap: 14px;
            }
            .timeline-meta-bar {
                display: flex;
                align-items: center;
                justify-content: space-between;
            }
            .time-badge-group {
                display: flex;
                align-items: center;
                gap: 10px;
            }
            .date-stamp {
                background: var(--doctor-purple);
                color: #fff;
                padding: 4px 12px;
                border-radius: 6px;
                font-size: 12px;
                font-weight: 600;
            }
            .time-stamp {
                color: var(--text-muted);
                font-size: 13px;
                font-weight: 500;
                display: flex;
                align-items: center;
                gap: 4px;
            }

            .status-pill {
                padding: 4px 12px;
                border-radius: 20px;
                font-size: 12px;
                font-weight: 600;
                text-transform: capitalize;
            }
            .status-pill.completed {
                background: #dcfce7;
                color: #15803d;
            }
            .status-pill.confirmed {
                background: #dbeafe;
                color: #1d4ed8;
            }
            .status-pill.pending {
                background: #fef9c3;
                color: #a16207;
            }
            .status-pill.scheduled {
                background: #e0f2fe;
                color: #0369a1;
            }
            .status-pill.cancelled {
                background: #fee2e2;
                color: #b91c1c;
            }

            .clinical-title-info h3 {
                font-size: 16px;
                font-weight: 700;
                color: var(--text-main);
                margin-bottom: 4px;
            }
            .clinical-title-info p {
                font-size: 13px;
                color: var(--text-muted);
                display: flex;
                align-items: center;
                gap: 6px;
            }

            .clinical-notes-block {
                background: #f8fafc;
                border: 1px solid var(--border-color);
                border-radius: 8px;
                padding: 14px 16px;
                font-size: 13px;
                line-height: 1.5;
                color: #334155;
            }
            .clinical-notes-block strong {
                color: var(--text-muted);
                font-size: 11px;
                text-transform: uppercase;
                display: block;
                margin-bottom: 4px;
                letter-spacing: 0.05em;
            }
        </style>
    </head>
    <body>

        <nav>
            <div class="nav-brand-container">
                <div class="nav-logo-frame"><img src="Images/LogoUMT.png" alt="UMT Logo"></div>
                <span class="nav-brand-title">Doctor Portal</span>
            </div>
            <div class="nav-links">
                <a href="DoctorController?view=appointments">My Schedule</a>
                <a href="DoctorController?view=records" class="active">Patient Records</a>
                <a href="DoctorController?view=prescriptions">Prescriptions</a>
                <a href="DoctorController?view=messages">Messages</a>
                <a href="LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>

        <div class="page-content-wrapper">
            <div class="container">

                <a href="DoctorController?view=records" class="back-nav-link"><i class="fas fa-arrow-left"></i> Back to Patient Directory</a>

                <%
                    Patient p = (Patient) request.getAttribute("patient");
                    List<Appointment> visits = (List<Appointment>) request.getAttribute("visitHistory");
                    int totalVisits = (request.getAttribute("totalVisVisits") != null) ? (Integer) request.getAttribute("totalVisVisits") : 0;

                    if (p != null) {
                        String rawContact = p.getContact() != null ? p.getContact() : "";
                        String emailStr = "";
                        String phoneStr = "";

                        if (rawContact.contains("<br>")) {
                            String[] sp = rawContact.split("<br>", 2);
                            emailStr = sp[0].trim();
                            phoneStr = sp[1].trim();
                        } else {
                            emailStr = rawContact.trim();
                            phoneStr = "";
                        }
                %>
                <div class="profile-dossier-card">
                    <div class="profile-meta-row">
                        <div class="user-identity-block">
                            <div class="avatar-image-frame">
                                <i class="fas fa-user"></i>
                            </div>

                            <div class="meta-text">
                                <h2><%= p.getName()%></h2>
                                <p>Student ID: <strong><%= p.getStudentId()%></strong></p>
                                <span class="badge-count"><%= totalVisits%> Total Visits</span>
                            </div>
                        </div>
                    </div>

                    <div class="contact-grid-metrics">
                        <div class="metric-item-card">
                            <div class="metric-icon-wrap email"><i class="fas fa-envelope"></i></div>
                            <div class="metric-label-layout">
                                <span>Email</span>
                                <p title="<%= emailStr%>"><%= emailStr.isEmpty() ? "N/A" : emailStr%></p>
                            </div>
                        </div>
                        <div class="metric-item-card">
                            <div class="metric-icon-wrap phone"><i class="fas fa-phone"></i></div>
                            <div class="metric-label-layout">
                                <span>Phone</span>
                                <p><%= phoneStr.isEmpty() ? "N/A" : phoneStr%></p>
                            </div>
                        </div>
                        <div class="metric-item-card">
                            <div class="metric-icon-wrap visit"><i class="fas fa-calendar-alt"></i></div>
                            <div class="metric-label-layout">
                                <span>Last Visit Date</span>
                                <p><%= p.getLastVisit()%></p>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="section-header-row">
                    <i class="fas fa-notes-medical"></i> Visit History
                </div>

                <div class="timeline-container-flow">
                    <%
                        if (visits != null && !visits.isEmpty()) {
                            for (Appointment appt : visits) {
                                String statusStyle = appt.getStatus().toLowerCase();
                    %>
                    <div class="timeline-card-entry">
                        <div class="timeline-meta-bar">
                            <div class="time-badge-group">
                                <span class="date-stamp"><%= appt.getDate()%></span>
                                <span class="time-stamp"><i class="far fa-clock"></i> <%= appt.getTime()%></span>
                            </div>
                            <span class="status-pill <%= statusStyle%>"><%= appt.getStatus()%></span>
                        </div>

                        <div class="clinical-title-info">
                            <h3><%= appt.getService()%></h3>
                            <p><i class="fas fa-user-md"></i> <%= appt.getDoctorName()%> &bull; <i class="fas fa-hospital-user"></i> <%= appt.getLocation()%></p>
                        </div>

                        <% if (appt.getNotes() != null && !appt.getNotes().trim().isEmpty()) {%>
                        <div class="clinical-notes-block">
                            <strong>Clinical Notes & Observation Parameters:</strong>
                            <%= appt.getNotes().replace("\n", "<br>")%>
                        </div>
                        <% } %>
                    </div>
                    <%
                        }
                    } else {
                    %>
                    <div style="background:#fff; border:1px dashed var(--border-color); border-radius:16px; padding:48px; text-align:center; color:var(--text-muted);">
                        <i class="fas fa-folder-open" style="font-size:32px; margin-bottom:12px; color:#cbd5e1;"></i>
                        <p>No historical clinical consultations mapped to this student folder file.</p>
                    </div>
                    <% }%>
                </div>
                <% } else { %>
                <div class="profile-dossier-card" style="text-align: center; color: var(--text-muted);">
                    <p>Error: Could not extract targeted medical profile data context parameters safely.</p>
                </div>
                <% }%>
            </div>
        </div>
    </body>
</html>