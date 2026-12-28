<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="includes/header.jsp">
    <jsp:param name="pageTitle" value="Reset Password - Expense Tracker"/>
</jsp:include>

<main class="d-flex align-items-center justify-content-center py-5">
    <div class="container">
        <div class="auth-card">
            <div class="auth-header">
                <i class="bi bi-shield-lock fs-1 text-warning mb-2 d-block"></i>
                <h3 class="fw-bold mb-1">Reset Password</h3>
                <p class="text-white-50 mb-0 small">Choose a strong new password for your account</p>
            </div>

            <div class="p-4 p-sm-5">
                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center" role="alert">
                        <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
                        <div>${errorMessage}</div>
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>

                <c:choose>
                    <c:when test="${tokenValid}">
                        <form id="resetPasswordForm" action="${pageContext.request.contextPath}/reset-password" method="post" autocomplete="off">
                            <input type="hidden" name="token" value="${token}">

                            <div class="mb-3">
                                <label for="newPassword" class="form-label fw-semibold">New Password</label>
                                <div class="input-group">
                                    <span class="input-group-text bg-light text-muted"><i class="bi bi-lock"></i></span>
                                    <input type="password" class="form-control" id="newPassword" name="newPassword"
                                           placeholder="At least 8 characters" minlength="8" required autofocus>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="confirmPassword" class="form-label fw-semibold">Confirm New Password</label>
                                <div class="input-group">
                                    <span class="input-group-text bg-light text-muted"><i class="bi bi-shield-check"></i></span>
                                    <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                                           placeholder="Re-enter new password" minlength="8" required>
                                </div>
                            </div>

                            <div id="resetPasswordClientError" class="text-danger small fw-semibold d-none mb-3"></div>

                            <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold shadow-sm mb-3">
                                <i class="bi bi-check2-circle me-1"></i> Reset Password
                            </button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center">
                            <a href="${pageContext.request.contextPath}/forgot-password" class="btn btn-outline-primary w-100 py-2 fw-semibold mb-3">
                                <i class="bi bi-arrow-repeat me-1"></i> Request a New Reset Link
                            </a>
                        </div>
                    </c:otherwise>
                </c:choose>

                <div class="text-center pt-3 border-top">
                    <p class="text-muted small mb-0">
                        <a href="${pageContext.request.contextPath}/login" class="fw-semibold text-decoration-none">
                            Back to Sign In
                        </a>
                    </p>
                </div>
            </div>
        </div>
    </div>
</main>

<script>
document.addEventListener("DOMContentLoaded", function () {
    const form = document.getElementById("resetPasswordForm");
    if (!form) return;
    const newPass = document.getElementById("newPassword");
    const confirmPass = document.getElementById("confirmPassword");
    const errEl = document.getElementById("resetPasswordClientError");

    form.addEventListener("submit", function (e) {
        if (newPass.value.length < 8) {
            e.preventDefault();
            errEl.textContent = "New password must be at least 8 characters long.";
            errEl.classList.remove("d-none");
            return;
        }
        if (newPass.value !== confirmPass.value) {
            e.preventDefault();
            errEl.textContent = "Passwords do not match.";
            errEl.classList.remove("d-none");
            return;
        }
        errEl.classList.add("d-none");
    });
});
</script>

<jsp:include page="includes/footer.jsp"/>
