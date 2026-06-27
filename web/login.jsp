<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Student Health Clinic - Login</title>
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
                padding: 50px 45px 40px 45px;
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
                margin-bottom: 24px;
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
                margin-bottom: 35px;
            }

            .auth-input-wrapper {
                text-align: left;
                margin-bottom: 22px;
            }

            .auth-input-wrapper label {
                display: block;
                font-size: 13px;
                font-weight: 600;
                color: #4b5563;
                margin-bottom: 8px;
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

            .auth-input-end-icon {
                position: absolute;
                right: 16px;
                font-size: 14px;
                padding: 6px;
                background: #e5e7eb;
                border-radius: 50%;
                display: inline-flex;
                justify-content: center;
                align-items: center;
                width: 24px;
                height: 24px;
                color: #6b7280;
                pointer-events: none;
            }

            .auth-card input[type="text"],
            .auth-card input[type="password"],
            .auth-card select {
                width: 100%;
                padding: 15px 48px;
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
                margin-bottom: 24px;
                transition: transform 0.15s ease, opacity 0.2s ease;
            }

            .auth-btn-submit:hover {
                opacity: 0.95;
                transform: translateY(-1px);
            }

            .auth-forgot-link {
                display: block;
                color: #a855f7;
                font-size: 13px;
                font-weight: 600;
                text-decoration: none;
                margin-bottom: 15px;
            }

            .auth-forgot-link:hover {
                color: #4f46e5;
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

            <h2>Student Health Clinic</h2>
            <p class="auth-subtitle">Welcome back! Please login to continue</p>

            <form action="LoginServlet" method="post">
                <input type="hidden" name="action" value="login">

                <div class="auth-input-wrapper">
                    <label id="idLabel">Student ID</label>
                    <div class="auth-field-container">
                        <span class="auth-input-icon">👤</span>
                        <input type="text" id="userId" name="userId" placeholder="Enter your student ID" required>
                        <span class="auth-input-end-icon">🛡️</span>
                    </div>
                </div>

                <div class="auth-input-wrapper">
                    <label>Password</label>
                    <div class="auth-field-container">
                        <span class="auth-input-icon">🔒</span>
                        <input type="password" name="password" placeholder="Enter your password" required>
                        <span class="auth-input-end-icon">🛡️</span>
                    </div>
                </div>

                <div class="auth-input-wrapper">
                    <label>Role</label>
                    <div class="auth-field-container">
                        <span id="roleIcon" class="auth-input-icon">🎓</span>
                        <select name="role" id="roleSelect">
                            <option value="student">&nbsp;Student</option>
                            <option value="staff">&nbsp;Staff</option>
                            <option value="doctor">&nbsp;Doctor</option>
                        </select>
                    </div>
                </div>

                <%-- Check for Redirect Success Parameter Alert --%>
                <% if ("true".equals(request.getParameter("success"))) { %>
                <p class="auth-success-msg">Password updated successfully! You can now log in.</p>
                <% } %>

                <% if (request.getAttribute("errorMessage") != null) {%>
                <p class="auth-error-msg"><%= request.getAttribute("errorMessage")%></p>
                <% }%>

                <button type="submit" class="auth-btn-submit">Login to Account</button>
            </form>

            <a href="forgotPassword.jsp" class="auth-forgot-link">Forgot password?</a>
            <a href="index.html" class="auth-home-link">← Back to Home</a>
        </div>

        <script>
            const roleSelect = document.getElementById('roleSelect');
            const idLabel = document.getElementById('idLabel');
            const userIdInput = document.getElementById('userId');
            const roleIcon = document.getElementById('roleIcon');

            roleSelect.addEventListener('change', function () {
                const selectedRole = this.value;
                if (selectedRole === 'student') {
                    idLabel.textContent = 'Student ID';
                    userIdInput.placeholder = 'Enter your student ID';
                    roleIcon.textContent = '🎓';
                } else if (selectedRole === 'staff') {
                    idLabel.textContent = 'Employee ID';
                    userIdInput.placeholder = 'Enter your employee ID';
                    roleIcon.textContent = '💼';
                } else if (selectedRole === 'doctor') {
                    idLabel.textContent = 'Employee ID';
                    userIdInput.placeholder = 'Enter your employee ID';
                    roleIcon.textContent = '🩺';
                }
            });
        </script>
    </body>
</html>