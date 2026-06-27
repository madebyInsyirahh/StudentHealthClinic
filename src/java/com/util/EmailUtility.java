package com.util; // Updated package to match your folder

import java.util.Properties;
import jakarta.mail.*;
import jakarta.mail.internet.*;

public class EmailUtility {
    
    private static final String SENDER_EMAIL = "nr.insyirah9@gmail.com";
    private static final String SENDER_PASSWORD = "stfa qigs kckd jfdv"; 

    public static void sendEmail(String recipientEmail, String subject, String messageContent) {
        
        Properties properties = new Properties();
        properties.put("mail.smtp.auth", "true");
        properties.put("mail.smtp.starttls.enable", "true");
        properties.put("mail.smtp.host", "smtp.gmail.com");
        properties.put("mail.smtp.port", "587");
        
        // Gmail TLS Secure Handshake parameters
        properties.put("mail.smtp.ssl.protocols", "TLSv1.2");
        properties.put("mail.smtp.ssl.trust", "smtp.gmail.com");

        // Tomcat 10 Class Loader override to map back-end drivers natively
        Thread.currentThread().setContextClassLoader(EmailUtility.class.getClassLoader());

        Session session = Session.getInstance(properties, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(SENDER_EMAIL, SENDER_PASSWORD);
            }
        });

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(SENDER_EMAIL, "UMT Student Health Clinic"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(recipientEmail));
            message.setSubject(subject);
            message.setText(messageContent);

            Transport.send(message);
            System.out.println("✅ Email successfully sent to: " + recipientEmail);

        } catch (Exception e) {
            System.err.println("❌ Failed to send email to: " + recipientEmail);
            e.printStackTrace();
        }
    }
}