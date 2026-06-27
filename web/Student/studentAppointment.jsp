<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="com.model.Message" %>
<%
    HttpSession currentSession = request.getSession(false);
    if (currentSession == null || currentSession.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    User user = (User) currentSession.getAttribute("user");

    // Dynamic Logic: Determine if there are any unread messages to display the red dot
    List<Message> navMessages = (List<Message>) request.getAttribute("Messages");
    boolean hasUnread = false;
    if (navMessages != null) {
        for (Message m : navMessages) {
            if (!m.isRead()) {
                hasUnread = true;
                break;
            }
        }
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Book Appointment - Health Clinic</title>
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

            .apt-navbar {
                background-color: #ffffff;
                width: 100%;
                padding: 12px 60px;
                display: flex;
                justify-content: space-between;
                align-items: center;
                border-bottom: 1px solid #e5e7eb;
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

            .apt-badge-container {
                position: relative;
            }

            .apt-notification-dot {
                position: absolute;
                top: -2px;
                right: -8px;
                width: 6px;
                height: 6px;
                background-color: #ef4444;
                border-radius: 50%;
            }

            .apt-main-layout {
                flex: 1;
                display: flex;
                flex-direction: column;
                align-items: center;
                padding: 40px 20px;
            }

            .apt-heading-group {
                text-align: center;
                margin-bottom: 30px;
            }

            .apt-heading-group h1 {
                font-size: 32px;
                font-weight: 700;
                color: #4338ca;
                margin-bottom: 6px;
            }

            .apt-heading-group p {
                font-size: 14px;
                color: #6b7280;
            }

            .apt-card {
                background: #ffffff;
                width: 100%;
                max-width: 680px;
                padding: 40px;
                border-radius: 24px;
                box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.05), 0 8px 10px -6px rgba(0, 0, 0, 0.05);
            }

            .apt-form-group {
                margin-bottom: 24px;
            }

            .apt-form-row {
                display: flex;
                gap: 20px;
                width: 100%;
            }

            .apt-flex-child {
                flex: 1;
            }

            .apt-field-label {
                display: flex;
                align-items: center;
                gap: 8px;
                font-size: 13px;
                font-weight: 600;
                margin-bottom: 10px;
            }

            .apt-lbl-blue {
                color: #4f46e5;
            }
            .apt-lbl-purple {
                color: #a855f7;
            }
            .apt-lbl-green {
                color: #10b981;
            }
            .apt-lbl-orange {
                color: #f97316;
            }
            .apt-lbl-lightblue {
                color: #3b82f6;
            }

            .apt-icon-badge {
                font-size: 12px;
                padding: 4px;
                border-radius: 6px;
                display: inline-flex;
                justify-content: center;
                align-items: center;
            }

            .apt-bg-blue {
                background: #eef2ff;
            }
            .apt-bg-purple {
                background: #fae8ff;
            }
            .apt-bg-green {
                background: #ecfdf5;
            }
            .apt-bg-orange {
                background: #fff7ed;
            }
            .apt-bg-lightblue {
                background: #eff6ff;
            }

            input[type="date"], select, textarea {
                width: 100%;
                padding: 14px 16px;
                border: 1px solid #e5e7eb;
                border-radius: 12px;
                background-color: #fafafa;
                font-size: 14px;
                color: #1f2937;
                outline: none;
                transition: all 0.2s ease;
            }

            input[type="date"]:focus, select:focus, textarea:focus {
                border-color: #6366f1;
                background-color: #ffffff;
                box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.1);
            }

            textarea {
                resize: none;
            }

            .apt-btn-submit {
                width: 100%;
                padding: 16px;
                border: none;
                border-radius: 14px;
                font-size: 15px;
                font-weight: 600;
                color: #ffffff;
                cursor: pointer;
                background: linear-gradient(135deg, #2563eb 0%, #d946ef 100%);
                box-shadow: 0 4px 12px rgba(37, 99, 235, 0.2);
                transition: transform 0.15s ease, opacity 0.2s ease;
                margin-top: 10px;
            }

            .apt-btn-submit:hover {
                opacity: 0.95;
                transform: translateY(-1px);
            }
            .alert-danger {
                background-color: #fee2e2;
                color: #ef4444;
                padding: 12px;
                border-radius: 8px;
                margin-bottom: 20px;
                font-size: 14px;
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
                <a href="StudentController?view=booking" class="apt-nav-item apt-active-pill">Booking</a>
                <a href="StudentController?view=viewAppointment" class="apt-nav-item">My Appointments</a>
                <a href="StudentController?view=messages" class="apt-nav-item apt-badge-container">
                    Notifications 
                    <% if (hasUnread) { %>
                    <span class="apt-notification-dot"></span>
                    <% }%>
                </a>
                <a href="LogoutServlet" class="apt-nav-item" style="color: red;">Logout</a>
            </nav>
        </header>

        <main class="apt-main-layout">
            <div class="apt-heading-group">
                <h1>Book an Appointment</h1>
                <p>Welcome back, <%= user.getFullName()%> — Schedule your visit with our healthcare professionals</p>
            </div>

            <div class="apt-card">
                <% if (request.getAttribute("error") != null) {%>
                <div class="alert-danger"><%= request.getAttribute("error")%></div>
                <% }%>

                <form action="StudentController" method="POST">
                    <input type="hidden" name="action" value="bookNow">

                    <div class="apt-form-group">
                        <label class="apt-field-label apt-lbl-blue">
                            <span class="apt-icon-badge apt-bg-blue">📋</span> Select Service
                        </label>
                        <select name="service" required>
                            <option value="" disabled selected hidden>Choose a service...</option>
                            <option value="General Consultation">General Consultation</option>
                            <option value="Mental Health Counseling">Mental Health Counseling</option>
                            <option value="Vaccination">Vaccination</option>
                            <option value="Physical Exam">Physical Exam</option>
                            <option value="Lab Tests">Lab Tests</option>
                            <option value="Prescription Refill">Prescription Refill</option>
                        </select>
                    </div>

                    <div class="apt-form-group">
                        <label class="apt-field-label apt-lbl-purple">
                            <span class="apt-icon-badge apt-bg-purple">👤</span> Preferred Doctor
                        </label>
                        <select id="doctorSelect" name="doctor" required>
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

                    <div class="apt-form-row">
                        <div class="apt-form-group apt-flex-child">
                            <label class="apt-field-label apt-lbl-green">
                                <span class="apt-icon-badge apt-bg-green">📅</span> Date
                            </label>
                            <input type="date" id="appointmentDate" name="date" required>
                        </div>
                        <div class="apt-form-group apt-flex-child">
                            <label class="apt-field-label apt-lbl-orange">
                                <span class="apt-icon-badge apt-bg-orange">🕒</span> Time
                            </label>
                            <select id="timeSelect" name="time" required>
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

                    <div class="apt-form-group">
                        <label class="apt-field-label apt-lbl-lightblue">
                            <span class="apt-icon-badge apt-bg-lightblue">📝</span> Additional Notes (Optional)
                        </label>
                        <textarea name="notes" rows="4" placeholder="Describe your symptoms or reason for visit..."></textarea>
                    </div>
                    <button type="submit" class="apt-btn-submit">Confirm Booking</button>
                </form>
            </div>
        </main>

        <script>
            // Enforce minimum booking date boundaries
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

            const doctorSelect = document.getElementById('doctorSelect');
            const timeSelect = document.getElementById('timeSelect');

            // Helper function to convert "hh:mm AM/PM" string into minutes from midnight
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
            // 🔄 DUAL FILTER: INTERCEPTS PAST TIMES AND ALREADY BOOKED DATABASE SLOTS
            // ==========================================================================
            function updateAvailableSlots() {
                const docVal = doctorSelect.value;
                const dateVal = dateInput.value;

                if (!dateVal)
                    return;

                const now = new Date();
                const currentMinutes = (now.getHours() * 60) + now.getMinutes();
                const isToday = (dateVal === strictMinDate);

                // FIXED: Explicit Context Root Mapping added to guarantee correct request endpoint delivery
                fetch('${pageContext.request.contextPath}/StudentController?action=checkTakenSlots&doctor=' + encodeURIComponent(docVal) + '&date=' + encodeURIComponent(dateVal))
                        .then(response => response.json())
                        .then(busyTimes => {

                            for (let option of timeSelect.options) {
                                if (!option.value)
                                    continue; // Skip placeholder text choice

                                const optionMinutes = convertTimeToMinutes(option.value);

                                if (isToday && optionMinutes < currentMinutes) {
                                    // Rule 1: Slot has physically passed for today
                                    option.disabled = true;
                                    option.text = option.value + " (Past)";
                                } else if (busyTimes.includes(option.value)) {
                                    // Rule 2: Slot belongs to another confirmed database record
                                    option.disabled = true;
                                    option.text = option.value + " (Booked)";
                                } else {
                                    // Slot is open and valid!
                                    option.disabled = false;
                                    option.text = option.value;
                                }

                                // Safety reset: if their active selection was disabled by the scan, clear it
                                if (option.disabled && timeSelect.value === option.value) {
                                    timeSelect.value = "";
                                }
                            }
                        })
                        .catch(err => console.error("Error loading slot ledger records via controller:", err));
            }

            // Bind real-time tracking handlers across selection components
            doctorSelect.addEventListener('change', updateAvailableSlots);
            dateInput.addEventListener('change', updateAvailableSlots);

            // Trigger filter immediately on load in case the browser caches field inputs
            window.addEventListener('DOMContentLoaded', updateAvailableSlots);
        </script>
    </body>
</html>