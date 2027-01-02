package com.expensetracker.model;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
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
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * Represents a single shared expense within an ExpenseGroup.
 */
@Entity
@Table(name = "group_expenses")
public class GroupExpense implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "group_id", nullable = false)
    private ExpenseGroup group;

    @ManyToOne(fetch = FetchType.LAZY, optional = true)
    @JoinColumn(name = "paid_by", nullable = true)
    private User paidBy;

    @Enumerated(EnumType.STRING)
    @Column(name = "payment_source", nullable = false, length = 20)
    private PaymentSource paymentSource = PaymentSource.MEMBER_DIRECT;

    @Column(name = "title", nullable = false, length = 150)
    private String title;

    @Column(name = "amount", nullable = false, precision = 15, scale = 2)
    private BigDecimal amount;

    @Column(name = "expense_date", nullable = false)
    private LocalDate expenseDate;

    @Enumerated(EnumType.STRING)
    @Column(name = "split_type", nullable = false, length = 20)
    private SplitType splitType = SplitType.EQUAL;

    @ManyToOne(fetch = FetchType.EAGER, optional = true)
    @JoinColumn(name = "category_id", nullable = true)
    private Category category;

    @OneToMany(mappedBy = "groupExpense", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    private List<GroupExpenseSplit> splits = new ArrayList<>();

    public GroupExpense() {
    }

    public GroupExpense(ExpenseGroup group, User paidBy, PaymentSource paymentSource, String title,
                        BigDecimal amount, LocalDate expenseDate, SplitType splitType) {
        this.group = group;
        this.paidBy = paidBy;
        this.paymentSource = paymentSource != null ? paymentSource : PaymentSource.MEMBER_DIRECT;
        this.title = title;
        this.amount = amount;
        this.expenseDate = expenseDate;
        this.splitType = splitType != null ? splitType : SplitType.EQUAL;
    }

    public GroupExpense(ExpenseGroup group, User paidBy, String title, BigDecimal amount, LocalDate expenseDate, SplitType splitType) {
        this(group, paidBy, PaymentSource.MEMBER_DIRECT, title, amount, expenseDate, splitType);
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

    public User getPaidBy() {
        return paidBy;
    }

    public void setPaidBy(User paidBy) {
        this.paidBy = paidBy;
    }

    public PaymentSource getPaymentSource() {
        return paymentSource != null ? paymentSource : PaymentSource.MEMBER_DIRECT;
    }

    public void setPaymentSource(PaymentSource paymentSource) {
        this.paymentSource = paymentSource != null ? paymentSource : PaymentSource.MEMBER_DIRECT;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public BigDecimal getAmount() {
        return amount;
    }

    public void setAmount(BigDecimal amount) {
        this.amount = amount;
    }

    public LocalDate getExpenseDate() {
        return expenseDate;
    }

    public void setExpenseDate(LocalDate expenseDate) {
        this.expenseDate = expenseDate;
    }

    public SplitType getSplitType() {
        return splitType;
    }

    public void setSplitType(SplitType splitType) {
        this.splitType = splitType;
    }

    public List<GroupExpenseSplit> getSplits() {
        return splits;
    }

    public void setSplits(List<GroupExpenseSplit> splits) {
        this.splits = splits;
    }

    public Category getCategory() {
        return category;
    }

    public void setCategory(Category category) {
        this.category = category;
    }
}
