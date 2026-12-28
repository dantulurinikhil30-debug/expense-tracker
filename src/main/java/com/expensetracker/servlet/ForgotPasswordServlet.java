package com.expensetracker.servlet;

import com.expensetracker.dao.UserDao;
import com.expensetracker.model.User;
import com.expensetracker.util.EmailUtil;
import com.expensetracker.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;

/**
 * Servlet handling password reset requests (/forgot-password).
 * Never leaks whether an email address exists in the database.
 */
@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final int TOKEN_TTL_MINUTES = 15;
    private UserDao userDao;

    @Override
    public void init() throws ServletException {
        userDao = new UserDao();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String email = req.getParameter("email");
        if (email == null || email.trim().isEmpty()) {
            req.setAttribute("errorMessage", "Please enter your email address.");
            req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
            return;
        }

        String trimmedEmail = email.trim();
        req.setAttribute("email", trimmedEmail);

        boolean smtpConfigured = EmailUtil.isSmtpConfigured();

        try {
            User user = userDao.findByEmail(trimmedEmail);
            if (user != null) {
                String rawToken = PasswordUtil.generateSecureToken();
                String tokenHash = PasswordUtil.sha256Hex(rawToken);
                LocalDateTime expiresAt = LocalDateTime.now().plusMinutes(TOKEN_TTL_MINUTES);

                userDao.createPasswordResetToken(user, tokenHash, expiresAt);

                String resetLink = buildResetUrl(req, rawToken);
                if (smtpConfigured) {
                    EmailUtil.sendPasswordResetEmail(user.getEmail(), user.getFullName(), resetLink);
                } else {
                    System.out.println("[PasswordReset] SMTP not configured. Reset link generated for user ID "
                            + user.getId() + ": " + resetLink);
                }
            }
        } catch (Exception e) {
            System.err.println("Error processing forgot-password request: " + e.getMessage());
        }

        if (smtpConfigured) {
            req.setAttribute("successMessage",
                    "If an account exists for that email address, a password reset link has been sent (valid for 15 minutes).");
        } else {
            req.setAttribute("infoMessage",
                    "If an account exists for that email address, a 15-minute reset link has been generated and logged for email configuration (SMTP is not configured in this environment).");
        }

        req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
    }

    private String buildResetUrl(HttpServletRequest req, String rawToken) {
        String forwardedProto = req.getHeader("X-Forwarded-Proto");
        String scheme = (forwardedProto != null && !forwardedProto.trim().isEmpty())
                ? forwardedProto.split(",")[0].trim()
                : req.getScheme();

        String forwardedHost = req.getHeader("X-Forwarded-Host");
        String hostHeader = (forwardedHost != null && !forwardedHost.trim().isEmpty())
                ? forwardedHost.split(",")[0].trim()
                : req.getHeader("Host");

        String baseUrl;
        if (hostHeader != null && !hostHeader.trim().isEmpty()) {
            baseUrl = scheme + "://" + hostHeader.trim();
        } else {
            int port = req.getServerPort();
            boolean defaultPort = ("http".equalsIgnoreCase(scheme) && port == 80)
                    || ("https".equalsIgnoreCase(scheme) && port == 443);
            baseUrl = scheme + "://" + req.getServerName() + (defaultPort ? "" : ":" + port);
        }

        return baseUrl + req.getContextPath() + "/reset-password?token="
                + URLEncoder.encode(rawToken, StandardCharsets.UTF_8);
    }
}
