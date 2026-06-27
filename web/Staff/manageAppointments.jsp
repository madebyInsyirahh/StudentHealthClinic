<%@ page import="java.util.List, com.model.Appointment" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Appointment Management - Student Health Clinic</title>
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
                --primary-blue: #2563eb;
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
                min-height: 100vh; /* FIXED: Allows content height to stretch naturally beyond screen limits */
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

            .page-content-wrapper {
                flex: 1;
                width: 100%;
                margin-top: 72px;
                padding: 32px 0 40px 0;
                display: flex;
                justify-content: center;
            }

            .container {
                max-width: 1280px;
                width: 100%;
                padding: 0 5%;
                display: flex;
                flex-direction: column;
            }

            .page-header-block {
                margin-bottom: 28px;
            }

            .page-title {
                font-size: 24px;
                font-weight: 700;
                color: var(--text-main);
                letter-spacing: -0.02em;
            }

            .search-filter-panel {
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                padding: 16px 24px;
                display: flex;
                flex-direction: column;
                gap: 16px;
                margin-bottom: 24px;
                box-shadow: var(--shadow-sm);
            }

            .panel-top-row {
                display: flex;
                justify-content: space-between;
                align-items: center;
                width: 100%;
            }

            .search-container {
                position: relative;
                flex: 1;
                max-width: 640px;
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
                padding: 10px 16px 10px 44px;
                border: 1px solid var(--border-color);
                border-radius: 8px;
                font-size: 14px;
                outline: none;
            }

            .filter-actions {
                display: flex;
                gap: 12px;
                align-items: center;
            }

            .btn-filter {
                background: #ffffff;
                border: 1px solid var(--border-color);
                color: var(--text-main);
                padding: 10px 20px;
                border-radius: 8px;
                font-size: 14px;
                font-weight: 500;
                cursor: pointer;
                display: flex;
                align-items: center;
                gap: 8px;
                transition: all 0.2s;
            }

            .btn-filter.active-toggle {
                border-color: var(--primary-blue);
                color: var(--primary-blue);
                background: #eff6ff;
            }

            .btn-green {
                background: var(--staff-green);
                color: #ffffff;
                border: none;
                padding: 10px 20px;
                border-radius: 8px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                display: inline-flex;
                align-items: center;
                gap: 8px;
                transition: background 0.2s ease;
            }

            .btn-green:hover {
                background: var(--staff-green-hover);
            }

            .advanced-filter-drawer {
                display: none;
                grid-template-columns: 1fr 1.8fr 1.3fr 1.3fr;
                gap: 16px;
                padding-top: 16px;
                border-top: 1px solid var(--border-color);
                align-items: flex-end;
                width: 100%;
            }

            .filter-group {
                display: flex;
                flex-direction: column;
                gap: 6px;
                width: 100%;
            }

            .filter-group label {
                font-size: 11px;
                font-weight: 700;
                color: var(--text-muted);
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }

            .filter-control {
                padding: 10px 12px;
                font-size: 14px;
                border: 1px solid var(--border-color);
                border-radius: 8px;
                outline: none;
                background: #ffffff;
                color: var(--text-main);
                width: 100%;
                height: 42px;
            }

            .date-range-split {
                display: flex;
                align-items: center;
                gap: 8px;
                width: 100%;
            }

            .date-range-split input[type="date"] {
                flex: 1;
                min-width: 0;
            }

            .table-container {
                background: #ffffff;
                border-radius: 12px;
                border: 1px solid var(--border-color);
                box-shadow: var(--shadow-sm);
                overflow: hidden;
                margin-bottom: 40px; /* Provides space between the table bottom and the window frame */
            }

            table {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
            }

            th {
                background: #ffffff;
                padding: 16px 24px;
                color: var(--text-muted);
                font-size: 13px;
                font-weight: 600;
                border-bottom: 1px solid var(--border-color);
            }

            td {
                padding: 16px 24px;
                border-bottom: 1px solid var(--border-color);
                font-size: 14px;
                color: var(--text-main);
                vertical-align: middle;
            }

            tr:last-child td {
                border-bottom: none;
            }

            .patient-meta {
                display: flex;
                flex-direction: column;
                gap: 2px;
            }

            .patient-name {
                font-weight: 600;
                color: var(--text-main);
            }

            .patient-id {
                font-size: 12px;
                color: var(--text-muted);
            }

            .status-pill {
                padding: 6px 14px;
                border-radius: 50px;
                font-size: 13px;
                font-weight: 600;
                display: inline-flex;
                align-items: center;
            }

            .confirmed {
                background: #e6f7ed;
                color: #00aa45;
            }
            .scheduled {
                background: #fff9e6;
                color: #f0a500;
            }
            .pending {
                background: #fff3eb;
                color: #ff7a00;
            }
            .completed {
                background: #f1f5f9;
                color: #475569;
            }
            .cancelled {
                background: #fef2f2;
                color: #ef4444;
            }

            .btn-edit {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                background: #ffffff;
                border: 1px solid var(--border-color);
                border-radius: 6px;
                padding: 6px 16px;
                color: var(--text-main);
                font-weight: 500;
                font-size: 14px;
                text-decoration: none;
                transition: background 0.2s;
            }

            .btn-edit:hover {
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
                <% String v = (String) request.getAttribute("currentView");%>
                <a href="StaffController?view=dashboard" class="<%= "dashboard".equals(v) || v == null ? "active" : ""%>">Dashboard</a>
                <a href="StaffController?view=appointments" class="<%= "appointments".equals(v) ? "active" : ""%>">Appointments</a>
                <a href="StaffController?view=patients" class="<%= "patients".equals(v) ? "active" : ""%>">Patients</a>
                <a href="StaffController?view=reports" class="<%= "reports".equals(v) ? "active" : ""%>">Reports</a>
                <a href="LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>

        <div class="page-content-wrapper">
            <div class="container">
                <div class="page-header-block">
                    <h2 class="page-title">Appointment Management</h2>
                </div>

                <div class="search-filter-panel">
                    <div class="panel-top-row">
                        <div class="search-container">
                            <i class="fas fa-search"></i>
                            <input type="text" id="dashboardSearch" class="search-input" placeholder="Search by patient name or ID..." onkeyup="processClientSideFilter()">
                        </div>
                        <div class="filter-actions">
                            <button class="btn-filter" id="filterToggleBtn" onclick="toggleFilterDrawer()">
                                <i class="fas fa-sliders-h"></i> Filter
                            </button>
                            <button class="btn-green" onclick="location.href = 'StaffController?action=walkInForm'">+ New Appointment</button>
                        </div>
                    </div>

                    <div class="advanced-filter-drawer" id="filterDrawer">
                        <div class="filter-group">
                            <label>Status</label>
                            <select id="filterStatus" class="filter-control" onchange="processClientSideFilter()">
                                <option value="ALL">All Statuses</option>
                                <option value="Confirmed">Confirmed</option>
                                <option value="Pending">Pending</option>
                                <option value="Cancelled">Cancelled</option>
                                <option value="Completed">Completed</option>
                            </select>
                        </div>

                        <div class="filter-group">
                            <label>Date Range</label>
                            <div class="date-range-split">
                                <input type="date" id="filterStartDate" class="filter-control" onchange="processClientSideFilter()">
                                <span style="color: var(--text-muted); font-size:12px;">to</span>
                                <input type="date" id="filterEndDate" class="filter-control" onchange="processClientSideFilter()">
                            </div>
                        </div>

                        <div class="filter-group">
                            <label>Practitioner / Doctor</label>
                            <select id="filterDoctor" class="filter-control" onchange="processClientSideFilter()">
                                <option value="ALL">All Doctors</option>
                                <option value="Dr. Sarah Rahman">Dr. Sarah Rahman</option>
                                <option value="Dr. Alex Wong">Dr. Alex Wong</option>
                                <option value="Dr. John Doe">Dr. John Doe</option>
                                <option value="Dr. Jane Smith">Dr. Jane Smith</option>
                                <option value="Dr. David Lee">Dr. David Lee</option>
                                <option value="Dr. Siti Aminah">Dr. Siti Aminah</option>
                                <option value="Dr. Michael Chang">Dr. Michael Chang</option>
                                <option value="Dr. Priya Nair">Dr. Priya Nair</option>
                                <option value="Dr. Ahmad Razak">Dr. Ahmad Razak</option>
                                <option value="Dr. Emily Watson">Dr. Emily Watson</option>
                            </select>
                        </div>

                        <div class="filter-group">
                            <label>Medical Service Type</label>
                            <select id="filterService" class="filter-control" onchange="processClientSideFilter()">
                                <option value="ALL">All Services</option>
                                <option value="General Consultation">General Consultation</option>
                                <option value="Mental Health Counseling">Mental Health Counseling</option>
                                <option value="Vaccination">Vaccination</option>
                                <option value="Physical Exam">Physical Exam</option>
                                <option value="Lab Tests">Lab Tests</option>
                                <option value="Prescription Refill">Prescription Refill</option>
                            </select>
                        </div>
                    </div>
                </div>

                <div class="table-container">
                    <table id="appointmentsTable">
                        <thead>
                            <tr>
                                <th>Date & Time</th>
                                <th>Patient Details</th>
                                <th>Doctor</th>
                                <th>Service</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                List<Appointment> appts = (List<Appointment>) request.getAttribute("allAppointments");
                                if (appts != null && !appts.isEmpty()) {
                                    for (Appointment a : appts) {
                                        String status = a.getStatus() != null ? a.getStatus() : "Pending";
                                        String statusClass = "pending";

                                        if (status.equalsIgnoreCase("Confirmed")) {
                                            statusClass = "confirmed";
                                        } else if (status.equalsIgnoreCase("Scheduled")) {
                                            statusClass = "scheduled";
                                        } else if (status.equalsIgnoreCase("Completed")) {
                                            statusClass = "completed";
                                        } else if (status.equalsIgnoreCase("Cancelled")) {
                                            statusClass = "cancelled";
                                        }

                                        String patientName = a.getStudentName();
                                        if (patientName == null || patientName.trim().isEmpty()) {
                                            patientName = "Patient ID: " + a.getStudentId();
                                        }
                            %>
                            <tr class="appointment-row" 
                                data-id="<%= a.getStudentId().toLowerCase()%>"
                                data-name="<%= patientName.toLowerCase()%>"
                                data-status="<%= status%>"
                                data-date="<%= a.getDate()%>"
                                data-doctor="<%= a.getDoctorName()%>"
                                data-service="<%= a.getService()%>">
                                <td>
                                    <strong><%= a.getDate()%></strong><br>
                                    <span style="color: var(--text-muted); font-size: 12px;"><%= a.getTime()%></span>
                                </td>
                                <td>
                                    <div class="patient-meta">
                                        <span class="patient-name"><%= patientName%></span>
                                        <span class="patient-id"><%= a.getStudentId()%></span>
                                    </div>
                                </td>
                                <td><%= a.getDoctorName()%></td>
                                <td><%= a.getService()%></td>
                                <td>
                                    <span class="status-pill <%= statusClass%>"><%= status%></span>
                                </td>
                                <td>
                                    <a href="StaffController?action=edit&id=<%= a.getId()%>" class="btn-edit">Edit</a>
                                </td>
                            </tr>
                            <%
                                }
                            } else {
                            %>
                            <tr id="noRecordsRow">
                                <td colspan="6" style="text-align: center; padding: 40px; color: var(--text-muted);">
                                    No appointments found
                                </td>
                            </tr>
                            <% }%>
                            <tr id="jsNoRecordsRow" style="display: none;">
                                <td colspan="6" style="text-align: center; padding: 40px; color: var(--text-muted);">
                                    No scheduled records match your selection filters criteria.
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <script>
            function toggleFilterDrawer() {
                var drawer = document.getElementById("filterDrawer");
                var btn = document.getElementById("filterToggleBtn");
                if (window.getComputedStyle(drawer).display === "grid") {
                    drawer.style.display = "none";
                    btn.classList.remove("active-toggle");
                } else {
                    drawer.style.display = "grid";
                    btn.classList.add("active-toggle");
                }
            }

            function processClientSideFilter() {
                var searchQuery = document.getElementById("dashboardSearch").value.toLowerCase();
                var selectedStatus = document.getElementById("filterStatus").value;
                var selectedDoctor = document.getElementById("filterDoctor").value;
                var selectedService = document.getElementById("filterService").value;
                var startDateStr = document.getElementById("filterStartDate").value;
                var endDateStr = document.getElementById("filterEndDate").value;

                var rows = document.getElementsByClassName("appointment-row");
                var visibleCount = 0;

                for (var i = 0; i < rows.length; i++) {
                    var row = rows[i];

                    var rowId = row.getAttribute("data-id");
                    var rowName = row.getAttribute("data-name");
                    var rowStatus = row.getAttribute("data-status");
                    var rowDate = row.getAttribute("data-date");
                    var rowDoctor = row.getAttribute("data-doctor");
                    var rowService = row.getAttribute("data-service");

                    var matchesSearch = rowId.includes(searchQuery) || rowName.includes(searchQuery);
                    var matchesStatus = (selectedStatus === "ALL" || rowStatus === selectedStatus);
                    var matchesDoctor = (selectedDoctor === "ALL" || rowDoctor === selectedDoctor);
                    var matchesService = (selectedService === "ALL" || rowService === selectedService);

                    var matchesDateRange = true;
                    if (startDateStr || endDateStr) {
                        var checkDate = new Date(rowDate);
                        checkDate.setHours(0, 0, 0, 0);

                        if (startDateStr) {
                            var startLimit = new Date(startDateStr);
                            startLimit.setHours(0, 0, 0, 0);
                            if (checkDate < startLimit)
                                matchesDateRange = false;
                        }
                        if (endDateStr) {
                            var endLimit = new Date(endDateStr);
                            endLimit.setHours(0, 0, 0, 0);
                            if (checkDate > endLimit)
                                matchesDateRange = false;
                        }
                    }

                    if (matchesSearch && matchesStatus && matchesDoctor && matchesService && matchesDateRange) {
                        row.style.display = "";
                        visibleCount++;
                    } else {
                        row.style.display = "none";
                    }
                }

                var fallbackRow = document.getElementById("jsNoRecordsRow");
                if (fallbackRow) {
                    fallbackRow.style.display = (visibleCount === 0 && rows.length > 0) ? "" : "none";
                }
            }
        </script>
    </body>
</html>