package com.expensetracker.servlet;

import com.expensetracker.dao.UserDao;
import com.expensetracker.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Servlet handling token-based password reset (/reset-password?token=...).
 */
@WebServlet("/reset-password")
public class ResetPasswordServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private UserDao userDao;

    @Override
    public void init() throws ServletException {
        userDao = new UserDao();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String rawToken = req.getParameter("token");
        if (rawToken == null || rawToken.trim().isEmpty()) {
            req.setAttribute("tokenValid", false);
            req.setAttribute("errorMessage", "Missing or invalid password reset link.");
            req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
            return;
        }

        String tokenHash = PasswordUtil.sha256Hex(rawToken.trim());
        boolean valid = userDao.isValidResetToken(tokenHash);
        req.setAttribute("tokenValid", valid);
        req.setAttribute("token", rawToken.trim());

        if (!valid) {
            req.setAttribute("errorMessage", "This password reset link is invalid or has expired. Please request a new one.");
        }

        req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String rawToken = req.getParameter("token");
        String newPassword = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        if (rawToken == null || rawToken.trim().isEmpty()) {
            req.setAttribute("tokenValid", false);
            req.setAttribute("errorMessage", "Missing or invalid password reset token.");
            req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
            return;
        }

        String trimmedToken = rawToken.trim();
        req.setAttribute("token", trimmedToken);

        if (newPassword == null || newPassword.length() < 8) {
            req.setAttribute("tokenValid", true);
            req.setAttribute("errorMessage", "New password must be at least 8 characters long.");
            req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            req.setAttribute("tokenValid", true);
            req.setAttribute("errorMessage", "Passwords do not match.");
            req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
            return;
        }

        String tokenHash = PasswordUtil.sha256Hex(trimmedToken);
        String newHash = PasswordUtil.hashPassword(newPassword);

        boolean updated = userDao.consumeResetTokenAndUpdatePassword(tokenHash, newHash);
        if (updated) {
            resp.sendRedirect(req.getContextPath() + "/login?reset=true");
        } else {
            req.setAttribute("tokenValid", false);
            req.setAttribute("errorMessage", "This password reset link is invalid, expired, or has already been used.");
            req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
        }
    }
}
