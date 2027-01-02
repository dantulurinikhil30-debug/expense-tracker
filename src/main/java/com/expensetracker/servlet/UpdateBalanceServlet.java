package com.expensetracker.servlet;

import com.expensetracker.dao.UserDao;
import com.expensetracker.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/**
 * Lightweight endpoint to update the logged-in user's total balance without
 * altering existing transactions, group expenses, or budgets.
 */
@WebServlet("/update-balance")
public class UpdateBalanceServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private UserDao userDao;

    @Override
    public void init() throws ServletException {
        userDao = new UserDao();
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

        String newBalanceStr = req.getParameter("newBalance");
        String redirectTo = req.getParameter("redirectTo");
        String contextPath = req.getContextPath();
        String target = resolveSafeRedirect(redirectTo, contextPath);

        if (newBalanceStr == null || newBalanceStr.trim().isEmpty()) {
            resp.sendRedirect(appendQueryParam(target, "error", "Please enter a valid non-negative balance."));
            return;
        }

        try {
            BigDecimal newBalance = new BigDecimal(newBalanceStr.trim());
            if (newBalance.compareTo(BigDecimal.ZERO) < 0) {
                resp.sendRedirect(appendQueryParam(target, "error", "Total balance cannot be negative."));
                return;
            }

            User updatedUser = userDao.updateTotalBalance(sessionUser.getId(), newBalance);
            session.setAttribute("currentUser", updatedUser);
            resp.sendRedirect(appendQueryParam(target, "success", "Total balance updated successfully."));
        } catch (NumberFormatException e) {
            resp.sendRedirect(appendQueryParam(target, "error", "Invalid balance amount format."));
        } catch (Exception e) {
            resp.sendRedirect(appendQueryParam(target, "error", "Failed to update balance: " + e.getMessage()));
        }
    }

    private String resolveSafeRedirect(String redirectTo, String contextPath) {
        if (redirectTo != null && !redirectTo.trim().isEmpty()) {
            String trimmed = redirectTo.trim();
            if (trimmed.startsWith("/") && !trimmed.startsWith("//")) {
                // Strip any stale success/error params before appending new status
                int qIdx = trimmed.indexOf('?');
                if (qIdx == -1) {
                    return trimmed;
                }
                String base = trimmed.substring(0, qIdx);
                String query = trimmed.substring(qIdx + 1);
                StringBuilder cleanQuery = new StringBuilder();
                for (String pair : query.split("&")) {
                    if (!pair.isEmpty() && !pair.startsWith("success=") && !pair.startsWith("error=")) {
                        if (cleanQuery.length() > 0) {
                            cleanQuery.append('&');
                        }
                        cleanQuery.append(pair);
                    }
                }
                return cleanQuery.length() > 0 ? base + "?" + cleanQuery : base;
            }
        }
        return contextPath + "/dashboard";
    }

    private String appendQueryParam(String url, String key, String value) {
        String sep = url.contains("?") ? "&" : "?";
        return url + sep + key + "=" + URLEncoder.encode(value, StandardCharsets.UTF_8);
    }
}
