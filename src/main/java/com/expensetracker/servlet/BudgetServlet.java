package com.expensetracker.servlet;

import com.expensetracker.dao.BudgetDao;
import com.expensetracker.dao.CategoryDao;
import com.expensetracker.dto.BudgetSummaryDto;
import com.expensetracker.model.BudgetPeriod;
import com.expensetracker.model.Category;
import com.expensetracker.model.CategoryType;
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
import java.util.List;

/**
 * Servlet handling Personal and Group Budget management (/budgets).
 */
@WebServlet("/budgets")
public class BudgetServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private BudgetDao budgetDao;
    private CategoryDao categoryDao;

    @Override
    public void init() throws ServletException {
        budgetDao = new BudgetDao();
        categoryDao = new CategoryDao();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        User sessionUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?authRequired=true");
            return;
        }

        List<Category> expenseCategories = categoryDao.findByUserIdAndType(sessionUser.getId(), CategoryType.EXPENSE);
        List<BudgetSummaryDto> budgets = budgetDao.getPersonalBudgetSummaries(sessionUser.getId());

        req.setAttribute("expenseCategories", expenseCategories);
        req.setAttribute("budgets", budgets);
        req.setAttribute("budgetPeriods", BudgetPeriod.values());

        String success = req.getParameter("success");
        String error = req.getParameter("error");
        if (success != null && !success.trim().isEmpty()) {
            req.setAttribute("successMessage", success);
        }
        if (error != null && !error.trim().isEmpty()) {
            req.setAttribute("errorMessage", error);
        }

        req.getRequestDispatcher("/budgets.jsp").forward(req, resp);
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

        Long groupId = parseLongParam(req.getParameter("groupId"));
        String action = req.getParameter("action");
        if (action == null) {
            redirectBack(req, resp, groupId, false, "Invalid budget action.");
            return;
        }

        try {
            switch (action) {
                case "add": {
                    Long categoryId = parseLongParam(req.getParameter("categoryId"));
                    BudgetPeriod period = parsePeriod(req.getParameter("periodType"));
                    BigDecimal amount = parseAmount(req.getParameter("amount"));
                    if (period == null) {
                        redirectBack(req, resp, groupId, false, "Please select a valid budget period.");
                        return;
                    }
                    if (amount == null) {
                        redirectBack(req, resp, groupId, false, "Please enter a valid budget amount greater than zero.");
                        return;
                    }

                    BudgetDao.ActionResult result = budgetDao.createBudget(
                            sessionUser.getId(), groupId, categoryId, period, amount);
                    redirectBack(req, resp, groupId, result.isSuccess(), result.getMessage());
                    break;
                }

                case "update": {
                    Long budgetId = parseLongParam(req.getParameter("budgetId"));
                    Long categoryId = parseLongParam(req.getParameter("categoryId"));
                    BudgetPeriod period = parsePeriod(req.getParameter("periodType"));
                    BigDecimal amount = parseAmount(req.getParameter("amount"));
                    if (budgetId == null || period == null || amount == null) {
                        redirectBack(req, resp, groupId, false, "Invalid budget update parameters.");
                        return;
                    }

                    BudgetDao.ActionResult result = budgetDao.updateBudget(
                            budgetId, sessionUser.getId(), categoryId, period, amount);
                    redirectBack(req, resp, groupId, result.isSuccess(), result.getMessage());
                    break;
                }

                case "delete": {
                    Long budgetId = parseLongParam(req.getParameter("budgetId"));
                    BudgetDao.ActionResult result = budgetDao.deleteBudget(budgetId, sessionUser.getId());
                    redirectBack(req, resp, groupId, result.isSuccess(), result.getMessage());
                    break;
                }

                default:
                    redirectBack(req, resp, groupId, false, "Unsupported budget action.");
            }
        } catch (Exception e) {
            redirectBack(req, resp, groupId, false, "Budget operation failed: " + e.getMessage());
        }
    }

    private Long parseLongParam(String val) {
        if (val == null || val.trim().isEmpty()) {
            return null;
        }
        try {
            return Long.parseLong(val.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private BudgetPeriod parsePeriod(String val) {
        if (val == null || val.trim().isEmpty()) {
            return null;
        }
        try {
            return BudgetPeriod.valueOf(val.trim().toUpperCase());
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    private BigDecimal parseAmount(String val) {
        if (val == null || val.trim().isEmpty()) {
            return null;
        }
        try {
            BigDecimal amt = new BigDecimal(val.trim());
            return amt.compareTo(BigDecimal.ZERO) > 0 ? amt : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private void redirectBack(HttpServletRequest req, HttpServletResponse resp, Long groupId,
                              boolean success, String message) throws IOException {
        String param = success ? "success" : "error";
        String encoded = URLEncoder.encode(message, StandardCharsets.UTF_8);
        if (groupId != null) {
            resp.sendRedirect(req.getContextPath() + "/group-details?id=" + groupId + "&" + param + "=" + encoded);
        } else {
            resp.sendRedirect(req.getContextPath() + "/budgets?" + param + "=" + encoded);
        }
    }
}
