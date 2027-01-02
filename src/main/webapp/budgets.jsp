<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="en_IN"/>

<jsp:include page="includes/header.jsp">
    <jsp:param name="pageTitle" value="Personal Budgets - Expense Tracker"/>
</jsp:include>
<jsp:include page="includes/navbar.jsp"/>

<main class="py-4">
    <div class="container-fluid px-lg-4">

        <!-- Page Header -->
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none text-muted small">
                    <i class="bi bi-arrow-left me-1"></i> Back to Dashboard
                </a>
                <h3 class="fw-bold mb-0 mt-1">
                    <i class="bi bi-piggy-bank-fill text-primary me-2"></i>Personal Budgets
                </h3>
                <p class="text-muted small mb-0">
                    Track personal expense limits by category and timeline. Completely isolated from group expenses.
                </p>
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

        <div class="row g-4">
            <!-- Left Column: Add Personal Budget Form -->
            <div class="col-12 col-lg-4">
                <div class="card content-card shadow-sm border-0">
                    <div class="card-header bg-white py-3 d-flex align-items-center gap-2">
                        <i class="bi bi-plus-circle-fill text-primary fs-5"></i>
                        <span class="fw-bold">Set Personal Budget</span>
                    </div>
                    <div class="card-body p-4">
                        <form action="${pageContext.request.contextPath}/budgets" method="post">
                            <input type="hidden" name="action" value="add">

                            <div class="mb-3">
                                <label for="budgetCategoryId" class="form-label fw-semibold small text-muted">Category</label>
                                <select class="form-select" id="budgetCategoryId" name="categoryId">
                                    <option value="">Overall / All Categories</option>
                                    <c:forEach var="cat" items="${expenseCategories}">
                                        <option value="${cat.id}">${cat.name}</option>
                                    </c:forEach>
                                </select>
                            </div>

                            <div class="mb-3">
                                <label for="budgetPeriodType" class="form-label fw-semibold small text-muted">Timeline <span class="text-danger">*</span></label>
                                <select class="form-select" id="budgetPeriodType" name="periodType" required>
                                    <option value="DAILY">Daily</option>
                                    <option value="WEEKLY">Weekly (Mon–Sun)</option>
                                    <option value="MONTHLY" selected>Monthly</option>
                                    <option value="YEARLY">Yearly</option>
                                </select>
                            </div>

                            <div class="mb-4">
                                <label for="budgetAmount" class="form-label fw-semibold small text-muted">Budget Limit (₹) <span class="text-danger">*</span></label>
                                <input type="number" step="0.01" min="0.01" class="form-control" id="budgetAmount"
                                       name="amount" value="" placeholder="0.00" required>
                            </div>

                            <button type="submit" class="btn btn-primary w-100 fw-semibold py-2 shadow-sm">
                                <i class="bi bi-check2-circle me-1"></i> Save Budget
                            </button>
                        </form>
                    </div>
                </div>
            </div>

            <!-- Right Column: Active Personal Budgets -->
            <div class="col-12 col-lg-8">
                <div class="card content-card shadow-sm border-0">
                    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                        <div class="d-flex align-items-center gap-2">
                            <i class="bi bi-bar-chart-steps text-primary"></i>
                            <span class="fw-bold">Active Personal Budgets</span>
                        </div>
                        <span class="badge bg-secondary-subtle text-secondary-emphasis rounded-pill px-3 py-1">
                            ${budgets.size()} budget(s)
                        </span>
                    </div>
                    <div class="card-body p-0">
                        <c:choose>
                            <c:when test="${empty budgets}">
                                <div class="text-center text-muted p-5">
                                    <i class="bi bi-piggy-bank fs-1 opacity-50 d-block mb-2"></i>
                                    No personal budgets created yet. Set a limit on the left to start tracking!
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="table-responsive">
                                    <table class="table table-hover align-middle mb-0">
                                        <thead class="table-light small text-muted">
                                            <tr>
                                                <th class="ps-3">Category &amp; Period</th>
                                                <th>Progress</th>
                                                <th class="text-end">Budget</th>
                                                <th class="text-end">Spent</th>
                                                <th class="text-end">Remaining</th>
                                                <th class="text-center">Status</th>
                                                <th class="text-center pe-3">Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="b" items="${budgets}">
                                                <tr>
                                                    <td class="ps-3">
                                                        <div class="fw-bold text-dark">${b.categoryName}</div>
                                                        <div class="small text-muted">
                                                            ${b.periodType} (${b.periodStart} to ${b.periodEnd})
                                                        </div>
                                                    </td>
                                                    <td style="min-width: 150px;">
                                                        <div class="progress" style="height: 10px;">
                                                            <div class="progress-bar ${b.status == 'EXCEEDED' ? 'bg-danger' : (b.status == 'WARNING' ? 'bg-warning' : 'bg-success')}"
                                                                 role="progressbar"
                                                                 style="width: ${b.progressBarWidth}%"
                                                                 aria-valuenow="${b.progressBarWidth}" aria-valuemin="0" aria-valuemax="100"></div>
                                                        </div>
                                                        <div class="small text-muted mt-1">${b.percentageUsed}% used</div>
                                                    </td>
                                                    <td class="text-end fw-semibold text-nowrap">
                                                        ₹<fmt:formatNumber value="${b.budgetAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                    </td>
                                                    <td class="text-end text-nowrap">
                                                        ₹<fmt:formatNumber value="${b.spentAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                    </td>
                                                    <td class="text-end fw-bold text-nowrap ${b.remainingAmount < 0 ? 'text-danger' : 'text-success'}">
                                                        <c:choose>
                                                            <c:when test="${b.remainingAmount < 0}">
                                                                -₹<fmt:formatNumber value="${b.exceededByAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                            </c:when>
                                                            <c:otherwise>
                                                                ₹<fmt:formatNumber value="${b.remainingAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="text-center">
                                                        <span class="badge ${b.status == 'EXCEEDED' ? 'bg-danger' : (b.status == 'WARNING' ? 'bg-warning text-dark' : 'bg-success')}">
                                                            ${b.status}
                                                        </span>
                                                    </td>
                                                    <td class="text-center pe-3 text-nowrap">
                                                        <button type="button"
                                                                class="btn btn-outline-primary btn-sm me-1 edit-budget-btn"
                                                                data-budget-id="${b.id}"
                                                                data-category-id="${b.categoryId != null ? b.categoryId : ''}"
                                                                data-period="${b.periodType}"
                                                                data-amount="${b.budgetAmount}"
                                                                data-bs-toggle="modal"
                                                                data-bs-target="#editBudgetModal"
                                                                title="Edit Budget">
                                                            <i class="bi bi-pencil"></i>
                                                        </button>
                                                        <form action="${pageContext.request.contextPath}/budgets" method="post"
                                                              class="d-inline"
                                                              onsubmit="return confirm('Delete this budget?');">
                                                            <input type="hidden" name="action" value="delete">
                                                            <input type="hidden" name="budgetId" value="${b.id}">
                                                            <button type="submit" class="btn btn-outline-danger btn-sm" title="Delete Budget">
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

<!-- Edit Budget Modal -->
<div class="modal fade" id="editBudgetModal" tabindex="-1" aria-labelledby="editBudgetModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header bg-primary text-white">
                <h5 class="modal-title fw-bold" id="editBudgetModalLabel">
                    <i class="bi bi-pencil-square me-2"></i>Edit Personal Budget
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form action="${pageContext.request.contextPath}/budgets" method="post">
                <div class="modal-body p-4">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="budgetId" id="editBudgetId" value="">

                    <div class="mb-3">
                        <label for="editBudgetCategoryId" class="form-label fw-semibold small text-muted">Category</label>
                        <select class="form-select" id="editBudgetCategoryId" name="categoryId">
                            <option value="">Overall / All Categories</option>
                            <c:forEach var="cat" items="${expenseCategories}">
                                <option value="${cat.id}">${cat.name}</option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="mb-3">
                        <label for="editBudgetPeriodType" class="form-label fw-semibold small text-muted">Timeline</label>
                        <select class="form-select" id="editBudgetPeriodType" name="periodType" required>
                            <option value="DAILY">Daily</option>
                            <option value="WEEKLY">Weekly (Mon–Sun)</option>
                            <option value="MONTHLY">Monthly</option>
                            <option value="YEARLY">Yearly</option>
                        </select>
                    </div>

                    <div class="mb-0">
                        <label for="editBudgetAmount" class="form-label fw-semibold small text-muted">Budget Limit (₹)</label>
                        <input type="number" step="0.01" min="0.01" class="form-control" id="editBudgetAmount"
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

<script>
document.addEventListener("DOMContentLoaded", function () {
    const editBtns = document.querySelectorAll(".edit-budget-btn");
    const idInput = document.getElementById("editBudgetId");
    const catSelect = document.getElementById("editBudgetCategoryId");
    const periodSelect = document.getElementById("editBudgetPeriodType");
    const amtInput = document.getElementById("editBudgetAmount");

    editBtns.forEach(btn => {
        btn.addEventListener("click", function () {
            if (idInput) idInput.value = btn.getAttribute("data-budget-id") || "";
            if (catSelect) catSelect.value = btn.getAttribute("data-category-id") || "";
            if (periodSelect) periodSelect.value = btn.getAttribute("data-period") || "MONTHLY";
            if (amtInput) amtInput.value = btn.getAttribute("data-amount") || "";
        });
    });
});
</script>

<jsp:include page="includes/footer.jsp"/>
