<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="en_IN"/>

<c:if test="${not empty sessionScope.currentUser}">
    <!-- Reusable Update Total Balance Modal -->
    <div class="modal fade" id="editTotalBalanceModal" tabindex="-1" aria-labelledby="editTotalBalanceModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <div class="modal-header bg-primary text-white">
                    <h5 class="modal-title fw-bold" id="editTotalBalanceModalLabel">
                        <i class="bi bi-pencil-square me-2"></i>Update Total Balance
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${pageContext.request.contextPath}/update-balance" method="post">
                    <div class="modal-body p-4">
                        <input type="hidden" name="redirectTo" id="editBalanceRedirectTo" value="">

                        <div class="mb-3">
                            <label class="form-label fw-semibold small text-muted">Current Total Balance</label>
                            <input type="text" class="form-control bg-light fw-bold"
                                   value="₹<fmt:formatNumber value='${sessionScope.currentUser.totalBalance}' type='number' minFractionDigits='2' maxFractionDigits='2'/>"
                                   readonly>
                        </div>

                        <div class="mb-3">
                            <label for="newTotalBalanceInput" class="form-label fw-semibold small text-muted">
                                New Balance (₹) <span class="text-danger">*</span>
                            </label>
                            <input type="number" step="0.01" min="0" class="form-control"
                                   id="newTotalBalanceInput" name="newBalance"
                                   value="" placeholder="0.00" required>
                        </div>

                        <div class="mb-0">
                            <label for="balanceAdjustNote" class="form-label fw-semibold small text-muted">
                                Note <span class="fw-normal">(Optional)</span>
                            </label>
                            <input type="text" class="form-control" id="balanceAdjustNote" name="note"
                                   placeholder="e.g., Adjusting initial balance" maxlength="150">
                        </div>
                    </div>
                    <div class="modal-footer bg-light">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary btn-sm fw-semibold">
                            <i class="bi bi-check2-circle me-1"></i> Save Balance
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</c:if>

<footer class="bg-white border-top py-3 mt-5 text-center text-muted">
    <div class="container">
        <small>&copy; <%= java.time.Year.now().getValue() %> Personal Expense &amp; Income Tracker | Built with Java Servlets, Hibernate ORM, MySQL &amp; Chart.js</small>
    </div>
</footer>

<!-- Bootstrap 5.3.3 Bundle JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>

<script>
document.addEventListener("DOMContentLoaded", function () {
    const modalEl = document.getElementById("editTotalBalanceModal");
    const redirectInput = document.getElementById("editBalanceRedirectTo");
    if (modalEl && redirectInput) {
        modalEl.addEventListener("show.bs.modal", function () {
            redirectInput.value = window.location.pathname + window.location.search;
        });
    }
});
</script>

<!-- Custom Dashboard JS -->
<script src="${pageContext.request.contextPath}/js/dashboard.js"></script>
</body>
</html>
