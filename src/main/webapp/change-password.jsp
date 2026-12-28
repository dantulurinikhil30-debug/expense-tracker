<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<jsp:include page="includes/header.jsp">
    <jsp:param name="pageTitle" value="Change Password - Expense Tracker"/>
</jsp:include>
<jsp:include page="includes/navbar.jsp"/>

<main class="py-4">
    <div class="container" style="max-width: 520px;">
        <div class="mb-3">
            <a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none text-muted small">
                <i class="bi bi-arrow-left me-1"></i> Back to Dashboard
            </a>
        </div>

        <div class="card content-card shadow-sm border-0">
            <div class="card-header bg-white py-3 d-flex align-items-center gap-2">
                <i class="bi bi-key-fill text-primary fs-5"></i>
                <span class="fw-bold">Change Password</span>
            </div>
            <div class="card-body p-4">
                <c:if test="${not empty successMessage}">
                    <div class="alert alert-success alert-dismissible fade show d-flex align-items-center" role="alert">
                        <i class="bi bi-check-circle-fill me-2 fs-5"></i>
                        <div>${successMessage}</div>
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>

                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center" role="alert">
                        <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
                        <div>${errorMessage}</div>
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>

                <form id="changePasswordForm" action="${pageContext.request.contextPath}/change-password" method="post" autocomplete="off">
                    <div class="mb-3">
                        <label for="currentPassword" class="form-label fw-semibold small text-muted">Current Password <span class="text-danger">*</span></label>
                        <input type="password" class="form-control" id="currentPassword" name="currentPassword"
                               placeholder="Enter your current password" required autofocus>
                    </div>

                    <div class="mb-3">
                        <label for="newPassword" class="form-label fw-semibold small text-muted">New Password <span class="text-danger">*</span></label>
                        <input type="password" class="form-control" id="newPassword" name="newPassword"
                               placeholder="At least 8 characters" minlength="8" required>
                    </div>

                    <div class="mb-3">
                        <label for="confirmPassword" class="form-label fw-semibold small text-muted">Confirm New Password <span class="text-danger">*</span></label>
                        <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                               placeholder="Re-enter new password" minlength="8" required>
                    </div>

                    <div id="changePasswordClientError" class="text-danger small fw-semibold d-none mb-3"></div>

                    <button type="submit" class="btn btn-primary w-100 fw-semibold py-2 shadow-sm">
                        <i class="bi bi-shield-check me-1"></i> Update Password
                    </button>
                </form>
            </div>
        </div>
    </div>
</main>

<script>
document.addEventListener("DOMContentLoaded", function () {
    const form = document.getElementById("changePasswordForm");
    const newPass = document.getElementById("newPassword");
    const confirmPass = document.getElementById("confirmPassword");
    const errEl = document.getElementById("changePasswordClientError");

    form.addEventListener("submit", function (e) {
        if (newPass.value.length < 8) {
            e.preventDefault();
            errEl.textContent = "New password must be at least 8 characters long.";
            errEl.classList.remove("d-none");
            return;
        }
        if (newPass.value !== confirmPass.value) {
            e.preventDefault();
            errEl.textContent = "New password and confirmation do not match.";
            errEl.classList.remove("d-none");
            return;
        }
        errEl.classList.add("d-none");
    });
});
</script>

<jsp:include page="includes/footer.jsp"/>
