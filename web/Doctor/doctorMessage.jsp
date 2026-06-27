<%@page import="com.dao.DBConnection"%>
<%@ page import="java.util.List, java.util.ArrayList, com.model.User, java.sql.Connection, java.sql.PreparedStatement, java.sql.ResultSet" %>
<%@ page import="com.model.Message" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    HttpSession currentSession = request.getSession(false);
    if (currentSession == null || currentSession.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    User currentUser = (User) currentSession.getAttribute("user");
    String doctorId = currentUser.getUserId();

    List<Message> doctorMessages = (List<Message>) request.getAttribute("doctorMessages");
    if (doctorMessages == null) {
        doctorMessages = new ArrayList<Message>();
    }
    String currentTab = (request.getAttribute("tab") != null) ? request.getAttribute("tab").toString() : "inbox";
    boolean unreadIndicator = (request.getAttribute("hasUnread") != null) ? (Boolean) request.getAttribute("hasUnread") : false;
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Doctor | Messages</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
        <style>
            :root {
                --doctor-purple: #7c3aed;
                --doctor-purple-hover: #6d28d9;
                --doctor-purple-light: #f5f3ff;
                --primary-blue: #2563eb;
                --primary-blue-hover: #1d4ed8;
                --bg-primary: #f8fafc;
                --text-main: #1e293b;
                --text-muted: #64748b;
                --border-color: #e2e8f0;
                --shadow-sm: 0 1px 3px rgba(0,0,0,0.05);
                --unread-dot: #2563eb;
            }

            * {
                box-sizing: border-box;
                margin: 0;
                padding: 0;
                font-family: 'Inter', system-ui, sans-serif;
            }

            body {
                background-color: var(--bg-primary);
                color: var(--text-main);
                min-height: 100vh;
                display: flex;
                flex-direction: column;
            }

            /* UNIFIED TOP NAVIGATION BAR STYLES */
            nav {
                display: flex;
                justify-content: space-between;
                align-items: center;
                padding: 0 5%;
                height: 72px;
                background: #ffffff;
                border-bottom: 1px solid var(--border-color);
                position: sticky;
                top: 0;
                z-index: 1000;
            }

            .nav-brand-container {
                display: flex;
                align-items: center;
                gap: 12px;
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
                color: var(--doctor-purple);
                background: var(--doctor-purple-light);
            }

            .nav-links a.active {
                color: var(--doctor-purple) !important;
                background: var(--doctor-purple-light);
                font-weight: 600 !important;
                border-bottom: 2px solid var(--doctor-purple);
                border-radius: 0;
            }

            .logout-link {
                color: #ef4444 !important;
                margin-left: 12px;
            }

            /* MAIN WORKSPACE CONTROLS LAYOUT */
            .msg-layout-container {
                max-width: 1200px;
                width: 100%;
                margin: 40px auto;
                padding: 0 20px;
                flex: 1;
            }

            .msg-workspace-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 24px;
            }

            .msg-workspace-title h1 {
                font-size: 24px;
                font-weight: 700;
                color: #000000;
            }

            /* NEW MESSAGE ACTION CARD TRIGGER BUTTON */
            .btn-action-compose {
                background-color: var(--primary-blue);
                color: #ffffff;
                padding: 10px 18px;
                border-radius: 8px;
                font-weight: 600;
                font-size: 13px;
                border: none;
                cursor: pointer;
                display: inline-flex;
                align-items: center;
                gap: 8px;
                box-shadow: var(--shadow-sm);
                transition: all 0.2s;
            }

            .btn-action-compose:hover {
                background-color: var(--primary-blue-hover);
                transform: translateY(-1px);
            }

            .msg-card-frame {
                background: #fff;
                border-radius: 12px;
                border: 1px solid var(--border-color);
                box-shadow: var(--shadow-sm);
                overflow: hidden;
            }

            .tabs-header-strip {
                display: flex;
                background: #f8fafc;
                border-bottom: 1px solid var(--border-color);
                padding: 0 16px;
            }

            .tab-link {
                padding: 16px 24px;
                color: var(--text-muted);
                text-decoration: none;
                font-weight: 500;
                font-size: 14px;
                border-bottom: 2px solid transparent;
                transition: all 0.2s;
            }

            .tab-link:hover {
                color: var(--text-main);
            }

            .tab-link.is-active-tab {
                color: var(--doctor-purple);
                border-bottom-color: var(--doctor-purple);
            }

            .msg-records-table {
                width: 100%;
                border-collapse: collapse;
            }

            .msg-records-table th {
                background: #f8fafc;
                text-align: left;
                padding: 12px 24px;
                font-size: 12px;
                font-weight: 600;
                color: var(--text-muted);
                text-transform: uppercase;
                border-bottom: 1px solid var(--border-color);
            }

            .msg-item-row {
                border-bottom: 1px solid var(--border-color);
                cursor: pointer;
                transition: background 0.15s;
            }

            .msg-item-row:hover {
                background: #f8fafc;
            }

            .msg-item-row.is-unread-row {
                background: var(--doctor-purple-light);
                font-weight: 600;
            }

            .msg-cell {
                padding: 16px 24px;
                font-size: 14px;
                vertical-align: middle;
            }

            .empty-state-banner {
                padding: 60px 20px;
                text-align: center;
                color: var(--text-muted);
            }

            .empty-state-banner i {
                font-size: 48px;
                color: #cbd5e1;
                margin-bottom: 16px;
            }

            /* OVERLAY BACKDROP MODALS */
            .modal-overlay-backdrop {
                position: fixed;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background: rgba(15, 23, 42, 0.4);
                backdrop-filter: blur(4px);
                display: none;
                justify-content: center;
                align-items: center;
                z-index: 1000;
                padding: 20px;
            }

            .modal-content-box {
                background: #fff;
                border-radius: 12px;
                width: 100%;
                max-width: 600px;
                box-shadow: 0 20px 25px -5px rgba(0,0,0,0.1);
                overflow: hidden;
                animation: slideUp 0.25s ease-out;
            }

            @keyframes slideUp {
                from {
                    transform: translateY(20px);
                    opacity: 0;
                }
                to {
                    transform: translateY(0);
                    opacity: 1;
                }
            }

            .modal-header {
                padding: 20px 24px;
                border-bottom: 1px solid var(--border-color);
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            .modal-title {
                font-size: 18px;
                font-weight: 600;
            }

            .modal-close-x {
                background: none;
                border: none;
                color: var(--text-muted);
                font-size: 20px;
                cursor: pointer;
            }

            .modal-body {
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

            .form-control-textarea {
                height: 130px;
                resize: vertical;
            }

            .meta-info-block {
                background: var(--bg-primary);
                padding: 16px;
                border-radius: 8px;
                margin-bottom: 20px;
                font-size: 14px;
                display: grid;
                gap: 8px;
            }

            .message-text-content {
                font-size: 15px;
                line-height: 1.6;
                white-space: pre-line;
                margin-bottom: 24px;
                color: #334155;
            }

            .form-control-area {
                width: 100%;
                min-height: 120px;
                padding: 12px;
                border: 1px solid var(--border-color);
                border-radius: 6px;
                resize: vertical;
                font-size: 14px;
                margin-bottom: 16px;
            }

            .form-control-area:focus {
                outline: 2px solid var(--doctor-purple);
            }

            .action-btn-row {
                display: flex;
                justify-content: flex-end;
                gap: 12px;
            }

            .btn-element {
                padding: 10px 20px;
                border-radius: 6px;
                font-size: 14px;
                font-weight: 500;
                cursor: pointer;
                border: none;
                display: inline-flex;
                align-items: center;
                gap: 8px;
            }

            .btn-primary-purple {
                background: var(--doctor-purple);
                color: #fff;
            }

            .btn-primary-purple:hover {
                background: var(--doctor-purple-hover);
            }

            .btn-secondary-plain {
                background: #f1f5f9;
                color: var(--text-main);
            }

            .btn-secondary-plain:hover {
                background: #e2e8f0;
            }
        </style>
    </head>
    <body>

        <nav>
            <div class="nav-brand-container">
                <div class="nav-logo-frame"><img src="Images/LogoUMT.png" alt="UMT Clinic Logo"></div>
                <span class="nav-brand-title">Doctor Portal</span>
            </div>
            <div class="nav-links">
                <a href="${pageContext.request.contextPath}/DoctorController?view=appointments">My Schedule</a>
                <a href="${pageContext.request.contextPath}/DoctorController?view=records">Patient Records</a>
                <a href="${pageContext.request.contextPath}/DoctorController?view=prescriptions">Prescriptions</a>
                <a href="${pageContext.request.contextPath}/DoctorController?view=messages" class="active">Messages</a>
                <a href="${pageContext.request.contextPath}/LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>

        <div class="msg-layout-container">
            <div class="msg-workspace-header">
                <div class="msg-workspace-title">
                    <h1>Messages</h1>
                </div>
                <button type="button" class="btn-action-compose" onclick="openComposeOverlay()">
                    <i class="fa-solid fa-paper-plane"></i> New Message
                </button>
            </div>

            <div class="msg-card-frame">
                <div class="tabs-header-strip">
                    <a href="${pageContext.request.contextPath}/DoctorController?view=messages&tab=inbox" class="tab-link <%= "inbox".equals(currentTab) ? "is-active-tab" : ""%>">
                        <i class="fa-solid fa-inbox"></i> Inbox
                    </a>
                    <a href="${pageContext.request.contextPath}/DoctorController?view=messages&tab=sent" class="tab-link <%= "sent".equals(currentTab) ? "is-active-tab" : ""%>">
                        <i class="fa-solid fa-paper-plane"></i> Sent Mail
                    </a>
                </div>

                <% if (doctorMessages.isEmpty()) { %>
                <div class="empty-state-banner">
                    <i class="fa-regular fa-envelope-open"></i>
                    <p>No communications mapped inside this listing directory folder.</p>
                </div>
                <% } else {%>
                <table class="msg-records-table">
                    <thead>
                        <tr>
                            <th><%= "sent".equals(currentTab) ? "Recipient ID" : "Sender Student ID"%></th>
                            <th>Subject Topic</th>
                            <th>Timestamp</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            for (Message m : doctorMessages) {
                                boolean isUnreadItem = ("inbox".equals(currentTab) && m.getIsRead() == 0);

                                // NULL-SAFETY ACCENT GUARDS: Overrides empty fields to prevent Tomcat Status 500 runtime rendering breaks
                                String safeSenderId = (m.getSenderId() != null) ? m.getSenderId() : "N/A";
                                String safeReceiverId = (m.getReceiverId() != null) ? m.getReceiverId() : "N/A";
                                String safeTimestamp = (m.getReceivedAt() != null) ? m.getReceivedAt() : "Just now";

                                String displaySubject = (m.getSubject() != null) ? m.getSubject() : "No Subject";
                                String displayContent = (m.getContent() != null) ? m.getContent() : "";

                                // Sanitize embedded characters before parsing to prevent breaking the onclick function parameters
                                String jsEscapedSubject = displaySubject.replace("'", "\\'").replace("\"", "\\\"");
                                String jsEscapedContent = displayContent.replace("`", "\\`").replace("'", "\\'").replace("\"", "\\\"");
                        %>
                        <tr class="msg-item-row <%= isUnreadItem ? "is-unread-row" : ""%>"  
                            id="msg-row-<%= m.getId()%>"
                            onclick="openMessageViewModal('<%= m.getId()%>', '<%= safeSenderId%>', '<%= safeReceiverId%>', '<%= jsEscapedSubject%>', `<%= jsEscapedContent%>`, '<%= safeTimestamp%>', '<%= isUnreadItem%>')">
                            <td class="msg-cell">
                                <i class="fa-solid <%= "sent".equals(currentTab) ? "fa-arrow-right" : "fa-arrow-left"%>" style="margin-right: 8px; opacity: 0.5;"></i>
                                <%= "sent".equals(currentTab) ? safeReceiverId : safeSenderId%>
                            </td>
                            <td class="msg-cell"><%= displaySubject%></td>
                            <td class="msg-cell" style="color: var(--text-muted); font-size: 13px;"><%= safeTimestamp%></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
                <% } %>
            </div>
        </div>

        <div id="viewMessageOverlay" class="modal-overlay-backdrop" onclick="closeViewModalOnBackdrop(event)">
            <div class="modal-content-box">
                <div class="modal-header">
                    <h3 class="modal-title" id="modalSubject">Subject Line</h3>
                    <button class="modal-close-x" onclick="closeViewModal()">&times;</button>
                </div>
                <div class="modal-body">
                    <div class="meta-info-block">
                        <div id="modalSenderRow"><strong>From Student ID:</strong> <span id="modalSender"></span></div>
                        <div id="modalRecipientRow"><strong>To Target ID:</strong> <span id="modalRecipient"></span></div>
                        <div><strong>Timestamp:</strong> <span id="modalTime"></span></div>
                    </div>

                    <div class="message-text-content" id="modalBodyText">
                        Message description content text blocks...
                    </div>

                    <form action="${pageContext.request.contextPath}/DoctorController" method="POST" id="quickReplySection" style="display: none; border-top: 1px solid var(--border-color); padding-top: 20px;">
                        <input type="hidden" name="action" value="sendMessage">
                        <input type="hidden" name="recipientUserId" id="replyTargetId">
                        <input type="hidden" name="subject" id="replySubjectHeader">

                        <label for="replyContent" style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 8px; text-transform: uppercase; color: var(--text-muted);">
                            Write Medical Follow-up Feedback Response:
                        </label>
                        <textarea class="form-control-area" name="content" id="replyContent" placeholder="Provide consultation guidelines, schedule requests, or prescription updates..." required></textarea>

                        <div class="action-btn-row">
                            <button type="button" class="btn-element btn-secondary-plain" onclick="toggleReplyForm(false)">Cancel</button>
                            <button type="submit" class="btn-element btn-primary-purple">
                                <i class="fa-solid fa-paper-plane"></i> Dispatch Reply
                            </button>
                        </div>
                    </form>

                    <div class="action-btn-row" id="initialActionBlock">
                        <button class="btn-element btn-secondary-plain" onclick="closeViewModal()">Close View</button>
                        <% if ("inbox".equals(currentTab)) { %>
                        <button class="btn-element btn-primary-purple" id="btnActionReply" onclick="toggleReplyForm(true)">
                            <i class="fa-solid fa-reply"></i> Formulate Response
                        </button>
                        <% }%>
                    </div>
                </div>
            </div>
        </div>

        <div id="composeMessageOverlay" class="modal-overlay-backdrop" onclick="closeComposeOverlayOnBackdrop(event)">
            <div class="modal-content-box">
                <div class="modal-header">
                    <h3 class="modal-title">Compose New Message Inquiries</h3>
                    <button type="button" class="modal-close-x" onclick="closeComposeOverlay()">&times;</button>
                </div>
                <form action="${pageContext.request.contextPath}/DoctorController" method="POST">
                    <input type="hidden" name="action" value="sendMessage">
                    <div class="modal-body">
                        <div class="form-group-block">
                            <label for="composeRecipient">Select Recipient Profile</label>
                            <select id="composeRecipient" name="recipientUserId" class="form-control-input" required>
                                <option value="" disabled selected>Select a patient student or staff profile...</option>
                                <%
                                    try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement("SELECT UserID, FullName, Role FROM users WHERE Role IN ('Student', 'Staff') ORDER BY FullName"); ResultSet rs = pst.executeQuery()) {
                                        while (rs.next()) {
                                %>
                                <option value="<%= rs.getString("UserID")%>"><%= rs.getString("FullName")%> (<%= rs.getString("UserID")%>) [<%= rs.getString("Role")%>]</option>
                                <%
                                        }
                                    } catch (Exception e) {
                                        e.printStackTrace();
                                    }
                                %>
                            </select>
                        </div>
                        <div class="form-group-block">
                            <label for="composeSubject">Subject Topic</label>
                            <input type="text" id="composeSubject" name="subject" class="form-control-input" placeholder="What is this message topic about?" required>
                        </div>
                        <div class="form-group-block" style="margin-bottom: 0;">
                            <label for="composeContent">Message Content Body</label>
                            <textarea id="composeContent" name="content" class="form-control-textarea" placeholder="Type your guidelines or consultation responses clear here..." required></textarea>
                        </div>
                    </div>
                    <div class="modal-footer-actions">
                        <button type="button" class="btn-element btn-secondary-plain" onclick="closeComposeOverlay()">Cancel</button>
                        <button type="submit" class="btn-element btn-primary-purple"><i class="fa-solid fa-paper-plane"></i> Dispatch Message</button>
                    </div>
                </form>
            </div>
        </div>

        <script>
            function openMessageViewModal(msgId, sender, recipient, subject, content, time, isUnread) {
                document.getElementById('modalSubject').innerText = subject;
                document.getElementById('modalSender').innerText = sender;
                document.getElementById('modalRecipient').innerText = recipient;
                document.getElementById('modalTime').innerText = time;
                document.getElementById('modalBodyText').innerText = content;

                document.getElementById('replyTargetId').value = sender;
                document.getElementById('replySubjectHeader').value = subject;

                toggleReplyForm(false);

                const currentFolder = '<%= currentTab%>';
                if (currentFolder === 'sent') {
                    document.getElementById('modalSenderRow').style.display = 'none';
                    document.getElementById('modalRecipientRow').style.display = 'block';
                } else {
                    document.getElementById('modalSenderRow').style.display = 'block';
                    document.getElementById('modalRecipientRow').style.display = 'none';
                }

                document.getElementById('viewMessageOverlay').style.display = 'flex';
                document.body.style.overflow = 'hidden';

                if (isUnread === 'true') {
                    fetch('${pageContext.request.contextPath}/DoctorController', {
                        method: 'POST',
                        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                        body: 'action=markAsRead&messageId=' + msgId
                    })
                            .then(response => {
                                if (response.ok) {
                                    const row = document.getElementById('msg-row-' + msgId);
                                    if (row)
                                        row.classList.remove('is-unread-row');
                                }
                            })
                            .catch(err => console.error('Error dynamic background update callback failure:', err));
                }
            }

            function openComposeOverlay() {
                document.getElementById('composeMessageOverlay').style.display = 'flex';
                document.body.style.overflow = 'hidden';
            }
            if (typeof closeComposeOverlay !== 'function') {
                window.closeComposeOverlay = function () {
                    document.getElementById('composeMessageOverlay').style.display = 'none';
                    document.body.style.overflow = '';
                    document.getElementById('composeSubject').value = '';
                    document.getElementById('composeContent').value = '';
                    document.getElementById('composeRecipient').selectedIndex = 0;
                };
            }
            function closeComposeOverlayOnBackdrop(event) {
                if (event.target === document.getElementById('composeMessageOverlay'))
                    closeComposeOverlay();
            }

            function toggleReplyForm(showForm) {
                const replyBox = document.getElementById('quickReplySection');
                const replyBtn = document.getElementById('btnActionReply');

                if (showForm) {
                    replyBox.style.display = 'block';
                    if (replyBtn)
                        replyBtn.style.display = 'none';
                    document.getElementById('replyContent').focus();
                } else {
                    replyBox.style.display = 'none';
                    if (replyBtn)
                        replyBtn.style.display = 'flex';
                    document.getElementById('replyContent').value = '';
                }
            }

            // Reader Dismiss Intermediaries
            function closeViewModal() {
                document.getElementById('viewMessageOverlay').style.display = 'none';
                document.body.style.overflow = '';
            }

            function closeViewModalOnBackdrop(event) {
                if (event.target === document.getElementById('viewMessageOverlay')) {
                    closeViewModal();
                }
            }
        </script>
    </body>
</html>