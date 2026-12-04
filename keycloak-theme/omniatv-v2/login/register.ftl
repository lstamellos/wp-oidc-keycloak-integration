<#import "template.ftl" as layout>
<#import "field.ftl" as field>
<#import "user-profile-commons.ftl" as userProfileCommons>
<#import "password-validation.ftl" as validator>
<#import "omnia.ftl" as omnia>
<#--
  OmniaTV registration page (omniatv-v2), based on keycloak.v2 26.7.2 register.ftl.
  Fields still come from the realm's user profile. Changes: a hint under the
  username, the terms as one checkbox line with links, Turnstile (reCAPTCHA
  compatibility mode) at full width, one primary button, a note that the
  password is set by email when the form has no password fields, and a
  "sign in" link instead of "« back to login".
-->
<@layout.registrationLayout displayMessage=messagesPerField.exists('global') displayRequiredFields=false; section>
<!-- template: register.ftl (omniatv-v2) -->

    <#if section = "header">
        <#if messageHeader??>
            ${msg(messageHeader)}
        <#else>
            ${msg("registerTitle")}
        </#if>
    <#elseif section = "form">
        <form id="kc-register-form" class="${properties.kcFormClass!} omnia-register-form" action="${url.registrationAction}" method="post" novalidate="novalidate"
              data-omnia-once data-omnia-turnstile-form>
            <@userProfileCommons.userProfileFormFields; callback, attribute>
                <#if callback = "afterField">
                    <#if attribute.name == 'username' && !realm.registrationEmailAsUsername>
                        <p class="omnia-hint" id="omnia-username-hint">${msg("omniaUsernameHint")}</p>
                    </#if>
                    <#-- render password fields just under the username or email (if used as username) -->
                    <#if passwordRequired?? && (attribute.name == 'username' || (attribute.name == 'email' && realm.registrationEmailAsUsername))>
                        <@field.password name="password" required=true label=msg("password") autocomplete="new-password" />
                        <@field.password name="password-confirm" required=true label=msg("passwordConfirm") autocomplete="new-password" />
                    </#if>
                </#if>
            </@userProfileCommons.userProfileFormFields>

            <#if termsAcceptanceRequired??>
                <div class="${properties.kcFormGroupClass} omnia-terms">
                    <div class="${properties.kcCheckboxClass}">
                        <input type="checkbox" id="termsAccepted" name="termsAccepted" class="${properties.kcCheckboxInputClass}"
                               aria-invalid="<#if messagesPerField.existsError('termsAccepted')>true</#if>"
                               <#if messagesPerField.existsError('termsAccepted')>aria-describedby="input-error-terms-accepted"</#if>/>
                        <label for="termsAccepted" class="${properties.kcCheckboxLabelClass}">${kcSanitize(msg("omniaAcceptTermsHtml"))?no_esc}</label>
                    </div>
                    <#if messagesPerField.existsError('termsAccepted')>
                        <p id="input-error-terms-accepted" class="omnia-field-error" aria-live="polite">${messagesPerField.get('termsAccepted')}</p>
                    </#if>
                </div>
            </#if>

            <@omnia.registrationCaptcha />

            <div id="kc-form-buttons" class="${properties.kcFormGroupClass}">
                <button class="${properties.kcButtonPrimaryClass} ${properties.kcButtonBlockClass}" type="submit" id="kc-register"
                        data-omnia-wait="${msg('omniaVerifying')}">${msg("doRegister")}</button>
                <#if !passwordRequired??>
                    <p class="omnia-hint omnia-hint--after-button">${msg("omniaRegisterEmailNote")}</p>
                </#if>
            </div>
        </form>

        <p class="omnia-switch">${msg("omniaHaveAccount")} <a href="${url.loginUrl}">${msg("omniaSignInLink")}</a></p>

        <#-- Stock keycloak.v2 adds this even without password fields, which throws a script error. -->
        <#if passwordRequired??>
            <@validator.templates/>
            <@validator.script field="password"/>
        </#if>
    </#if>
</@layout.registrationLayout>
