package com.expensetracker.model;

/**
 * Defines how a GroupExpense was funded: directly by a member or from the shared group pool.
 */
public enum PaymentSource {
    MEMBER_DIRECT,
    GROUP_ONLINE,
    GROUP_CASH
}
