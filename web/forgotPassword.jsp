<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Student Health Clinic - Reset Password</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <style>
            * {
                margin: 0;
                padding: 0;
                box-sizing: border-box;
                font-family: 'Inter', system-ui, sans-serif;
            }

            body {
                background: linear-gradient(135deg, #4f46e5 0%, #d946ef 100%);
                min-height: 100vh;
                display: flex;
                justify-content: center;
                align-items: center;
                padding: 20px;
            }

            .auth-card {
                background: #ffffff;
                width: 100%;
                max-width: 500px;
                padding: 45px 45px 35px 45px;
                border-radius: 32px;
                box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
                text-align: center;
                position: relative;
            }

            .auth-logo-badge {
                background: #ffffff;
                width: 72px;
                height: 72px;
                border-radius: 20px;
                display: inline-flex;
                justify-content: center;
                align-items: center;
                box-shadow: 0 10px 20px rgba(0, 0, 0, 0.08);
                margin-bottom: 20px;
                overflow: hidden;
                padding: 6px;
                border: 1px solid #f0f1f3;
            }

            .auth-logo-img {
                width: 100%;
                height: 100%;
                object-fit: contain;
            }

            .auth-card h2 {
                font-size: 30px;
                font-weight: 700;
                color: #4f46e5;
                letter-spacing: -0.5px;
                margin-bottom: 8px;
            }

            .auth-subtitle {
                font-size: 14px;
                color: #6b7280;
                margin-bottom: 25px;
            }

            .auth-input-wrapper {
                text-align: left;
                margin-bottom: 18px;
            }

            .auth-input-wrapper label {
                display: block;
                font-size: 13px;
                font-weight: 600;
                color: #4b5563;
                margin-bottom: 6px;
            }

            .auth-field-container {
                position: relative;
                display: flex;
                align-items: center;
            }

            .auth-input-icon {
                position: absolute;
                left: 16px;
                font-size: 14px;
                color: #9ca3af;
                pointer-events: none;
            }

            .auth-card input[type="text"],
            .auth-card input[type="password"],
            .auth-card select {
                width: 100%;
                padding: 14px 48px;
                border: 1px solid #f0f1f3;
                border-radius: 14px;
                background-color: #fafbfc;
                font-size: 14px;
                color: #1f2937;
                outline: none;
                transition: all 0.2s ease;
                appearance: none;
            }

            .auth-card select {
                background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='%239ca3af' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polyline points='6 9 12 15 18 9'></polyline></svg>");
                background-repeat: no-repeat;
                background-position: right 16px center;
                background-size: 16px;
            }

            .auth-card input:focus,
            .auth-card select:focus {
                border-color: #6366f1;
                background-color: #ffffff;
                box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.08);
            }

            .auth-error-msg {
                color: #ef4444;
                font-size: 13px;
                font-weight: 500;
                margin-bottom: 15px;
                text-align: left;
            }

            .auth-success-msg {
                color: #10b981;
                font-size: 13px;
                font-weight: 600;
                margin-bottom: 15px;
                text-align: left;
                background-color: #ecfdf5;
                padding: 12px;
                border-radius: 10px;
                border: 1px solid #a7f3d0;
            }

            .auth-btn-submit {
                width: 100%;
                padding: 16px;
                border: none;
                border-radius: 16px;
                font-size: 15px;
                font-weight: 600;
                color: #ffffff;
                cursor: pointer;
                background: linear-gradient(90deg, #2563eb 0%, #d946ef 100%);
                box-shadow: 0 4px 15px rgba(37, 99, 235, 0.2);
                margin-top: 10px;
                margin-bottom: 20px;
                transition: transform 0.15s ease, opacity 0.2s ease;
            }

            .auth-btn-submit:hover {
                opacity: 0.95;
                transform: translateY(-1px);
            }

            .auth-home-link {
                display: inline-block;
                color: #9ca3af;
                font-size: 13px;
                text-decoration: none;
            }

            .auth-home-link:hover {
                color: #4b5563;
            }
        </style>
    </head>
    <body>
        <div class="auth-card">
            <div class="auth-logo-badge">
                <img src="Images/LogoUMT.png" alt="UMT Logo" class="auth-logo-img">
            </div>

            <h2>Reset Password</h2>
            <p class="auth-subtitle">Verify your account details and set your new password directly.</p>

            <form action="LoginServlet" method="post" onsubmit="return validateForm()">
                <input type="hidden" name="action" value="unifiedResetPassword">

                <div class="auth-input-wrapper">
                    <label id="idLabel">Student ID</label>
                    <div class="auth-field-container">
                        <span class="auth-input-icon">👤</span>
                        <input type="text" id="userId" name="userId" value="<%= request.getParameter("userId") != null ? request.getParameter("userId") : ""%>" placeholder="Enter your student ID" required>
                    </div>
                </div>

                <div class="auth-input-wrapper">
                    <label>Role</label>
                    <div class="auth-field-container">
                        <span id="roleIcon" class="auth-input-icon">🎓</span>
                        <select name="role" id="roleSelect">
                            <option value="student" <%= "student".equals(request.getParameter("role")) ? "selected" : ""%>>&nbsp;Student</option>
                            <option value="staff" <%= "staff".equals(request.getParameter("role")) ? "selected" : ""%>>&nbsp;Staff</option>
                            <option value="doctor" <%= "doctor".equals(request.getParameter("role")) ? "selected" : ""%>>&nbsp;Doctor</option>
                        </select>
                    </div>
                </div>

                <div class="auth-input-wrapper">
                    <label>New Password</label>
                    <div class="auth-field-container">
                        <span class="auth-input-icon">🔒</span>
                        <input type="password" id="newPassword" name="newPassword" placeholder="Minimum 6 characters" required>
                    </div>
                </div>

                <div class="auth-input-wrapper">
                    <label>Confirm New Password</label>
                    <div class="auth-field-container">
                        <span class="auth-input-icon">🔒</span>
                        <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Repeat your new password" required>
                    </div>
                </div>

                <%-- Error or Success Messages --%>
                <p id="jsErrorMessage" class="auth-error-msg" style="display:none;"></p>

                <% if (request.getAttribute("errorMessage") != null) {%>
                <p class="auth-error-msg"><%= request.getAttribute("errorMessage")%></p>
                <% } %>

                <% if (request.getAttribute("successMessage") != null) {%>
                <p class="auth-success-msg"><%= request.getAttribute("successMessage")%></p>
                <% }%>

                <button type="submit" class="auth-btn-submit">Reset & Change Password</button>
            </form>

            <a href="login.jsp" class="auth-home-link">← Back to Login</a>
        </div>

        <script>
            // Client side match check validation (Fixed typo syntax)
            function validateForm() {
                const pass = document.getElementById('newPassword').value;
                const confirm = document.getElementById('confirmPassword').value;
                const errorPara = document.getElementById('jsErrorMessage');

                if (pass.length < 6) {
                    errorPara.textContent = "Password must be at least 6 characters long.";
                    errorPara.style.display = "block";
                    return false;
                }

                if (pass !== confirm) {
                    errorPara.textContent = "Passwords do not match. Please verify.";
                    errorPara.style.display = "block";
                    return false;
                }
                errorPara.style.display = "none";
                return true;
            }

            // Text Label placeholder toggling script
            const roleSelect = document.getElementById('roleSelect');
            const idLabel = document.getElementById('idLabel');
            const userIdInput = document.getElementById('userId');
            const roleIcon = document.getElementById('roleIcon');

            function updateUI(selectedRole) {
                if (selectedRole === 'student') {
                    idLabel.textContent = 'Student ID';
                    userIdInput.placeholder = 'Enter your student ID';
                    roleIcon.textContent = '🎓';
                } else {
                    idLabel.textContent = 'Employee ID';
                    userIdInput.placeholder = 'Enter your employee ID';
                    roleIcon.textContent = selectedRole === 'doctor' ? '🩺' : '💼';
                }
            }

            roleSelect.addEventListener('change', function () {
                updateUI(this.value);
            });
            updateUI(roleSelect.value); // Initialization run
        </script>
    </body>
</html>