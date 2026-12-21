<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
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

                    <!-- Inline Add Member Form -->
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
                                               name="share_${m.user.id}" value="0.00" placeholder="0.00">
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
                        <span class="badge bg-success-subtle text-success-emphasis rounded-pill px-3 py-1">
                            ${payments.size()} payment(s)
                        </span>
                    </div>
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
                                        <tbody>
                                            <c:forEach var="p" items="${payments}">
                                                <tr>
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
                        <span class="badge bg-secondary-subtle text-secondary-emphasis rounded-pill px-3 py-1">
                            ${expenses.size()} item(s)
                        </span>
                    </div>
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
                                        <tbody>
                                            <c:forEach var="exp" items="${expenses}">
                                                <tr>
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
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>

<script>
document.addEventListener("DOMContentLoaded", function () {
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
