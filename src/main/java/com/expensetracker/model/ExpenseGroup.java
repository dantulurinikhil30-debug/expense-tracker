package com.expensetracker.model;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Represents a shared expense group (e.g., a trip or outing) isolated from personal balances.
 */
@Entity
@Table(name = "expense_groups")
public class ExpenseGroup implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "name", nullable = false, length = 120)
    private String name;

    @Column(name = "description", length = 500)
    private String description;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "created_by", nullable = false)
    private User createdBy;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt = LocalDateTime.now();

    @Column(name = "online_balance", nullable = false, precision = 15, scale = 2)
    private BigDecimal onlineBalance = BigDecimal.ZERO;

    @Column(name = "cash_balance", nullable = false, precision = 15, scale = 2)
    private BigDecimal cashBalance = BigDecimal.ZERO;

    @OneToMany(mappedBy = "group", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    private List<GroupMember> members = new ArrayList<>();

    @OneToMany(mappedBy = "group", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    private List<GroupExpense> expenses = new ArrayList<>();

    @OneToMany(mappedBy = "group", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    private List<GroupContribution> contributions = new ArrayList<>();

    public ExpenseGroup() {
    }

    public ExpenseGroup(String name, String description, User createdBy) {
        this.name = name;
        this.description = description;
        this.createdBy = createdBy;
        this.createdAt = LocalDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public User getCreatedBy() {
        return createdBy;
    }

    public void setCreatedBy(User createdBy) {
        this.createdBy = createdBy;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public List<GroupMember> getMembers() {
        return members;
    }

    public void setMembers(List<GroupMember> members) {
        this.members = members;
    }

    public BigDecimal getTotalGroupBalance() {
        BigDecimal online = onlineBalance != null ? onlineBalance : BigDecimal.ZERO;
        BigDecimal cash = cashBalance != null ? cashBalance : BigDecimal.ZERO;
        return online.add(cash);
    }

    public BigDecimal getOnlineBalance() {
        return onlineBalance != null ? onlineBalance : BigDecimal.ZERO;
    }

    public void setOnlineBalance(BigDecimal onlineBalance) {
        this.onlineBalance = onlineBalance != null ? onlineBalance : BigDecimal.ZERO;
    }

    public BigDecimal getCashBalance() {
        return cashBalance != null ? cashBalance : BigDecimal.ZERO;
    }

    public void setCashBalance(BigDecimal cashBalance) {
        this.cashBalance = cashBalance != null ? cashBalance : BigDecimal.ZERO;
    }

    public List<GroupContribution> getContributions() {
        return contributions;
    }

    public void setContributions(List<GroupContribution> contributions) {
        this.contributions = contributions;
    }

    public List<GroupExpense> getExpenses() {
        return expenses;
    }

    public void setExpenses(List<GroupExpense> expenses) {
        this.expenses = expenses;
    }
}
