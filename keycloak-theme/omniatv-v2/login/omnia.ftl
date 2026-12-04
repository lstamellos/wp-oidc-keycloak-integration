<#-- Shared OmniaTV macros for the omniatv-v2 login theme. -->

<#--
  Password field whose label row carries "Ξεχάσατε τον κωδικό;" on the right.
  Same input id/name and visibility toggle as keycloak.v2's field.password.
-->
<#macro passwordWithForgot autofocus=false>
  <#assign hasError = messagesPerField.existsError('username','password')>
  <div class="${properties.kcFormGroupClass}">
    <div class="${properties.kcFormGroupLabelClass} omnia-label-row">
      <label for="password" class="${properties.kcFormLabelClass}">
        <span class="${properties.kcFormLabelTextClass}">${msg("password")}</span>
      </label>
      <#if realm.resetPasswordAllowed>
        <a class="omnia-forgot" id="kc-forgot-password" href="${url.loginResetCredentialsUrl}">${msg("doForgotPassword")}</a>
      </#if>
    </div>
    <div class="${properties.kcInputGroup}">
      <div class="${properties.kcInputGroupItemClass} ${properties.kcFill}">
        <span class="${properties.kcInputClass} <#if hasError>${properties.kcError}</#if>">
          <input id="password" name="password" type="password" autocomplete="current-password" <#if autofocus>autofocus</#if>
                 aria-invalid="<#if hasError>true</#if>"/>
        </span>
      </div>
      <div class="${properties.kcInputGroupItemClass}">
        <button class="${properties.kcFormPasswordVisibilityButtonClass}" type="button" aria-label="${msg('showPassword')}"
                aria-controls="password" data-password-toggle
                data-icon-show="${properties.kcFormPasswordVisibilityIconShow}" data-icon-hide="${properties.kcFormPasswordVisibilityIconHide}"
                data-label-show="${msg('showPassword')}" data-label-hide="${msg('hidePassword')}" id="password-show-password">
            <i class="${properties.kcFormPasswordVisibilityIconShow}" aria-hidden="true"></i>
        </button>
      </div>
    </div>
  </div>
</#macro>

<#--
  Cloudflare Turnstile for pages whose authenticator sets turnstileSiteKey and
  turnstileAction (login, reset password). The widget follows the device's
  light/dark setting and the page language, and only appears when Cloudflare
  needs the user to interact. omnia-turnstile.js holds the submit until a token
  exists.
-->
<#macro turnstile>
  <#if turnstileSiteKey?? && turnstileAction??>
    <div class="${properties.kcFormGroupClass} omnia-turnstile">
      <div class="cf-turnstile"
           data-sitekey="${turnstileSiteKey}"
           data-action="${turnstileAction}"
           data-theme="auto"
           data-size="flexible"
           data-appearance="interaction-only"
           data-language="${locale.currentLanguageTag!'el'}"
           data-callback="omniaTurnstileReady"
           data-expired-callback="omniaTurnstileExpired"
           data-error-callback="omniaTurnstileError"></div>
      <p class="omnia-turnstile__error" hidden role="alert">${msg("turnstileFailed")}</p>
    </div>
  </#if>
</#macro>

<#--
  Registration: the omniatv-turnstile-registration FormAction reuses Keycloak's
  reCAPTCHA hooks (recaptchaRequired, recaptchaSiteKey, recaptchaAction) and
  loads Turnstile with ?compat=recaptcha, which renders .g-recaptcha elements
  and posts g-recaptcha-response. Keep that class; only the look changes.
-->
<#macro registrationCaptcha>
  <#if recaptchaRequired??>
    <div class="${properties.kcFormGroupClass} omnia-turnstile">
      <div class="g-recaptcha"
           data-sitekey="${recaptchaSiteKey}"
           data-action="${recaptchaAction}"
           data-theme="auto"
           data-size="flexible"
           data-appearance="interaction-only"
           data-language="${locale.currentLanguageTag!'el'}"
           data-callback="omniaTurnstileReady"
           data-expired-callback="omniaTurnstileExpired"
           data-error-callback="omniaTurnstileError"></div>
      <p class="omnia-turnstile__error" hidden role="alert">${msg("turnstileFailed")}</p>
    </div>
  </#if>
</#macro>
