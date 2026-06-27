<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.model.Appointment" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Create New Appointment - Staff Portal</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <style>
            :root {
                --staff-green: #008744;
                --staff-green-light: #e6f3ec;
                --primary-blue: #2563eb;
                --primary-blue-hover: #1d4ed8;
                --bg-primary: #f8fafc;
                --border-color: #cbd5e1;
                --text-main: #1e293b;
                --text-muted: #64748b;
                --shadow-sm: 0 1px 3px rgba(0,0,0,0.05);
            }

            * {
                box-sizing: border-box;
                margin: 0;
                padding: 0;
                font-family: 'Inter', sans-serif;
            }

            body {
                background-color: var(--bg-primary);
                color: var(--text-main);
                height: 100vh;
                overflow: hidden;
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
                border-bottom: 1px solid #e2e8f0;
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

            .page-content-wrapper {
                flex: 1;
                width: 100%;
                margin-top: 72px;
                overflow-y: auto;
                padding: 32px 0 60px 0;
                display: flex;
                justify-content: center;
            }
            .container {
                width: 100%;
                max-width: 680px;
                padding: 0 20px;
                display: flex;
                flex-direction: column;
            }
            .back-container {
                margin-bottom: 20px;
            }
            .back-link {
                text-decoration: none;
                color: var(--text-muted);
                font-size: 14px;
                font-weight: 500;
                display: inline-flex;
                align-items: center;
                gap: 6px;
                transition: color 0.2s;
            }
            .back-link:hover {
                color: var(--text-main);
            }
            .form-title {
                font-size: 24px;
                font-weight: 700;
                margin-bottom: 24px;
                letter-spacing: -0.02em;
                color: var(--text-main);
            }
            .form-card {
                background: #ffffff;
                width: 100%;
                padding: 32px;
                border-radius: 12px;
                border: 1px solid #e2e8f0;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
            }
            .form-group {
                display: flex;
                flex-direction: column;
                gap: 8px;
                margin-bottom: 20px;
            }
            .form-row-split {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 16px;
            }
            label {
                font-size: 14px;
                font-weight: 600;
                color: var(--text-main);
            }

            .input-control {
                width: 100%;
                padding: 12px 14px;
                border: 1px solid #cbd5e1;
                border-radius: 6px;
                font-size: 14px;
                color: var(--text-main);
                outline: none;
                background-color: #ffffff;
                transition: all 0.15s;
            }
            .input-control::placeholder {
                color: #94a3b8;
            }
            .input-control:focus {
                border-color: var(--primary-blue);
                box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15);
            }

            select.input-control {
                cursor: pointer;
                appearance: none;
                background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' fill='none' viewBox='0 0 24 24' stroke='%2364748b'%3E%3Cpath stroke-linecap='round' stroke-linejoin='round' stroke-width='2' d='M19 9l-7 7-7-7'/%3E%3C/svg%3E");
                background-repeat: no-repeat;
                background-position: right 14px center;
                background-size: 16px;
                padding-right: 40px;
            }
            textarea.input-control {
                resize: vertical;
                min-height: 100px;
            }
            .actions-panel {
                display: flex;
                flex-direction: column;
                gap: 12px;
                margin-top: 12px;
            }
            .btn-submit {
                width: 100%;
                padding: 12px;
                border: none;
                border-radius: 6px;
                font-size: 14px;
                font-weight: 600;
                color: #ffffff;
                background-color: var(--primary-blue);
                cursor: pointer;
                transition: background-color 0.2s;
            }
            .btn-submit:hover {
                background-color: var(--primary-blue-hover);
            }
            .btn-cancel {
                width: 100%;
                padding: 12px;
                border: 1px solid #e2e8f0;
                border-radius: 6px;
                font-size: 14px;
                font-weight: 500;
                color: var(--text-muted);
                background-color: #ffffff;
                text-align: center;
                text-decoration: none;
                transition: all 0.2s;
                cursor: pointer;
            }
            .btn-cancel:hover {
                background-color: #f8fafc;
                color: var(--text-main);
            }

            .realtime-indicator {
                font-size: 12px;
                font-weight: 500;
                margin-top: -2px;
                color: var(--text-muted);
                display: none;
            }
            .alert-danger {
                background-color: #fee2e2;
                color: #ef4444;
                padding: 12px;
                border-radius: 6px;
                margin-bottom: 20px;
                font-size: 14px;
                font-weight: 500;
                border: 1px solid #fca5a5;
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
                <a href="StaffController?view=dashboard" class="<%= "dashboard".equals(v) ? "active" : ""%>">Dashboard</a>
                <a href="StaffController?view=appointments" class="active">Appointments</a>
                <a href="StaffController?view=patients" class="<%= "patients".equals(v) ? "active" : ""%>">Patients</a>
                <a href="StaffController?view=reports" class="<%= "reports".equals(v) ? "active" : ""%>">Reports</a>
                <a href="LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>

        <div class="page-content-wrapper">
            <div class="container">

                <div class="back-container">
                    <a href="StaffController?view=appointments" class="back-link">← Back</a>
                </div>

                <h2 class="form-title">Create New Appointment</h2>

                <div class="form-card">
                    <% if (request.getAttribute("error") != null) {%>
                    <div class="alert-danger">⚠️ <%= request.getAttribute("error")%></div>
                    <% }%>

                    <form action="StaffController" method="POST">
                        <input type="hidden" name="action" value="submitWalkIn">

                        <div class="form-group">
                            <label for="patientId">Patient ID</label>
                            <input type="text" id="patientId" name="patientId" class="input-control" placeholder="Enter patient ID (e.g., S12345)" oninput="fetchPatientDataLive('id')" autocomplete="off" required>
                            <span id="idLookupStatus" class="realtime-indicator"></span>
                        </div>

                        <div class="form-group">
                            <label for="patientName">Patient Name</label>
                            <input type="text" id="patientName" name="patientName" class="input-control" placeholder="Enter patient name" oninput="fetchPatientDataLive('name')" autocomplete="off" required>
                            <span id="nameLookupStatus" class="realtime-indicator"></span>
                        </div>

                        <div class="form-group">
                            <label for="serviceType">Service Type</label>
                            <select id="serviceType" name="serviceType" class="input-control" required>
                                <option value="" disabled selected hidden>Choose a service...</option>
                                <option value="General Consultation">General Consultation</option>
                                <option value="Mental Health Counseling">Mental Health Counseling</option>
                                <option value="Vaccination">Vaccination</option>
                                <option value="Physical Exam">Physical Exam</option>
                                <option value="Lab Tests">Lab Tests</option>
                                <option value="Prescription Refill">Prescription Refill</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label for="assignDoctor">Assign Doctor</label>
                            <select id="assignDoctor" name="assignDoctor" class="input-control" required>
                                <option value="Any available doctor" selected>Any available doctor</option>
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

                        <div class="form-row-split">
                            <div class="form-group">
                                <label for="appointmentDate">Date</label>
                                <input type="date" id="appointmentDate" name="apptDate" class="input-control" required>
                            </div>
                            <div class="form-group">
                                <label for="apptTime">Time</label>
                                <select id="apptTime" name="apptTime" class="input-control" required>
                                    <option value="" disabled selected hidden>Select time...</option>
                                    <option value="08:00 AM">08:00 AM</option>
                                    <option value="08:30 AM">08:30 AM</option>
                                    <option value="09:00 AM">09:00 AM</option>
                                    <option value="09:30 AM">09:30 AM</option>
                                    <option value="10:00 AM">10:00 AM</option>
                                    <option value="10:30 AM">10:30 AM</option>
                                    <option value="11:00 AM">11:00 AM</option>
                                    <option value="11:30 AM">11:30 AM</option>
                                    <option value="12:00 PM">12:00 PM</option>
                                    <option value="12:30 PM">12:30 PM</option>
                                    <option value="02:00 PM">02:00 PM</option>
                                    <option value="02:30 PM">02:30 PM</option>
                                    <option value="03:00 PM">03:00 PM</option>
                                    <option value="03:30 PM">03:30 PM</option>
                                    <option value="04:00 PM">04:00 PM</option>
                                </select>
                            </div>
                        </div>

                        <div class="form-group">
                            <label for="notes">Notes</label>
                            <textarea id="notes" name="notes" class="input-control" placeholder="Describe your symptoms or reason for visit..."></textarea>
                        </div>

                        <div class="actions-panel">
                            <button type="submit" class="btn-submit">Create Appointment</button>
                            <a href="StaffController?view=appointments" class="btn-cancel">Cancel</a>
                        </div>
                    </form>
                </div>

            </div>
        </div>

        <script>
            const today = new Date();
            const yyyy = today.getFullYear();
            let mm = today.getMonth() + 1;
            let dd = today.getDate();

            if (mm < 10)
                mm = '0' + mm;
            if (dd < 10)
                dd = '0' + dd;

            const strictMinDate = yyyy + '-' + mm + '-' + dd;
            const dateInput = document.getElementById('appointmentDate');
            dateInput.setAttribute('min', strictMinDate);

            const doctorSelect = document.getElementById('assignDoctor');
            const timeSelect = document.getElementById('apptTime');

            function convertTimeToMinutes(timeStr) {
                const [time, modifier] = timeStr.split(' ');
                let [hours, minutes] = time.split(':').map(Number);
                if (hours === 12)
                    hours = 0;
                if (modifier === 'PM')
                    hours += 12;
                return (hours * 60) + minutes;
            }

            // ==========================================================================
            // 🔄 REALTIME CONFLICT LOOKUP FILTER ENGINE FOR CLINIC STAFF PORTAL
            // ==========================================================================
            function updateAvailableSlots() {
                const docVal = doctorSelect.value;
                const dateVal = dateInput.value;

                if (!dateVal)
                    return;

                const now = new Date();
                const currentMinutes = (now.getHours() * 60) + now.getMinutes();
                const isToday = (dateVal === strictMinDate);

                // Added dynamic absolute path resolution referencing the student base context api
                fetch('${pageContext.request.contextPath}/StudentController?action=checkTakenSlots&doctor=' + encodeURIComponent(docVal) + '&date=' + encodeURIComponent(dateVal))
                        .then(response => response.json())
                        .then(busyTimes => {
                            for (let option of timeSelect.options) {
                                if (!option.value)
                                    continue;
                                const optionMinutes = convertTimeToMinutes(option.value);

                                if (isToday && optionMinutes < currentMinutes) {
                                    option.disabled = true;
                                    option.text = option.value + " (Past)";
                                } else if (busyTimes.includes(option.value)) {
                                    option.disabled = true;
                                    option.text = option.value + " (Booked)";
                                } else {
                                    option.disabled = false;
                                    option.text = option.value;
                                }

                                if (option.disabled && timeSelect.value === option.value) {
                                    timeSelect.value = "";
                                }
                            }
                        })
                        .catch(err => console.error("Error loading slot records inside Staff view:", err));
            }

            doctorSelect.addEventListener('change', updateAvailableSlots);
            dateInput.addEventListener('change', updateAvailableSlots);
            window.addEventListener('DOMContentLoaded', updateAvailableSlots);

            // ==========================================================================
            // DUAL-DIRECTION PATIENT AUTOFILL AUTO-COMPLETION MODULE
            // ==========================================================================
            let typingTimer;
            function fetchPatientDataLive(triggeredBy) {
                clearTimeout(typingTimer);

                const idInput = document.getElementById("patientId");
                const nameInput = document.getElementById("patientName");
                const idStatus = document.getElementById("idLookupStatus");
                const nameStatus = document.getElementById("nameLookupStatus");

                const activeValue = (triggeredBy === 'id') ? idInput.value.trim() : nameInput.value.trim();
                const activeStatus = (triggeredBy === 'id') ? idStatus : nameStatus;

                if (triggeredBy === 'id') {
                    nameStatus.style.display = "none";
                } else {
                    idStatus.style.display = "none";
                }

                if (activeValue.length === 0) {
                    idInput.value = "";
                    nameInput.value = "";
                    idStatus.style.display = "none";
                    nameStatus.style.display = "none";
                    return;
                }

                if (activeValue.length < 3) {
                    activeStatus.style.display = "none";
                    return;
                }

                activeStatus.style.display = "block";
                activeStatus.style.color = "var(--text-muted)";
                activeStatus.innerText = "Searching patient ledger...";

                typingTimer = setTimeout(() => {
                    const currentActiveValue = (triggeredBy === 'id') ? idInput.value.trim() : nameInput.value.trim();
                    if (currentActiveValue.length === 0)
                        return;

                    const url = "StaffController?action=findPatientData&type=" + triggeredBy + "&value=" + encodeURIComponent(activeValue);

                    fetch(url)
                            .then(response => response.json())
                            .then(data => {
                                if (((triggeredBy === 'id') ? idInput.value.trim() : nameInput.value.trim()).length === 0)
                                    return;

                                if (data && data.success) {
                                    if (triggeredBy === 'id') {
                                        nameInput.value = data.patientName;
                                    } else {
                                        idInput.value = data.patientId;
                                    }
                                    activeStatus.style.color = "var(--staff-green)";
                                    activeStatus.innerText = "✓ Match found.";
                                } else {
                                    activeStatus.style.color = "#ef4444";
                                    activeStatus.innerText = "✕ No single exact profile match found.";
                                }
                            })
                            .catch(err => {
                                console.error("Autofill processing error:", err);
                                activeStatus.style.display = "none";
                            });
                }, 450);
            }
        </script>
    </body>
</html>