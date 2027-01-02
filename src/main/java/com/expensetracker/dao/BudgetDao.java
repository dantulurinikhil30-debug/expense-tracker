package com.expensetracker.dao;

import com.expensetracker.dto.BudgetSummaryDto;
import com.expensetracker.model.Budget;
import com.expensetracker.model.BudgetPeriod;
import com.expensetracker.model.Category;
import com.expensetracker.model.CategoryType;
import com.expensetracker.model.ExpenseGroup;
import com.expensetracker.model.TransactionType;
import com.expensetracker.model.User;
import com.expensetracker.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object and calculation service for Personal and Group Budgets.
 * Strictly isolates Personal budgets (from personal Transaction expenses)
 * and Group budgets (only the user's own GroupExpenseSplit shares inside that specific group).
 */
public class BudgetDao {

    public static class ActionResult {
        private final boolean success;
        private final String message;

        public ActionResult(boolean success, String message) {
            this.success = success;
            this.message = message;
        }

        public boolean isSuccess() {
            return success;
        }

        public String getMessage() {
            return message;
        }
    }

    /**
     * Computes [start, end] date window for the given BudgetPeriod as of today.
     */
    public LocalDate[] getCurrentPeriodWindow(BudgetPeriod periodType) {
        LocalDate today = LocalDate.now();
        BudgetPeriod effective = (periodType != null) ? periodType : BudgetPeriod.MONTHLY;
        switch (effective) {
            case DAILY:
                return new LocalDate[]{today, today};
            case WEEKLY:
                return new LocalDate[]{
                        today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY)),
                        today.with(TemporalAdjusters.nextOrSame(DayOfWeek.SUNDAY))
                };
            case YEARLY:
                return new LocalDate[]{
                        today.withDayOfYear(1),
                        today.withDayOfYear(today.lengthOfYear())
                };
            case MONTHLY:
            default:
                return new LocalDate[]{
                        today.withDayOfMonth(1),
                        today.withDayOfMonth(today.lengthOfMonth())
                };
        }
    }

    /**
     * Creates a new active Personal (groupId == null) or Group (groupId != null) budget.
     */
    public ActionResult createBudget(Long userId, Long groupId, Long categoryId,
                                     BudgetPeriod periodType, BigDecimal amount) {
        if (userId == null || periodType == null) {
            return new ActionResult(false, "User and budget period are required.");
        }
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            return new ActionResult(false, "Budget amount must be greater than zero.");
        }
        BigDecimal normalizedAmount = amount.setScale(2, RoundingMode.HALF_UP);
        if (normalizedAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return new ActionResult(false, "Budget amount must be greater than zero.");
        }

        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            User user = session.get(User.class, userId);
            if (user == null) {
                return new ActionResult(false, "User account not found.");
            }

            ExpenseGroup group = null;
            if (groupId != null) {
                group = session.get(ExpenseGroup.class, groupId);
                if (group == null) {
                    return new ActionResult(false, "Group not found.");
                }
                Long memberCount = session.createQuery(
                        "SELECT COUNT(gm.id) FROM GroupMember gm WHERE gm.group.id = :gid AND gm.user.id = :uid",
                        Long.class)
                        .setParameter("gid", groupId)
                        .setParameter("uid", userId)
                        .uniqueResult();
                if (memberCount == null || memberCount == 0) {
                    return new ActionResult(false, "Unauthorized: you are not a member of this group.");
                }
            }

            Category category = null;
            if (categoryId != null) {
                category = session.get(Category.class, categoryId);
                if (category == null || !category.getUser().getId().equals(userId)
                        || category.getType() != CategoryType.EXPENSE) {
                    return new ActionResult(false, "Invalid expense category selected.");
                }
            }

            if (existsDuplicateActiveBudget(session, userId, groupId, categoryId, periodType, null)) {
                return new ActionResult(false,
                        "An active " + periodType.name().toLowerCase() + " budget for "
                                + (category != null ? category.getName() : "All Categories")
                                + " already exists. Please edit or delete the existing budget.");
            }

            Budget budget = new Budget(user, group, category, periodType, normalizedAmount);
            session.persist(budget);
            tx.commit();

            String scope = (group != null) ? "group '" + group.getName() + "'" : "personal";
            String catLabel = (category != null) ? category.getName() : "All Categories";
            return new ActionResult(true, "Created " + periodType.name().toLowerCase() + " " + scope + " budget for " + catLabel + ".");
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            return new ActionResult(false, "Failed to create budget: " + e.getMessage());
        }
    }

    /**
     * Updates an existing budget owned by userId.
     */
    public ActionResult updateBudget(Long budgetId, Long userId, Long categoryId,
                                     BudgetPeriod periodType, BigDecimal amount) {
        if (budgetId == null || userId == null || periodType == null) {
            return new ActionResult(false, "Invalid budget update request.");
        }
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            return new ActionResult(false, "Budget amount must be greater than zero.");
        }
        BigDecimal normalizedAmount = amount.setScale(2, RoundingMode.HALF_UP);
        if (normalizedAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return new ActionResult(false, "Budget amount must be greater than zero.");
        }

        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            Budget budget = session.get(Budget.class, budgetId);
            if (budget == null || !budget.getUser().getId().equals(userId)) {
                return new ActionResult(false, "Budget not found or unauthorized.");
            }

            Category category = null;
            if (categoryId != null) {
                category = session.get(Category.class, categoryId);
                if (category == null || !category.getUser().getId().equals(userId)
                        || category.getType() != CategoryType.EXPENSE) {
                    return new ActionResult(false, "Invalid expense category selected.");
                }
            }

            Long groupId = budget.getGroup() != null ? budget.getGroup().getId() : null;
            if (existsDuplicateActiveBudget(session, userId, groupId, categoryId, periodType, budgetId)) {
                return new ActionResult(false,
                        "Another active " + periodType.name().toLowerCase() + " budget for "
                                + (category != null ? category.getName() : "All Categories")
                                + " already exists.");
            }

            budget.setCategory(category);
            budget.setPeriodType(periodType);
            budget.setAmount(normalizedAmount);
            session.merge(budget);

            tx.commit();
            return new ActionResult(true, "Budget updated successfully.");
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            return new ActionResult(false, "Failed to update budget: " + e.getMessage());
        }
    }

    /**
     * Deletes a budget owned by userId.
     */
    public ActionResult deleteBudget(Long budgetId, Long userId) {
        if (budgetId == null || userId == null) {
            return new ActionResult(false, "Invalid delete request.");
        }

        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            Budget budget = session.get(Budget.class, budgetId);
            if (budget == null || !budget.getUser().getId().equals(userId)) {
                return new ActionResult(false, "Budget not found or unauthorized.");
            }

            session.remove(budget);
            tx.commit();
            return new ActionResult(true, "Budget deleted.");
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            return new ActionResult(false, "Failed to delete budget: " + e.getMessage());
        }
    }

    /**
     * Returns computed Personal budget summaries for the given user (group IS NULL).
     */
    public List<BudgetSummaryDto> getPersonalBudgetSummaries(Long userId) {
        List<BudgetSummaryDto> summaries = new ArrayList<>();
        if (userId == null) {
            return summaries;
        }
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            List<Budget> budgets = session.createQuery(
                    "SELECT b FROM Budget b LEFT JOIN FETCH b.category " +
                    "WHERE b.user.id = :uid AND b.group IS NULL AND b.active = true " +
                    "ORDER BY b.periodType ASC, b.id DESC",
                    Budget.class)
                    .setParameter("uid", userId)
                    .list();

            for (Budget b : budgets) {
                LocalDate[] window = getCurrentPeriodWindow(b.getPeriodType());
                BigDecimal spent = calculatePersonalSpent(session, userId, b.getCategory(), window[0], window[1]);
                summaries.add(buildSummaryDto(b, spent, window[0], window[1]));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return summaries;
    }

    /**
     * Returns computed private Group budget summaries for the given user within a specific group.
     */
    public List<BudgetSummaryDto> getGroupBudgetSummaries(Long userId, Long groupId) {
        List<BudgetSummaryDto> summaries = new ArrayList<>();
        if (userId == null || groupId == null) {
            return summaries;
        }
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            List<Budget> budgets = session.createQuery(
                    "SELECT b FROM Budget b LEFT JOIN FETCH b.category " +
                    "WHERE b.user.id = :uid AND b.group.id = :gid AND b.active = true " +
                    "ORDER BY b.periodType ASC, b.id DESC",
                    Budget.class)
                    .setParameter("uid", userId)
                    .setParameter("gid", groupId)
                    .list();

            for (Budget b : budgets) {
                LocalDate[] window = getCurrentPeriodWindow(b.getPeriodType());
                BigDecimal spent = calculateGroupUserSpent(session, userId, groupId, b.getCategory(), window[0], window[1]);
                summaries.add(buildSummaryDto(b, spent, window[0], window[1]));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return summaries;
    }

    private BigDecimal calculatePersonalSpent(Session session, Long userId, Category category,
                                              LocalDate start, LocalDate end) {
        String hql = "SELECT COALESCE(SUM(t.amount), 0) FROM Transaction t " +
                "WHERE t.user.id = :uid AND t.type = :expType " +
                "AND t.transactionDate >= :start AND t.transactionDate <= :end";
        if (category != null) {
            hql += " AND t.category.id = :catId";
        }
        Query<BigDecimal> q = session.createQuery(hql, BigDecimal.class)
                .setParameter("uid", userId)
                .setParameter("expType", TransactionType.EXPENSE)
                .setParameter("start", start)
                .setParameter("end", end);
        if (category != null) {
            q.setParameter("catId", category.getId());
        }
        BigDecimal res = q.uniqueResult();
        return res != null ? res.setScale(2, RoundingMode.HALF_UP) : BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
    }

    private BigDecimal calculateGroupUserSpent(Session session, Long userId, Long groupId, Category category,
                                               LocalDate start, LocalDate end) {
        String hql = "SELECT COALESCE(SUM(s.shareAmount), 0) " +
                "FROM GroupExpenseSplit s JOIN s.groupExpense e " +
                "WHERE s.member.id = :uid AND e.group.id = :gid " +
                "AND e.expenseDate >= :start AND e.expenseDate <= :end";
        if (category != null) {
            hql += " AND e.category IS NOT NULL AND LOWER(e.category.name) = LOWER(:catName)";
        }
        Query<BigDecimal> q = session.createQuery(hql, BigDecimal.class)
                .setParameter("uid", userId)
                .setParameter("gid", groupId)
                .setParameter("start", start)
                .setParameter("end", end);
        if (category != null) {
            q.setParameter("catName", category.getName());
        }
        BigDecimal res = q.uniqueResult();
        return res != null ? res.setScale(2, RoundingMode.HALF_UP) : BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
    }

    private BudgetSummaryDto buildSummaryDto(Budget b, BigDecimal spent, LocalDate start, LocalDate end) {
        BigDecimal budgetAmt = b.getAmount().setScale(2, RoundingMode.HALF_UP);
        BigDecimal remaining = budgetAmt.subtract(spent).setScale(2, RoundingMode.HALF_UP);
        BigDecimal exceededBy = spent.compareTo(budgetAmt) > 0
                ? spent.subtract(budgetAmt).setScale(2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);

        BigDecimal pct = BigDecimal.ZERO;
        if (budgetAmt.compareTo(BigDecimal.ZERO) > 0) {
            pct = spent.multiply(BigDecimal.valueOf(100)).divide(budgetAmt, 1, RoundingMode.HALF_UP);
        }

        int barWidth = Math.min(100, Math.max(0, pct.setScale(0, RoundingMode.HALF_UP).intValue()));
        String status;
        if (pct.compareTo(BigDecimal.valueOf(100)) >= 0) {
            status = "EXCEEDED";
        } else if (pct.compareTo(BigDecimal.valueOf(80)) >= 0) {
            status = "WARNING";
        } else {
            status = "SAFE";
        }

        Long groupId = b.getGroup() != null ? b.getGroup().getId() : null;
        Long catId = b.getCategory() != null ? b.getCategory().getId() : null;
        String catName = b.getCategory() != null ? b.getCategory().getName() : "All Categories";

        return new BudgetSummaryDto(
                b.getId(),
                groupId,
                catId,
                catName,
                b.getPeriodType(),
                budgetAmt,
                spent,
                remaining,
                exceededBy,
                pct,
                barWidth,
                status,
                start,
                end
        );
    }

    private boolean existsDuplicateActiveBudget(Session session, Long userId, Long groupId,
                                                Long categoryId, BudgetPeriod periodType, Long excludeBudgetId) {
        StringBuilder hql = new StringBuilder(
                "SELECT COUNT(b.id) FROM Budget b WHERE b.user.id = :uid AND b.active = true AND b.periodType = :period");
        hql.append(groupId == null ? " AND b.group IS NULL" : " AND b.group.id = :gid");
        hql.append(categoryId == null ? " AND b.category IS NULL" : " AND b.category.id = :cid");
        if (excludeBudgetId != null) {
            hql.append(" AND b.id <> :excludeId");
        }

        Query<Long> q = session.createQuery(hql.toString(), Long.class)
                .setParameter("uid", userId)
                .setParameter("period", periodType);
        if (groupId != null) {
            q.setParameter("gid", groupId);
        }
        if (categoryId != null) {
            q.setParameter("cid", categoryId);
        }
        if (excludeBudgetId != null) {
            q.setParameter("excludeId", excludeBudgetId);
        }

        Long count = q.uniqueResult();
        return count != null && count > 0;
    }
}
