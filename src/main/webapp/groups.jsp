<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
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
                <div class="d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2 mb-3">
                    <div class="d-flex align-items-center gap-2">
                        <h5 class="fw-bold mb-0">My Groups</h5>
                        <span id="groupsCountBadge" class="badge bg-secondary-subtle text-secondary-emphasis rounded-pill px-3 py-1">
                            ${groups.size()} group(s)
                        </span>
                    </div>
                </div>

                <c:if test="${not empty groups}">
                    <div class="card content-card shadow-sm border-0 mb-3">
                        <div class="card-body p-3">
                            <div class="row g-2 align-items-center">
                                <div class="col-12 col-md-5">
                                    <div class="input-group input-group-sm">
                                        <span class="input-group-text bg-light text-muted"><i class="bi bi-search"></i></span>
                                        <input type="text" id="groupSearchInput" class="form-control"
                                               placeholder="Search groups by name...">
                                    </div>
                                </div>
                                <div class="col-8 col-md-5">
                                    <div class="input-group input-group-sm">
                                        <span class="input-group-text bg-light text-muted">Sort</span>
                                        <select id="groupSortSelect" class="form-select">
                                            <option value="newest" selected>Newest First</option>
                                            <option value="oldest">Oldest First</option>
                                            <option value="name_asc">Name A–Z</option>
                                            <option value="name_desc">Name Z–A</option>
                                        </select>
                                    </div>
                                </div>
                                <div class="col-4 col-md-2 d-grid">
                                    <button type="button" id="resetGroupFilters" class="btn btn-outline-secondary btn-sm">
                                        Reset
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:if>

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
                        <div class="row g-3" id="groupsGrid">
                            <c:forEach var="grp" items="${groups}" varStatus="st">
                                <div class="col-12 col-md-6 group-card-col"
                                     data-name="${fn:escapeXml(fn:toLowerCase(grp.name))}"
                                     data-created="${grp.createdAt}"
                                     data-order="${st.index}">
                                    <div class="card content-card shadow-sm border-0 h-100">
                                        <div class="card-body p-4 d-flex flex-column justify-content-between">
                                            <div>
                                                <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
                                                    <h5 class="fw-bold mb-0 text-dark">${grp.name}</h5>
                                                    <span class="badge bg-primary-subtle text-primary border border-primary-subtle rounded-pill text-nowrap">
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

                                            <div class="pt-3 border-top d-flex justify-content-between align-items-center gap-2">
                                                <div>
                                                    <small class="text-muted d-block">Total Group Spend</small>
                                                    <span class="fw-bold fs-5 text-dark">
                                                        ₹<fmt:formatNumber value="${grp.totalSpend}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                    </span>
                                                </div>
                                                <div class="d-flex align-items-center gap-2">
                                                    <c:if test="${grp.createdById == sessionScope.currentUser.id || sessionScope.currentUser.role == 'ADMIN'}">
                                                        <button type="button"
                                                                class="btn btn-outline-danger btn-sm rounded-pill delete-group-btn"
                                                                data-group-id="${grp.id}"
                                                                data-group-name="${fn:escapeXml(grp.name)}"
                                                                data-bs-toggle="modal"
                                                                data-bs-target="#deleteGroupModal"
                                                                title="Delete Group">
                                                            <i class="bi bi-trash"></i>
                                                        </button>
                                                    </c:if>
                                                    <a href="${pageContext.request.contextPath}/group-details?id=${grp.id}"
                                                       class="btn btn-outline-primary btn-sm px-3 fw-semibold rounded-pill">
                                                        Open Group <i class="bi bi-arrow-right ms-1"></i>
                                                    </a>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>

                        <div id="noGroupsMatchMsg" class="card content-card shadow-sm border-0 text-center p-4 d-none mt-2">
                            <p class="text-muted small mb-0">No groups match your search criteria.</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</main>

<!-- Delete Group Confirmation Modal -->
<div class="modal fade" id="deleteGroupModal" tabindex="-1" aria-labelledby="deleteGroupModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title fw-bold" id="deleteGroupModalLabel">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>Delete Group
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form action="${pageContext.request.contextPath}/groups" method="post">
                <div class="modal-body p-4">
                    <input type="hidden" name="action" value="deleteGroup">
                    <input type="hidden" name="groupId" id="deleteGroupIdInput" value="">
                    <p class="mb-2">
                        Are you sure you want to permanently delete <strong id="deleteGroupNameLabel">this group</strong>?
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

<script>
document.addEventListener("DOMContentLoaded", function () {
    const deleteBtns = document.querySelectorAll(".delete-group-btn");
    const deleteIdInput = document.getElementById("deleteGroupIdInput");
    const deleteNameLabel = document.getElementById("deleteGroupNameLabel");
    deleteBtns.forEach(btn => {
        btn.addEventListener("click", function () {
            if (deleteIdInput) deleteIdInput.value = btn.getAttribute("data-group-id") || "";
            if (deleteNameLabel) deleteNameLabel.textContent = btn.getAttribute("data-group-name") || "this group";
        });
    });

    const searchInput = document.getElementById("groupSearchInput");
    const sortSelect = document.getElementById("groupSortSelect");
    const resetBtn = document.getElementById("resetGroupFilters");
    const grid = document.getElementById("groupsGrid");
    const countBadge = document.getElementById("groupsCountBadge");
    const emptyMsg = document.getElementById("noGroupsMatchMsg");

    if (!grid || !searchInput || !sortSelect) return;

    function applyGroupFilterAndSort() {
        const query = searchInput.value.trim().toLowerCase();
        const sortMode = sortSelect.value;
        const cards = Array.from(grid.querySelectorAll(".group-card-col"));

        cards.sort((a, b) => {
            const nameA = a.getAttribute("data-name") || "";
            const nameB = b.getAttribute("data-name") || "";
            const createdA = a.getAttribute("data-created") || "";
            const createdB = b.getAttribute("data-created") || "";
            const orderA = parseInt(a.getAttribute("data-order") || "0", 10);
            const orderB = parseInt(b.getAttribute("data-order") || "0", 10);

            if (sortMode === "name_asc") return nameA.localeCompare(nameB);
            if (sortMode === "name_desc") return nameB.localeCompare(nameA);
            if (sortMode === "oldest") {
                const cmp = createdA.localeCompare(createdB);
                return cmp !== 0 ? cmp : orderB - orderA;
            }
            const cmp = createdB.localeCompare(createdA);
            return cmp !== 0 ? cmp : orderA - orderB;
        });

        let visibleCount = 0;
        cards.forEach(card => {
            const name = card.getAttribute("data-name") || "";
            const matches = !query || name.indexOf(query) !== -1;
            card.classList.toggle("d-none", !matches);
            if (matches) visibleCount++;
            grid.appendChild(card);
        });

        if (countBadge) countBadge.textContent = visibleCount + " group(s)";
        if (emptyMsg) emptyMsg.classList.toggle("d-none", visibleCount > 0);
    }

    searchInput.addEventListener("input", applyGroupFilterAndSort);
    sortSelect.addEventListener("change", applyGroupFilterAndSort);
    if (resetBtn) {
        resetBtn.addEventListener("click", function () {
            searchInput.value = "";
            sortSelect.value = "newest";
            applyGroupFilterAndSort();
        });
    }
});
</script>

<jsp:include page="includes/footer.jsp"/>
