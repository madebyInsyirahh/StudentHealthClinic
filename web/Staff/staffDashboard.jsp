<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.model.Appointment" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Staff Portal - Student Health Clinic</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
        <style>
            /* =========================================
               1. GLOBAL STYLES & THEME INITIALIZATION
            ========================================= */
            :root {
                --staff-green: #008744;
                --staff-green-light: #e6f3ec;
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
                min-height: 100vh;
                display: flex;
                flex-direction: column;
            }

            /* =========================================
               2. TOP NAVIGATION BAR (HEADER)
            ========================================= */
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
                letter-spacing: -0.02em;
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

            .logout-link:hover {
                background: #fef2f2 !important;
            }

            /* =========================================
               3. CORE LAYOUT & CONTAINER
            ========================================= */
            .container {
                max-width: 1280px;
                width: 100%;
                margin: 0 auto;
                padding: 32px 5%;
                flex: 1;
            }

            .page-header-block {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 28px;
            }

            .page-title {
                font-size: 24px;
                font-weight: 700;
                color: var(--text-main);
                letter-spacing: -0.02em;
            }

            /* =========================================
               4. STATISTICAL METRIC CARDS
            ========================================= */
            .card-row {
                display: grid;
                grid-template-columns: repeat(4, 1fr);
                gap: 20px;
                margin-bottom: 32px;
            }

            .stat-card {
                background: #ffffff;
                padding: 24px;
                border-radius: 14px;
                border: 1px solid var(--border-color);
                box-shadow: var(--shadow-sm);
                display: flex;
                flex-direction: column;
                justify-content: space-between;
                position: relative;
                overflow: hidden;
            }

            .stat-card::before {
                content: '';
                position: absolute;
                top: 0;
                left: 0;
                width: 4px;
                height: 100%;
                background: transparent;
            }

            .stat-card:nth-child(1)::before {
                background: #3b82f6;
            }
            .stat-card:nth-child(2)::before {
                background: #eab308;
            }
            .stat-card:nth-child(3)::before {
                background: #10b981;
            }
            .stat-card:nth-child(4)::before {
                background: #6366f1;
            }

            .stat-card span {
                font-size: 13px;
                font-weight: 600;
                color: var(--text-muted);
                text-transform: uppercase;
                letter-spacing: 0.05em;
                margin-bottom: 8px;
            }

            .stat-card h1 {
                margin: 0;
                font-size: 32px;
                font-weight: 700;
                color: var(--text-main);
                line-height: 1.1;
            }

            /* =========================================
               5. DATA TABLES & CONTENT BOXES
            ========================================= */
            .content-panel {
                background: #ffffff;
                border-radius: 14px;
                border: 1px solid var(--border-color);
                box-shadow: var(--shadow-sm);
                overflow: hidden;
                margin-bottom: 24px;
            }

            .panel-header-row {
                display: flex;
                justify-content: space-between;
                align-items: center;
                padding: 20px 24px;
                border-bottom: 1px solid var(--border-color);
                background: #ffffff;
            }

            .panel-title {
                font-size: 16px;
                font-weight: 600;
                color: var(--text-main);
            }

            /* Table Formatting */
            table {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
                table-layout: fixed;
            }

            th {
                background: #f8fafc;
                padding: 14px 18px;
                color: var(--text-muted);
                font-size: 11px;
                font-weight: 600;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                border-bottom: 1px solid var(--border-color);
            }

            td {
                padding: 16px 18px;
                border-bottom: 1px solid var(--border-color);
                font-size: 14px;
                color: var(--text-main);
                vertical-align: middle;
                word-wrap: break-word;
            }

            /* UPDATED: Balanced layout sizes to expand Status and Action view columns */
            .col-date   {
                width: 14%;
                min-width: 115px;
            }
            .col-id     {
                width: 10%;
                min-width: 85px;
            }
            .col-name   {
                width: 18%;
                min-width: 140px;
            }
            .col-doc    {
                width: 16%;
                min-width: 130px;
            }
            .col-srv    {
                width: 14%;
                min-width: 120px;
            }
            .col-status {
                width: 14%;
                min-width: 120px;
            }
            .col-action {
                width: 14%;
                min-width: 110px;
            }

            tr:last-child td {
                border-bottom: none;
            }

            tr:hover td {
                background: #f8fafc;
            }

            /* Status Pills Mapping Colors */
            .status-pill {
                padding: 5px 12px;
                border-radius: 12px;
                font-size: 12px;
                font-weight: 600;
                display: inline-flex;
                align-items: center;
                white-space: nowrap; /* Ensures status badges never clip text lines */
            }

            .confirmed {
                background: #e6f4ea;
                color: #1e7e34;
            }
            .pending {
                background: #fff7ed;
                color: #ea580c;
            }
            .rescheduled {
                background: #eff6ff;
                color: #1d4ed8;
            }
            .completed {
                background: #f1f5f9;
                color: #475569;
            }
            .cancelled {
                background: #fef2f2;
                color: #b91c1c;
            }

            /* =========================================
               6. ACTION BUTTONS
            ========================================= */
            .btn-blue {
                background: #2b6df5;
                color: #ffffff;
                border: none;
                padding: 10px 18px;
                border-radius: 8px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                display: inline-flex;
                align-items: center;
                gap: 8px;
                transition: background 0.2s ease;
            }

            .btn-blue:hover {
                background: #1d53c9;
            }

            .btn-action-outline {
                background: #ffffff;
                color: var(--text-main);
                border: 1px solid var(--border-color);
                padding: 6px 16px;
                border-radius: 6px;
                font-size: 13px;
                font-weight: 500;
                cursor: pointer;
                transition: all 0.2s ease;
                text-decoration: none;
                display: inline-block;
                text-align: center;
                width: auto;
                white-space: nowrap; /* UPDATED: Locks the text into a single cohesive line */
            }

            .btn-action-outline:hover {
                background: #f1f5f9;
                border-color: #cbd5e1;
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

        <div class="container">

            <% if ("dashboard".equals(v) || v == null) {%>
            <div class="page-header-block">
                <h2 class="page-title">Staff Dashboard</h2>
            </div>

            <div class="card-row">
                <div class="stat-card">
                    <span>Today's Appointments</span>
                    <h1><%= request.getAttribute("todayCount") != null ? request.getAttribute("todayCount") : "0"%></h1>
                </div>
                <div class="stat-card">
                    <span>Patients Waiting</span>
                    <h1><%= request.getAttribute("waitingCount") != null ? request.getAttribute("waitingCount") : "0"%></h1>
                </div>
                <div class="stat-card">
                    <span>Pending Requests</span>
                    <h1><%= request.getAttribute("pendingCount") != null ? request.getAttribute("pendingCount") : "0"%></h1>
                </div>
                <div class="stat-card">
                    <span>Notifications</span>
                    <h1><%= request.getAttribute("notifCount") != null ? request.getAttribute("notifCount") : "0"%></h1>
                </div>
            </div>

            <div class="content-panel">
                <div class="panel-header-row">
                    <strong class="panel-title">Today's Appointments</strong>
                    <button class="btn-blue" onclick="location.href = 'StaffController?action=walkInForm'">Add Walk-in</button>
                </div>

                <div style="overflow-x: auto; width: 100%;">
                    <table>
                        <thead>
                            <tr>
                                <th class="col-date">Date & Time</th>
                                <th class="col-id">Patient ID</th>
                                <th class="col-name">Patient Name</th>
                                <th class="col-doc">Assigned Practitioner</th>
                                <th class="col-srv">Medical Service</th>
                                <th class="col-status">Current Status</th>
                                <th class="col-action">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                List<Appointment> todayList = (List<Appointment>) request.getAttribute("todayAppointments");
                                if (todayList != null && !todayList.isEmpty()) {
                                    for (Appointment a : todayList) {
                                        String pillClass = "pending";
                                        if ("Confirmed".equalsIgnoreCase(a.getStatus())) {
                                            pillClass = "confirmed";
                                        } else if ("Rescheduled".equalsIgnoreCase(a.getStatus())) {
                                            pillClass = "rescheduled";
                                        } else if ("Completed".equalsIgnoreCase(a.getStatus())) {
                                            pillClass = "completed";
                                        } else if ("Cancelled".equalsIgnoreCase(a.getStatus())) {
                                            pillClass = "cancelled";
                                        }
                            %>
                            <tr>
                                <td>
                                    <strong><%= a.getDate()%></strong><br>
                                    <span style="color: var(--text-muted); font-size: 12px;"><%= a.getTime()%></span>
                                </td>
                                <td>
                                    <strong><%= a.getStudentId()%></strong>
                                </td>
                                <td>
                                    <span style="font-weight: 500;"><%= a.getStudentName() != null ? a.getStudentName() : "N/A"%></span>
                                </td>
                                <td><%= a.getDoctorName()%></td>
                                <td><%= a.getService()%></td>
                                <td><span class="status-pill <%= pillClass%>"><%= a.getStatus()%></span></td>
                                <td>
                                    <a href="StaffController?action=edit&id=<%= a.getId()%>" class="btn-action-outline">Manage</a>
                                </td>
                            </tr>
                            <%
                                }
                            } else {
                            %>
                            <tr>
                                <td colspan="7" style="text-align: center; color: var(--text-muted); padding: 32px 24px;">
                                    There are no appointments scheduled for today.
                                </td>
                            </tr>
                            <%
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>
            <% }%>
        </div>
    </body>
</html>