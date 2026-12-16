package com.expensetracker.dto;

import java.math.BigDecimal;

/**
 * Represents a simplified "Who Pays Whom" settlement transfer within a group.
 */
public class SettlementTransfer {

    private final String fromUserName;
    private final String toUserName;
    private final BigDecimal amount;

    public SettlementTransfer(String fromUserName, String toUserName, BigDecimal amount) {
        this.fromUserName = fromUserName;
        this.toUserName = toUserName;
        this.amount = amount;
    }

    public String getFromUserName() {
        return fromUserName;
    }

    public String getToUserName() {
        return toUserName;
    }

    public BigDecimal getAmount() {
        return amount;
    }
}
