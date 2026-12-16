<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="en_IN"/>

<jsp:include page="includes/header.jsp">
    <jsp:param name="pageTitle" value="Group Expenses &amp; Trip Splitting - Expense Tracker"/>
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
                    <i class="bi bi-people-fill text-primary me-2"></i>Group Expenses &amp; Trip Splitting
                </h3>
                <p class="text-muted small mb-0">
                    Share expenses with friends or trip mates, track who paid what, and settle up cleanly.
                </p>
            </div>
            <div>
                <span class="badge bg-info-subtle text-info-emphasis border border-info-subtle px-3 py-2 rounded-pill">
                    <i class="bi bi-shield-check me-1"></i> Completely isolated from personal Bank &amp; Cash balances
                </span>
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

        <c:if test="${not empty warningMessage}">
            <div class="alert alert-warning alert-dismissible fade show d-flex align-items-center shadow-sm" role="alert">
                <i class="bi bi-exclamation-circle-fill me-2 fs-5"></i>
                <div>${warningMessage}</div>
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
            <!-- Left Column: Create New Group -->
            <div class="col-12 col-lg-4">
                <div class="card content-card shadow-sm border-0">
                    <div class="card-header bg-white py-3 d-flex align-items-center gap-2">
                        <i class="bi bi-plus-circle-fill text-primary fs-5"></i>
                        <span class="fw-bold">Create New Group</span>
                    </div>
                    <div class="card-body p-4">
                        <form action="${pageContext.request.contextPath}/groups" method="post">
                            <div class="mb-3">
                                <label for="groupName" class="form-label fw-semibold small text-muted">
                                    Group Name <span class="text-danger">*</span>
                                </label>
                                <input type="text" class="form-control" id="groupName" name="name"
                                       placeholder="e.g., Goa Trip, Weekend Outing" maxlength="120" required>
                            </div>

                            <div class="mb-3">
                                <label for="groupDesc" class="form-label fw-semibold small text-muted">
                                    Description <span class="text-muted fw-normal">(Optional)</span>
                                </label>
                                <textarea class="form-control" id="groupDesc" name="description" rows="2"
                                          placeholder="Short note about the trip or shared bills..." maxlength="500"></textarea>
                            </div>

                            <div class="mb-4">
                                <label for="memberEmails" class="form-label fw-semibold small text-muted">
                                    Invite Members by Email <span class="text-muted fw-normal">(Optional)</span>
                                </label>
                                <input type="text" class="form-control" id="memberEmails" name="memberEmails"
                                       placeholder="rahul@example.com, priya@example.com">
                                <div class="form-text small">
                                    Comma-separated emails of registered users. You are added automatically.
                                </div>
                            </div>

                            <button type="submit" class="btn btn-primary w-100 fw-semibold py-2 shadow-sm">
                                <i class="bi bi-people-fill me-1"></i> Create Group
                            </button>
                        </form>
                    </div>
                </div>
            </div>

            <!-- Right Column: My Groups Grid -->
            <div class="col-12 col-lg-8">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="fw-bold mb-0">My Groups</h5>
                    <span class="badge bg-secondary-subtle text-secondary-emphasis rounded-pill px-3 py-1">
                        ${groups.size()} group(s)
                    </span>
                </div>

                <c:choose>
                    <c:when test="${empty groups}">
                        <div class="card content-card shadow-sm border-0 text-center p-5">
                            <div class="text-muted mb-3">
                                <i class="bi bi-people fs-1 opacity-50"></i>
                            </div>
                            <h5 class="fw-semibold">No groups yet</h5>
                            <p class="text-muted small mb-0">
                                Create a group on the left to start tracking shared trip or outing expenses with friends.
                            </p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="row g-3">
                            <c:forEach var="grp" items="${groups}">
                                <div class="col-12 col-md-6">
                                    <div class="card content-card shadow-sm border-0 h-100">
                                        <div class="card-body p-4 d-flex flex-column justify-content-between">
                                            <div>
                                                <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
                                                    <h5 class="fw-bold mb-0 text-dark">${grp.name}</h5>
                                                    <span class="badge bg-primary-subtle text-primary border border-primary-subtle rounded-pill">
                                                        <i class="bi bi-person-fill me-1"></i>${grp.memberCount} members
                                                    </span>
                                                </div>
                                                <c:if test="${not empty grp.description}">
                                                    <p class="text-muted small mb-3">${grp.description}</p>
                                                </c:if>
                                                <c:if test="${empty grp.description}">
                                                    <p class="text-muted small fst-italic mb-3">No description provided.</p>
                                                </c:if>
                                            </div>

                                            <div class="pt-3 border-top d-flex justify-content-between align-items-center">
                                                <div>
                                                    <small class="text-muted d-block">Total Group Spend</small>
                                                    <span class="fw-bold fs-5 text-dark">
                                                        ₹<fmt:formatNumber value="${grp.totalSpend}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                    </span>
                                                </div>
                                                <a href="${pageContext.request.contextPath}/group-details?id=${grp.id}"
                                                   class="btn btn-outline-primary btn-sm px-3 fw-semibold rounded-pill">
                                                    Open Group <i class="bi bi-arrow-right ms-1"></i>
                                                </a>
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
</main>

<jsp:include page="includes/footer.jsp"/>
