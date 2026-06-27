<%@ page import="java.util.List, com.model.Patient, com.model.Appointment" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Student Folder View - UMT Portal</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
        <style>
            :root {
                --staff-green: #008744;
                --staff-green-hover: #006e37;
                --staff-green-light: #e6f3ec;
                --bg-primary: #f1f5f9;
                --text-main: #1e293b;
                --text-muted: #64748b;
                --border-color: #e2e8f0;
                --shadow-sm: 0 4px 6px -1px rgba(0,0,0,0.05);
                --shadow-card: 0 10px 25px -5px rgba(0,0,0,0.05);
                --primary-blue: #2563eb;
            }

            * {
                box-sizing: border-box;
                margin: 0;
                padding: 0;
                font-family: 'Inter', sans-serif;
            }
            body {
                background: #f8fafc;
                color: var(--text-main);
                min-height: 100vh;
                display: flex;
                flex-direction: column;
            }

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
            }
            .nav-links a:hover {
                color: var(--staff-green);
                background: var(--staff-green-light);
            }
            .active {
                color: var(--staff-green) !important;
                background: var(--staff-green-light);
                font-weight: 600;
            }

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
            }

            .toast-success-banner {
                background-color: #f0fdf4;
                border: 1px solid #bbf7d0;
                color: #16a34a;
                padding: 14px 20px;
                border-radius: 12px;
                font-size: 14px;
                font-weight: 500;
                display: flex;
                align-items: center;
                gap: 10px;
                box-shadow: var(--shadow-sm);
            }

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
            .avatar-image-frame img {
                width: 100%;
                height: 100%;
                object-fit: cover;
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

            .btn-edit {
                background: var(--primary-blue);
                color: #fff;
                border: none;
                padding: 10px 18px;
                border-radius: 8px;
                font-weight: 600;
                font-size: 13px;
                cursor: pointer;
                display: flex;
                align-items: center;
                gap: 8px;
                transition: background 0.15s;
            }
            .btn-edit:hover {
                background: #1d4ed8;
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
                color: var(--staff-green);
            }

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
                background: #10b981;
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

            .modal-overlay {
                position: fixed;
                top:0;
                left:0;
                width:100%;
                height:100%;
                background: rgba(15, 23, 42, 0.4);
                backdrop-filter: blur(4px);
                z-index: 2000;
                display: flex;
                align-items: center;
                justify-content: center;
                opacity: 0;
                pointer-events: none;
                transition: opacity 0.2s ease;
            }
            .modal-overlay.open {
                opacity: 1;
                pointer-events: auto;
            }
            .modal-container {
                background: #ffffff;
                border-radius: 16px;
                max-width: 500px;
                width: 100%;
                padding: 32px;
                box-shadow: 0 20px 25px -5px rgba(0,0,0,0.1);
                border: 1px solid var(--border-color);
                transform: translateY(-20px);
                transition: transform 0.2s ease;
            }
            .modal-overlay.open .modal-container {
                transform: translateY(0);
            }
            .modal-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 24px;
            }
            .modal-header h3 {
                font-size: 18px;
                font-weight: 700;
                color: var(--text-main);
            }
            .btn-close-modal {
                background: none;
                border: none;
                color: var(--text-muted);
                font-size: 18px;
                cursor: pointer;
            }

            .form-group {
                display: flex;
                flex-direction: column;
                gap: 8px;
                margin-bottom: 20px;
            }
            .form-group label {
                font-size: 13px;
                font-weight: 600;
                color: var(--text-main);
            }
            .form-control {
                width: 100%;
                padding: 12px 14px;
                border: 1px solid var(--border-color);
                border-radius: 8px;
                font-size: 14px;
                color: var(--text-main);
                outline: none;
            }
            .form-control:focus {
                border-color: var(--primary-blue);
                box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
            }
            .form-control:disabled {
                background: #f8fafc;
                color: var(--text-muted);
                cursor: not-allowed;
            }

            .modal-actions {
                display: flex;
                justify-content: flex-end;
                gap: 12px;
                margin-top: 28px;
                border-top: 1px solid var(--border-color);
                padding-top: 20px;
            }
            .btn-cancel {
                background: #fff;
                border: 1px solid var(--border-color);
                color: var(--text-muted);
                padding: 10px 16px;
                border-radius: 6px;
                font-size: 13px;
                font-weight: 500;
                cursor: pointer;
            }
            .btn-save {
                background: var(--primary-blue);
                border: none;
                color: #fff;
                padding: 10px 20px;
                border-radius: 6px;
                font-size: 13px;
                font-weight: 600;
                cursor: pointer;
            }
            .btn-save:hover {
                background: #1d4ed8;
            }
        </style>
    </head>
    <body>

        <nav>
            <div class="nav-brand-container">
                <div class="nav-logo-frame"><img src="Images/LogoUMT.png" alt="Logo"></div>
                <span class="nav-brand-title">Staff Portal</span>
            </div>
            <div class="nav-links">
                <a href="StaffController?view=dashboard">Dashboard</a>
                <a href="StaffController?view=appointments">Appointments</a>
                <a href="StaffController?view=patients" class="active">Patients</a>
                <a href="StaffController?view=reports">Reports</a>
                <a href="LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>

        <div class="page-content-wrapper">
            <div class="container">

                <a href="StaffController?view=patients" class="back-nav-link"><i class="fas fa-arrow-left"></i> Back to Patients</a>

                <%
                    Patient p = (Patient) request.getAttribute("patient");
                    List<Appointment> visits = (List<Appointment>) request.getAttribute("visitHistory");

                    // FIXED: Aligned target key assignment string parameter attribute payload token name with StaffController
                    int totalVisits = (Integer) request.getAttribute("totalVisVisits");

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

                    String updateToast = (String) session.getAttribute("editSuccessMsg");
                    if (updateToast != null) {
                        session.removeAttribute("editSuccessMsg");
                %>
                <div class="toast-success-banner">
                    <i class="fas fa-check-circle"></i> <%= updateToast%>
                </div>
                <% }%>

                <div class="profile-dossier-card">
                    <div class="profile-meta-row">
                        <div class="user-identity-block">

                            <div class="avatar-image-frame">
                                <img src="Images/student-avatar-placeholder.png" alt="Student Profile Photo" onerror="this.style.display='none'; document.getElementById('fallbackUserIcon').style.display='block';">
                                <i class="fas fa-user" id="fallbackUserIcon" style="display: none;"></i>
                            </div>

                            <div class="meta-text">
                                <h2><%= p.getName()%></h2>
                                <p>Student ID: <strong><%= p.getStudentId()%></strong></p>
                                <span class="badge-count"><%= totalVisits%> Total Visits</span>
                            </div>
                        </div>
                        <button class="btn-edit" onclick="openEditModal()">
                            <i class="fas fa-pen"></i> Edit Information
                        </button>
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

            </div>
        </div>

        <div class="modal-overlay" id="editModalOverlay">
            <div class="modal-container">
                <div class="modal-header">
                    <h3>Edit Personal Information</h3>
                    <button class="btn-close-modal" onclick="closeEditModal()">&times;</button>
                </div>

                <form action="StaffController" method="POST">
                    <input type="hidden" name="action" value="updatePatientDetails">
                    <input type="hidden" name="userId" value="<%= p.getStudentId()%>">

                    <div class="form-group">
                        <label>Student ID</label>
                        <input type="text" class="form-control" value="<%= p.getStudentId()%>" disabled>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="fullName">Full Name</label>
                        <input type="text" id="fullName" name="fullName" class="form-control" value="<%= p.getName()%>" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="email">Email Address</label>
                        <input type="email" id="email" name="email" class="form-control" value="<%= emailStr%>">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="phoneNo">Phone Number</label>
                        <input type="text" id="phoneNo" name="phoneNo" class="form-control" value="<%= phoneStr%>">
                    </div>

                    <div class="modal-actions">
                        <button type="button" class="btn-cancel" onclick="closeEditModal()">Cancel</button>
                        <button type="submit" class="btn-save">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>

        <script>
            const overlay = document.getElementById('editModalOverlay');

            function openEditModal() {
                overlay.classList.add('open');
            }

            function closeEditModal() {
                overlay.classList.remove('open');
            }

            window.onclick = function (event) {
                if (event.target === overlay) {
                    closeEditModal();
                }
            }
        </script>
    </body>
</html>