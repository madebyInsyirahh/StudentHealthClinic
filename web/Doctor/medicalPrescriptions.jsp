<%@ page import="java.util.List, com.model.User, com.model.Prescription, java.sql.Connection, java.sql.PreparedStatement, java.sql.ResultSet" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Doctor | Prescriptions</title>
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
                --primary-blue: #2563eb;
                --primary-blue-hover: #1d4ed8;
                --status-active-bg: #ecfdf5;
                --status-active-text: #10b981;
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
            .nav-logo-frame {
                height: 40px;
                width: 40px;
                display: flex;
                align-items: center;
                justify-content: center;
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

            .container {
                max-width: 1280px; /* Expanded layout area spacing */
                margin: 40px auto;
                padding: 0 24px;
            }
            .header-action-row {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 28px;
            }
            .page-title {
                font-size: 26px;
                font-weight: 700;
                letter-spacing: -0.02em;
            }

            .btn-new-prescription {
                background: var(--primary-blue);
                color: #ffffff;
                border: none;
                padding: 12px 20px;
                border-radius: 8px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                display: inline-flex;
                align-items: center;
                gap: 8px;
                transition: background-color 0.15s ease;
                box-shadow: var(--shadow-sm);
                text-decoration: none;
            }
            .btn-new-prescription:hover {
                background: var(--primary-blue-hover);
            }

            .table-card {
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                overflow: hidden;
                box-shadow: var(--shadow-sm);
            }

            table {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
                table-layout: fixed; /* Secure table structure definition */
            }
            th {
                background: #fafafa;
                padding: 16px 20px;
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

            /* PROPORTIONAL GRID COLUMN WEIGHT DISTRIBUTION RULES */
            .col-patient   {
                width: 20%;
            }
            .col-med       {
                width: 14%;
            }
            .col-dosage    {
                width: 28%;
            } /* Largest tracking sector assignment */
            .col-duration  {
                width: 9%;
            }
            .col-date      {
                width: 13%;
            } /* Fixed cutoff protection */
            .col-status    {
                width: 9%;
            }
            .col-actions   {
                width: 7%;
            }

            .date-cell {
                white-space: nowrap; /* Forces date value onto a clean line */
            }

            tr:last-child td {
                border-bottom: none;
            }

            .patient-name-wrapper {
                display: flex;
                flex-direction: column;
                gap: 2px;
            }
            .patient-name {
                font-weight: 600;
                color: var(--text-main);
            }
            .patient-id-sub {
                font-size: 12px;
                color: var(--text-muted);
                font-weight: 500;
            }
            .medication-link {
                color: var(--primary-blue);
                text-decoration: none;
                font-weight: 500;
                display: inline-flex;
                align-items: center;
                gap: 6px;
            }
            .status-badge {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                padding: 6px 14px;
                border-radius: 50px;
                font-size: 12px;
                font-weight: 600;
                background: var(--status-active-bg);
                color: var(--status-active-text);
                white-space: nowrap;
            }

            .btn-table-action {
                background: #ffffff;
                border: 1px solid var(--border-color);
                padding: 8px 16px;
                border-radius: 8px;
                font-weight: 600;
                font-size: 13px;
                color: var(--text-main);
                cursor: pointer;
                transition: all 0.15s ease;
                text-decoration: none;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                box-shadow: 0 1px 2px rgba(0,0,0,0.02);
            }
            .btn-table-action:hover {
                background: var(--bg-primary);
                border-color: #cbd5e1;
                color: #000000;
            }
            .empty-state {
                padding: 40px;
                text-align: center;
                color: var(--text-muted);
            }

            /* LAYERBACK COMPONENT BACKDROPS */
            .modal-backdrop {
                display: none;
                position: fixed;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background-color: rgba(15, 23, 42, 0.4);
                backdrop-filter: blur(4px);
                z-index: 2000;
                justify-content: center;
                align-items: center;
            }
            .modal-box {
                background-color: #ffffff;
                width: 90%;
                max-width: 540px;
                border-radius: 12px;
                box-shadow: 0 20px 25px -5px rgba(0,0,0,0.1);
                display: flex;
                flex-direction: column;
                overflow: hidden;
                border: 1px solid var(--border-color);
            }
            .modal-header {
                padding: 18px 24px;
                border-bottom: 1px solid var(--border-color);
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            .modal-title {
                font-size: 16px;
                font-weight: 700;
                color: #0f172a;
                display: flex;
                align-items: center;
                gap: 8px;
            }
            .modal-close-btn {
                background: none;
                border: none;
                font-size: 16px;
                color: var(--text-muted);
                cursor: pointer;
                padding: 4px;
                border-radius: 6px;
            }
            .modal-close-btn:hover {
                background-color: #f1f5f9;
                color: #0f172a;
            }
            .modal-body {
                padding: 24px;
            }

            /* SUMMARY FIELD ROW ELEMENTS */
            .info-row {
                display: flex;
                justify-content: space-between;
                padding: 14px 0;
                border-bottom: 1px solid #f1f5f9;
            }
            .info-row:last-child {
                border-bottom: none;
            }
            .info-label {
                font-weight: 600;
                color: #64748b;
                font-size: 13px;
                text-transform: uppercase;
            }
            .info-value {
                color: #1e293b;
                font-weight: 500;
                text-align: right;
                max-width: 65%;
                word-wrap: break-word;
            }

            .form-group {
                margin-bottom: 18px;
                display: flex;
                flex-direction: column;
                gap: 6px;
            }
            .form-label {
                font-size: 13px;
                font-weight: 600;
                color: #334155;
            }
            .form-input-select, .form-input-text {
                width: 100%;
                padding: 10px 14px;
                font-size: 14px;
                border: 1px solid var(--border-color);
                border-radius: 6px;
                outline: none;
                background: #ffffff;
                color: var(--text-main);
            }
            .modal-footer {
                padding: 16px 24px;
                background-color: #f8fafc;
                border-top: 1px solid var(--border-color);
                display: flex;
                justify-content: flex-end;
                gap: 12px;
                margin-top: 10px;
            }
            .btn-modal-cancel {
                background: #ffffff;
                color: var(--text-main);
                border: 1px solid var(--border-color);
                padding: 10px 18px;
                border-radius: 6px;
                font-weight: 500;
                font-size: 13px;
                cursor: pointer;
            }
            .btn-modal-save {
                background: var(--primary-blue);
                color: white;
                border: none;
                padding: 10px 18px;
                border-radius: 6px;
                font-weight: 600;
                font-size: 13px;
                cursor: pointer;
            }
            .btn-modal-save:hover {
                background: var(--primary-blue-hover);
            }
        </style>
    </head>
    <body>

        <%
            User currentUser = (User) session.getAttribute("user");
            if (currentUser == null) {
                response.sendRedirect("login.jsp");
                return;
            }

            String activeDoctorName = (currentUser.getFullName() != null) ? currentUser.getFullName().trim() : "";
            String searchKeyword = activeDoctorName;
            if (searchKeyword.toUpperCase().startsWith("DR.")) {
                searchKeyword = searchKeyword.substring(3).trim();
            }
            searchKeyword = "%" + searchKeyword + "%";

            List<Prescription> scripts = (List<Prescription>) request.getAttribute("prescriptionsList");
            if (scripts == null) {
                scripts = new java.util.ArrayList<>();
                String fetchSql = "SELECT * FROM prescriptions WHERE DoctorID = ? ORDER BY ID DESC";
                try (Connection conn = com.dao.DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(fetchSql)) {
                    ps.setString(1, activeDoctorName);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            Prescription p = new Prescription();
                            p.setId(rs.getInt("ID"));
                            p.setDoctorId(rs.getString("DoctorID"));
                            p.setPatientName(rs.getString("PatientName"));
                            p.setMedicationName(rs.getString("Medication"));
                            p.setDosage(rs.getString("Dosage"));
                            p.setDuration(rs.getString("Duration"));
                            p.setDatePrescribed(rs.getString("DateIssued"));
                            p.setStatus(rs.getString("Status"));
                            scripts.add(p);
                        }
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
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
                <a href="DoctorController?view=records">Patient Records</a>
                <a href="DoctorController?view=prescriptions" class="active">Prescriptions</a>
                <a href="DoctorController?view=messages">Messages</a>
                <a href="LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>

        <div class="container">
            <div class="header-action-row">
                <h1 class="page-title">Prescriptions</h1>
                <button class="btn-new-prescription" onclick="openRxModal()">
                    <i class="fas fa-plus"></i> New Prescription
                </button>
            </div>

            <div class="table-card">
                <table>
                    <thead>
                        <tr>
                            <th class="col-patient">Patient Name</th>
                            <th class="col-med">Medication</th>
                            <th class="col-dosage">Dosage Instructions</th>
                            <th class="col-duration">Duration</th>
                            <th class="col-date">Date Issued</th>
                            <th class="col-status">Status</th>
                            <th class="col-actions">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            if (scripts != null && !scripts.isEmpty()) {
                                for (Prescription s : scripts) {
                                    String displayName = s.getPatientName();
                                    String displayId = "N/A";

                                    if (displayName != null && displayName.contains("(") && displayName.contains(")")) {
                                        int openBrace = displayName.indexOf("(");
                                        int closeBrace = displayName.indexOf(")");
                                        displayId = displayName.substring(openBrace + 1, closeBrace).trim();
                                        displayName = displayName.substring(0, openBrace).trim();
                                    }

                                    String escapedName = displayName.replace("'", "\\'");
                                    String escapedMed = s.getMedicationName().replace("'", "\\'");
                                    String escapedDosage = s.getDosage().replace("'", "\\'");
                                    String escapedDuration = s.getDuration().replace("'", "\\'");
                        %>
                        <tr>
                            <td>
                                <div class="patient-name-wrapper">
                                    <span class="patient-name"><%= displayName%></span>
                                    <span class="patient-id-sub"><%= displayId%></span>
                                </div>
                            </td>
                            <td>
                                <span class="medication-link">
                                    <i class="fas fa-pills" style="font-size: 12px;"></i> <%= s.getMedicationName()%>
                                </span>
                            </td>
                            <td><%= s.getDosage()%></td>
                            <td><%= s.getDuration()%></td>
                            <td class="date-cell"><%= s.getDatePrescribed()%></td>
                            <td><span class="status-badge"><%= s.getStatus()%></span></td>
                            <td>
                                <button type="button" class="btn-table-action" onclick="openViewRxModal('<%= escapedName%>', '<%= displayId%>', '<%= escapedMed%>', '<%= escapedDosage%>', '<%= escapedDuration%>', '<%= s.getDatePrescribed()%>', '<%= s.getStatus()%>')">View</button>
                            </td>
                        </tr>
                        <%
                            }
                        } else {
                        %>
                        <tr>
                            <td colspan="7" class="empty-state">
                                <i class="fas fa-capsules" style="font-size: 24px; display: block; margin-bottom: 8px; color: var(--text-muted);"></i>
                                No active medical prescription records found in the system registry.
                            </td>
                        </tr>
                        <%  }%>
                    </tbody>
                </table>
            </div>
        </div>

        <div id="newRxOverlay" class="modal-backdrop" onclick="closeRxModalOnBackdrop(event)">
            <div class="modal-box">
                <div class="modal-header">
                    <div class="modal-title">
                        <i class="fas fa-plus-circle" style="color: var(--primary-blue);"></i>
                        <span>Issue New Prescription</span>
                    </div>
                    <button class="modal-close-btn" onclick="closeRxModal()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>

                <form action="${pageContext.request.contextPath}/DoctorController" method="POST">
                    <input type="hidden" name="action" value="submitNewPrescription">
                    <div class="modal-body">

                        <div class="form-group">
                            <label class="form-label" for="rxPatient">Linked Patient Profile</label>
                            <select id="rxPatient" name="patientName" class="form-input-select" required>
                                <option value="" disabled selected hidden>Select patient profile...</option>
                                <%
                                    String userSql = "SELECT UserID, FullName FROM users WHERE Role = 'student' ORDER BY FullName ASC";
                                    try (Connection conn = com.dao.DBConnection.getConnection(); PreparedStatement psUser = conn.prepareStatement(userSql); ResultSet rsUser = psUser.executeQuery()) {

                                        while (rsUser.next()) {
                                            String name = rsUser.getString("FullName");
                                            String studentId = rsUser.getString("UserID");
                                            luxury:
                                %>
                                <option value="<%= name%> (<%= studentId%>)">
                                    <%= name%> (<%= studentId%>)
                                </option>
                                <%
                                        }
                                    } catch (Exception e) {
                                        e.printStackTrace();
                                    }
                                %>
                            </select>
                        </div>

                        <input type="hidden" name="appointmentId" value="">

                        <div class="form-group">
                            <label class="form-label" for="rxMed">Medication</label>
                            <input type="text" id="rxMed" name="medicationName" class="form-input-text" placeholder="e.g., Cetirizine 10mg" required />
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="rxDosage">Dosage Instructions</label>
                            <input type="text" id="rxDosage" name="dosage" class="form-input-text" placeholder="e.g., Once daily after food" required />
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="rxDuration">Duration</label>
                            <input type="text" id="rxDuration" name="duration" class="form-input-text" placeholder="e.g., 30 days" required />
                        </div>
                    </div>

                    <div class="modal-footer">
                        <button type="button" class="btn-modal-cancel" onclick="closeRxModal()">Cancel</button>
                        <button type="submit" class="btn-modal-save"><i class="fas fa-check"></i> Save Prescription</button>
                    </div>
                </form>
            </div>
        </div>

        <div id="viewRxOverlay" class="modal-backdrop" onclick="closeViewRxModalOnBackdrop(event)">
            <div class="modal-box">
                <div class="modal-header">
                    <div class="modal-title" style="color: var(--doctor-purple);">
                        <i class="fas fa-file-medical"></i>
                        <span>Prescription Details Summary</span>
                    </div>
                    <button class="modal-close-btn" onclick="closeViewRxModal()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                <div class="modal-body">
                    <div class="info-row">
                        <div class="info-label">Patient Student Name</div>
                        <div class="info-value" id="viewPatientName">N/A</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">Student ID</div>
                        <div class="info-value" id="viewPatientId">N/A</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">Prescribed Medication</div>
                        <div class="info-value" id="viewMedication" style="color: var(--primary-blue); font-weight:600;">N/A</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">Dosage Guideline</div>
                        <div class="info-value" id="viewDosage">N/A</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">Course Duration</div>
                        <div class="info-value" id="viewDuration">N/A</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">Date Issued</div>
                        <div class="info-value" id="viewDate">N/A</div>
                    </div>
                    <div class="info-row">
                        <div class="info-label">Status</div>
                        <div class="info-value"><span class="status-badge" id="viewStatus">N/A</span></div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-modal-cancel" style="background:#f1f5f9; border:none;" onclick="closeViewRxModal()">Close Details</button>
                </div>
            </div>
        </div>

        <script>
            function openRxModal() {
                document.getElementById('newRxOverlay').style.display = 'flex';
                document.body.style.overflow = 'hidden';
            }
            function closeRxModal() {
                document.getElementById('newRxOverlay').style.display = 'none';
                document.body.style.overflow = '';
            }
            function closeRxModalOnBackdrop(event) {
                if (event.target === document.getElementById('newRxOverlay'))
                    closeRxModal();
            }

            function openViewRxModal(name, id, med, dosage, duration, date, status) {
                document.getElementById('viewPatientName').innerText = name;
                document.getElementById('viewPatientId').innerText = id;
                document.getElementById('viewMedication').innerText = med;
                document.getElementById('viewDosage').innerText = dosage;
                document.getElementById('viewDuration').innerText = duration;
                document.getElementById('viewDate').innerText = date;
                document.getElementById('viewStatus').innerText = status;

                document.getElementById('viewRxOverlay').style.display = 'flex';
                document.body.style.overflow = 'hidden';
            }
            function closeViewRxModal() {
                document.getElementById('viewRxOverlay').style.display = 'none';
                document.body.style.overflow = '';
            }
            function closeViewRxModalOnBackdrop(event) {
                if (event.target === document.getElementById('viewRxOverlay'))
                    closeViewRxModal();
            }
        </script>
    </body>
</html>