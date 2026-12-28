package com.expensetracker.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Summary DTO for displaying a user's group card on the Groups hub page.
 */
public class GroupSummaryDto {

    private final Long id;
    private final String name;
    private final String description;
    private final Long createdById;
    private final String createdByName;
    private final LocalDateTime createdAt;
    private final int memberCount;
    private final BigDecimal totalSpend;

    public GroupSummaryDto(Long id, String name, String description, Long createdById,
                           String createdByName, LocalDateTime createdAt,
                           int memberCount, BigDecimal totalSpend) {
        this.id = id;
        this.name = name;
        this.description = description;
        this.createdById = createdById;
        this.createdByName = createdByName;
        this.createdAt = createdAt;
        this.memberCount = memberCount;
        this.totalSpend = totalSpend != null ? totalSpend : BigDecimal.ZERO;
    }

    public Long getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public String getDescription() {
        return description;
    }

    public Long getCreatedById() {
        return createdById;
    }

    public String getCreatedByName() {
        return createdByName;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public int getMemberCount() {
        return memberCount;
    }

    public BigDecimal getTotalSpend() {
        return totalSpend;
    }
}
