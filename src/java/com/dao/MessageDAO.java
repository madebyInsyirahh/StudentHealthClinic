package com.dao;

import com.model.Message;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

public class MessageDAO {

    private String getCurrentTimestamp() {
        return LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
    }

    // --- CHECK FOR UNREAD NOTIFICATIONS ---
    public boolean hasUnreadNotifications(String receiverId) {
        boolean hasUnread = false;
        String sql = "SELECT COUNT(*) FROM messages WHERE ReceiverID = ? AND IsRead = 0";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, receiverId != null ? receiverId.trim() : "");
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    hasUnread = rs.getInt(1) > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return hasUnread;
    }

    // --- CREATE NOTIFICATION ---
    public boolean createNotification(String receiverId, String subject, String content) {
        boolean rowInserted = false;
        String sql = "INSERT INTO messages (ReceiverID, SenderID, Subject, Content, ReceivedAt, IsRead) VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, receiverId);
            pst.setString(2, "System");
            pst.setString(3, subject);
            pst.setString(4, content);
            pst.setString(5, getCurrentTimestamp());
            pst.setInt(6, 0); // 0 means Unread

            rowInserted = pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return rowInserted;
    }

    // --- CLEAN SINGLE-OBJECT METHOD SIGNATURE ---
    public boolean sendMessage(Message msg) {
        boolean rowInserted = false;
        String sql = "INSERT INTO messages (ReceiverID, SenderID, Subject, Content, ReceivedAt, IsRead) VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, msg.getReceiverId() != null ? msg.getReceiverId().trim() : "");
            pst.setString(2, msg.getSenderId() != null ? msg.getSenderId().trim() : "");
            pst.setString(3, msg.getSubject() != null ? msg.getSubject().trim() : "");
            pst.setString(4, msg.getContent() != null ? msg.getContent().trim() : "");
            pst.setString(5, getCurrentTimestamp());
            pst.setInt(6, 0); // Initialized default state: 0 (Unread)

            rowInserted = pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return rowInserted;
    }

    // --- RETAINED FOR BACKWARDS COMPATIBILITY ---
    public boolean sendMessage(String senderId, String receiverId, Message msg) {
        if (msg == null) {
            return false;
        }
        msg.setSenderId(senderId);
        msg.setReceiverId(receiverId);
        return sendMessage(msg);
    }

    // --- MARK ALL AS READ ---
    public void markAllAsRead(String receiverId) {
        String sql = "UPDATE messages SET IsRead = 1 WHERE ReceiverID = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setString(1, receiverId);
            pst.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // --- MARK SINGLE AS READ (FIXED MessageID -> ID) ---
    public void markAsRead(int messageId) {
        String sql = "UPDATE messages SET IsRead = 1 WHERE ID = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setInt(1, messageId);
            pst.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // --- FETCH STUDENT NOTIFICATIONS (FIXED MessageID -> ID) ---
    public List<Message> getStudentMessages(String receiverId) {
        List<Message> messages = new ArrayList<>();
        String sql = "SELECT ID, ReceiverID, SenderID, Subject, Content, ReceivedAt, IsRead FROM messages WHERE ReceiverID = ? ORDER BY ID DESC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, receiverId);
            try (ResultSet rs = pst.executeQuery()) {
                while (rs.next()) {
                    Message msg = new Message();
                    msg.setId(rs.getInt("ID"));
                    msg.setReceiverId(rs.getString("ReceiverID"));
                    msg.setSenderId(rs.getString("SenderID"));
                    msg.setSubject(rs.getString("Subject"));
                    msg.setContent(rs.getString("Content"));
                    msg.setReceivedAt(rs.getString("ReceivedAt"));
                    msg.setIsRead(rs.getInt("IsRead"));

                    messages.add(msg);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return messages;
    }

    // --- FETCH DOCTOR MESSAGES (FIXED MessageID -> ID) ---
    public List<Message> getDoctorMessages(String doctorId) {
        List<Message> messages = new ArrayList<>();
        String sql = "SELECT ID, ReceiverID, SenderID, Subject, Content, ReceivedAt, IsRead FROM messages WHERE ReceiverID = ? ORDER BY ID DESC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pst = conn.prepareStatement(sql)) {

            pst.setString(1, doctorId);
            try (ResultSet rs = pst.executeQuery()) {
                while (rs.next()) {
                    Message msg = new Message();
                    msg.setId(rs.getInt("ID"));
                    msg.setReceiverId(rs.getString("ReceiverID"));
                    msg.setSenderId(rs.getString("SenderID"));
                    msg.setSubject(rs.getString("Subject"));
                    msg.setContent(rs.getString("Content"));
                    msg.setReceivedAt(rs.getString("ReceivedAt"));
                    msg.setIsRead(rs.getInt("IsRead"));

                    messages.add(msg);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return messages;
    }
}
