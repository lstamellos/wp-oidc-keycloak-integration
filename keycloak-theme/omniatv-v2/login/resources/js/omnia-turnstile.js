/*
 * OmniaTV Turnstile helper (omniatv-v2 login theme).
 *
 * The widget runs with data-appearance="interaction-only", so most visitors
 * never see it. A form marked data-omnia-turnstile-form is held on submit
 * until Turnstile has produced a token, then submitted automatically.
 * Forms marked data-omnia-once can only be submitted once (replaces the stock
 * onsubmit="login.disabled = true").
 */
(function () {
  "use strict";

  var TOKEN_FIELDS = ["cf-turnstile-response", "g-recaptcha-response"];
  var ready = false;
  var pendingForm = null;

  function hasToken(form) {
    for (var i = 0; i < TOKEN_FIELDS.length; i++) {
      var field = form.querySelector('[name="' + TOKEN_FIELDS[i] + '"]');
      if (field && field.value) {
        return true;
      }
    }
    return false;
  }

  function hasWidget(form) {
    return !!form.querySelector(".cf-turnstile, .g-recaptcha");
  }

  function submitButton(form) {
    return form.querySelector('button[type="submit"], input[type="submit"]');
  }

  function setWaiting(form, waiting, verifying) {
    var button = submitButton(form);
    if (!button) {
      return;
    }
    if (waiting) {
      if (!button.dataset.omniaLabel) {
        button.dataset.omniaLabel = button.tagName === "INPUT" ? button.value : button.textContent;
      }
      var wait = button.dataset.omniaWait;
      if (verifying && wait) {
        if (button.tagName === "INPUT") {
          button.value = wait;
        } else {
          button.textContent = wait;
        }
      }
      button.setAttribute("aria-busy", "true");
      button.disabled = true;
    } else {
      if (button.dataset.omniaLabel) {
        if (button.tagName === "INPUT") {
          button.value = button.dataset.omniaLabel;
        } else {
          button.textContent = button.dataset.omniaLabel;
        }
      }
      button.removeAttribute("aria-busy");
      button.disabled = false;
    }
  }

  function showError(show) {
    var errors = document.querySelectorAll(".omnia-turnstile__error");
    for (var i = 0; i < errors.length; i++) {
      errors[i].hidden = !show;
    }
  }

  function doSubmit(form) {
    form.dataset.omniaSubmitted = "true";
    setWaiting(form, true);
    HTMLFormElement.prototype.submit.call(form);
  }

  window.omniaTurnstileReady = function () {
    ready = true;
    showError(false);
    if (pendingForm) {
      var form = pendingForm;
      pendingForm = null;
      doSubmit(form);
    }
  };

  window.omniaTurnstileExpired = function () {
    ready = false;
  };

  window.omniaTurnstileError = function () {
    ready = false;
    showError(true);
    if (pendingForm) {
      setWaiting(pendingForm, false);
      pendingForm = null;
    }
  };

  document.addEventListener(
    "submit",
    function (event) {
      var form = event.target;
      if (!(form instanceof HTMLFormElement)) {
        return;
      }

      if (form.hasAttribute("data-omnia-once") && form.dataset.omniaSubmitted === "true") {
        event.preventDefault();
        return;
      }

      if (form.hasAttribute("data-omnia-turnstile-form") && hasWidget(form) && !ready && !hasToken(form)) {
        event.preventDefault();
        pendingForm = form;
        setWaiting(form, true, true);
        return;
      }

      if (form.hasAttribute("data-omnia-once")) {
        form.dataset.omniaSubmitted = "true";
        setWaiting(form, true);
      }
    },
    true
  );

  // Back/forward cache: re-enable buttons when the page is shown again.
  window.addEventListener("pageshow", function (event) {
    if (!event.persisted) {
      return;
    }
    var forms = document.querySelectorAll("form[data-omnia-once]");
    for (var i = 0; i < forms.length; i++) {
      forms[i].dataset.omniaSubmitted = "";
      setWaiting(forms[i], false);
    }
  });
})();
