package com.expensetracker.dto;

import java.math.BigDecimal;

/**
 * Per-member financial summary within a group:
 * directPaid, totalShare, paymentsMade (sent to others), paymentsReceived (received from others), and netBalance.
 */
public class GroupMemberSummary {

    private final Long userId;
    private final String fullName;
    private final String email;
    private final BigDecimal directPaid;
    private final BigDecimal totalShare;
    private final BigDecimal paymentsMade;
    private final BigDecimal paymentsReceived;
    private final BigDecimal netBalance;

    public GroupMemberSummary(Long userId, String fullName, String email,
                              BigDecimal directPaid, BigDecimal totalShare,
                              BigDecimal paymentsMade, BigDecimal paymentsReceived,
                              BigDecimal netBalance) {
        this.userId = userId;
        this.fullName = fullName;
        this.email = email;
        this.directPaid = directPaid != null ? directPaid : BigDecimal.ZERO;
        this.totalShare = totalShare != null ? totalShare : BigDecimal.ZERO;
        this.paymentsMade = paymentsMade != null ? paymentsMade : BigDecimal.ZERO;
        this.paymentsReceived = paymentsReceived != null ? paymentsReceived : BigDecimal.ZERO;
        this.netBalance = netBalance != null ? netBalance : BigDecimal.ZERO;
    }

    public Long getUserId() {
        return userId;
    }

    public String getFullName() {
        return fullName;
    }

    public String getEmail() {
        return email;
    }

    public BigDecimal getDirectPaid() {
        return directPaid;
    }

    public BigDecimal getTotalShare() {
        return totalShare;
    }

    public BigDecimal getPaymentsMade() {
        return paymentsMade;
    }

    public BigDecimal getPaymentsReceived() {
        return paymentsReceived;
    }

    public BigDecimal getNetBalance() {
        return netBalance;
    }
}
