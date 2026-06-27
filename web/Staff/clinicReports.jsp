<%@ page import="java.util.List, com.model.Report" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Reports & Analytics - Student Health Clinic</title>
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
                --primary-blue-hover: #1145bc;
                --success-green: #10b981;
                --danger-red: #ef4444;
                --pdf-red: #ef4444;
                --pdf-red-hover: #dc2626;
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
                box-shadow: var(--shadow-sm);
                position: sticky;
                top: 0;
                z-index: 100;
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

            .container {
                max-width: 1200px;
                margin: 0 auto;
                padding: 32px 24px;
            }
            .page-title {
                font-size: 24px;
                font-weight: 700;
                margin-bottom: 28px;
                letter-spacing: -0.02em;
            }

            .analytics-grid {
                display: grid;
                grid-template-columns: repeat(3, 1fr);
                gap: 24px;
                margin-bottom: 32px;
            }
            .stat-card {
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                padding: 24px;
                box-shadow: var(--shadow-sm);
            }
            .stat-header {
                display: flex;
                align-items: center;
                gap: 8px;
                color: var(--text-muted);
                font-size: 13px;
                font-weight: 500;
                margin-bottom: 12px;
            }
            .stat-value {
                font-size: 28px;
                font-weight: 700;
                margin-bottom: 6px;
            }
            .stat-subtext {
                font-size: 12px;
                font-weight: 500;
            }
            .text-up {
                color: var(--success-green);
            }
            .text-down {
                color: var(--danger-red);
            }

            .interactive-card {
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                padding: 24px;
                margin-bottom: 32px;
                box-shadow: var(--shadow-sm);
            }
            .card-heading {
                font-size: 16px;
                font-weight: 700;
                margin-bottom: 20px;
            }
            .form-row {
                display: grid;
                grid-template-columns: 2fr 1.5fr 1.5fr;
                gap: 20px;
                margin-bottom: 20px;
            }
            .form-group {
                display: flex;
                flex-direction: column;
                gap: 8px;
            }
            .form-group label {
                font-size: 12px;
                font-weight: 600;
                color: var(--text-main);
            }
            .form-control {
                width: 100%;
                padding: 10px 14px;
                border: 1px solid var(--border-color);
                border-radius: 6px;
                font-size: 14px;
                background-color: #fff;
                color: var(--text-main);
                outline: none;
            }
            .btn-submit {
                background: var(--primary-blue);
                color: #ffffff;
                border: none;
                padding: 12px 24px;
                border-radius: 6px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                transition: background 0.2s;
                width: max-content;
            }
            .btn-submit:hover {
                background: var(--primary-blue-hover);
            }

            .table-section {
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                box-shadow: var(--shadow-sm);
                overflow: hidden;
            }
            .table-title-bar {
                padding: 20px 24px;
                font-size: 15px;
                font-weight: 700;
                border-bottom: 1px solid var(--border-color);
            }
            table {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
            }
            th {
                background: #fafafa;
                padding: 14px 24px;
                color: var(--text-main);
                font-size: 13px;
                font-weight: 700;
                border-bottom: 1px solid var(--border-color);
            }
            td {
                padding: 18px 24px;
                border-bottom: 1px solid var(--border-color);
                font-size: 14px;
                color: var(--text-main);
                vertical-align: middle;
            }
            tr:last-child td {
                border-bottom: none;
            }

            .btn-pdf-download {
                display: inline-flex;
                align-items: center;
                gap: 8px;
                background-color: var(--pdf-red);
                color: #ffffff;
                text-decoration: none;
                padding: 8px 14px;
                border-radius: 6px;
                font-size: 13px;
                font-weight: 600;
                transition: background-color 0.15s ease;
                cursor: pointer;
                border: none;
            }
            .btn-pdf-download:hover {
                background-color: var(--pdf-red-hover);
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
                <a href="StaffController?view=patients">Patients</a>
                <a href="StaffController?view=reports" class="active">Reports</a>
                <a href="LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>

        <div class="container">
            <h1 class="page-title">Reports & Analytics</h1>

            <%
                String rSuccess = (String) session.getAttribute("successMsg");
                String rError = (String) session.getAttribute("errorMsg");
                if (rSuccess != null) {
                    session.removeAttribute("successMsg");
            %>
            <div style="background-color: #f0fdf4; border: 1px solid #bbf7d0; color: #16a34a; padding: 12px 16px; border-radius: 8px; font-size: 14px; margin-bottom: 20px;">
                <i class="fas fa-check-circle"></i> <%= rSuccess%>
            </div>
            <% }
                if (rError != null) {
                    session.removeAttribute("errorMsg");
            %>
            <div style="background-color: #fef2f2; border: 1px solid #fca5a5; color: #b91c1c; padding: 12px 16px; border-radius: 8px; font-size: 14px; margin-bottom: 20px;">
                <i class="fas fa-exclamation-circle"></i> <%= rError%>
            </div>
            <% } %>

            <div class="analytics-grid">
                <%
                    int totalMonthAppts = request.getAttribute("monthAppointmentCount") != null ? (Integer) request.getAttribute("monthAppointmentCount") : 0;
                    int totalPatientsRegistered = request.getAttribute("totalPatients") != null ? (Integer) request.getAttribute("totalPatients") : 0;
                    int activeCancellationRate = request.getAttribute("cancellationRate") != null ? (Integer) request.getAttribute("cancellationRate") : 0;
                %>
                <div class="stat-card">
                    <div class="stat-header"><i class="fas fa-arrow-trend-up"></i> Total Appointments (This Month)</div>
                    <div class="stat-value"><%= totalMonthAppts%></div>
                    <div class="stat-subtext text-up"><i class="fas fa-arrow-up"></i> 12% from last month</div>
                </div>
                <div class="stat-card">
                    <div class="stat-header"><i class="fas fa-user-friends"></i> Total Registered Students</div>
                    <div class="stat-value"><%= totalPatientsRegistered%></div>
                    <div class="stat-subtext text-muted" style="color: var(--text-muted);">Active clinical record profiles</div>
                </div>
                <div class="stat-card">
                    <div class="stat-header"><i class="fas fa-percent"></i> Cancellation Rate</div>
                    <div class="stat-value"><%= activeCancellationRate%>%</div>
                    <div class="stat-subtext text-down"><i class="fas fa-arrow-down"></i> 3% from last month</div>
                </div>
            </div>

            <div class="interactive-card">
                <div class="card-heading">Generate New Report</div>
                <form action="StaffController" method="POST">
                    <input type="hidden" name="action" value="generateReportSubmit">

                    <div class="form-row">
                        <div class="form-group">
                            <label for="reportType">Report Type</label>
                            <select id="reportType" name="reportType" class="form-control">
                                <option value="Appointment Summary">Appointment Summary</option>
                                <option value="Patient Visit Statistics">Patient Visit Statistics</option>
                                <option value="Service Utilization">Service Utilization Report</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="startDate">Start Date</label>
                            <input type="date" id="startDate" name="startDate" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label for="endDate">End Date</label>
                            <input type="date" id="endDate" name="endDate" class="form-control" required>
                        </div>
                    </div>
                    <button type="submit" class="btn-submit">Generate Report</button>
                </form>
            </div>

            <div class="table-section">
                <div class="table-title-bar">Recent Reports</div>
                <table>
                    <thead>
                        <tr>
                            <th>Report Name</th>
                            <th>Type</th>
                            <th>Period</th>
                            <th>Generated</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Report> reports = (List<Report>) request.getAttribute("reportsList");
                            if (reports != null && !reports.isEmpty()) {
                                for (Report r : reports) {
                                    // FIXED: Dynamically appends the individual report entry identity parameter token
                                    String dynamicServletRoute = "StaffController?action=downloadReport&id=" + r.getId();
                        %>
                        <tr>
                            <td><strong><%= r.getReportType()%></strong></td>
                            <td><%= r.getGeneratedBy()%></td>
                            <td><%= r.getContent()%></td>
                            <td><%= r.getDateCreated()%></td>
                            <td>
                                <a href="<%= dynamicServletRoute%>" 
                                   class="btn-pdf-download" 
                                   target="_blank">
                                    <i class="fas fa-file-pdf"></i> Open & Download PDF
                                </a>
                            </td>
                        </tr>
                        <%
                            }
                        } else {
                        %>
                        <tr>
                            <td colspan="5" style="text-align: center; color: var(--text-muted); padding: 32px 0;">
                                <i class="fas fa-folder-open" style="font-size: 24px; margin-bottom: 8px; display: block;"></i>
                                No generated reports available yet. Select parameters above to compile data.
                            </td>
                        </tr>
                        <% }%>
                    </tbody>
                </table>
            </div>
        </div>
    </body>
</html>