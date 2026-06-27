<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.model.Message" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.dao.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Notifications - Health Clinic</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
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

            /* --- NAVBAR --- */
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
                text-decoration: none;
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
                display: flex;
                align-items: center;
                gap: 8px;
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

            /* --- CONTENT CONTAINER LAYOUT --- */
            .msg-dashboard-container {
                max-width: 1100px;
                width: 100%;
                margin: 40px auto;
                padding: 0 24px;
                flex: 1;
            }

            .msg-header-panel {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 28px;
            }

            .msg-title-area h1 {
                font-size: 28px;
                color: #0f172a;
                font-weight: 700;
                margin-bottom: 6px;
            }

            .msg-title-area p {
                color: #64748b;
                font-size: 15px;
            }

            .msg-action-group {
                display: flex;
                gap: 12px;
            }

            .btn-action-compose {
                background-color: #4f46e5;
                color: #ffffff;
                padding: 12px 20px;
                border-radius: 10px;
                font-weight: 600;
                font-size: 14px;
                border: none;
                cursor: pointer;
                display: inline-flex;
                align-items: center;
                gap: 8px;
                box-shadow: 0 4px 6px -1px rgba(79, 70, 229, 0.2);
                transition: all 0.2s;
            }

            .btn-action-compose:hover {
                background-color: #4338ca;
                transform: translateY(-1px);
            }

            .btn-action-readall {
                background-color: #ffffff;
                color: #475569;
                padding: 12px 20px;
                border-radius: 10px;
                font-weight: 600;
                font-size: 14px;
                border: 1px solid #e2e8f0;
                cursor: pointer;
                display: inline-flex;
                align-items: center;
                gap: 8px;
                transition: all 0.2s;
            }

            .btn-action-readall:hover {
                background-color: #f8fafc;
                color: #1e293b;
                border-color: #cbd5e1;
            }

            .alert-reminder-box {
                background-color: #fffbeb;
                border: 1px solid #fef3c7;
                border-left: 4px solid #d97706;
                padding: 16px 20px;
                border-radius: 12px;
                margin-bottom: 24px;
                display: flex;
                align-items: center;
                gap: 14px;
                color: #92400e;
                font-size: 15px;
                font-weight: 500;
            }

            .messages-stack {
                display: flex;
                flex-direction: column;
                gap: 14px;
            }

            .message-item-card {
                background-color: #ffffff;
                border: 1px solid #e2e8f0;
                border-radius: 14px;
                padding: 20px;
                display: flex;
                gap: 20px;
                align-items: flex-start;
                cursor: pointer;
                transition: all 0.2s;
                box-shadow: 0 1px 3px rgba(0, 0, 0, 0.02);
                position: relative;
            }

            .message-item-card:hover {
                border-color: #cbd5e1;
                box-shadow: 0 4px 12px rgba(15, 23, 42, 0.04);
                transform: translateY(-1px);
            }

            .is-unread-item {
                background-color: #f8fafc;
                border-left: 4px solid #4f46e5;
                padding-left: 16px;
            }

            .avatar-badge-wrapper {
                position: relative;
                flex-shrink: 0;
            }

            .sender-avatar-circle {
                width: 48px;
                height: 48px;
                border-radius: 50%;
                background-color: #eef2ff;
                color: #4f46e5;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 700;
                font-size: 16px;
                border: 1px solid #c7d2fe;
            }

            .sender-avatar-circle.is-sys-avatar {
                background-color: #fef2f2;
                color: #ef4444;
                border-color: #fca5a5;
            }

            .unread-indicator-dot {
                position: absolute;
                top: 0;
                right: 0;
                width: 11px;
                height: 11px;
                background-color: #4f46e5;
                border-radius: 50%;
                border: 2px solid #ffffff;
            }

            .message-body-summary {
                flex: 1;
                min-width: 0;
            }

            .msg-metadata-row {
                display: flex;
                justify-content: space-between;
                align-items: baseline;
                margin-bottom: 4px;
            }

            .sender-title-text {
                font-weight: 600;
                color: #0f172a;
                font-size: 15px;
            }

            .role-badge {
                font-size: 11px;
                font-weight: 500;
                padding: 2px 8px;
                border-radius: 9999px;
                margin-left: 8px;
                background-color: #f1f5f9;
                color: #475569;
            }

            .role-badge.badge-doctor {
                background-color: #f5f3ff;
                color: #7c3aed;
            }

            .role-badge.badge-sys {
                background-color: #fee2e2;
                color: #ef4444;
            }

            .timestamp-string {
                font-size: 12px;
                color: #94a3b8;
            }

            .subject-headline {
                font-weight: 600;
                color: #334155;
                font-size: 14px;
                margin-bottom: 6px;
            }

            .body-excerpt-para {
                color: #64748b;
                font-size: 14px;
                line-height: 1.5;
                overflow: hidden;
                text-overflow: ellipsis;
                display: -webkit-box;
                -webkit-line-clamp: 2;
                -webkit-box-orient: vertical;
            }

            .empty-state-card {
                background: #ffffff;
                border: 1px dashed #cbd5e1;
                padding: 48px 32px;
                text-align: center;
                color: #64748b;
                border-radius: 14px;
            }

            .empty-state-icon {
                font-size: 40px;
                color: #94a3b8;
                margin-bottom: 16px;
            }

            /* --- OVERLAY MODALS --- */
            .modal-overlay-backdrop {
                position: fixed;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background-color: rgba(15, 23, 42, 0.4);
                backdrop-filter: blur(4px);
                display: none;
                align-items: center;
                justify-content: center;
                z-index: 1000;
                padding: 20px;
            }

            .modal-content-container {
                background-color: #ffffff;
                border-radius: 16px;
                width: 100%;
                max-width: 540px;
                box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1);
                overflow: hidden;
            }

            .modal-header-section {
                padding: 20px 24px;
                border-bottom: 1px solid #e2e8f0;
                display: flex;
                justify-content: space-between;
                align-items: center;
                background-color: #f8fafc;
            }

            .modal-header-section h2 {
                font-size: 18px;
                color: #0f172a;
                font-weight: 700;
            }

            .btn-close-modal {
                background: none;
                border: none;
                color: #94a3b8;
                font-size: 18px;
                cursor: pointer;
            }

            .modal-body-section {
                padding: 24px;
            }

            .form-group-block {
                margin-bottom: 20px;
            }

            .form-group-block label {
                display: block;
                font-size: 13px;
                font-weight: 600;
                color: #475569;
                margin-bottom: 6px;
                text-transform: uppercase;
            }

            .form-control-input, .form-control-textarea {
                width: 100%;
                padding: 10px 14px;
                border: 1px solid #cbd5e1;
                border-radius: 8px;
                font-size: 14px;
            }

            .modal-footer-actions {
                padding: 16px 24px;
                border-top: 1px solid #e2e8f0;
                display: flex;
                justify-content: flex-end;
                gap: 12px;
                background-color: #f8fafc;
            }

            .btn-modal-dismiss {
                padding: 10px 16px;
                border-radius: 8px;
                font-weight: 600;
                background-color: #ffffff;
                border: 1px solid #cbd5e1;
                color: #475569;
                cursor: pointer;
            }

            .btn-modal-submit {
                padding: 10px 18px;
                border-radius: 8px;
                font-weight: 600;
                background-color: #4f46e5;
                border: none;
                color: #ffffff;
                cursor: pointer;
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
                <a href="${pageContext.request.contextPath}/StudentController?view=booking" class="apt-nav-item">Booking</a>
                <a href="${pageContext.request.contextPath}/StudentController?view=viewAppointment" class="apt-nav-item">My Appointments</a>
                <a href="${pageContext.request.contextPath}/StudentController?view=messages" class="apt-nav-item apt-active-pill apt-badge-container">
                    Notifications 
                    <%
                        boolean hasUnread = false;
                        List<Message> messagesList = (List<Message>) request.getAttribute("messages");
                        if (messagesList != null) {
                            for (Message m : messagesList) {
                                if (m.getIsRead() == 0) {
                                    hasUnread = true;
                                    break;
                                }
                            }
                        }
                        if (hasUnread) {
                    %>
                    <span class="apt-notification-dot"></span>
                    <% } %>
                </a>
                <a href="${pageContext.request.contextPath}/LogoutServlet" class="apt-nav-item" style="color: red;">Logout</a>
            </nav>
        </header>

        <main class="msg-dashboard-container">
            <%
                String successMsg = (String) request.getAttribute("success");
                if (successMsg != null) {
            %>
            <div class="alert-reminder-box" style="background-color: #ecfdf5; border: 1px solid #a7f3d0; border-left: 4px solid #10b981; color: #065f46;">
                <i class="fa-solid fa-circle-check" style="color: #10b981; margin-right: 8px;"></i>
                <%= successMsg%>
            </div>
            <% } %>

            <div class="msg-header-panel">
                <div class="msg-title-area">
                    <h1>Notifications Hub</h1>
                    <p>Track clinical schedules updates, reminders, and system alerts</p>
                </div>
                <div class="msg-action-group">
                    <button type="button" class="btn-action-readall" onclick="markAllAsRead()">
                        <i class="fa-solid fa-check-double"></i> Mark all read
                    </button>
                    <button type="button" class="btn-action-compose" onclick="openComposeOverlay()">
                        <i class="fa-solid fa-pen-to-square"></i> Send Message
                    </button>
                </div>
            </div>

            <div class="messages-stack">
                <%
                    if (messagesList == null || messagesList.isEmpty()) {
                %>
                <div class="empty-state-card">
                    <div class="empty-state-icon"><i class="fa-regular fa-envelope-open"></i></div>
                    <h3>No notifications found</h3>
                    <p>Your inbox is clean. When appointments are verified, rescheduled, or cancelled, updates appear here.</p>
                </div>
                <%
                } else {
                    for (Message msg : messagesList) {
                        boolean isUnread = (msg.getIsRead() == 0);
                        String cardClass = isUnread ? "message-item-card is-unread-item" : "message-item-card";
                        boolean isSystem = "SYSTEM".equalsIgnoreCase(msg.getSenderId());

                        String timestampStr = msg.getReceivedAt();
                        if (timestampStr == null || timestampStr.trim().equalsIgnoreCase("null") || timestampStr.trim().isEmpty()) {
                            timestampStr = "Just now";
                        }

                        String cleanContent = msg.getContent()
                                .replace("\\", "\\\\")
                                .replace("`", "\\`")
                                .replace("'", "\\'")
                                .replace("\"", "\\\"")
                                .replace("\n", " ")
                                .replace("\r", " ");
                %>
                <div class="<%= cardClass%>" id="msg-card-<%= msg.getId()%>" onclick="openViewModal(<%= msg.getId()%>, '<%= msg.getSenderId()%>', '<%= msg.getSubject()%>', '<%= timestampStr%>', `<%= cleanContent%>`)">
                    <div class="avatar-badge-wrapper">
                        <% if (isSystem) { %>
                        <div class="sender-avatar-circle is-sys-avatar">
                            <i class="fa-solid fa-bell"></i>
                        </div>
                        <% } else { %>
                        <div class="sender-avatar-circle">DR</div>
                        <% } %>

                        <% if (isUnread) {%>
                        <span class="unread-indicator-dot" id="dot-<%= msg.getId()%>"></span>
                        <% }%>
                    </div>
                    <div class="message-body-summary">
                        <div class="msg-metadata-row">
                            <div>
                                <span class="sender-title-text"><%= isSystem ? "Automated System Alert" : "Medical Staff Officer"%></span>
                                <span class="role-badge <%= isSystem ? "badge-sys" : "badge-doctor"%>"><%= isSystem ? "System" : "Doctor"%></span>
                            </div>
                            <span class="timestamp-string"><%= timestampStr%></span>
                        </div>
                        <div class="subject-headline" style="<%= isSystem ? "color: #1e3a8a; font-weight:700;" : ""%>"><%= msg.getSubject()%></div>
                        <div class="body-excerpt-para"><%= msg.getContent()%></div>
                    </div>
                </div>
                <%
                        }
                    }
                %>
            </div>
        </main>

        <div id="viewMessageOverlay" class="modal-overlay-backdrop" onclick="closeViewModalOnBackdrop(event)">
            <div class="modal-content-container">
                <div class="modal-header-section">
                    <h2 id="viewMsgSubject">Message Subject Title</h2>
                    <button type="button" class="btn-close-modal" onclick="closeViewModal()"><i class="fa-solid fa-xmark"></i></button>
                </div>
                <div class="modal-body-section">
                    <div class="form-group-block">
                        <label>Sender Identity</label>
                        <div id="viewMsgSender" style="font-size: 14px; font-weight: 600;"></div>
                    </div>
                    <div class="form-group-block">
                        <label>Date Received</label>
                        <div id="viewMsgTimestamp" style="font-size: 13px; color: #64748b;"></div>
                    </div>
                    <div class="form-group-block" style="margin-bottom: 0;">
                        <label>Message Content</label>
                        <div id="viewMsgContent" style="font-size: 14px; color: #334155; line-height: 1.6; white-space: pre-wrap; background: #f8fafc; padding: 16px; border-radius: 8px; border: 1px solid #e2e8f0;"></div>
                    </div>
                </div>
                <div class="modal-footer-actions">
                    <button type="button" class="btn-modal-dismiss" onclick="closeViewModal()">Close</button>
                </div>
            </div>
        </div>

        <div id="composeMessageOverlay" class="modal-overlay-backdrop" onclick="closeComposeOverlayOnBackdrop(event)">
            <div class="modal-content-container">
                <div class="modal-header-section">
                    <h2>Compose Message Inquiry</h2>
                    <button type="button" class="btn-close-modal" onclick="closeComposeOverlay()"><i class="fa-solid fa-xmark"></i></button>
                </div>
                <form action="${pageContext.request.contextPath}/StudentController" method="POST">
                    <input type="hidden" name="action" value="sendMessageToDoctor">
                    <div class="modal-body-section">
                        <div class="form-group-block">
                            <label for="composeDoctor">Send To Recipient</label>
                            <select id="composeDoctor" name="recipientDoctorId" class="form-control-input" required>
                                <option value="" disabled selected>Select a medical officer...</option>
                                <%
                                    try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement("SELECT UserID, FullName FROM users WHERE Role = 'Doctor' ORDER BY FullName"); ResultSet rs = pst.executeQuery()) {
                                        while (rs.next()) {
                                %>
                                <option value="<%= rs.getString("UserID")%>"><%= rs.getString("FullName")%></option>
                                <%
                                        }
                                    } catch (Exception e) {
                                        e.printStackTrace();
                                    }
                                %>
                            </select>
                        </div>
                        <div class="form-group-block">
                            <label for="composeSubject">Subject Header</label>
                            <input type="text" id="composeSubject" name="subject" class="form-control-input" placeholder="What is this inquiry about?" required>
                        </div>
                        <div class="form-group-block" style="margin-bottom: 0;">
                            <label for="composeContent">Message Body</label>
                            <textarea id="composeContent" name="content" class="form-control-textarea" rows="5" placeholder="Type your concerns clear here..." required></textarea>
                        </div>
                    </div>
                    <div class="modal-footer-actions">
                        <button type="button" class="btn-modal-dismiss" onclick="closeComposeOverlay()">Cancel</button>
                        <button type="submit" class="btn-modal-submit">Send Message</button>
                    </div>
                </form>
            </div>
        </div>

        <script>
            function markAllAsRead() {
                fetch('${pageContext.request.contextPath}/StudentController', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                    body: 'action=markAllRead'
                })
                        .then(response => {
                            document.querySelectorAll('.unread-indicator-dot').forEach(dot => dot.style.display = 'none');
                            document.querySelectorAll('.apt-notification-dot').forEach(dot => dot.style.display = 'none');
                            document.querySelectorAll('.message-item-card').forEach(card => card.classList.remove('is-unread-item'));
                        })
                        .catch(err => console.error('Error handling mark all as read:', err));
            }

            function openViewModal(msgId, sender, subject, dateStr, content) {
                document.getElementById('viewMsgSubject').innerText = subject;
                document.getElementById('viewMsgSender').innerText = (sender === 'SYSTEM' || sender === 'System') ? 'Automated System Alert' : 'Dr. ' + sender;
                document.getElementById('viewMsgTimestamp').innerText = dateStr;
                document.getElementById('viewMsgContent').innerText = content;

                document.getElementById('viewMessageOverlay').style.display = 'flex';
                document.body.style.overflow = 'hidden';

                const dot = document.getElementById('dot-' + msgId);
                const card = document.getElementById('msg-card-' + msgId);

                if (dot && dot.style.display !== 'none') {
                    fetch('${pageContext.request.contextPath}/StudentController', {
                        method: 'POST',
                        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                        body: 'action=markAsRead&messageId=' + msgId
                    })
                            .then(response => {
                                dot.style.display = 'none';
                                if (card)
                                    card.classList.remove('is-unread-item');
                            })
                            .catch(err => console.error('Error handling single unread status update:', err));
                }
            }

            // MODALS CLOSING INTERACTIVES
            function openComposeOverlay() {
                document.getElementById('composeMessageOverlay').style.display = 'flex';
                document.body.style.overflow = 'hidden';
            }
            function closeComposeOverlay() {
                document.getElementById('composeMessageOverlay').style.display = 'none';
                document.body.style.overflow = '';
            }
            function closeComposeOverlayOnBackdrop(event) {
                if (event.target === document.getElementById('composeMessageOverlay'))
                    closeComposeOverlay();
            }
            function closeViewModal() {
                document.getElementById('viewMessageOverlay').style.display = 'none';
                document.body.style.overflow = '';
            }
            function closeViewModalOnBackdrop(event) {
                if (event.target === document.getElementById('viewMessageOverlay'))
                    closeViewModal();
            }
        </script>
    </body>
</html>