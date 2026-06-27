<%@ page import="java.util.List, com.model.Patient, com.model.User, java.sql.Connection, java.sql.PreparedStatement, java.sql.ResultSet" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Doctor | Patient Records</title>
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

            /* CONTENT LAYOUT */
            .container {
                max-width: 1100px;
                margin: 40px auto;
                padding: 0 24px;
            }
            .page-header {
                margin-bottom: 32px;
            }
            .page-title {
                font-size: 26px;
                font-weight: 700;
                letter-spacing: -0.02em;
            }

            /* SEARCH BAR STYLING */
            .search-container {
                position: relative;
                margin-bottom: 24px;
            }
            .search-container i {
                position: absolute;
                left: 16px;
                top: 50%;
                transform: translateY(-50%);
                color: var(--text-muted);
            }
            .search-input {
                width: 100%;
                padding: 14px 16px 14px 48px;
                border: 1px solid var(--border-color);
                border-radius: 10px;
                font-size: 15px;
                background: #fff;
                outline: none;
                transition: border-color 0.2s;
            }
            .search-input:focus {
                border-color: var(--doctor-purple);
            }

            /* PATIENT CARD LAYOUT */
            .patient-card {
                background: #fff;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                padding: 24px;
                margin-bottom: 16px;
                display: flex;
                justify-content: space-between;
                align-items: center;
                box-shadow: var(--shadow-sm);
            }

            .patient-main-info h3 {
                font-size: 18px;
                font-weight: 700;
                margin-bottom: 4px;
            }
            .patient-id {
                color: var(--text-muted);
                font-weight: 400;
                font-size: 15px;
            }

            .patient-details-grid {
                display: flex;
                gap: 48px;
                margin-top: 12px;
            }

            .detail-item {
                display: flex;
                flex-direction: column;
                gap: 4px;
            }
            .detail-label {
                font-size: 12px;
                color: var(--text-muted);
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }
            .detail-value {
                font-size: 14px;
                font-weight: 500;
            }

            .btn-view-record {
                padding: 10px 20px;
                border: 1px solid var(--border-color);
                background: #fff;
                border-radius: 8px;
                font-weight: 600;
                font-size: 14px;
                cursor: pointer;
                display: flex;
                align-items: center;
                gap: 8px;
                transition: all 0.2s;
            }

            .btn-view-record:hover {
                background: var(--bg-primary);
                border-color: var(--text-main);
            }

            /* EMPTY FILTER CONTAINER STATE */
            .no-results-card {
                background: #fff;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                padding: 40px;
                text-align: center;
                color: var(--text-muted);
                box-shadow: var(--shadow-sm);
            }
        </style>
    </head>
    <body>
        <%
            User userObj = (User) session.getAttribute("user");
            String displayDoctorName = (userObj != null && userObj.getFullName() != null) ? userObj.getFullName().trim() : "";
        %>

        <nav>
            <div class="nav-brand-container">
                <div class="nav-logo-frame">
                    <img src="Images/LogoUMT.png" alt="UMT Clinic Logo">
                </div>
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

        <div class="container">
            <div class="page-header">
                <h1 class="page-title">Patient Records</h1>
            </div>

            <div class="search-container">
                <i class="fas fa-search"></i>
                <input type="text" id="patientSearchInput" class="search-input" placeholder="Search patient by name or ID..." onkeyup="filterPatientCards()">
            </div>

            <div class="records-list" id="patientRecordsList">
                <%
                    List<Patient> patients = (List<Patient>) request.getAttribute("patientList");
                    boolean hasDoctorPatients = false;

                    if (patients != null && !patients.isEmpty()) {
                        for (Patient p : patients) {

                            boolean assignedToMe = false;
                            String lastVisitDate = "Never Visited";
                            String lastDiagnosis = "No Records Found";
                            String nextAppointmentDate = "None Scheduled";

                            try (Connection conn = com.dao.DBConnection.getConnection()) {

                                // ==========================================================================
                                // 🔒 BOUNDARY LAYER check: Has this student booked an appointment with me?
                                // ==========================================================================
                                String checkRelationSql = "SELECT COUNT(*) FROM appointments WHERE UserID = ? AND DoctorName = ?";
                                try (PreparedStatement psCheck = conn.prepareStatement(checkRelationSql)) {
                                    psCheck.setString(1, p.getStudentId());
                                    psCheck.setString(2, displayDoctorName);
                                    try (ResultSet rsCheck = psCheck.executeQuery()) {
                                        if (rsCheck.next() && rsCheck.getInt(1) > 0) {
                                            assignedToMe = true;
                                        }
                                    }
                                }

                                // Skip this patient entirely if they have no appointment record with this doctor
                                if (!assignedToMe) {
                                    continue;
                                }

                                hasDoctorPatients = true;

                                // 1. LAST VISIT: Chronologically pulls the latest COMPLETED row in history (past or today)
                                String historicQuery = "SELECT AppDate, Service FROM appointments WHERE UserID = ? AND Status = 'Completed' ORDER BY AppDate DESC, AppTime DESC LIMIT 1";
                                try (PreparedStatement psHist = conn.prepareStatement(historicQuery)) {
                                    psHist.setString(1, p.getStudentId());
                                    try (ResultSet rsHist = psHist.executeQuery()) {
                                        if (rsHist.next()) {
                                            lastVisitDate = rsHist.getString("AppDate");
                                            lastDiagnosis = rsHist.getString("Service");
                                        }
                                    }
                                }

                                // 2. NEXT APPOINTMENT: Chronologically pulls the absolute closest future booking remaining today or ahead
                                String upcomingQuery = "SELECT AppDate, AppTime FROM appointments WHERE UserID = ? AND Status IN ('Confirmed', 'Scheduled', 'Pending') AND AppDate >= CURDATE() ORDER BY AppDate ASC, AppTime ASC LIMIT 1";
                                try (PreparedStatement psUp = conn.prepareStatement(upcomingQuery)) {
                                    psUp.setString(1, p.getStudentId());
                                    try (ResultSet rsUp = psUp.executeQuery()) {
                                        if (rsUp.next()) {
                                            nextAppointmentDate = rsUp.getString("AppDate") + " @ " + rsUp.getString("AppTime");
                                        }
                                    }
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                %>
                <div class="patient-card clickable-search-card">
                    <div class="patient-info-wrapper">
                        <div class="patient-main-info">
                            <h3 class="search-target-name"><%= p.getName()%> <span class="patient-id">(<span class="search-target-id"><%= p.getStudentId()%></span>)</span></h3>
                        </div>

                        <div class="patient-details-grid">
                            <div class="detail-item">
                                <span class="detail-label">Last Visit</span>
                                <span class="detail-value"><%= lastVisitDate%></span>
                            </div>
                            <div class="detail-item">
                                <span class="detail-label">Last Diagnosis</span>
                                <span class="detail-value"><%= lastDiagnosis%></span>
                            </div>
                            <div class="detail-item">
                                <span class="detail-label">Next Appointment</span>
                                <span class="detail-value"><%= nextAppointmentDate%></span>
                            </div>
                        </div>
                    </div>

                    <button class="btn-view-record" onclick="location.href = 'DoctorController?action=viewPatient&id=<%= p.getStudentId()%>'">
                        <i class="far fa-file-alt"></i> View Full Record
                    </button>
                </div>
                <%
                        }
                    }

                    if (!hasDoctorPatients) {
                %>
                <div class="no-results-card">
                    <i class="fas fa-folder-open" style="font-size: 32px; color: var(--text-muted); margin-bottom: 12px;"></i>
                    <p>No patient profiles match your profile index ledger context.</p>
                </div>
                <% }%>

                <div id="noResultsState" class="no-results-card" style="display: none;">
                    <i class="fas fa-user-slash" style="font-size: 32px; color: var(--text-muted); margin-bottom: 12px;"></i>
                    <p>No medical record profiles found matching that name or registration ID query.</p>
                </div>
            </div>
        </div>

        <script>
            function filterPatientCards() {
                var queryInput = document.getElementById('patientSearchInput').value.toLowerCase().trim();
                var patientCards = document.getElementsByClassName('clickable-search-card');
                var totalMatchesCount = 0;

                for (var i = 0; i < patientCards.length; i++) {
                    var nameText = patientCards[i].querySelector('.search-target-name').textContent.toLowerCase();
                    var idText = patientCards[i].querySelector('.search-target-id').textContent.toLowerCase();

                    if (nameText.includes(queryInput) || idText.includes(queryInput)) {
                        patientCards[i].style.display = "flex";
                        totalMatchesCount++;
                    } else {
                        patientCards[i].style.display = "none";
                    }
                }

                var fallbackNotice = document.getElementById('noResultsState');
                if (totalMatchesCount === 0) {
                    fallbackNotice.style.display = "block";
                } else {
                    fallbackNotice.style.display = "none";
                }
            }
        </script>
    </body>
</html>