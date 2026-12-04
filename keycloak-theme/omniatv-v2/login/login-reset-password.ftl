<#import "template.ftl" as layout>
<#import "field.ftl" as field>
<#import "omnia.ftl" as omnia>
<#--
  OmniaTV "forgot password" page (omniatv-v2), based on keycloak.v2 26.7.2
  login-reset-password.ftl. Back link at the top, instructions above the field,
  Turnstile (set by omniatv-turnstile-reset-choose-user), one primary button.
-->
<@layout.registrationLayout displayInfo=false displayMessage=!messagesPerField.existsError('username') showContinueTo=false; section>
<!-- template: login-reset-password.ftl (omniatv-v2) -->
    <#if section = "header">
        ${msg("emailForgotTitle")}
    <#elseif section = "form">
        <p class="omnia-lead">
            <#if realm.duplicateEmailsAllowed>
                ${msg("emailInstructionUsername")}
            <#else>
                ${msg("emailInstruction")}
            </#if>
        </p>
        <form id="kc-reset-password-form" class="${properties.kcFormClass!}" action="${url.loginAction}" method="post"
              data-omnia-once data-omnia-turnstile-form>
            <#assign label>
                <#if !realm.loginWithEmailAllowed>${msg("username")}<#elseif !realm.registrationEmailAsUsername>${msg("usernameOrEmail")}<#else>${msg("email")}</#if>
            </#assign>
            <@field.input name="username" label=label value=auth.attemptedUsername!'' autofocus=true autocomplete="username" />

            <@omnia.turnstile />

            <div id="kc-form-buttons" class="${properties.kcFormGroupClass}">
                <button class="${properties.kcButtonPrimaryClass} ${properties.kcButtonBlockClass}" type="submit"
                        data-omnia-wait="${msg('omniaVerifying')}">${msg("omniaSendResetLink")}</button>
            </div>
        </form>
        <p class="omnia-switch"><a href="${url.loginUrl}">${msg("backToLogin")}</a></p>
    </#if>
</@layout.registrationLayout>
