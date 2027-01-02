package com.expensetracker.dao;

import com.expensetracker.model.AccountType;
import com.expensetracker.model.Category;
import com.expensetracker.model.CategoryType;
import com.expensetracker.model.ExpenseGroup;
import com.expensetracker.model.GroupExpense;
import com.expensetracker.model.PasswordResetToken;
import com.expensetracker.model.PaymentMode;
import com.expensetracker.model.User;
import com.expensetracker.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;

/**
 * Data Access Object for User entity operations, including atomic registration
 * and automated seeding of default Categories and Payment Modes.
 */
public class UserDao {

    /**
     * Finds a User by their primary key.
     */
    public User findById(Long id) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.get(User.class, id);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    /**
     * Finds a User by their email address.
     */
    public User findByEmail(String email) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Query<User> query = session.createQuery("FROM User WHERE LOWER(email) = LOWER(:email)", User.class);
            query.setParameter("email", email.trim());
            return query.uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    /**
     * Checks if an email address is already registered.
     */
    public boolean emailExists(String email) {
        return findByEmail(email) != null;
    }

    /**
     * Atomically registers a new user with initial Bank and Cash balances,
     * and seeds default Categories and Payment Modes.
     */
    public User registerUserWithDefaults(User user, BigDecimal initialBankBalance, BigDecimal initialCashBalance) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            // Set balances
            user.setBankBalance(initialBankBalance != null ? initialBankBalance : BigDecimal.ZERO);
            user.setCashBalance(initialCashBalance != null ? initialCashBalance : BigDecimal.ZERO);

            // Persist User
            session.persist(user);

            // 1. Seed Default Expense Categories
            List<String> defaultExpenseCats = Arrays.asList(
                    "Food & Dining",
                    "Rent & Housing",
                    "Groceries",
                    "Shopping",
                    "Transportation",
                    "Utilities & Bills",
                    "Entertainment",
                    "Healthcare"
            );
            for (String catName : defaultExpenseCats) {
                Category cat = new Category(catName, CategoryType.EXPENSE, user);
                session.persist(cat);
            }

            // 2. Seed Default Income Categories
            List<String> defaultIncomeCats = Arrays.asList(
                    "Salary",
                    "Freelancing",
                    "Investments & Dividends",
                    "Gift / Bonus",
                    "Other Income"
            );
            for (String catName : defaultIncomeCats) {
                Category cat = new Category(catName, CategoryType.INCOME, user);
                session.persist(cat);
            }

            // 3. Seed Default Payment Modes
            session.persist(new PaymentMode("Cash", AccountType.CASH, user));
            session.persist(new PaymentMode("Debit Card", AccountType.BANK, user));
            session.persist(new PaymentMode("UPI / Digital Wallet", AccountType.BANK, user));
            session.persist(new PaymentMode("Net Banking", AccountType.BANK, user));
            session.persist(new PaymentMode("Credit Card", AccountType.BANK, user));

            tx.commit();
            return user;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw new RuntimeException("Failed to register user and seed defaults: " + e.getMessage(), e);
        }
    }

    /**
     * Updates an existing User's attributes.
     */
    public void updateUser(User user) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.merge(user);
            tx.commit();
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw new RuntimeException("Failed to update user: " + e.getMessage(), e);
        }
    }

    /**
     * Retrieves all registered users ordered by ID ascending.
     */
    public List<User> findAllUsers() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Query<User> query = session.createQuery("FROM User ORDER BY id ASC", User.class);
            return query.list();
        } catch (Exception e) {
            e.printStackTrace();
            return new java.util.ArrayList<>();
        }
    }

    /**
     * Atomically deletes a user and ALL associated data (transactions, payment modes,
     * categories) in the correct order to avoid foreign key constraint violations.
     * Uses explicit ordered HQL bulk deletes within a single transaction.
     */
    public void deleteUserAndAllData(Long userId) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            // 0. Clean up Group Expenses & Trip Splitting records referencing this user
            session.createMutationQuery("DELETE FROM Budget b WHERE b.user.id = :userId")
                    .setParameter("userId", userId)
                    .executeUpdate();

            session.createMutationQuery("DELETE FROM PasswordResetToken prt WHERE prt.user.id = :userId")
                    .setParameter("userId", userId)
                    .executeUpdate();

            session.createMutationQuery("DELETE FROM GroupPayment gp WHERE gp.paidBy.id = :userId OR gp.paidTo.id = :userId")
                    .setParameter("userId", userId)
                    .executeUpdate();

            session.createMutationQuery("DELETE FROM GroupExpenseSplit s WHERE s.member.id = :userId")
                    .setParameter("userId", userId)
                    .executeUpdate();

            List<GroupExpense> paidGroupExpenses = session.createQuery(
                    "FROM GroupExpense ge WHERE ge.paidBy.id = :userId", GroupExpense.class)
                    .setParameter("userId", userId)
                    .list();
            for (GroupExpense ge : paidGroupExpenses) {
                session.remove(ge);
            }
            session.flush();

            session.createMutationQuery("DELETE FROM GroupMember gm WHERE gm.user.id = :userId")
                    .setParameter("userId", userId)
                    .executeUpdate();

            List<ExpenseGroup> createdGroups = session.createQuery(
                    "FROM ExpenseGroup eg WHERE eg.createdBy.id = :userId", ExpenseGroup.class)
                    .setParameter("userId", userId)
                    .list();
            for (ExpenseGroup eg : createdGroups) {
                session.remove(eg);
            }
            session.flush();

            // 1. Delete all Transactions belonging to this user
            session.createMutationQuery("DELETE FROM Transaction t WHERE t.user.id = :userId")
                    .setParameter("userId", userId)
                    .executeUpdate();

            // 2. Delete all PaymentModes belonging to this user
            session.createMutationQuery("DELETE FROM PaymentMode pm WHERE pm.user.id = :userId")
                    .setParameter("userId", userId)
                    .executeUpdate();

            // 3. Delete all Categories belonging to this user
            session.createMutationQuery("DELETE FROM Category c WHERE c.user.id = :userId")
                    .setParameter("userId", userId)
                    .executeUpdate();

            // 4. Delete the User record itself
            User user = session.get(User.class, userId);
            if (user != null) {
                session.remove(user);
            }

            tx.commit();
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw new RuntimeException("Failed to delete user and all data: " + e.getMessage(), e);
        }
    }

    /**
     * Updates a user's total balance by adjusting bank/cash while keeping both non-negative
     * and without altering any existing transactions, group expenses, or budgets.
     */
    public User updateTotalBalance(Long userId, BigDecimal newTotalBalance) {
        if (userId == null || newTotalBalance == null || newTotalBalance.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Total balance cannot be negative.");
        }
        BigDecimal targetTotal = newTotalBalance.setScale(2, RoundingMode.HALF_UP);
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            User user = session.get(User.class, userId);
            if (user == null) {
                throw new IllegalArgumentException("User not found.");
            }
            BigDecimal currentBank = user.getBankBalance();
            BigDecimal currentCash = user.getCashBalance();
            BigDecimal delta = targetTotal.subtract(currentBank.add(currentCash));
            BigDecimal newBank = currentBank.add(delta);
            if (newBank.compareTo(BigDecimal.ZERO) >= 0) {
                user.setBankBalance(newBank.setScale(2, RoundingMode.HALF_UP));
            } else {
                user.setBankBalance(BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP));
                user.setCashBalance(targetTotal);
            }
            session.merge(user);
            tx.commit();
            return user;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw new RuntimeException("Failed to update total balance: " + e.getMessage(), e);
        }
    }

    /**
     * Updates a user's hashed password.
     */
    public void updatePassword(Long userId, String newHashedPassword) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            User user = session.get(User.class, userId);
            if (user == null) {
                throw new IllegalArgumentException("User not found.");
            }
            user.setPassword(newHashedPassword);
            session.merge(user);
            tx.commit();
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw new RuntimeException("Failed to update password: " + e.getMessage(), e);
        }
    }

    /**
     * Invalidates any active unused reset tokens for the user and stores a new token hash.
     */
    public void createPasswordResetToken(User user, String tokenHash, LocalDateTime expiresAt) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.createMutationQuery(
                    "UPDATE PasswordResetToken prt SET prt.used = true WHERE prt.user.id = :userId AND prt.used = false")
                    .setParameter("userId", user.getId())
                    .executeUpdate();

            User managedUser = session.get(User.class, user.getId());
            if (managedUser != null) {
                session.persist(new PasswordResetToken(managedUser, tokenHash, expiresAt));
            }
            tx.commit();
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw new RuntimeException("Failed to create password reset token: " + e.getMessage(), e);
        }
    }

    /**
     * Checks whether a hashed reset token exists, is unused, and has not expired.
     */
    public boolean isValidResetToken(String tokenHash) {
        if (tokenHash == null || tokenHash.isEmpty()) {
            return false;
        }
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Long count = session.createQuery(
                    "SELECT COUNT(prt.id) FROM PasswordResetToken prt " +
                    "WHERE prt.tokenHash = :tokenHash AND prt.used = false AND prt.expiresAt > :now",
                    Long.class)
                    .setParameter("tokenHash", tokenHash)
                    .setParameter("now", LocalDateTime.now())
                    .uniqueResult();
            return count != null && count > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Atomically validates a reset token, updates the user's password, and marks the token used.
     */
    public boolean consumeResetTokenAndUpdatePassword(String tokenHash, String newHashedPassword) {
        if (tokenHash == null || tokenHash.isEmpty() || newHashedPassword == null || newHashedPassword.isEmpty()) {
            return false;
        }
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();

            PasswordResetToken resetToken = session.createQuery(
                    "SELECT prt FROM PasswordResetToken prt JOIN FETCH prt.user " +
                    "WHERE prt.tokenHash = :tokenHash AND prt.used = false AND prt.expiresAt > :now",
                    PasswordResetToken.class)
                    .setParameter("tokenHash", tokenHash)
                    .setParameter("now", LocalDateTime.now())
                    .uniqueResult();

            if (resetToken == null) {
                return false;
            }

            User user = resetToken.getUser();
            user.setPassword(newHashedPassword);
            session.merge(user);

            resetToken.setUsed(true);
            session.merge(resetToken);

            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            e.printStackTrace();
            return false;
        }
    }
}
