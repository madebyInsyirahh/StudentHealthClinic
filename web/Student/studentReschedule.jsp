<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.Appointment" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Reschedule Appointment - Student Health Clinic</title>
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

            /* --- Global Application Navigation Bar matching viewAppointment.jsp --- */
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

            /* --- Main Content Portal Workspace Container Structure --- */
            .dashboard-container {
                flex: 1;
                width: 100%;
                max-width: 800px;
                margin: 0 auto;
                padding: 40px 20px;
            }

            .back-link {
                display: inline-flex;
                align-items: center;
                gap: 6px;
                text-decoration: none;
                color: #4b5563;
                font-size: 14px;
                font-weight: 500;
                margin-bottom: 20px;
                transition: color 0.2s;
            }

            .back-link:hover {
                color: #111827;
            }

            .page-title {
                font-size: 32px;
                font-weight: 700;
                color: #4f46e5;
                margin-bottom: 6px;
            }

            .page-subtitle {
                font-size: 14px;
                color: #6b7280;
                margin-bottom: 30px;
            }

            .form-card {
                background: #ffffff;
                border-radius: 24px;
                padding: 35px;
                box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.02), 0 8px 10px -6px rgba(0, 0, 0, 0.02);
                border: 1px solid rgba(229, 231, 235, 0.5);
            }

            /* Current Appointment Card Snapshot Layout */
            .current-apt-box {
                background-color: #f8fafc;
                border: 1px solid #e2e8f0;
                border-radius: 16px;
                padding: 20px;
                margin-bottom: 30px;
            }

            .context-label {
                display: inline-block;
                font-size: 11px;
                font-weight: 700;
                color: #2563eb;
                background-color: #eff6ff;
                padding: 4px 10px;
                border-radius: 8px;
                text-transform: uppercase;
                margin-bottom: 12px;
            }

            .current-service {
                font-size: 20px;
                font-weight: 700;
                color: #1f2937;
                margin-bottom: 4px;
            }

            .current-doctor {
                font-size: 14px;
                color: #4b5563;
                margin-bottom: 16px;
            }

            .current-meta-pills {
                display: flex;
                gap: 12px;
            }

            .meta-pill {
                display: inline-flex;
                align-items: center;
                gap: 6px;
                background: #ffffff;
                border: 1px solid #e5e7eb;
                padding: 8px 14px;
                border-radius: 10px;
                font-size: 13px;
                font-weight: 600;
                color: #374151;
            }

            .section-divider {
                border: 0;
                height: 1px;
                background: #e5e7eb;
                margin-bottom: 25px;
            }

            .form-section-heading {
                font-size: 18px;
                font-weight: 700;
                color: #4f46e5;
                margin-bottom: 20px;
            }

            /* Form Layout Grid Structure */
            .form-grid {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 20px;
                margin-bottom: 25px;
            }

            .form-group {
                display: flex;
                flex-direction: column;
                gap: 8px;
            }

            .form-group-full {
                grid-column: span 2;
            }

            .form-label {
                display: flex;
                align-items: center;
                gap: 6px;
                font-size: 13px;
                font-weight: 600;
                color: #374151;
            }

            .input-control {
                width: 100%;
                padding: 14px 16px;
                border: 1px solid #d1d5db;
                border-radius: 12px;
                font-size: 14px;
                color: #1f2937;
                background-color: #ffffff;
                outline: none;
                transition: border-color 0.15s ease, box-shadow 0.15s ease;
            }

            .input-control:focus {
                border-color: #4f46e5;
                box-shadow: 0 0 0 3px rgba(79, 70, 229, 0.1);
            }

            textarea.input-control {
                resize: none;
                min-height: 110px;
            }

            /* Operational Interaction Panel */
            .action-panel {
                display: flex;
                align-items: center;
                gap: 15px;
                margin-top: 30px;
            }

            .btn-submit {
                flex: 1;
                padding: 16px;
                border: none;
                border-radius: 14px;
                font-size: 15px;
                font-weight: 600;
                color: #ffffff;
                background: linear-gradient(135deg, #2563eb 0%, #d946ef 100%);
                box-shadow: 0 4px 15px rgba(37, 99, 235, 0.2);
                cursor: pointer;
                transition: opacity 0.2s ease, transform 0.1s ease;
            }

            .btn-submit:hover {
                opacity: 0.95;
            }

            .btn-submit:active {
                transform: scale(0.99);
            }

            .btn-back-cancel {
                padding: 16px 30px;
                border: 1px solid #d1d5db;
                border-radius: 14px;
                font-size: 15px;
                font-weight: 600;
                color: #374151;
                background-color: #ffffff;
                text-decoration: none;
                text-align: center;
                transition: background-color 0.2s;
            }

            .btn-back-cancel:hover {
                background-color: #f9fafb;
            }

            .alert-danger {
                background-color: #fee2e2;
                color: #ef4444;
                padding: 14px 16px;
                border-radius: 12px;
                margin-bottom: 25px;
                font-size: 14px;
                font-weight: 500;
                border: 1px solid #fca5a5;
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
                <a href="StudentController?view=messages" class="apt-nav-item">Notifications</a>
                <a href="LogoutServlet" class="apt-nav-item" style="color: red;">Logout</a>
            </nav>
        </header>

        <div class="dashboard-container">

            <%
                Appointment apt = (Appointment) request.getAttribute("appointment");
                if (apt != null) {
            %>

            <a href="StudentController?view=viewAppointment" class="back-link">← Back to My Appointments</a>

            <h1 class="page-title">Reschedule Appointment</h1>
            <p class="page-subtitle">Select a new date and time for your appointment</p>

            <div class="form-card">
                <% if (request.getAttribute("error") != null) {%>
                <div class="alert-danger">
                    ⚠️ <%= request.getAttribute("error")%>
                </div>
                <% }%>

                <div class="current-apt-box">
                    <span class="context-label">📋 Current Appointment</span>
                    <h2 class="current-service"><%= apt.getService()%></h2>
                    <p class="current-doctor">with <%= apt.getDoctorName()%></p>

                    <div class="current-meta-pills">
                        <span class="meta-pill">📅 <%= apt.getDate()%></span>
                        <span class="meta-pill">🕒 <%= apt.getTime()%></span>
                    </div>
                </div>

                <hr class="section-divider">

                <form action="StudentController" method="POST">
                    <input type="hidden" name="action" value="updateReschedule">
                    <input type="hidden" name="id" value="<%= apt.getId()%>">

                    <h3 class="form-section-heading">Select New Date & Time</h3>

                    <div class="form-grid">
                        <div class="form-group">
                            <label class="form-label">📅 New Date</label>
                            <input type="date" id="rescheduleDate" name="newDate" class="input-control" required>
                        </div>

                        <div class="form-group">
                            <label class="form-label">🕒 New Time</label>
                            <select id="timeSelect" name="newTime" class="input-control" required>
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

                        <div class="form-group form-group-full">
                            <label class="form-label">📝 Reason for Rescheduling (Optional)</label>
                            <textarea name="rescheduleReason" class="input-control" placeholder="Please let us know why you need to reschedule..."></textarea>
                        </div>
                    </div>

                    <div class="action-panel">
                        <button type="submit" class="btn-submit">Confirm Reschedule</button>
                        <a href="StudentController?view=viewAppointment" class="btn-back-cancel">Cancel</a>
                    </div>
                </form>
            </div>

            <%
            } else {
            %>
            <div class="form-card" style="text-align: center; color: #6b7280;">
                <p>Error: Appointment records details could not be found or processed correctly.</p>
                <a href="StudentController?view=viewAppointment" class="back-link" style="margin-top: 15px; display: inline-block;">Return to list</a>
            </div>
            <%
                }
            %>
        </div>

        <script>
            document.addEventListener("DOMContentLoaded", function () {
                const today = new Date();
                const yyyy = today.getFullYear();
                let mm = today.getMonth() + 1;
                let dd = today.getDate();

                if (mm < 10)
                    mm = '0' + mm;
                if (dd < 10)
                    dd = '0' + dd;

                const strictMinDate = yyyy + '-' + mm + '-' + dd;
                const dateInput = document.getElementById('rescheduleDate');
                const timeSelect = document.getElementById('timeSelect');

                if (dateInput) {
                    dateInput.setAttribute('min', strictMinDate);
                }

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
                // 🔄 LIVE CLIENT-SIDE ASYNC SYNCHRONIZATION FILTER FOR RESCHEDULING
                // ==========================================================================
                function filterPastTimeSlots() {
                    const selectedDate = dateInput.value;
                    const currentDoctorName = "<%= (apt != null) ? apt.getDoctorName() : ""%>";

                    if (!selectedDate || !timeSelect || !currentDoctorName)
                        return;

                    const now = new Date();
                    const currentMinutes = (now.getHours() * 60) + now.getMinutes();
                    const isToday = (selectedDate === strictMinDate);

                    // FIXED: Context Path applied here to resolve servlet destination without dependency breakages
                    fetch('${pageContext.request.contextPath}/StudentController?action=checkTakenSlots&doctor=' + encodeURIComponent(currentDoctorName) + '&date=' + encodeURIComponent(selectedDate))
                            .then(res => res.json())
                            .then(takenSlots => {
                                for (let option of timeSelect.options) {
                                    if (!option.value)
                                        continue;
                                    const optionMinutes = convertTimeToMinutes(option.value);

                                    if (isToday && optionMinutes < currentMinutes) {
                                        // Rule 1: Slot has passed for today
                                        option.disabled = true;
                                        option.text = option.value + " (Past)";
                                    } else if (takenSlots.includes(option.value)) {
                                        // Rule 2: Slot belongs to another patient context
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
                            .catch(err => console.error("Reschedule UI Synchronization error:", err));
                }

                if (dateInput) {
                    dateInput.addEventListener('change', filterPastTimeSlots);
                }

                // Trigger dynamic evaluation on startup loop check context parameters
                filterPastTimeSlots();
            });
        </script>
    </body>
</html>