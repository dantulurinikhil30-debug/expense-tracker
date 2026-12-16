package com.expensetracker.dao;

import com.expensetracker.dto.GroupMemberSummary;
import com.expensetracker.dto.GroupSummaryDto;
import com.expensetracker.dto.SettlementTransfer;
import com.expensetracker.model.ExpenseGroup;
import com.expensetracker.model.GroupContribution;
import com.expensetracker.model.GroupExpense;
import com.expensetracker.model.GroupExpenseSplit;
import com.expensetracker.model.GroupMember;
import com.expensetracker.model.PaymentSource;
import com.expensetracker.model.SplitType;
import com.expensetracker.model.User;
import com.expensetracker.util.HibernateUtil;
import org.hibernate.LockMode;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Data Access Object for isolated Group Expenses & Trip Splitting operations.
 * Never reads or modifies personal User.bankBalance, User.cashBalance, or personal Transaction records.
 */
public class GroupDao {

    /**
     * Result of creating a group, capturing any invited emails that were not found.
     */
    public static class GroupCreateResult {
        private final ExpenseGroup group;
        private final List<String> addedEmails;
        private final List<String> notFoundEmails;

        public GroupCreateResult(ExpenseGroup group, List<String> addedEmails, List<String> notFoundEmails) {
            this.group = group;
            this.addedEmails = addedEmails;
            this.notFoundEmails = notFoundEmails;
        }

        public ExpenseGroup getGroup() {
            return group;
        }

        public List<String> getAddedEmails() {
            return addedEmails;
        }

        public List<String> getNotFoundEmails() {
            return notFoundEmails;
        }
    }

    /**
     * Status result for member addition or expense actions.
     */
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
     * Checks whether a user is a verified member of the given group.
     */
    public boolean isUserMember(Long groupId, Long userId) {
        if (groupId == null || userId == null) {
            return false;
        }
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Long count = session.createQuery(
                    "SELECT COUNT(gm.id) FROM GroupMember gm WHERE gm.group.id = :groupId AND gm.user.id = :userId",
                    Long.class)
                    .setParameter("groupId", groupId)
                    .setParameter("userId", userId)
                    .uniqueResult();
            return count != null && count > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Creates a new ExpenseGroup, adds the creator as a GroupMember, and adds any valid
     * registered users from memberEmails. Reports any emails that were not found.
     */
    public GroupCreateResult createGroup(String name, String description, User creator, List<String> memberEmails) {
        if (name == null || name.trim().isEmpty()) {
            throw new IllegalArgumentException("Group name cannot be empty.");
        }
        if (creator == null || creator.getId() == null) {
            throw new IllegalArgumentException("Valid creator is required.");
        }

        List<String> addedEmails = new ArrayList<>();
        List<String> notFoundEmails = new ArrayList<>();
        Transaction tx = null;

        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            User managedCreator = session.get(User.class, creator.getId());
            if (managedCreator == null) {
                throw new IllegalArgumentException("Creator account not found.");
            }

            ExpenseGroup group = new ExpenseGroup(
                    name.trim(),
                    description != null && !description.trim().isEmpty() ? description.trim() : null,
                    managedCreator
            );
            session.persist(group);

            // Always add creator as the first member
            session.persist(new GroupMember(group, managedCreator));
            Set<Long> addedUserIds = new LinkedHashSet<>();
            addedUserIds.add(managedCreator.getId());

            if (memberEmails != null) {
                for (String rawEmail : memberEmails) {
                    if (rawEmail == null || rawEmail.trim().isEmpty()) {
                        continue;
                    }
                    String email = rawEmail.trim();
                    User foundUser = session.createQuery(
                            "FROM User u WHERE LOWER(u.email) = LOWER(:email)", User.class)
                            .setParameter("email", email)
                            .uniqueResult();

                    if (foundUser == null) {
                        notFoundEmails.add(email);
                    } else if (!addedUserIds.contains(foundUser.getId())) {
                        session.persist(new GroupMember(group, foundUser));
                        addedUserIds.add(foundUser.getId());
                        addedEmails.add(foundUser.getEmail());
                    }
                }
            }

            tx.commit();
            return new GroupCreateResult(group, addedEmails, notFoundEmails);
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw new RuntimeException("Failed to create group: " + e.getMessage(), e);
        }
    }

    /**
     * Adds a registered user to a group by email if not already a member.
     */
    public ActionResult addMemberByEmail(Long groupId, String email) {
        if (groupId == null || email == null || email.trim().isEmpty()) {
            return new ActionResult(false, "Please enter a valid email address.");
        }

        String trimmedEmail = email.trim();
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            ExpenseGroup group = session.get(ExpenseGroup.class, groupId, LockMode.PESSIMISTIC_WRITE);
            if (group == null) {
                return new ActionResult(false, "Group not found.");
            }

            User userToAdd = session.createQuery(
                    "FROM User u WHERE LOWER(u.email) = LOWER(:email)", User.class)
                    .setParameter("email", trimmedEmail)
                    .uniqueResult();

            if (userToAdd == null) {
                return new ActionResult(false, "No registered user found with email '" + trimmedEmail + "'.");
            }

            Long existingCount = session.createQuery(
                    "SELECT COUNT(gm.id) FROM GroupMember gm WHERE gm.group.id = :groupId AND gm.user.id = :userId",
                    Long.class)
                    .setParameter("groupId", groupId)
                    .setParameter("userId", userToAdd.getId())
                    .uniqueResult();

            if (existingCount != null && existingCount > 0) {
                return new ActionResult(false, userToAdd.getFullName() + " (" + userToAdd.getEmail() + ") is already a member of this group.");
            }

            session.persist(new GroupMember(group, userToAdd));
            tx.commit();
            return new ActionResult(true, userToAdd.getFullName() + " (" + userToAdd.getEmail() + ") added to the group!");
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            return new ActionResult(false, "Failed to add member: " + e.getMessage());
        }
    }

    /**
     * Adds an upfront contribution (Online/Card and/or Cash) to the shared group pool.
     * Isolated from personal User balances.
     */
    public ActionResult addGroupContribution(Long groupId, Long memberUserId,
                                             BigDecimal onlineAmount, BigDecimal cashAmount, String note) {
        if (groupId == null || memberUserId == null) {
            return new ActionResult(false, "Invalid group or member.");
        }
        BigDecimal online = onlineAmount != null ? onlineAmount.setScale(2, RoundingMode.HALF_UP) : BigDecimal.ZERO;
        BigDecimal cash = cashAmount != null ? cashAmount.setScale(2, RoundingMode.HALF_UP) : BigDecimal.ZERO;

        if (online.compareTo(BigDecimal.ZERO) < 0 || cash.compareTo(BigDecimal.ZERO) < 0) {
            return new ActionResult(false, "Contribution amounts cannot be negative.");
        }
        if (online.add(cash).compareTo(BigDecimal.ZERO) <= 0) {
            return new ActionResult(false, "Please enter an Online/Card or Cash amount greater than zero.");
        }

        if (!isUserMember(groupId, memberUserId)) {
            return new ActionResult(false, "Selected user is not a member of this group.");
        }

        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            ExpenseGroup group = session.get(ExpenseGroup.class, groupId, LockMode.PESSIMISTIC_WRITE);
            User member = session.get(User.class, memberUserId);
            if (group == null || member == null) {
                return new ActionResult(false, "Group or member not found.");
            }

            String cleanNote = (note != null && !note.trim().isEmpty()) ? note.trim() : null;
            GroupContribution contribution = new GroupContribution(group, member, online, cash, cleanNote);
            session.persist(contribution);

            group.setOnlineBalance(group.getOnlineBalance().add(online));
            group.setCashBalance(group.getCashBalance().add(cash));
            session.merge(group);

            tx.commit();
            return new ActionResult(true, "Added ₹" + online.add(cash) + " to group pool for " + member.getFullName() + "!");
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            return new ActionResult(false, "Failed to add contribution: " + e.getMessage());
        }
    }

    /**
     * Deletes a group pool contribution only if subtracting its amounts will not
     * cause either group pool balance (Online or Cash) to drop below zero.
     */
    public ActionResult deleteGroupContribution(Long groupId, Long contributionId, User requestingUser) {
        if (groupId == null || contributionId == null || requestingUser == null) {
            return new ActionResult(false, "Invalid delete request.");
        }
        if (!isUserMember(groupId, requestingUser.getId())) {
            return new ActionResult(false, "Unauthorized: you are not a member of this group.");
        }

        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            ExpenseGroup group = session.get(ExpenseGroup.class, groupId, LockMode.PESSIMISTIC_WRITE);
            if (group == null) {
                return new ActionResult(false, "Group not found.");
            }

            GroupContribution contribution = session.get(GroupContribution.class, contributionId);
            if (contribution == null || !contribution.getGroup().getId().equals(groupId)) {
                return new ActionResult(false, "Contribution record not found in this group.");
            }
            BigDecimal newOnline = group.getOnlineBalance().subtract(contribution.getOnlineAmount());
            BigDecimal newCash = group.getCashBalance().subtract(contribution.getCashAmount());

            if (newOnline.compareTo(BigDecimal.ZERO) < 0 || newCash.compareTo(BigDecimal.ZERO) < 0) {
                return new ActionResult(false,
                        "Cannot delete contribution: part of these pool funds have already been spent.");
            }

            group.setOnlineBalance(newOnline);
            group.setCashBalance(newCash);
            session.merge(group);
            session.remove(contribution);

            tx.commit();
            return new ActionResult(true, "Pool contribution deleted and group balance updated.");
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            return new ActionResult(false, "Failed to delete contribution: " + e.getMessage());
        }
    }

    /**
     * Backward-compatible overload defaulting paymentSource to MEMBER_DIRECT.
     */
    public ActionResult addGroupExpense(Long groupId, Long paidByUserId, String title,
                                        BigDecimal amount, LocalDate date, String splitTypeStr,
                                        Map<Long, BigDecimal> customShares) {
        return addGroupExpense(groupId, paidByUserId, PaymentSource.MEMBER_DIRECT, title, amount, date, splitTypeStr, customShares);
    }

    /**
     * Adds a shared expense to the group funded either by a member directly (MEMBER_DIRECT)
     * or from the shared group pool (GROUP_ONLINE / GROUP_CASH), and creates GroupExpenseSplit rows.
     */
    public ActionResult addGroupExpense(Long groupId, Long paidByUserId, PaymentSource paymentSource,
                                        String title, BigDecimal amount, LocalDate date, String splitTypeStr,
                                        Map<Long, BigDecimal> customShares) {
        if (groupId == null) {
            return new ActionResult(false, "Invalid group.");
        }
        PaymentSource source = paymentSource != null ? paymentSource : PaymentSource.MEMBER_DIRECT;
        if (source == PaymentSource.MEMBER_DIRECT && paidByUserId == null) {
            return new ActionResult(false, "Please select who paid for this expense.");
        }
        if (title == null || title.trim().isEmpty()) {
            return new ActionResult(false, "Expense title cannot be empty.");
        }
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            return new ActionResult(false, "Amount must be greater than zero.");
        }
        if (date == null) {
            return new ActionResult(false, "Expense date is required.");
        }

        SplitType splitType;
        try {
            splitType = SplitType.valueOf(splitTypeStr != null ? splitTypeStr.trim().toUpperCase() : "EQUAL");
        } catch (IllegalArgumentException e) {
            return new ActionResult(false, "Invalid split type.");
        }

        BigDecimal normalizedAmount = amount.setScale(2, RoundingMode.HALF_UP);
        Transaction tx = null;

        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            ExpenseGroup group = session.get(ExpenseGroup.class, groupId, LockMode.PESSIMISTIC_WRITE);
            if (group == null) {
                return new ActionResult(false, "Group not found.");
            }

            List<GroupMember> members = session.createQuery(
                    "SELECT gm FROM GroupMember gm JOIN FETCH gm.user WHERE gm.group.id = :groupId ORDER BY gm.id ASC",
                    GroupMember.class)
                    .setParameter("groupId", groupId)
                    .list();

            if (members.isEmpty()) {
                return new ActionResult(false, "Group has no members.");
            }

            Map<Long, User> memberUsers = new HashMap<>();
            for (GroupMember gm : members) {
                memberUsers.put(gm.getUser().getId(), gm.getUser());
            }

            User paidByUser = null;
            if (source == PaymentSource.MEMBER_DIRECT) {
                paidByUser = memberUsers.get(paidByUserId);
                if (paidByUser == null) {
                    return new ActionResult(false, "Selected payer is not a member of this group.");
                }
            } else if (source == PaymentSource.GROUP_ONLINE) {
                if (group.getOnlineBalance().compareTo(normalizedAmount) < 0) {
                    return new ActionResult(false,
                            "Insufficient Group Online/Card balance (Available: ₹" + group.getOnlineBalance() + ").");
                }
                group.setOnlineBalance(group.getOnlineBalance().subtract(normalizedAmount));
                session.merge(group);
            } else if (source == PaymentSource.GROUP_CASH) {
                if (group.getCashBalance().compareTo(normalizedAmount) < 0) {
                    return new ActionResult(false,
                            "Insufficient Group Cash balance (Available: ₹" + group.getCashBalance() + ").");
                }
                group.setCashBalance(group.getCashBalance().subtract(normalizedAmount));
                session.merge(group);
            }

            GroupExpense expense = new GroupExpense(
                    group,
                    paidByUser,
                    source,
                    title.trim(),
                    normalizedAmount,
                    date,
                    splitType
            );
            session.persist(expense);

            if (splitType == SplitType.EQUAL) {
                int count = members.size();
                BigDecimal countBd = BigDecimal.valueOf(count);
                BigDecimal baseShare = normalizedAmount.divide(countBd, 2, RoundingMode.DOWN);
                BigDecimal remainder = normalizedAmount.subtract(baseShare.multiply(countBd));
                int remainderCents = remainder.movePointRight(2).intValueExact();

                for (int i = 0; i < count; i++) {
                    BigDecimal share = baseShare;
                    if (i < remainderCents) {
                        share = share.add(new BigDecimal("0.01"));
                    }
                    GroupExpenseSplit split = new GroupExpenseSplit(expense, members.get(i).getUser(), share);
                    session.persist(split);
                }
            } else {
                if (customShares == null || customShares.isEmpty()) {
                    tx.rollback();
                    return new ActionResult(false, "Custom split amounts are required.");
                }

                BigDecimal sum = BigDecimal.ZERO;
                List<GroupExpenseSplit> splitsToSave = new ArrayList<>();

                for (Map.Entry<Long, BigDecimal> entry : customShares.entrySet()) {
                    Long memberId = entry.getKey();
                    BigDecimal share = entry.getValue();

                    User splitUser = memberUsers.get(memberId);
                    if (splitUser == null) {
                        tx.rollback();
                        return new ActionResult(false, "All split participants must be members of this group.");
                    }
                    if (share == null || share.compareTo(BigDecimal.ZERO) < 0) {
                        tx.rollback();
                        return new ActionResult(false, "Split shares cannot be negative.");
                    }

                    BigDecimal scaledShare = share.setScale(2, RoundingMode.HALF_UP);
                    sum = sum.add(scaledShare);
                    if (scaledShare.compareTo(BigDecimal.ZERO) > 0) {
                        splitsToSave.add(new GroupExpenseSplit(expense, splitUser, scaledShare));
                    }
                }

                BigDecimal diff = normalizedAmount.subtract(sum).abs();
                if (diff.compareTo(new BigDecimal("0.01")) > 0) {
                    tx.rollback();
                    return new ActionResult(false,
                            "Custom split total (₹" + sum.setScale(2, RoundingMode.HALF_UP) +
                            ") must equal the expense amount (₹" + normalizedAmount + ").");
                }

                if (splitsToSave.isEmpty()) {
                    tx.rollback();
                    return new ActionResult(false, "At least one member must have a share greater than zero.");
                }

                for (GroupExpenseSplit split : splitsToSave) {
                    session.persist(split);
                }
            }

            tx.commit();
            return new ActionResult(true, "Group expense '" + title.trim() + "' added successfully!");
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            return new ActionResult(false, "Failed to add group expense: " + e.getMessage());
        }
    }

    /**
     * Deletes a group expense after verifying the requesting user is a member of the group
     * and the expense belongs to that group.
     */
    public ActionResult deleteGroupExpense(Long groupId, Long expenseId, User requestingUser) {
        if (groupId == null || expenseId == null || requestingUser == null) {
            return new ActionResult(false, "Invalid delete request.");
        }

        if (!isUserMember(groupId, requestingUser.getId())) {
            return new ActionResult(false, "Unauthorized: you are not a member of this group.");
        }

        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            ExpenseGroup group = session.get(ExpenseGroup.class, groupId, LockMode.PESSIMISTIC_WRITE);
            if (group == null) {
                return new ActionResult(false, "Group not found.");
            }

            GroupExpense expense = session.get(GroupExpense.class, expenseId);
            if (expense == null || !expense.getGroup().getId().equals(groupId)) {
                return new ActionResult(false, "Group expense not found in this group.");
            }
            if (expense.getPaymentSource() == PaymentSource.GROUP_ONLINE) {
                group.setOnlineBalance(group.getOnlineBalance().add(expense.getAmount()));
                session.merge(group);
            } else if (expense.getPaymentSource() == PaymentSource.GROUP_CASH) {
                group.setCashBalance(group.getCashBalance().add(expense.getAmount()));
                session.merge(group);
            }

            String title = expense.getTitle();
            session.remove(expense);
            tx.commit();
            return new ActionResult(true, "Deleted group expense '" + title + "'.");
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            return new ActionResult(false, "Failed to delete group expense: " + e.getMessage());
        }
    }

    /**
     * Returns summary cards for all groups the user belongs to.
     */
    public List<GroupSummaryDto> findGroupsForUser(Long userId) {
        List<GroupSummaryDto> summaries = new ArrayList<>();
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            List<ExpenseGroup> groups = session.createQuery(
                    "SELECT DISTINCT g FROM ExpenseGroup g " +
                    "JOIN FETCH g.createdBy " +
                    "JOIN g.members gm " +
                    "WHERE gm.user.id = :userId " +
                    "ORDER BY g.createdAt DESC, g.id DESC",
                    ExpenseGroup.class)
                    .setParameter("userId", userId)
                    .list();

            for (ExpenseGroup g : groups) {
                Long memberCount = session.createQuery(
                        "SELECT COUNT(m.id) FROM GroupMember m WHERE m.group.id = :gid", Long.class)
                        .setParameter("gid", g.getId())
                        .uniqueResult();

                BigDecimal totalSpend = session.createQuery(
                        "SELECT COALESCE(SUM(e.amount), 0) FROM GroupExpense e WHERE e.group.id = :gid", BigDecimal.class)
                        .setParameter("gid", g.getId())
                        .uniqueResult();

                summaries.add(new GroupSummaryDto(
                        g.getId(),
                        g.getName(),
                        g.getDescription(),
                        g.getCreatedBy().getFullName(),
                        g.getCreatedAt(),
                        memberCount != null ? memberCount.intValue() : 0,
                        totalSpend
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return summaries;
    }

    /**
     * Loads a group by ID only if the given user is a verified member. Returns null otherwise.
     */
    public ExpenseGroup findGroupByIdIfMember(Long groupId, Long userId) {
        if (!isUserMember(groupId, userId)) {
            return null;
        }
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT g FROM ExpenseGroup g JOIN FETCH g.createdBy WHERE g.id = :groupId",
                    ExpenseGroup.class)
                    .setParameter("groupId", groupId)
                    .uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    /**
     * Loads all GroupMembers for a group with User eagerly fetched.
     */
    public List<GroupMember> findMembersByGroupId(Long groupId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT gm FROM GroupMember gm JOIN FETCH gm.user WHERE gm.group.id = :groupId ORDER BY gm.id ASC",
                    GroupMember.class)
                    .setParameter("groupId", groupId)
                    .list();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Loads all GroupContributions for a group with member eagerly fetched.
     */
    public List<GroupContribution> findContributionsByGroupId(Long groupId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT c FROM GroupContribution c JOIN FETCH c.member WHERE c.group.id = :groupId ORDER BY c.contributedAt DESC, c.id DESC",
                    GroupContribution.class)
                    .setParameter("groupId", groupId)
                    .list();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Loads all GroupExpenses for a group with paidBy (optional) and splits+members eagerly fetched.
     */
    public List<GroupExpense> findExpensesByGroupId(Long groupId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Query<GroupExpense> query = session.createQuery(
                    "SELECT DISTINCT e FROM GroupExpense e " +
                    "LEFT JOIN FETCH e.paidBy " +
                    "LEFT JOIN FETCH e.splits s " +
                    "LEFT JOIN FETCH s.member " +
                    "WHERE e.group.id = :groupId " +
                    "ORDER BY e.expenseDate DESC, e.id DESC",
                    GroupExpense.class);
            query.setParameter("groupId", groupId);
            return query.list();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Computes totalContributed, directPaid, totalShare, and
     * netBalance = (totalContributed + directPaid) - totalShare for each member of a group.
     */
    public List<GroupMemberSummary> calculateMemberSummaries(List<GroupMember> members,
                                                               List<GroupExpense> expenses,
                                                               List<GroupContribution> contributions) {
        Map<Long, BigDecimal> contributedMap = new HashMap<>();
        Map<Long, BigDecimal> directPaidMap = new HashMap<>();
        Map<Long, BigDecimal> shareMap = new HashMap<>();

        for (GroupMember gm : members) {
            Long uid = gm.getUser().getId();
            contributedMap.put(uid, BigDecimal.ZERO);
            directPaidMap.put(uid, BigDecimal.ZERO);
            shareMap.put(uid, BigDecimal.ZERO);
        }

        if (contributions != null) {
            for (GroupContribution c : contributions) {
                Long memberId = c.getMember().getId();
                contributedMap.merge(memberId, c.getTotalAmount(), BigDecimal::add);
            }
        }

        for (GroupExpense exp : expenses) {
            if (exp.getPaymentSource() == PaymentSource.MEMBER_DIRECT && exp.getPaidBy() != null) {
                Long payerId = exp.getPaidBy().getId();
                directPaidMap.merge(payerId, exp.getAmount(), BigDecimal::add);
            }

            for (GroupExpenseSplit split : exp.getSplits()) {
                Long memberId = split.getMember().getId();
                shareMap.merge(memberId, split.getShareAmount(), BigDecimal::add);
            }
        }

        List<GroupMemberSummary> summaries = new ArrayList<>();
        for (GroupMember gm : members) {
            User u = gm.getUser();
            BigDecimal contributed = contributedMap.getOrDefault(u.getId(), BigDecimal.ZERO).setScale(2, RoundingMode.HALF_UP);
            BigDecimal directPaid = directPaidMap.getOrDefault(u.getId(), BigDecimal.ZERO).setScale(2, RoundingMode.HALF_UP);
            BigDecimal share = shareMap.getOrDefault(u.getId(), BigDecimal.ZERO).setScale(2, RoundingMode.HALF_UP);
            BigDecimal net = contributed.add(directPaid).subtract(share).setScale(2, RoundingMode.HALF_UP);
            summaries.add(new GroupMemberSummary(u.getId(), u.getFullName(), u.getEmail(), contributed, directPaid, share, net));
        }
        return summaries;
    }

    /**
     * Convenience overload that queries members, expenses, and contributions for the group first.
     */
    public List<GroupMemberSummary> calculateMemberSummaries(Long groupId) {
        List<GroupMember> members = findMembersByGroupId(groupId);
        List<GroupExpense> expenses = findExpensesByGroupId(groupId);
        List<GroupContribution> contributions = findContributionsByGroupId(groupId);
        return calculateMemberSummaries(members, expenses, contributions);
    }

    /**
     * Generates simplified "Who Pays Whom" settlement transfers using a greedy creditor/debtor matching algorithm.
     */
    public List<SettlementTransfer> calculateSettlements(List<GroupMemberSummary> summaries) {
        class BalanceEntry {
            final String name;
            BigDecimal amount;

            BalanceEntry(String name, BigDecimal amount) {
                this.name = name;
                this.amount = amount;
            }
        }

        BigDecimal threshold = new BigDecimal("0.01");
        List<BalanceEntry> debtors = new ArrayList<>();
        List<BalanceEntry> creditors = new ArrayList<>();

        for (GroupMemberSummary s : summaries) {
            BigDecimal net = s.getNetBalance();
            if (net.compareTo(threshold.negate()) <= 0) {
                debtors.add(new BalanceEntry(s.getFullName(), net.abs()));
            } else if (net.compareTo(threshold) >= 0) {
                creditors.add(new BalanceEntry(s.getFullName(), net));
            }
        }

        // Sort largest-first for cleaner greedy matching
        debtors.sort(Comparator.comparing((BalanceEntry b) -> b.amount).reversed());
        creditors.sort(Comparator.comparing((BalanceEntry b) -> b.amount).reversed());

        List<SettlementTransfer> transfers = new ArrayList<>();
        int i = 0;
        int j = 0;

        while (i < debtors.size() && j < creditors.size()) {
            BalanceEntry debtor = debtors.get(i);
            BalanceEntry creditor = creditors.get(j);

            BigDecimal transferAmt = debtor.amount.min(creditor.amount).setScale(2, RoundingMode.HALF_UP);
            if (transferAmt.compareTo(threshold) >= 0) {
                transfers.add(new SettlementTransfer(debtor.name, creditor.name, transferAmt));
            }

            debtor.amount = debtor.amount.subtract(transferAmt);
            creditor.amount = creditor.amount.subtract(transferAmt);

            if (debtor.amount.compareTo(threshold) < 0) {
                i++;
            }
            if (creditor.amount.compareTo(threshold) < 0) {
                j++;
            }
        }

        return transfers;
    }
}
