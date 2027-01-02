package com.expensetracker.servlet;

import com.expensetracker.dao.BudgetDao;
import com.expensetracker.dao.CategoryDao;
import com.expensetracker.dao.GroupDao;
import com.expensetracker.dto.BudgetSummaryDto;
import com.expensetracker.dto.GroupMemberSummary;
import com.expensetracker.dto.SettlementTransfer;
import com.expensetracker.model.BudgetPeriod;
import com.expensetracker.model.Category;
import com.expensetracker.model.CategoryType;
import com.expensetracker.model.ExpenseGroup;
import com.expensetracker.model.GroupExpense;
import com.expensetracker.model.GroupMember;
import com.expensetracker.model.GroupPayment;
import com.expensetracker.model.PaymentSource;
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
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Servlet for the Group Details & Split Workspace (/group-details).
 * Enforces strict group membership verification on every GET and POST request.
 */
@WebServlet("/group-details")
public class GroupDetailsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private GroupDao groupDao;
    private BudgetDao budgetDao;
    private CategoryDao categoryDao;

    @Override
    public void init() throws ServletException {
        groupDao = new GroupDao();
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

        Long groupId = parseLongParam(req.getParameter("id"));
        if (groupId == null) {
            redirectGroupsError(req, resp, "Invalid group specified.");
            return;
        }

        // Strict membership verification
        ExpenseGroup group = groupDao.findGroupByIdIfMember(groupId, sessionUser.getId());
        if (group == null) {
            redirectGroupsError(req, resp, "Access denied: you are not a member of that group or it does not exist.");
            return;
        }

        List<GroupMember> members = groupDao.findMembersByGroupId(groupId);
        List<GroupExpense> expenses = groupDao.findExpensesByGroupId(groupId);
        List<GroupPayment> payments = groupDao.findPaymentsByGroupId(groupId);
        List<GroupMemberSummary> memberSummaries = groupDao.calculateMemberSummaries(members, expenses, payments);
        List<SettlementTransfer> settlements = groupDao.calculateSettlements(memberSummaries);

        BigDecimal totalGroupSpend = BigDecimal.ZERO;
        for (GroupExpense exp : expenses) {
            if (exp.getAmount() != null) {
                totalGroupSpend = totalGroupSpend.add(exp.getAmount());
            }
        }

        BigDecimal totalPaymentsAmount = BigDecimal.ZERO;
        for (GroupPayment p : payments) {
            if (p.getAmount() != null) {
                totalPaymentsAmount = totalPaymentsAmount.add(p.getAmount());
            }
        }

        BigDecimal pendingSettlementsTotal = BigDecimal.ZERO;
        for (SettlementTransfer st : settlements) {
            if (st.getAmount() != null) {
                pendingSettlementsTotal = pendingSettlementsTotal.add(st.getAmount());
            }
        }

        List<BudgetSummaryDto> groupBudgets = budgetDao.getGroupBudgetSummaries(sessionUser.getId(), groupId);
        java.util.List<BudgetSummaryDto> groupBudgetAlerts = new java.util.ArrayList<>();
        for (BudgetSummaryDto b : groupBudgets) {
            if ("WARNING".equals(b.getStatus()) || "EXCEEDED".equals(b.getStatus())) {
                groupBudgetAlerts.add(b);
            }
        }
        List<Category> expenseCategories = categoryDao.findByUserIdAndType(sessionUser.getId(), CategoryType.EXPENSE);

        req.setAttribute("group", group);
        req.setAttribute("members", members);
        req.setAttribute("expenses", expenses);
        req.setAttribute("payments", payments);
        req.setAttribute("memberSummaries", memberSummaries);
        req.setAttribute("settlements", settlements);
        req.setAttribute("totalGroupSpend", totalGroupSpend);
        req.setAttribute("totalPaymentsAmount", totalPaymentsAmount);
        req.setAttribute("pendingSettlementsTotal", pendingSettlementsTotal);
        req.setAttribute("groupBudgets", groupBudgets);
        req.setAttribute("groupBudgetAlerts", groupBudgetAlerts);
        req.setAttribute("expenseCategories", expenseCategories);
        req.setAttribute("budgetPeriods", BudgetPeriod.values());
        req.setAttribute("todayDate", LocalDate.now().toString());

        String success = req.getParameter("success");
        String error = req.getParameter("error");
        if (success != null && !success.trim().isEmpty()) {
            req.setAttribute("successMessage", success);
        }
        if (error != null && !error.trim().isEmpty()) {
            req.setAttribute("errorMessage", error);
        }

        req.getRequestDispatcher("/group-details.jsp").forward(req, resp);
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
        if (groupId == null) {
            redirectGroupsError(req, resp, "Invalid group specified.");
            return;
        }

        // Strict membership verification before mutating anything
        if (!groupDao.isUserMember(groupId, sessionUser.getId())) {
            redirectGroupsError(req, resp, "Unauthorized: you are not a member of that group.");
            return;
        }

        String action = req.getParameter("action");
        if (action == null) {
            resp.sendRedirect(req.getContextPath() + "/group-details?id=" + groupId);
            return;
        }

        try {
            switch (action) {
                case "addMember": {
                    String email = req.getParameter("email");
                    GroupDao.ActionResult result = groupDao.addMemberByEmail(groupId, email);
                    redirectDetails(req, resp, groupId, result.isSuccess(), result.getMessage());
                    break;
                }

                case "addPayment": {
                    Long paidByUserId = parseLongParam(req.getParameter("paidByUserId"));
                    Long paidToUserId = parseLongParam(req.getParameter("paidToUserId"));
                    String amountStr = req.getParameter("amount");
                    String paymentMode = req.getParameter("paymentMode");
                    String paymentDateStr = req.getParameter("paymentDate");
                    String note = req.getParameter("note");

                    if (amountStr == null || amountStr.trim().isEmpty()) {
                        redirectDetails(req, resp, groupId, false, "Payment amount is required.");
                        return;
                    }

                    BigDecimal amount = new BigDecimal(amountStr.trim());
                    LocalDate paymentDate = (paymentDateStr != null && !paymentDateStr.trim().isEmpty())
                            ? LocalDate.parse(paymentDateStr.trim())
                            : LocalDate.now();

                    GroupDao.ActionResult result = groupDao.addGroupPayment(
                            groupId, paidByUserId, paidToUserId, amount, paymentMode, note, paymentDate
                    );
                    redirectDetails(req, resp, groupId, result.isSuccess(), result.getMessage());
                    break;
                }

                case "deletePayment": {
                    Long paymentId = parseLongParam(req.getParameter("paymentId"));
                    GroupDao.ActionResult result = groupDao.deleteGroupPayment(groupId, paymentId, sessionUser);
                    redirectDetails(req, resp, groupId, result.isSuccess(), result.getMessage());
                    break;
                }

                case "addExpense": {
                    String title = req.getParameter("title");
                    String amountStr = req.getParameter("amount");
                    String dateStr = req.getParameter("expenseDate");
                    String paymentSourceOption = req.getParameter("paymentSourceOption");
                    String splitType = req.getParameter("splitType");
                    Long categoryId = parseLongParam(req.getParameter("categoryId"));

                    if (amountStr == null || amountStr.trim().isEmpty()) {
                        redirectDetails(req, resp, groupId, false, "Amount is required.");
                        return;
                    }
                    BigDecimal amount = new BigDecimal(amountStr.trim());
                    LocalDate expenseDate = (dateStr != null && !dateStr.trim().isEmpty())
                            ? LocalDate.parse(dateStr.trim())
                            : LocalDate.now();

                    PaymentSource paymentSource;
                    Long paidByUserId = null;
                    if ("GROUP_ONLINE".equals(paymentSourceOption)) {
                        paymentSource = PaymentSource.GROUP_ONLINE;
                    } else if ("GROUP_CASH".equals(paymentSourceOption)) {
                        paymentSource = PaymentSource.GROUP_CASH;
                    } else if (paymentSourceOption != null && paymentSourceOption.startsWith("MEMBER:")) {
                        paymentSource = PaymentSource.MEMBER_DIRECT;
                        paidByUserId = Long.parseLong(paymentSourceOption.substring("MEMBER:".length()));
                    } else {
                        redirectDetails(req, resp, groupId, false, "Please select a valid payment source.");
                        return;
                    }

                    Map<Long, BigDecimal> customShares = new HashMap<>();
                    if ("CUSTOM".equalsIgnoreCase(splitType)) {
                        List<GroupMember> members = groupDao.findMembersByGroupId(groupId);
                        for (GroupMember gm : members) {
                            Long memberId = gm.getUser().getId();
                            String shareVal = req.getParameter("share_" + memberId);
                            BigDecimal share = (shareVal != null && !shareVal.trim().isEmpty())
                                    ? new BigDecimal(shareVal.trim())
                                    : BigDecimal.ZERO;
                            customShares.put(memberId, share);
                        }
                    }

                    GroupDao.ActionResult result = groupDao.addGroupExpense(
                            groupId, paidByUserId, paymentSource, title, amount, expenseDate, splitType, customShares, categoryId
                    );
                    redirectDetails(req, resp, groupId, result.isSuccess(), result.getMessage());
                    break;
                }

                case "deleteExpense": {
                    Long expenseId = parseLongParam(req.getParameter("expenseId"));
                    GroupDao.ActionResult result = groupDao.deleteGroupExpense(groupId, expenseId, sessionUser);
                    redirectDetails(req, resp, groupId, result.isSuccess(), result.getMessage());
                    break;
                }

                case "deleteGroup": {
                    GroupDao.ActionResult result = groupDao.deleteGroup(groupId, sessionUser);
                    if (result.isSuccess()) {
                        resp.sendRedirect(req.getContextPath() + "/groups?success="
                                + URLEncoder.encode(result.getMessage(), StandardCharsets.UTF_8));
                    } else {
                        redirectDetails(req, resp, groupId, false, result.getMessage());
                    }
                    break;
                }

                default:
                    resp.sendRedirect(req.getContextPath() + "/group-details?id=" + groupId);
            }
        } catch (NumberFormatException e) {
            redirectDetails(req, resp, groupId, false, "Please enter valid numeric values.");
        } catch (Exception e) {
            redirectDetails(req, resp, groupId, false, "Operation failed: " + e.getMessage());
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

    private void redirectGroupsError(HttpServletRequest req, HttpServletResponse resp, String msg) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/groups?error=" + URLEncoder.encode(msg, StandardCharsets.UTF_8));
    }

    private void redirectDetails(HttpServletRequest req, HttpServletResponse resp, Long groupId,
                                 boolean success, String message) throws IOException {
        String param = success ? "success" : "error";
        resp.sendRedirect(req.getContextPath() + "/group-details?id=" + groupId +
                "&" + param + "=" + URLEncoder.encode(message, StandardCharsets.UTF_8));
    }
}
