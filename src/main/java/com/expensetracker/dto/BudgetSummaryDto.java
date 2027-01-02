package com.expensetracker.dto;

import com.expensetracker.model.BudgetPeriod;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * Computed budget status DTO for Personal and Group budget displays & alerts.
 */
public class BudgetSummaryDto {

    private final Long id;
    private final Long groupId;
    private final Long categoryId;
    private final String categoryName;
    private final BudgetPeriod periodType;
    private final BigDecimal budgetAmount;
    private final BigDecimal spentAmount;
    private final BigDecimal remainingAmount;
    private final BigDecimal exceededByAmount;
    private final BigDecimal percentageUsed;
    private final int progressBarWidth;
    private final String status; // SAFE, WARNING, EXCEEDED
    private final LocalDate periodStart;
    private final LocalDate periodEnd;

    public BudgetSummaryDto(Long id, Long groupId, Long categoryId, String categoryName,
                            BudgetPeriod periodType, BigDecimal budgetAmount, BigDecimal spentAmount,
                            BigDecimal remainingAmount, BigDecimal exceededByAmount,
                            BigDecimal percentageUsed, int progressBarWidth, String status,
                            LocalDate periodStart, LocalDate periodEnd) {
        this.id = id;
        this.groupId = groupId;
        this.categoryId = categoryId;
        this.categoryName = categoryName;
        this.periodType = periodType;
        this.budgetAmount = budgetAmount;
        this.spentAmount = spentAmount;
        this.remainingAmount = remainingAmount;
        this.exceededByAmount = exceededByAmount;
        this.percentageUsed = percentageUsed;
        this.progressBarWidth = progressBarWidth;
        this.status = status;
        this.periodStart = periodStart;
        this.periodEnd = periodEnd;
    }

    public Long getId() {
        return id;
    }

    public Long getGroupId() {
        return groupId;
    }

    public Long getCategoryId() {
        return categoryId;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public BudgetPeriod getPeriodType() {
        return periodType;
    }

    public BigDecimal getBudgetAmount() {
        return budgetAmount;
    }

    public BigDecimal getSpentAmount() {
        return spentAmount;
    }

    public BigDecimal getRemainingAmount() {
        return remainingAmount;
    }

    public BigDecimal getExceededByAmount() {
        return exceededByAmount;
    }

    public BigDecimal getPercentageUsed() {
        return percentageUsed;
    }

    public int getProgressBarWidth() {
        return progressBarWidth;
    }

    public String getStatus() {
        return status;
    }

    public LocalDate getPeriodStart() {
        return periodStart;
    }

    public LocalDate getPeriodEnd() {
        return periodEnd;
    }
}
