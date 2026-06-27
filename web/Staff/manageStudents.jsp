<%@ page import="java.util.List, com.model.Patient" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Patient Records - Student Health Clinic</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
        <style>
            :root {
                --staff-green: #008744;
                --staff-green-hover: #006e37;
                --staff-green-light: #e6f3ec;
                --bg-primary: #f8fafc;
                --text-main: #1e293b;
                --text-muted: #64748b;
                --border-color: #e2e8f0;
                --shadow-sm: 0 1px 3px rgba(0,0,0,0.05);
                --primary-blue: #2b6df5;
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
            }
            .nav-logo-frame img {
                height: 32px;
                width: auto;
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

            .page-content-wrapper {
                flex: 1;
                width: 100%;
                margin-top: 72px;
                padding: 32px 0;
                display: flex;
                justify-content: center;
            }
            .container {
                max-width: 1200px;
                width: 100%;
                padding: 0 20px;
            }
            .page-title {
                font-size: 24px;
                font-weight: 700;
                margin-bottom: 24px;
                letter-spacing: -0.02em;
                color: var(--text-main);
            }

            .account-success-box {
                background-color: #f0fdf4;
                border: 1px solid #bbf7d0;
                border-radius: 12px;
                padding: 20px;
                margin-bottom: 24px;
                display: flex;
                gap: 16px;
                box-shadow: var(--shadow-sm);
            }
            .account-success-box i {
                color: #16a34a;
                font-size: 22px;
                margin-top: 2px;
            }
            .account-info-layout {
                display: flex;
                flex-direction: column;
                gap: 4px;
            }
            .account-info-layout h4 {
                font-size: 15px;
                font-weight: 700;
                color: #14532d;
            }
            .account-info-layout p {
                font-size: 13px;
                color: #166534;
            }
            .credential-badges-row {
                display: flex;
                gap: 12px;
                margin-top: 10px;
                align-items: center;
            }
            .cred-badge {
                background: #ffffff;
                border: 1px solid #d1fae5;
                padding: 6px 12px;
                border-radius: 6px;
                font-size: 13px;
                font-weight: 600;
                color: #1e293b;
            }
            .cred-badge strong {
                color: var(--primary-blue);
                font-family: monospace;
                font-size: 14px;
            }

            .action-bar {
                background: #fff;
                padding: 16px 24px;
                border-radius: 12px;
                border: 1px solid var(--border-color);
                display: flex;
                align-items: center;
                margin-bottom: 24px;
                box-shadow: var(--shadow-sm);
            }
            .search-wrapper {
                position: relative;
                width: 100%;
            }
            .search-wrapper i {
                position: absolute;
                left: 16px;
                top: 50%;
                transform: translateY(-50%);
                color: var(--text-muted);
            }
            .search-input {
                width: 100%;
                padding: 10px 16px 10px 44px;
                border: 1px solid var(--border-color);
                border-radius: 8px;
                outline: none;
                font-size: 14px;
            }

            .table-card {
                background: #fff;
                border-radius: 12px;
                border: 1px solid var(--border-color);
                overflow: hidden;
                box-shadow: var(--shadow-sm);
            }
            table {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
                table-layout: fixed;
            }
            th {
                padding: 16px 24px;
                background: #ffffff;
                color: var(--text-muted);
                font-size: 13px;
                font-weight: 600;
                border-bottom: 1px solid var(--border-color);
            }
            td {
                padding: 16px 24px;
                border-bottom: 1px solid var(--border-color);
                font-size: 14px;
                vertical-align: middle;
                word-wrap: break-word;
            }

            /* Dedicated Column Dimension Settings to lock sizing layout rows */
            .p-col-id     {
                width: 15%;
            }
            .p-col-name   {
                width: 30%;
            }
            .p-col-contact{
                width: 25%;
            }
            .p-col-visit  {
                width: 15%;
            }
            .p-col-action {
                width: 15%;
            }

            tr:last-child td {
                border-bottom: none;
            }

            .patient-info {
                display: flex;
                align-items: center;
                gap: 10px;
            }
            .patient-info i {
                color: var(--text-muted);
                font-size: 18px;
            }
            .contact-info {
                color: var(--text-muted);
                font-size: 13px;
                line-height: 1.4;
            }
            .btn-view {
                background: #ffffff;
                border: 1px solid var(--border-color);
                padding: 6px 16px;
                border-radius: 6px;
                font-weight: 500;
                font-size: 14px;
                cursor: pointer;
                transition: background 0.2s;
                white-space: nowrap;
                display: inline-block;
                text-align: center;
            }
            .btn-view:hover {
                background: var(--bg-primary);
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
                <a href="StaffController?view=appointments">Appointments</a>
                <a href="StaffController?view=patients" class="active">Patients</a>
                <a href="StaffController?view=reports">Reports</a>
                <a href="LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>

        <div class="page-content-wrapper">
            <div class="container">
                <h1 class="page-title">Patient Records</h1>

                <%
                    String flashSuccess = (String) session.getAttribute("flashSuccessMsg");
                    if (flashSuccess != null) {
                        String uId = (String) session.getAttribute("flashNewUser");
                        String uPass = (String) session.getAttribute("flashNewPass");

                        session.removeAttribute("flashSuccessMsg");
                        session.removeAttribute("flashNewUser");
                        session.removeAttribute("flashNewPass");
                %>
                <div class="account-success-box">
                    <i class="fas fa-check-circle"></i>
                    <div class="account-info-layout">
                        <h4><%= flashSuccess%></h4>
                        <p>A secure portal profile has been compiled into the system database. Share these credentials with the student:</p>
                        <div class="credential-badges-row">
                            <div class="cred-badge">Username: <strong><%= uId%></strong></div>
                            <div class="cred-badge">Temporal Password: <strong><%= uPass%></strong></div>
                        </div>
                    </div>
                </div>
                <% } %>

                <div class="action-bar">
                    <div class="search-wrapper">
                        <i class="fas fa-search"></i>
                        <input type="text" id="studentSearchInput" class="search-input" placeholder="Search by name, student ID, or contact details..." onkeyup="filterStudentsTable()">
                    </div>
                </div>

                <div class="table-card">
                    <table id="studentRecordsTable">
                        <thead>
                            <tr>
                                <th class="p-col-id">Student ID</th>
                                <th class="p-col-name">Name</th>
                                <th class="p-col-contact">Contact</th>
                                <th class="p-col-visit">Last Visit</th>
                                <th class="p-col-action">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                List<Patient> patients = (List<Patient>) request.getAttribute("patientList");
                                boolean printedAtLeastOne = false;

                                if (patients != null && !patients.isEmpty()) {
                                    for (Patient p : patients) {
                                        String lastVisitStr = p.getLastVisit() != null ? p.getLastVisit().trim() : "";

                                        // ==========================================================================
                                        // 🔍 EXCLUSION LAYER: SKIP LOGS WITH NO VERIFIED CLINICAL HISTORIES
                                        // ==========================================================================
                                        if (lastVisitStr.isEmpty()
                                                || "Never Visited".equalsIgnoreCase(lastVisitStr)
                                                || "0000-00-00".equals(lastVisitStr)) {
                                            continue; // Skip this student row entry completely
                                        }

                                        printedAtLeastOne = true;
                                        String id = p.getStudentId() != null ? p.getStudentId() : "";
                                        String name = p.getName() != null ? p.getName() : "Unknown Student";
                            %>
                            <tr class="student-record-row" data-id="<%= id.toLowerCase()%>" data-name="<%= name.toLowerCase()%>">
                                <td><strong><%= id%></strong></td>
                                <td>
                                    <div class="patient-info">
                                        <i class="fas fa-user-circle"></i>
                                        <%= name%>
                                    </div>
                                </td>
                                <td class="contact-info"><%= p.getContact()%></td>
                                <td><%= p.getLastVisit()%></td>
                                <td>
                                    <button class="btn-view" onclick="location.href = 'StaffController?action=viewPatient&id=<%= id%>'">View Details</button>
                                </td>
                            </tr>
                            <%      }
                                }

                                if (!printedAtLeastOne) { %>
                            <tr>
                                <td colspan="5" style="text-align: center; padding: 40px; color: var(--text-muted);">
                                    No student patient profiles registered with active medical histories.
                                </td>
                            </tr>
                            <%  }%>
                            <tr id="emptySearchFallbackRow" style="display: none;">
                                <td colspan="5" style="text-align: center; padding: 40px; color: var(--text-muted);">
                                    No patient profiles match your typed keywords criteria.
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <script>
            function filterStudentsTable() {
                var searchStr = document.getElementById("studentSearchInput").value.toLowerCase();
                var targetRows = document.getElementsByClassName("student-record-row");
                var filterMatches = 0;

                for (var i = 0; i < targetRows.length; i++) {
                    var singleRow = targetRows[i];
                    var dataId = singleRow.getAttribute("data-id") || "";
                    var dataName = singleRow.getAttribute("data-name") || "";

                    if (dataId.includes(searchStr) || dataName.includes(searchStr)) {
                        singleRow.style.display = "";
                        filterMatches++;
                    } else {
                        singleRow.style.display = "none";
                    }
                }

                var fallbackRow = document.getElementById("emptySearchFallbackRow");
                if (fallbackRow) {
                    fallbackRow.style.display = (filterMatches === 0 && targetRows.length > 0) ? "" : "none";
                }
            }
        </script>
    </body>
</html>