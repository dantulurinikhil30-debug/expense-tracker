package com.expensetracker.util;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import java.util.Properties;

/**
 * Optional SMTP email helper driven by environment variables:
 * SMTP_HOST, SMTP_PORT (default 587), SMTP_USER, SMTP_PASS, and optional SMTP_FROM.
 */
public class EmailUtil {

    public static boolean isSmtpConfigured() {
        String host = System.getenv("SMTP_HOST");
        String user = System.getenv("SMTP_USER");
        String pass = System.getenv("SMTP_PASS");
        return host != null && !host.trim().isEmpty()
                && user != null && !user.trim().isEmpty()
                && pass != null && !pass.trim().isEmpty();
    }

    /**
     * Sends a password reset link if SMTP environment variables are configured.
     * Never throws if SMTP is unconfigured or fails; returns true only if delivery succeeded.
     */
    public static boolean sendPasswordResetEmail(String toEmail, String fullName, String resetLink) {
        if (!isSmtpConfigured()) {
            return false;
        }

        String host = System.getenv("SMTP_HOST").trim();
        String portStr = System.getenv("SMTP_PORT");
        String port = (portStr != null && !portStr.trim().isEmpty()) ? portStr.trim() : "587";
        String username = System.getenv("SMTP_USER").trim();
        String password = System.getenv("SMTP_PASS");
        String fromEnv = System.getenv("SMTP_FROM");
        String fromAddress = (fromEnv != null && !fromEnv.trim().isEmpty()) ? fromEnv.trim() : username;

        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.host", host);
        props.put("mail.smtp.port", port);
        if ("465".equals(port)) {
            props.put("mail.smtp.ssl.enable", "true");
        } else {
            props.put("mail.smtp.starttls.enable", "true");
        }

        try {
            Session mailSession = Session.getInstance(props, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(username, password);
                }
            });

            Message message = new MimeMessage(mailSession);
            message.setFrom(new InternetAddress(fromAddress));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject("ExpenseTracker - Password Reset Request");

            String safeName = (fullName != null && !fullName.trim().isEmpty()) ? fullName.trim() : "there";
            String body = "Hello " + safeName + ",\n\n"
                    + "We received a request to reset your ExpenseTracker password.\n"
                    + "Use the link below within 15 minutes to set a new password:\n\n"
                    + resetLink + "\n\n"
                    + "If you did not request this, you can safely ignore this email.\n";

            message.setText(body);
            Transport.send(message);
            return true;
        } catch (Exception e) {
            System.err.println("SMTP password reset delivery failed: " + e.getMessage());
            return false;
        }
    }
}
