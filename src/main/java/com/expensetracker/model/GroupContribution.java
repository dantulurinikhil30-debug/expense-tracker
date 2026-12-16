package com.expensetracker.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Represents an upfront contribution by a group member to the shared group pool
 * (Online/Card and/or Cash), isolated from personal balances.
 */
@Entity
@Table(name = "group_contributions")
public class GroupContribution implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "group_id", nullable = false)
    private ExpenseGroup group;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "member_id", nullable = false)
    private User member;

    @Column(name = "online_amount", nullable = false, precision = 15, scale = 2)
    private BigDecimal onlineAmount = BigDecimal.ZERO;

    @Column(name = "cash_amount", nullable = false, precision = 15, scale = 2)
    private BigDecimal cashAmount = BigDecimal.ZERO;

    @Column(name = "note", length = 255)
    private String note;

    @Column(name = "contributed_at", nullable = false, updatable = false)
    private LocalDateTime contributedAt = LocalDateTime.now();

    public GroupContribution() {
    }

    public GroupContribution(ExpenseGroup group, User member, BigDecimal onlineAmount, BigDecimal cashAmount, String note) {
        this.group = group;
        this.member = member;
        this.onlineAmount = onlineAmount != null ? onlineAmount : BigDecimal.ZERO;
        this.cashAmount = cashAmount != null ? cashAmount : BigDecimal.ZERO;
        this.note = note;
        this.contributedAt = LocalDateTime.now();
    }

    public BigDecimal getTotalAmount() {
        BigDecimal o = onlineAmount != null ? onlineAmount : BigDecimal.ZERO;
        BigDecimal c = cashAmount != null ? cashAmount : BigDecimal.ZERO;
        return o.add(c);
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public ExpenseGroup getGroup() {
        return group;
    }

    public void setGroup(ExpenseGroup group) {
        this.group = group;
    }

    public User getMember() {
        return member;
    }

    public void setMember(User member) {
        this.member = member;
    }

    public BigDecimal getOnlineAmount() {
        return onlineAmount != null ? onlineAmount : BigDecimal.ZERO;
    }

    public void setOnlineAmount(BigDecimal onlineAmount) {
        this.onlineAmount = onlineAmount != null ? onlineAmount : BigDecimal.ZERO;
    }

    public BigDecimal getCashAmount() {
        return cashAmount != null ? cashAmount : BigDecimal.ZERO;
    }

    public void setCashAmount(BigDecimal cashAmount) {
        this.cashAmount = cashAmount != null ? cashAmount : BigDecimal.ZERO;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }

    public LocalDateTime getContributedAt() {
        return contributedAt;
    }

    public void setContributedAt(LocalDateTime contributedAt) {
        this.contributedAt = contributedAt;
    }
}
