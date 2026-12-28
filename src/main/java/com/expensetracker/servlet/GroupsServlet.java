package com.expensetracker.servlet;

import com.expensetracker.dao.GroupDao;
import com.expensetracker.dto.GroupSummaryDto;
import com.expensetracker.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

/**
 * Servlet for the Groups Hub (/groups): lists groups the user belongs to and creates new groups.
 */
@WebServlet("/groups")
public class GroupsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private GroupDao groupDao;

    @Override
    public void init() throws ServletException {
        groupDao = new GroupDao();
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

        List<GroupSummaryDto> groups = groupDao.findGroupsForUser(sessionUser.getId());
        req.setAttribute("groups", groups);

        String success = req.getParameter("success");
        String error = req.getParameter("error");
        String warning = req.getParameter("warning");
        if (success != null && !success.trim().isEmpty()) {
            req.setAttribute("successMessage", success);
        }
        if (error != null && !error.trim().isEmpty()) {
            req.setAttribute("errorMessage", error);
        }
        if (warning != null && !warning.trim().isEmpty()) {
            req.setAttribute("warningMessage", warning);
        }

        req.getRequestDispatcher("/groups.jsp").forward(req, resp);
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

        String action = req.getParameter("action");
        if ("deleteGroup".equals(action)) {
            String groupIdStr = req.getParameter("groupId");
            Long groupId = null;
            if (groupIdStr != null && !groupIdStr.trim().isEmpty()) {
                try {
                    groupId = Long.parseLong(groupIdStr.trim());
                } catch (NumberFormatException ignored) {
                }
            }
            GroupDao.ActionResult result = groupDao.deleteGroup(groupId, sessionUser);
            String param = result.isSuccess() ? "success" : "error";
            resp.sendRedirect(req.getContextPath() + "/groups?" + param + "="
                    + URLEncoder.encode(result.getMessage(), StandardCharsets.UTF_8));
            return;
        }

        String name = req.getParameter("name");
        String description = req.getParameter("description");
        String memberEmailsRaw = req.getParameter("memberEmails");

        if (name == null || name.trim().isEmpty()) {
            String err = URLEncoder.encode("Group name is required.", StandardCharsets.UTF_8);
            resp.sendRedirect(req.getContextPath() + "/groups?error=" + err);
            return;
        }

        List<String> memberEmails = new ArrayList<>();
        if (memberEmailsRaw != null && !memberEmailsRaw.trim().isEmpty()) {
            String[] parts = memberEmailsRaw.split(",");
            for (String part : parts) {
                if (part != null && !part.trim().isEmpty()) {
                    memberEmails.add(part.trim());
                }
            }
        }

        try {
            GroupDao.GroupCreateResult result = groupDao.createGroup(name, description, sessionUser, memberEmails);
            String successMsg = "Group '" + result.getGroup().getName() + "' created successfully!";
            String redirectUrl = req.getContextPath() + "/groups?success=" + URLEncoder.encode(successMsg, StandardCharsets.UTF_8);

            if (!result.getNotFoundEmails().isEmpty()) {
                String warnMsg = "Some invited emails were not found and skipped: " + String.join(", ", result.getNotFoundEmails());
                redirectUrl += "&warning=" + URLEncoder.encode(warnMsg, StandardCharsets.UTF_8);
            }

            resp.sendRedirect(redirectUrl);
        } catch (Exception e) {
            String err = URLEncoder.encode("Failed to create group: " + e.getMessage(), StandardCharsets.UTF_8);
            resp.sendRedirect(req.getContextPath() + "/groups?error=" + err);
        }
    }
}
