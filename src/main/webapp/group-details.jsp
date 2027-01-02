<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="en_IN"/>

<jsp:include page="includes/header.jsp">
    <jsp:param name="pageTitle" value="${group.name} - Group Expenses"/>
</jsp:include>
<jsp:include page="includes/navbar.jsp"/>

<main class="py-4">
    <div class="container-fluid px-lg-4">

        <!-- Header & Add Member Bar -->
        <div class="card content-card shadow-sm border-0 mb-4">
            <div class="card-body p-4">
                <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-start gap-3">
                    <div>
                        <a href="${pageContext.request.contextPath}/groups" class="text-decoration-none text-muted small">
                            <i class="bi bi-arrow-left me-1"></i> Back to My Groups
                        </a>
                        <h3 class="fw-bold mb-1 mt-1">${group.name}</h3>
                        <c:if test="${not empty group.description}">
                            <p class="text-muted small mb-2">${group.description}</p>
                        </c:if>
                        <div class="d-flex flex-wrap gap-2 mt-2">
                            <c:forEach var="m" items="${members}">
                                <span class="badge bg-light text-dark border px-2 py-1">
                                    <i class="bi bi-person-circle text-primary me-1"></i>
                                    ${m.user.fullName}
                                    <c:if test="${m.user.id == sessionScope.currentUser.id}">
                                        <span class="text-muted">(You)</span>
                                    </c:if>
                                </span>
                            </c:forEach>
                        </div>
                    </div>

                    <!-- Inline Add Member Form & Delete Group -->
                    <div class="d-flex flex-column align-items-lg-end gap-2">
                        <div class="bg-light p-3 rounded-3 border" style="min-width: 310px;">
                            <form action="${pageContext.request.contextPath}/group-details" method="post" class="d-flex gap-2 align-items-center">
                                <input type="hidden" name="action" value="addMember">
                                <input type="hidden" name="groupId" value="${group.id}">
                                <input type="email" name="email" class="form-control form-control-sm"
                                       placeholder="Add member by email..." required>
                                <button type="submit" class="btn btn-primary btn-sm px-3 text-nowrap fw-semibold">
                                    <i class="bi bi-person-plus-fill me-1"></i> Add
                                </button>
                            </form>
                        </div>
                        <c:if test="${group.createdBy.id == sessionScope.currentUser.id || sessionScope.currentUser.role == 'ADMIN'}">
                            <button type="button" class="btn btn-outline-danger btn-sm fw-semibold"
                                    data-bs-toggle="modal" data-bs-target="#deleteGroupDetailsModal">
                                <i class="bi bi-trash me-1"></i> Delete Group
                            </button>
                        </c:if>
                    </div>
                </div>

                <!-- Privacy Isolation Notice -->
                <div class="mt-3 pt-3 border-top d-flex align-items-center text-muted small">
                    <i class="bi bi-shield-lock-fill text-info me-2 fs-6"></i>
                    <span>
                        Group pool balances &amp; expenses are shared only with members of this group and do not affect your personal Bank or Cash balances.
                    </span>
                </div>
            </div>
        </div>

        <!-- Feedback Alerts -->
        <c:if test="${not empty successMessage}">
            <div class="alert alert-success alert-dismissible fade show d-flex align-items-center shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2 fs-5"></i>
                <div>${successMessage}</div>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center shadow-sm" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
                <div>${errorMessage}</div>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <!-- My Group Budget Alerts Banner -->
        <c:if test="${not empty groupBudgetAlerts}">
            <div class="mb-4 d-flex flex-column gap-2">
                <c:forEach var="gba" items="${groupBudgetAlerts}">
                    <c:choose>
                        <c:when test="${gba.status == 'EXCEEDED'}">
                            <div class="alert alert-danger d-flex align-items-center shadow-sm mb-0 py-2">
                                <i class="bi bi-exclamation-octagon-fill me-2"></i>
                                <div>
                                    <strong>My Group Budget Alert:</strong> Your ${gba.periodType} <strong>${gba.categoryName}</strong> budget in this group exceeded by
                                    <strong>₹<fmt:formatNumber value="${gba.exceededByAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/></strong>
                                    (Your Share: ₹<fmt:formatNumber value="${gba.spentAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/> /
                                    ₹<fmt:formatNumber value="${gba.budgetAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>).
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="alert alert-warning d-flex align-items-center shadow-sm mb-0 py-2">
                                <i class="bi bi-exclamation-triangle-fill me-2"></i>
                                <div>
                                    <strong>My Group Budget Warning:</strong> Your ${gba.periodType} <strong>${gba.categoryName}</strong> budget in this group is at
                                    <strong>${gba.percentageUsed}%</strong>
                                    (Your Share: ₹<fmt:formatNumber value="${gba.spentAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/> /
                                    ₹<fmt:formatNumber value="${gba.budgetAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>).
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </c:forEach>
            </div>
        </c:if>

        <!-- 1. Group Summary Row (4 Cards) -->
        <div class="row g-3 mb-4">
            <div class="col-12 col-sm-6 col-xl-3">
                <div class="card content-card shadow-sm border-0 h-100 bg-primary text-white">
                    <div class="card-body p-3">
                        <div class="text-white-50 small text-uppercase fw-bold mb-1">
                            <i class="bi bi-receipt-cutoff me-1"></i> Total Group Spend
                        </div>
                        <div class="fs-3 fw-bold">
                            ₹<fmt:formatNumber value="${totalGroupSpend}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                        </div>
                        <div class="small text-white-50 mt-1">
                            ${expenses.size()} expense(s) recorded
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-xl-3">
                <div class="card content-card shadow-sm border-0 h-100">
                    <div class="card-body p-3">
                        <div class="text-success small text-uppercase fw-bold mb-1">
                            <i class="bi bi-send-check me-1"></i> Direct Payments Recorded
                        </div>
                        <div class="fs-3 fw-bold text-dark">
                            ₹<fmt:formatNumber value="${totalPaymentsAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                        </div>
                        <div class="small text-muted mt-1">${payments.size()} transfer(s)</div>
                    </div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-xl-3">
                <div class="card content-card shadow-sm border-0 h-100">
                    <div class="card-body p-3">
                        <div class="text-warning small text-uppercase fw-bold mb-1">
                            <i class="bi bi-arrow-left-right me-1"></i> Remaining Settlements
                        </div>
                        <div class="fs-3 fw-bold text-dark">
                            ₹<fmt:formatNumber value="${pendingSettlementsTotal}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                        </div>
                        <div class="small text-muted mt-1">${settlements.size()} transfer(s) pending</div>
                    </div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-xl-3">
                <div class="card content-card shadow-sm border-0 h-100">
                    <div class="card-body p-3">
                        <div class="text-secondary small text-uppercase fw-bold mb-1">
                            <i class="bi bi-people-fill me-1"></i> Group Members
                        </div>
                        <div class="fs-3 fw-bold text-dark">
                            ${members.size()}
                        </div>
                        <div class="small text-muted mt-1">Active participants</div>
                    </div>
                </div>
            </div>
        </div>

        <!-- 2. Member Balances & Suggested Settlements Row -->
        <div class="row g-4 mb-4">
            <!-- Member Balances Table -->
            <div class="col-12 col-lg-8">
                <div class="card content-card shadow-sm border-0 h-100">
                    <div class="card-header bg-white py-3 d-flex align-items-center gap-2">
                        <i class="bi bi-bar-chart-fill text-primary"></i>
                        <span class="fw-bold">Member Balances</span>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0 small">
                                <thead class="table-light">
                                    <tr>
                                        <th class="ps-3">Member</th>
                                        <th class="text-end">Expenses Paid (₹)</th>
                                        <th class="text-end">Total Share (₹)</th>
                                        <th class="text-end">Paid Out (₹)</th>
                                        <th class="text-end">Received (₹)</th>
                                        <th class="text-end pe-3">Net Balance</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="ms" items="${memberSummaries}">
                                        <tr>
                                            <td class="ps-3 fw-semibold">${ms.fullName}</td>
                                            <td class="text-end">
                                                ₹<fmt:formatNumber value="${ms.directPaid}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </td>
                                            <td class="text-end">
                                                ₹<fmt:formatNumber value="${ms.totalShare}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </td>
                                            <td class="text-end text-primary">
                                                ₹<fmt:formatNumber value="${ms.paymentsMade}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </td>
                                            <td class="text-end text-info-emphasis">
                                                ₹<fmt:formatNumber value="${ms.paymentsReceived}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </td>
                                            <td class="text-end pe-3 fw-bold text-nowrap">
                                                <c:choose>
                                                    <c:when test="${ms.netBalance > 0}">
                                                        <span class="text-success">
                                                            +₹<fmt:formatNumber value="${ms.netBalance}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                        </span>
                                                        <span class="badge bg-success-subtle text-success ms-1">Gets Back</span>
                                                    </c:when>
                                                    <c:when test="${ms.netBalance < 0}">
                                                        <span class="text-danger">
                                                            -₹<fmt:formatNumber value="${ms.netBalance.abs()}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                        </span>
                                                        <span class="badge bg-danger-subtle text-danger ms-1">Owes</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="text-muted">₹0.00</span>
                                                        <span class="badge bg-secondary-subtle text-secondary ms-1">Settled</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Suggested Settlements Card -->
            <div class="col-12 col-lg-4">
                <div class="card content-card shadow-sm border-0 h-100">
                    <div class="card-header bg-white py-3 d-flex align-items-center gap-2">
                        <i class="bi bi-arrow-left-right text-success"></i>
                        <span class="fw-bold">Settlements / Who Owes Whom</span>
                    </div>
                    <div class="card-body p-3">
                        <c:choose>
                            <c:when test="${empty settlements}">
                                <div class="text-center text-success py-4">
                                    <i class="bi bi-check-circle-fill fs-2 d-block mb-2"></i>
                                    <span class="fw-semibold">All settled up!</span>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <ul class="list-group list-group-flush">
                                    <c:forEach var="st" items="${settlements}">
                                        <li class="list-group-item px-1 py-2 d-flex justify-content-between align-items-center">
                                            <div>
                                                <span class="fw-semibold text-danger">${st.fromUserName}</span>
                                                <span class="text-muted small mx-1">owes</span>
                                                <span class="fw-semibold text-success">${st.toUserName}</span>
                                            </div>
                                            <span class="badge bg-dark-subtle text-dark fs-6 fw-bold px-2 py-1">
                                                ₹<fmt:formatNumber value="${st.amount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </span>
                                        </li>
                                    </c:forEach>
                                </ul>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>

        <!-- My Group Budgets (Private to Logged-In Member) -->
        <div class="card content-card shadow-sm border-0 mb-4">
            <div class="card-header bg-white py-3 d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2">
                <div class="d-flex align-items-center gap-2">
                    <i class="bi bi-piggy-bank-fill text-primary"></i>
                    <span class="fw-bold">My Group Budgets</span>
                    <span class="badge bg-info-subtle text-info-emphasis border border-info-subtle rounded-pill">
                        <i class="bi bi-lock-fill me-1"></i>Private to You
                    </span>
                </div>
                <small class="text-muted">
                    Tracks only your own expense shares in this group. Other members' budgets, splits, and "Paid To" transfers do not affect it.
                </small>
            </div>
            <div class="card-body p-4">
                <div class="row g-4">
                    <!-- Add Group Budget Form -->
                    <div class="col-12 col-lg-4">
                        <form action="${pageContext.request.contextPath}/budgets" method="post" class="p-3 bg-light rounded-3 border">
                            <input type="hidden" name="action" value="add">
                            <input type="hidden" name="groupId" value="${group.id}">
                            <h6 class="fw-bold mb-3">Set My Budget in ${group.name}</h6>

                            <div class="mb-2">
                                <label for="groupBudgetCatId" class="form-label fw-semibold small text-muted">Category</label>
                                <select class="form-select form-select-sm" id="groupBudgetCatId" name="categoryId">
                                    <option value="">Overall / All Categories</option>
                                    <c:forEach var="cat" items="${expenseCategories}">
                                        <option value="${cat.id}">${cat.name}</option>
                                    </c:forEach>
                                </select>
                            </div>

                            <div class="row g-2 mb-3">
                                <div class="col-6">
                                    <label for="groupBudgetPeriod" class="form-label fw-semibold small text-muted">Timeline</label>
                                    <select class="form-select form-select-sm" id="groupBudgetPeriod" name="periodType" required>
                                        <option value="DAILY">Daily</option>
                                        <option value="WEEKLY">Weekly</option>
                                        <option value="MONTHLY" selected>Monthly</option>
                                        <option value="YEARLY">Yearly</option>
                                    </select>
                                </div>
                                <div class="col-6">
                                    <label for="groupBudgetAmount" class="form-label fw-semibold small text-muted">Limit (₹)</label>
                                    <input type="number" step="0.01" min="0.01" class="form-control form-control-sm"
                                           id="groupBudgetAmount" name="amount" value="" placeholder="0.00" required>
                                </div>
                            </div>

                            <button type="submit" class="btn btn-primary btn-sm w-100 fw-semibold">
                                <i class="bi bi-plus-circle me-1"></i> Save My Group Budget
                            </button>
                        </form>
                    </div>

                    <!-- My Group Budgets List -->
                    <div class="col-12 col-lg-8">
                        <c:choose>
                            <c:when test="${empty groupBudgets}">
                                <div class="text-center text-muted py-4 small">
                                    You haven't set any personal budgets for this group yet.
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="row g-3">
                                    <c:forEach var="gb" items="${groupBudgets}">
                                        <div class="col-12 col-md-6">
                                            <div class="p-3 border rounded-3 h-100">
                                                <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
                                                    <div>
                                                        <div class="fw-bold text-dark">${gb.categoryName}</div>
                                                        <div class="small text-muted">${gb.periodType} (${gb.periodStart} to ${gb.periodEnd})</div>
                                                    </div>
                                                    <span class="badge ${gb.status == 'EXCEEDED' ? 'bg-danger' : (gb.status == 'WARNING' ? 'bg-warning text-dark' : 'bg-success')}">
                                                        ${gb.status} (${gb.percentageUsed}%)
                                                    </span>
                                                </div>
                                                <div class="progress mb-2" style="height: 8px;">
                                                    <div class="progress-bar ${gb.status == 'EXCEEDED' ? 'bg-danger' : (gb.status == 'WARNING' ? 'bg-warning' : 'bg-success')}"
                                                         role="progressbar"
                                                         style="width: ${gb.progressBarWidth}%"
                                                         aria-valuenow="${gb.progressBarWidth}" aria-valuemin="0" aria-valuemax="100"></div>
                                                </div>
                                                <div class="d-flex justify-content-between small text-muted mb-2">
                                                    <span>Your Share: ₹<fmt:formatNumber value="${gb.spentAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
                                                    <span>Limit: ₹<fmt:formatNumber value="${gb.budgetAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
                                                </div>
                                                <div class="d-flex justify-content-between align-items-center pt-2 border-top">
                                                    <span class="small fw-semibold ${gb.remainingAmount < 0 ? 'text-danger' : 'text-success'}">
                                                        <c:choose>
                                                            <c:when test="${gb.remainingAmount < 0}">
                                                                Exceeded by ₹<fmt:formatNumber value="${gb.exceededByAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                            </c:when>
                                                            <c:otherwise>
                                                                Remaining: ₹<fmt:formatNumber value="${gb.remainingAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </span>
                                                    <div class="d-flex gap-1">
                                                        <button type="button"
                                                                class="btn btn-outline-primary btn-sm py-0 px-2 edit-group-budget-btn"
                                                                data-budget-id="${gb.id}"
                                                                data-category-id="${gb.categoryId != null ? gb.categoryId : ''}"
                                                                data-period="${gb.periodType}"
                                                                data-amount="${gb.budgetAmount}"
                                                                data-bs-toggle="modal"
                                                                data-bs-target="#editGroupBudgetModal"
                                                                title="Edit">
                                                            <i class="bi bi-pencil"></i>
                                                        </button>
                                                        <form action="${pageContext.request.contextPath}/budgets" method="post"
                                                              onsubmit="return confirm('Delete this group budget?');">
                                                            <input type="hidden" name="action" value="delete">
                                                            <input type="hidden" name="groupId" value="${group.id}">
                                                            <input type="hidden" name="budgetId" value="${gb.id}">
                                                            <button type="submit" class="btn btn-outline-danger btn-sm py-0 px-2" title="Delete">
                                                                <i class="bi bi-trash"></i>
                                                            </button>
                                                        </form>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>

        <!-- 3. Forms Column (Record Payment + Add Expense) & History Column -->
        <div class="row g-4">
            <div class="col-12 col-lg-4 d-flex flex-column gap-4">

                <!-- Record Payment (Paid To) Card -->
                <div class="card content-card shadow-sm border-0">
                    <div class="card-header bg-white py-3 d-flex align-items-center gap-2">
                        <i class="bi bi-send-check-fill text-success"></i>
                        <span class="fw-bold">Record Payment (Paid To)</span>
                    </div>
                    <div class="card-body p-4">
                        <c:choose>
                            <c:when test="${members.size() < 2}">
                                <p class="text-muted small mb-0">
                                    Add at least one more member to this group to record member-to-member payments.
                                </p>
                            </c:when>
                            <c:otherwise>
                                <form id="recordPaymentForm" action="${pageContext.request.contextPath}/group-details" method="post">
                                    <input type="hidden" name="action" value="addPayment">
                                    <input type="hidden" name="groupId" value="${group.id}">

                                    <div class="mb-3">
                                        <label for="paidByUserId" class="form-label fw-semibold small text-muted">Paid By <span class="text-danger">*</span></label>
                                        <select class="form-select form-select-sm" id="paidByUserId" name="paidByUserId" required>
                                            <c:forEach var="m" items="${members}">
                                                <option value="${m.user.id}" ${m.user.id == sessionScope.currentUser.id ? 'selected' : ''}>
                                                    ${m.user.fullName}
                                                </option>
                                            </c:forEach>
                                        </select>
                                    </div>

                                    <div class="mb-3">
                                        <label for="paidToUserId" class="form-label fw-semibold small text-muted">Paid To <span class="text-danger">*</span></label>
                                        <select class="form-select form-select-sm" id="paidToUserId" name="paidToUserId" required>
                                            <c:forEach var="m" items="${members}">
                                                <c:if test="${m.user.id != sessionScope.currentUser.id}">
                                                    <option value="${m.user.id}">${m.user.fullName}</option>
                                                </c:if>
                                            </c:forEach>
                                            <c:forEach var="m" items="${members}">
                                                <c:if test="${m.user.id == sessionScope.currentUser.id}">
                                                    <option value="${m.user.id}">${m.user.fullName}</option>
                                                </c:if>
                                            </c:forEach>
                                        </select>
                                    </div>

                                    <div class="row g-2 mb-3">
                                        <div class="col-6">
                                            <label for="paymentAmount" class="form-label fw-semibold small text-muted">Amount (₹) <span class="text-danger">*</span></label>
                                            <input type="number" step="0.01" min="0.01" class="form-control form-control-sm"
                                                   id="paymentAmount" name="amount" placeholder="0.00" required>
                                        </div>
                                        <div class="col-6">
                                            <label for="paymentDate" class="form-label fw-semibold small text-muted">Date <span class="text-danger">*</span></label>
                                            <input type="date" class="form-control form-control-sm"
                                                   id="paymentDate" name="paymentDate" value="${todayDate}" required>
                                        </div>
                                    </div>

                                    <div class="mb-3">
                                        <label class="form-label fw-semibold small text-muted d-block">Payment Mode</label>
                                        <div class="btn-group w-100" role="group">
                                            <input type="radio" class="btn-check" name="paymentMode" id="modeOnline" value="ONLINE" checked>
                                            <label class="btn btn-outline-primary btn-sm fw-semibold" for="modeOnline">
                                                <i class="bi bi-credit-card me-1"></i>Online
                                            </label>

                                            <input type="radio" class="btn-check" name="paymentMode" id="modeCash" value="CASH">
                                            <label class="btn btn-outline-success btn-sm fw-semibold" for="modeCash">
                                                <i class="bi bi-cash-stack me-1"></i>Cash
                                            </label>
                                        </div>
                                    </div>

                                    <div class="mb-3">
                                        <label for="paymentNote" class="form-label fw-semibold small text-muted">Note <span class="fw-normal">(Optional)</span></label>
                                        <input type="text" class="form-control form-control-sm" id="paymentNote" name="note"
                                               placeholder="e.g., Settled dinner share" maxlength="255">
                                    </div>

                                    <div id="paymentFormError" class="text-danger small fw-semibold d-none mb-2"></div>

                                    <button type="submit" class="btn btn-success btn-sm w-100 fw-semibold py-2 shadow-sm">
                                        <i class="bi bi-check2-circle me-1"></i> Record Payment (Paid To)
                                    </button>
                                </form>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <!-- Add Group Expense Card -->
                <div class="card content-card shadow-sm border-0">
                    <div class="card-header bg-white py-3 d-flex align-items-center gap-2">
                        <i class="bi bi-plus-circle-fill text-primary"></i>
                        <span class="fw-bold">Add Group Expense</span>
                    </div>
                    <div class="card-body p-4">
                        <form id="addGroupExpenseForm" action="${pageContext.request.contextPath}/group-details" method="post">
                            <input type="hidden" name="action" value="addExpense">
                            <input type="hidden" name="groupId" value="${group.id}">

                            <div class="mb-3">
                                <label for="expenseTitle" class="form-label fw-semibold small text-muted">What For <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="expenseTitle" name="title"
                                       placeholder="e.g., Dinner at Beach Shack, Cab, Hotel" maxlength="150" required>
                            </div>

                            <div class="mb-3">
                                <label for="expenseCategoryId" class="form-label fw-semibold small text-muted">Category <span class="fw-normal">(Optional)</span></label>
                                <select class="form-select form-select-sm" id="expenseCategoryId" name="categoryId">
                                    <option value="">General / Uncategorized</option>
                                    <c:forEach var="cat" items="${expenseCategories}">
                                        <option value="${cat.id}">${cat.name}</option>
                                    </c:forEach>
                                </select>
                            </div>

                            <div class="row g-2 mb-3">
                                <div class="col-6">
                                    <label for="expenseAmount" class="form-label fw-semibold small text-muted">Amount (₹) <span class="text-danger">*</span></label>
                                    <input type="number" step="0.01" min="0.01" class="form-control" id="expenseAmount"
                                           name="amount" placeholder="0.00" required>
                                </div>
                                <div class="col-6">
                                    <label for="expenseDate" class="form-label fw-semibold small text-muted">Date <span class="text-danger">*</span></label>
                                    <input type="date" class="form-control" id="expenseDate" name="expenseDate"
                                           value="${todayDate}" required>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="paymentSourceOption" class="form-label fw-semibold small text-muted">Paid By / Payment Source <span class="text-danger">*</span></label>
                                <select class="form-select" id="paymentSourceOption" name="paymentSourceOption" required>
                                    <c:if test="${group.onlineBalance > 0}">
                                        <option value="GROUP_ONLINE">
                                            Group Online / Card Pool (Available: ₹<fmt:formatNumber value="${group.onlineBalance}" type="number" minFractionDigits="2" maxFractionDigits="2"/>)
                                        </option>
                                    </c:if>
                                    <c:if test="${group.cashBalance > 0}">
                                        <option value="GROUP_CASH">
                                            Group Cash Pool (Available: ₹<fmt:formatNumber value="${group.cashBalance}" type="number" minFractionDigits="2" maxFractionDigits="2"/>)
                                        </option>
                                    </c:if>
                                    <c:forEach var="m" items="${members}">
                                        <option value="MEMBER:${m.user.id}" ${m.user.id == sessionScope.currentUser.id ? 'selected' : ''}>
                                            Paid Directly by ${m.user.fullName}
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>

                            <div class="mb-3">
                                <label class="form-label fw-semibold small text-muted d-block">Split Type</label>
                                <div class="btn-group w-100" role="group">
                                    <input type="radio" class="btn-check" name="splitType" id="splitEqual" value="EQUAL" checked>
                                    <label class="btn btn-outline-primary btn-sm fw-semibold" for="splitEqual">
                                        Split Equally
                                    </label>

                                    <input type="radio" class="btn-check" name="splitType" id="splitCustom" value="CUSTOM">
                                    <label class="btn btn-outline-primary btn-sm fw-semibold" for="splitCustom">
                                        Custom Split
                                    </label>
                                </div>
                            </div>

                            <!-- Dynamic Custom Split Inputs -->
                            <div id="customSplitContainer" class="mb-3 p-3 bg-light rounded-3 border d-none">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="small fw-bold text-muted">Per-Member Share (₹)</span>
                                    <span id="customSplitRemaining" class="small fw-bold text-muted"></span>
                                </div>
                                <c:forEach var="m" items="${members}">
                                    <div class="input-group input-group-sm mb-2">
                                        <span class="input-group-text w-50 text-truncate">${m.user.fullName}</span>
                                        <span class="input-group-text">₹</span>
                                        <input type="number" step="0.01" min="0" class="form-control custom-share-input"
                                               name="share_${m.user.id}" value="" placeholder="0.00">
                                    </div>
                                </c:forEach>
                                <div id="customSplitError" class="text-danger small fw-semibold d-none mt-1"></div>
                            </div>

                            <button type="submit" class="btn btn-primary w-100 fw-semibold py-2 shadow-sm">
                                <i class="bi bi-check2-circle me-1"></i> Save Group Expense
                            </button>
                        </form>
                    </div>
                </div>

            </div>

            <!-- Right Column: Payment History & Group Expenses -->
            <div class="col-12 col-lg-8 d-flex flex-column gap-4">

                <!-- Payment History Card -->
                <div class="card content-card shadow-sm border-0">
                    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                        <div class="d-flex align-items-center gap-2">
                            <i class="bi bi-arrow-left-right text-success"></i>
                            <span class="fw-bold">Payment History (Paid To Transfers)</span>
                        </div>
                        <span id="paymentsCountBadge" class="badge bg-success-subtle text-success-emphasis rounded-pill px-3 py-1">
                            ${payments.size()} payment(s)
                        </span>
                    </div>
                    <c:if test="${not empty payments}">
                        <div class="p-3 bg-light border-bottom">
                            <div class="row g-2 align-items-center">
                                <div class="col-12 col-md-4">
                                    <input type="text" id="paymentSearchInput" class="form-control form-control-sm"
                                           placeholder="Search note or member...">
                                </div>
                                <div class="col-6 col-md-3">
                                    <select id="paymentMemberFilter" class="form-select form-select-sm">
                                        <option value="">All Members</option>
                                        <c:forEach var="m" items="${members}">
                                            <option value="${m.user.id}">${m.user.fullName}</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="col-6 col-md-2">
                                    <select id="paymentModeFilter" class="form-select form-select-sm">
                                        <option value="">All Modes</option>
                                        <option value="ONLINE">Online</option>
                                        <option value="CASH">Cash</option>
                                    </select>
                                </div>
                                <div class="col-12 col-md-3">
                                    <select id="paymentSortSelect" class="form-select form-select-sm">
                                        <option value="date_desc">Date: Newest</option>
                                        <option value="date_asc">Date: Oldest</option>
                                        <option value="amt_desc">Amount: High to Low</option>
                                        <option value="amt_asc">Amount: Low to High</option>
                                    </select>
                                </div>
                                <div class="col-5 col-md-4">
                                    <input type="date" id="paymentFromDate" class="form-control form-control-sm" title="From Date">
                                </div>
                                <div class="col-5 col-md-4">
                                    <input type="date" id="paymentToDate" class="form-control form-control-sm" title="To Date">
                                </div>
                                <div class="col-2 col-md-4 d-grid">
                                    <button type="button" id="resetPaymentFilters" class="btn btn-outline-secondary btn-sm">
                                        Reset Filters
                                    </button>
                                </div>
                            </div>
                        </div>
                    </c:if>
                    <div class="card-body p-0">
                        <c:choose>
                            <c:when test="${empty payments}">
                                <div class="text-center text-muted p-4 small">
                                    No direct payments recorded yet. Use <strong>Record Payment (Paid To)</strong> to settle balances between members.
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="table-responsive">
                                    <table class="table table-hover align-middle mb-0">
                                        <thead class="table-light small text-muted">
                                            <tr>
                                                <th class="ps-3">Date</th>
                                                <th>Transfer</th>
                                                <th>Mode</th>
                                                <th>Note</th>
                                                <th class="text-end">Amount</th>
                                                <th class="text-center pe-3">Action</th>
                                            </tr>
                                        </thead>
                                        <tbody id="paymentsTableBody">
                                            <c:forEach var="p" items="${payments}" varStatus="pst">
                                                <tr class="payment-row"
                                                    data-date="${p.paymentDate}"
                                                    data-amount="${p.amount}"
                                                    data-mode="${p.paymentMode}"
                                                    data-paid-by="${p.paidBy.id}"
                                                    data-paid-to="${p.paidTo.id}"
                                                    data-text="${fn:escapeXml(fn:toLowerCase(p.paidBy.fullName))} ${fn:escapeXml(fn:toLowerCase(p.paidTo.fullName))} ${fn:escapeXml(fn:toLowerCase(p.note))}"
                                                    data-order="${pst.index}">
                                                    <td class="ps-3 text-nowrap small text-muted">${p.paymentDate}</td>
                                                    <td>
                                                        <span class="fw-semibold">${p.paidBy.fullName}</span>
                                                        <span class="text-muted small mx-1">paid</span>
                                                        <span class="fw-semibold text-success">${p.paidTo.fullName}</span>
                                                    </td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${p.paymentMode == 'CASH'}">
                                                                <span class="badge bg-success-subtle text-success border border-success-subtle">
                                                                    <i class="bi bi-cash-stack me-1"></i>Cash
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-primary-subtle text-primary border border-primary-subtle">
                                                                    <i class="bi bi-credit-card me-1"></i>Online
                                                                </span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="small text-muted">
                                                        <c:choose>
                                                            <c:when test="${not empty p.note}">${p.note}</c:when>
                                                            <c:otherwise><span class="opacity-50">—</span></c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="text-end fw-bold text-nowrap text-success">
                                                        ₹<fmt:formatNumber value="${p.amount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                    </td>
                                                    <td class="text-center pe-3">
                                                        <form action="${pageContext.request.contextPath}/group-details" method="post"
                                                              onsubmit="return confirm('Delete this payment record?');">
                                                            <input type="hidden" name="action" value="deletePayment">
                                                            <input type="hidden" name="groupId" value="${group.id}">
                                                            <input type="hidden" name="paymentId" value="${p.id}">
                                                            <button type="submit" class="btn btn-outline-danger btn-sm" title="Delete Payment">
                                                                <i class="bi bi-trash"></i>
                                                            </button>
                                                        </form>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                                <div id="noPaymentsMatchMsg" class="text-center text-muted p-3 small d-none">
                                    No payments match the selected filters.
                                </div>
                                <div id="paymentsShowMoreWrap" class="text-center py-2 border-top bg-light d-none">
                                    <button type="button" id="paymentsShowMoreBtn" class="btn btn-outline-primary btn-sm px-4 rounded-pill fw-semibold">
                                        Show More
                                    </button>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <!-- Group Expenses Table -->
                <div class="card content-card shadow-sm border-0">
                    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                        <div class="d-flex align-items-center gap-2">
                            <i class="bi bi-list-ul text-primary"></i>
                            <span class="fw-bold">Group Expenses</span>
                        </div>
                        <span id="expensesCountBadge" class="badge bg-secondary-subtle text-secondary-emphasis rounded-pill px-3 py-1">
                            ${expenses.size()} item(s)
                        </span>
                    </div>
                    <c:if test="${not empty expenses}">
                        <div class="p-3 bg-light border-bottom">
                            <div class="row g-2 align-items-center">
                                <div class="col-12 col-md-4">
                                    <input type="text" id="expenseSearchInput" class="form-control form-control-sm"
                                           placeholder="Search expense title or payer...">
                                </div>
                                <div class="col-6 col-md-3">
                                    <select id="expenseMemberFilter" class="form-select form-select-sm">
                                        <option value="">All Members</option>
                                        <c:forEach var="m" items="${members}">
                                            <option value="${m.user.id}">${m.user.fullName}</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="col-6 col-md-2">
                                    <select id="expenseModeFilter" class="form-select form-select-sm">
                                        <option value="">All Sources</option>
                                        <option value="MEMBER_DIRECT">Member Direct</option>
                                        <option value="GROUP_ONLINE">Online Pool</option>
                                        <option value="GROUP_CASH">Cash Pool</option>
                                    </select>
                                </div>
                                <div class="col-12 col-md-3">
                                    <select id="expenseSortSelect" class="form-select form-select-sm">
                                        <option value="date_desc">Date: Newest</option>
                                        <option value="date_asc">Date: Oldest</option>
                                        <option value="amt_desc">Amount: High to Low</option>
                                        <option value="amt_asc">Amount: Low to High</option>
                                    </select>
                                </div>
                                <div class="col-5 col-md-4">
                                    <input type="date" id="expenseFromDate" class="form-control form-control-sm" title="From Date">
                                </div>
                                <div class="col-5 col-md-4">
                                    <input type="date" id="expenseToDate" class="form-control form-control-sm" title="To Date">
                                </div>
                                <div class="col-2 col-md-4 d-grid">
                                    <button type="button" id="resetExpenseFilters" class="btn btn-outline-secondary btn-sm">
                                        Reset Filters
                                    </button>
                                </div>
                            </div>
                        </div>
                    </c:if>
                    <div class="card-body p-0">
                        <c:choose>
                            <c:when test="${empty expenses}">
                                <div class="text-center text-muted p-5">
                                    <i class="bi bi-receipt fs-1 opacity-50 d-block mb-2"></i>
                                    No group expenses recorded yet. Add your first shared expense on the left!
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="table-responsive">
                                    <table class="table table-hover align-middle mb-0">
                                        <thead class="table-light small text-muted">
                                            <tr>
                                                <th class="ps-3">Date</th>
                                                <th>What For</th>
                                                <th>Paid By</th>
                                                <th>Split Breakdown</th>
                                                <th class="text-end">Amount</th>
                                                <th class="text-center pe-3">Action</th>
                                            </tr>
                                        </thead>
                                        <tbody id="expensesTableBody">
                                            <c:forEach var="exp" items="${expenses}" varStatus="est">
                                                <tr class="expense-row"
                                                    data-date="${exp.expenseDate}"
                                                    data-amount="${exp.amount}"
                                                    data-source="${exp.paymentSource}"
                                                    data-paid-by="${exp.paidBy != null ? exp.paidBy.id : ''}"
                                                    data-text="${fn:escapeXml(fn:toLowerCase(exp.title))} ${exp.paidBy != null ? fn:escapeXml(fn:toLowerCase(exp.paidBy.fullName)) : ''}"
                                                    data-order="${est.index}">
                                                    <td class="ps-3 text-nowrap small text-muted">${exp.expenseDate}</td>
                                                    <td class="fw-semibold">${exp.title}</td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${exp.paymentSource == 'GROUP_ONLINE'}">
                                                                <span class="badge bg-primary-subtle text-primary border border-primary-subtle">
                                                                    <i class="bi bi-credit-card me-1"></i>Group Online Pool
                                                                </span>
                                                            </c:when>
                                                            <c:when test="${exp.paymentSource == 'GROUP_CASH'}">
                                                                <span class="badge bg-success-subtle text-success border border-success-subtle">
                                                                    <i class="bi bi-cash-stack me-1"></i>Group Cash Pool
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-info-subtle text-info-emphasis border border-info-subtle">
                                                                    ${exp.paidBy.fullName}
                                                                </span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="small">
                                                        <c:choose>
                                                            <c:when test="${exp.splitType == 'EQUAL'}">
                                                                <span class="badge bg-primary-subtle text-primary">
                                                                    Equal (${exp.splits.size()} members)
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-warning-subtle text-warning-emphasis mb-1">Custom</span>
                                                                <div class="text-muted" style="font-size: 0.78rem;">
                                                                    <c:forEach var="sp" items="${exp.splits}" varStatus="st">
                                                                        ${sp.member.fullName}: ₹<fmt:formatNumber value="${sp.shareAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/><c:if test="${!st.last}">, </c:if>
                                                                    </c:forEach>
                                                                </div>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="text-end fw-bold text-nowrap">
                                                        ₹<fmt:formatNumber value="${exp.amount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                    </td>
                                                    <td class="text-center pe-3">
                                                        <form action="${pageContext.request.contextPath}/group-details" method="post"
                                                              onsubmit="return confirm('Delete this group expense?');">
                                                            <input type="hidden" name="action" value="deleteExpense">
                                                            <input type="hidden" name="groupId" value="${group.id}">
                                                            <input type="hidden" name="expenseId" value="${exp.id}">
                                                            <button type="submit" class="btn btn-outline-danger btn-sm" title="Delete">
                                                                <i class="bi bi-trash"></i>
                                                            </button>
                                                        </form>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                                <div id="noExpensesMatchMsg" class="text-center text-muted p-3 small d-none">
                                    No expenses match the selected filters.
                                </div>
                                <div id="expensesShowMoreWrap" class="text-center py-2 border-top bg-light d-none">
                                    <button type="button" id="expensesShowMoreBtn" class="btn btn-outline-primary btn-sm px-4 rounded-pill fw-semibold">
                                        Show More
                                    </button>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>

<!-- Edit Group Budget Modal -->
<div class="modal fade" id="editGroupBudgetModal" tabindex="-1" aria-labelledby="editGroupBudgetModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header bg-primary text-white">
                <h5 class="modal-title fw-bold" id="editGroupBudgetModalLabel">
                    <i class="bi bi-pencil-square me-2"></i>Edit My Group Budget
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form action="${pageContext.request.contextPath}/budgets" method="post">
                <div class="modal-body p-4">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="groupId" value="${group.id}">
                    <input type="hidden" name="budgetId" id="editGroupBudgetId" value="">

                    <div class="mb-3">
                        <label for="editGroupBudgetCatId" class="form-label fw-semibold small text-muted">Category</label>
                        <select class="form-select" id="editGroupBudgetCatId" name="categoryId">
                            <option value="">Overall / All Categories</option>
                            <c:forEach var="cat" items="${expenseCategories}">
                                <option value="${cat.id}">${cat.name}</option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="mb-3">
                        <label for="editGroupBudgetPeriod" class="form-label fw-semibold small text-muted">Timeline</label>
                        <select class="form-select" id="editGroupBudgetPeriod" name="periodType" required>
                            <option value="DAILY">Daily</option>
                            <option value="WEEKLY">Weekly</option>
                            <option value="MONTHLY">Monthly</option>
                            <option value="YEARLY">Yearly</option>
                        </select>
                    </div>

                    <div class="mb-0">
                        <label for="editGroupBudgetAmount" class="form-label fw-semibold small text-muted">Limit (₹)</label>
                        <input type="number" step="0.01" min="0.01" class="form-control" id="editGroupBudgetAmount"
                               name="amount" placeholder="0.00" required>
                    </div>
                </div>
                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-primary btn-sm fw-semibold">Save Changes</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Delete Group Confirmation Modal -->
<c:if test="${group.createdBy.id == sessionScope.currentUser.id || sessionScope.currentUser.role == 'ADMIN'}">
    <div class="modal fade" id="deleteGroupDetailsModal" tabindex="-1" aria-labelledby="deleteGroupDetailsModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <div class="modal-header bg-danger text-white">
                    <h5 class="modal-title fw-bold" id="deleteGroupDetailsModalLabel">
                        <i class="bi bi-exclamation-triangle-fill me-2"></i>Delete Group
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${pageContext.request.contextPath}/group-details" method="post">
                    <div class="modal-body p-4">
                        <input type="hidden" name="action" value="deleteGroup">
                        <input type="hidden" name="groupId" value="${group.id}">
                        <p class="mb-2">
                            Are you sure you want to permanently delete <strong>${group.name}</strong>?
                        </p>
                        <div class="alert alert-warning small mb-0">
                            <i class="bi bi-info-circle-fill me-1"></i>
                            This permanently removes all group members, expenses, splits, and "Paid To" payment records. This action cannot be undone.
                        </div>
                    </div>
                    <div class="modal-footer bg-light">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-danger btn-sm fw-semibold">
                            <i class="bi bi-trash me-1"></i> Delete Permanently
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</c:if>

<script>
document.addEventListener("DOMContentLoaded", function () {
    document.querySelectorAll(".edit-group-budget-btn").forEach(btn => {
        btn.addEventListener("click", function () {
            const idEl = document.getElementById("editGroupBudgetId");
            const catEl = document.getElementById("editGroupBudgetCatId");
            const periodEl = document.getElementById("editGroupBudgetPeriod");
            const amtEl = document.getElementById("editGroupBudgetAmount");
            if (idEl) idEl.value = btn.getAttribute("data-budget-id") || "";
            if (catEl) catEl.value = btn.getAttribute("data-category-id") || "";
            if (periodEl) periodEl.value = btn.getAttribute("data-period") || "MONTHLY";
            if (amtEl) amtEl.value = btn.getAttribute("data-amount") || "";
        });
    });
    function setupTableFilterSort(cfg) {
        const tbody = document.getElementById(cfg.tbodyId);
        if (!tbody) return;
        const searchEl = document.getElementById(cfg.searchId);
        const memberEl = document.getElementById(cfg.memberId);
        const modeEl = document.getElementById(cfg.modeId);
        const fromEl = document.getElementById(cfg.fromId);
        const toEl = document.getElementById(cfg.toId);
        const sortEl = document.getElementById(cfg.sortId);
        const resetEl = document.getElementById(cfg.resetId);
        const badgeEl = document.getElementById(cfg.badgeId);
        const emptyEl = document.getElementById(cfg.emptyId);
        const showMoreWrap = document.getElementById(cfg.showMoreWrapId);
        const showMoreBtn = document.getElementById(cfg.showMoreBtnId);
        const PAGE_LIMIT = 5;
        let expanded = false;

        function run() {
            const q = searchEl ? searchEl.value.trim().toLowerCase() : "";
            const member = memberEl ? memberEl.value : "";
            const mode = modeEl ? modeEl.value : "";
            const fromDate = fromEl ? fromEl.value : "";
            const toDate = toEl ? toEl.value : "";
            const sortMode = sortEl ? sortEl.value : "date_desc";

            const rows = Array.from(tbody.querySelectorAll("tr." + cfg.rowClass));
            rows.sort((a, b) => {
                const dA = a.getAttribute("data-date") || "";
                const dB = b.getAttribute("data-date") || "";
                const aA = parseFloat(a.getAttribute("data-amount") || "0");
                const aB = parseFloat(b.getAttribute("data-amount") || "0");
                const oA = parseInt(a.getAttribute("data-order") || "0", 10);
                const oB = parseInt(b.getAttribute("data-order") || "0", 10);

                if (sortMode === "date_asc") {
                    const cmp = dA.localeCompare(dB);
                    return cmp !== 0 ? cmp : oB - oA;
                }
                if (sortMode === "amt_desc") return aB - aA;
                if (sortMode === "amt_asc") return aA - aB;
                const cmp = dB.localeCompare(dA);
                return cmp !== 0 ? cmp : oA - oB;
            });

            let matched = 0;
            rows.forEach(row => {
                const text = row.getAttribute("data-text") || "";
                const date = row.getAttribute("data-date") || "";
                const rowMode = row.getAttribute(cfg.modeAttr) || "";
                const paidBy = row.getAttribute("data-paid-by") || "";
                const paidTo = row.getAttribute("data-paid-to") || "";

                const matchQ = !q || text.indexOf(q) !== -1;
                const matchMember = !member || paidBy === member || paidTo === member;
                const matchMode = !mode || rowMode === mode;
                const matchFrom = !fromDate || date >= fromDate;
                const matchTo = !toDate || date <= toDate;

                const matches = matchQ && matchMember && matchMode && matchFrom && matchTo;
                if (matches) {
                    matched++;
                    const withinLimit = expanded || matched <= PAGE_LIMIT;
                    row.classList.toggle("d-none", !withinLimit);
                } else {
                    row.classList.add("d-none");
                }
                tbody.appendChild(row);
            });

            if (badgeEl) badgeEl.textContent = matched + " " + cfg.unitLabel;
            if (emptyEl) emptyEl.classList.toggle("d-none", matched > 0);
            if (showMoreWrap && showMoreBtn) {
                if (matched > PAGE_LIMIT) {
                    showMoreWrap.classList.remove("d-none");
                    showMoreBtn.textContent = expanded
                        ? "Show Less"
                        : "Show More (" + (matched - PAGE_LIMIT) + " more)";
                } else {
                    showMoreWrap.classList.add("d-none");
                }
            }
        }

        if (showMoreBtn) {
            showMoreBtn.addEventListener("click", function () {
                expanded = !expanded;
                run();
            });
        }
        [searchEl, fromEl, toEl].forEach(el => {
            if (el) el.addEventListener("input", run);
        });
        [memberEl, modeEl, sortEl].forEach(el => {
            if (el) el.addEventListener("change", run);
        });
        if (resetEl) {
            resetEl.addEventListener("click", function () {
                if (searchEl) searchEl.value = "";
                if (memberEl) memberEl.value = "";
                if (modeEl) modeEl.value = "";
                if (fromEl) fromEl.value = "";
                if (toEl) toEl.value = "";
                if (sortEl) sortEl.value = "date_desc";
                expanded = false;
                run();
            });
        }
        run();
    }

    setupTableFilterSort({
        tbodyId: "paymentsTableBody",
        rowClass: "payment-row",
        searchId: "paymentSearchInput",
        memberId: "paymentMemberFilter",
        modeId: "paymentModeFilter",
        modeAttr: "data-mode",
        fromId: "paymentFromDate",
        toId: "paymentToDate",
        sortId: "paymentSortSelect",
        resetId: "resetPaymentFilters",
        badgeId: "paymentsCountBadge",
        emptyId: "noPaymentsMatchMsg",
        showMoreWrapId: "paymentsShowMoreWrap",
        showMoreBtnId: "paymentsShowMoreBtn",
        unitLabel: "payment(s)"
    });

    setupTableFilterSort({
        tbodyId: "expensesTableBody",
        rowClass: "expense-row",
        searchId: "expenseSearchInput",
        memberId: "expenseMemberFilter",
        modeId: "expenseModeFilter",
        modeAttr: "data-source",
        fromId: "expenseFromDate",
        toId: "expenseToDate",
        sortId: "expenseSortSelect",
        resetId: "resetExpenseFilters",
        badgeId: "expensesCountBadge",
        emptyId: "noExpensesMatchMsg",
        showMoreWrapId: "expensesShowMoreWrap",
        showMoreBtnId: "expensesShowMoreBtn",
        unitLabel: "item(s)"
    });
    const paymentForm = document.getElementById("recordPaymentForm");
    const paidBySelect = document.getElementById("paidByUserId");
    const paidToSelect = document.getElementById("paidToUserId");
    const paymentErrorEl = document.getElementById("paymentFormError");

    if (paymentForm && paidBySelect && paidToSelect) {
        function syncPaidToOptions() {
            const selectedFrom = paidBySelect.value;
            if (paidToSelect.value === selectedFrom) {
                for (let i = 0; i < paidToSelect.options.length; i++) {
                    if (paidToSelect.options[i].value !== selectedFrom) {
                        paidToSelect.value = paidToSelect.options[i].value;
                        break;
                    }
                }
            }
            if (paymentErrorEl) {
                paymentErrorEl.classList.add("d-none");
            }
        }

        paidBySelect.addEventListener("change", syncPaidToOptions);
        paidToSelect.addEventListener("change", function () {
            if (paymentErrorEl) {
                paymentErrorEl.classList.add("d-none");
            }
        });

        paymentForm.addEventListener("submit", function (e) {
            if (paidBySelect.value === paidToSelect.value) {
                e.preventDefault();
                if (paymentErrorEl) {
                    paymentErrorEl.textContent = "Paid By and Paid To cannot be the same member.";
                    paymentErrorEl.classList.remove("d-none");
                }
            }
        });
    }

    const splitEqual = document.getElementById("splitEqual");
    const splitCustom = document.getElementById("splitCustom");
    const customContainer = document.getElementById("customSplitContainer");
    const amountInput = document.getElementById("expenseAmount");
    const shareInputs = document.querySelectorAll(".custom-share-input");
    const remainingEl = document.getElementById("customSplitRemaining");
    const errorEl = document.getElementById("customSplitError");
    const form = document.getElementById("addGroupExpenseForm");

    function updateRemaining() {
        const total = parseFloat(amountInput.value) || 0;
        let sum = 0;
        shareInputs.forEach(inp => {
            sum += parseFloat(inp.value) || 0;
        });
        const diff = total - sum;
        if (Math.abs(diff) <= 0.01 && total > 0) {
            remainingEl.textContent = "Matched ₹" + total.toFixed(2);
            remainingEl.className = "small fw-bold text-success";
            errorEl.classList.add("d-none");
        } else {
            remainingEl.textContent = "Remaining: ₹" + diff.toFixed(2);
            remainingEl.className = "small fw-bold text-danger";
        }
        return { total, sum, diff };
    }

    function toggleSplitMode() {
        if (splitCustom.checked) {
            customContainer.classList.remove("d-none");
            updateRemaining();
        } else {
            customContainer.classList.add("d-none");
            errorEl.classList.add("d-none");
        }
    }

    splitEqual.addEventListener("change", toggleSplitMode);
    splitCustom.addEventListener("change", toggleSplitMode);
    amountInput.addEventListener("input", updateRemaining);
    shareInputs.forEach(inp => inp.addEventListener("input", updateRemaining));

    form.addEventListener("submit", function (e) {
        if (splitCustom.checked) {
            const { total, sum, diff } = updateRemaining();
            if (total <= 0) {
                e.preventDefault();
                errorEl.textContent = "Enter an expense amount greater than 0.";
                errorEl.classList.remove("d-none");
                return;
            }
            if (Math.abs(diff) > 0.01) {
                e.preventDefault();
                errorEl.textContent = "Custom split total (₹" + sum.toFixed(2) + ") must equal ₹" + total.toFixed(2) + ".";
                errorEl.classList.remove("d-none");
            }
        }
    });
});
</script>

<jsp:include page="includes/footer.jsp"/>
