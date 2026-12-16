package com.expensetracker.dto;

import java.math.BigDecimal;

/**
 * Per-member financial summary within a group:
 * totalContributed (Pool Added), directPaid, totalShare, and netBalance.
 */
public class GroupMemberSummary {

    private final Long userId;
    private final String fullName;
    private final String email;
    private final BigDecimal totalContributed;
    private final BigDecimal directPaid;
    private final BigDecimal totalShare;
    private final BigDecimal netBalance;

    public GroupMemberSummary(Long userId, String fullName, String email,
                              BigDecimal totalContributed, BigDecimal directPaid,
                              BigDecimal totalShare, BigDecimal netBalance) {
        this.userId = userId;
        this.fullName = fullName;
        this.email = email;
        this.totalContributed = totalContributed != null ? totalContributed : BigDecimal.ZERO;
        this.directPaid = directPaid != null ? directPaid : BigDecimal.ZERO;
        this.totalShare = totalShare != null ? totalShare : BigDecimal.ZERO;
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

    public BigDecimal getTotalContributed() {
        return totalContributed;
    }

    public BigDecimal getDirectPaid() {
        return directPaid;
    }

    public BigDecimal getTotalShare() {
        return totalShare;
    }

    public BigDecimal getNetBalance() {
        return netBalance;
    }
}
