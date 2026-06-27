package com.model;

public class Message {

    private int id;
    private String receiverId; // Aligned from userId to mirror database ReceiverID
    private String senderId;   // Represents the Sender (Database Column: SenderID)
    private String subject;
    private String content;
    private String receivedAt;
    private int isRead;        // 0 = Unread, 1 = Read

    public Message() {
    }

    // --- HELPER ALIAS: Maps getTitle() cleanly to your subject property string ---
    public String getTitle() {
        return subject;
    }

    // --- VIEW LAYER HELPER: Provides exact signature expected by JSP scriptlets (!m.isRead()) ---
    public boolean isRead() {
        return this.isRead == 1;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getReceiverId() {
        return receiverId;
    }

    public void setReceiverId(String receiverId) {
        this.receiverId = receiverId;
    }

    public String getSenderId() {
        return senderId;
    }

    public void setSenderId(String senderId) {
        this.senderId = senderId;
    }

    public String getSubject() {
        return subject;
    }

    public void setSubject(String subject) {
        this.subject = subject;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getReceivedAt() {
        return receivedAt;
    }

    public void setReceivedAt(String receivedAt) {
        this.receivedAt = receivedAt;
    }

    public int getIsRead() {
        return isRead;
    }

    public void setIsRead(int isRead) {
        this.isRead = isRead;
    }
}
