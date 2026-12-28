package com.expensetracker.servlet;

import com.expensetracker.dao.UserDao;
import com.expensetracker.model.User;
import com.expensetracker.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Servlet allowing authenticated users to change their password after verifying their current password.
 */
@WebServlet("/change-password")
public class ChangePasswordServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private UserDao userDao;

    @Override
    public void init() throws ServletException {
        userDao = new UserDao();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User sessionUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?authRequired=true");
            return;
        }
        req.getRequestDispatcher("/change-password.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        User sessionUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?authRequired=true");
            return;
        }

        String currentPassword = req.getParameter("currentPassword");
        String newPassword = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        if (currentPassword == null || currentPassword.isEmpty()
                || newPassword == null || newPassword.isEmpty()
                || confirmPassword == null || confirmPassword.isEmpty()) {
            req.setAttribute("errorMessage", "All password fields are required.");
            req.getRequestDispatcher("/change-password.jsp").forward(req, resp);
            return;
        }

        if (newPassword.length() < 8) {
            req.setAttribute("errorMessage", "New password must be at least 8 characters long.");
            req.getRequestDispatcher("/change-password.jsp").forward(req, resp);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            req.setAttribute("errorMessage", "New password and confirmation do not match.");
            req.getRequestDispatcher("/change-password.jsp").forward(req, resp);
            return;
        }

        User freshUser = userDao.findById(sessionUser.getId());
        if (freshUser == null || !PasswordUtil.checkPassword(currentPassword, freshUser.getPassword())) {
            req.setAttribute("errorMessage", "Current password is incorrect.");
            req.getRequestDispatcher("/change-password.jsp").forward(req, resp);
            return;
        }

        if (PasswordUtil.checkPassword(newPassword, freshUser.getPassword())) {
            req.setAttribute("errorMessage", "New password must be different from your current password.");
            req.getRequestDispatcher("/change-password.jsp").forward(req, resp);
            return;
        }

        try {
            String newHash = PasswordUtil.hashPassword(newPassword);
            userDao.updatePassword(freshUser.getId(), newHash);
            freshUser.setPassword(newHash);
            session.setAttribute("currentUser", freshUser);

            req.setAttribute("successMessage", "Your password has been updated securely.");
            req.getRequestDispatcher("/change-password.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMessage", "Failed to update password: " + e.getMessage());
            req.getRequestDispatcher("/change-password.jsp").forward(req, resp);
        }
    }
}
