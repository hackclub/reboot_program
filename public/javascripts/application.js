// Reboot Frontend Application
// Minimal JS - most logic handled server-side via Rails forms
(function () {
  /**
   * Initializes signout button across all pages.
   * Creates a form to POST the signout request.
   */
  function initSignout() {
    const signoutBtn = document.getElementById("signout-btn");
    if (signoutBtn) {
      signoutBtn.addEventListener("click", (e) => {
        e.preventDefault();
        const form = document.createElement("form");
        form.method = "POST";
        form.action = "/signout";

        const methodInput = document.createElement("input");
        methodInput.type = "hidden";
        methodInput.name = "_method";
        methodInput.value = "delete";
        form.appendChild(methodInput);

        const csrfToken = document.querySelector('meta[name="csrf-token"]');
        if (csrfToken) {
          const tokenInput = document.createElement("input");
          tokenInput.type = "hidden";
          tokenInput.name = "authenticity_token";
          tokenInput.value = csrfToken.content;
          form.appendChild(tokenInput);
        }

        document.body.appendChild(form);
        form.submit();
      });
    }
  }

  /**
   * Shop page interactions:
   * - Clicking a category item on the left shows its detail panel on the right
   * - Visually toggles the active state
   */
  function initShopPage() {
    const buttons = document.querySelectorAll(".shop-category-item[data-target]");
    const panels = document.querySelectorAll(".shop-item-detail");
    if (!buttons.length || !panels.length) return;

    function activate(targetId) {
      buttons.forEach((b) => b.classList.remove("is-active"));
      panels.forEach((p) => p.classList.remove("is-active"));
      const btn = Array.from(buttons).find((b) => b.dataset.target === targetId);
      const panel = document.getElementById(targetId);
      if (btn) btn.classList.add("is-active");
      if (panel) panel.classList.add("is-active");
    }

    buttons.forEach((btn) => {
      btn.addEventListener("click", () => {
        activate(btn.dataset.target);
      });
    });
  }

  // Page initialization
  document.addEventListener("DOMContentLoaded", () => {
    initSignout();

    const page = document.body.dataset.page;
    if (page === "shop") {
      initShopPage();
    }
  });
})();
