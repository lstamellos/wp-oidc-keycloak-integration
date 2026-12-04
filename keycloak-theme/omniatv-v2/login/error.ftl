<#import "template.ftl" as layout>
<#--
  OmniaTV error page (omniatv-v2). Keeps the omniatv-theme-dev behaviour for
  the Nextcloud access-denied return URL and adds a clear way back.
-->
<@layout.registrationLayout displayMessage=false showContinueTo=false; section>
    <#if section = "header">
        ${kcSanitize(msg("errorTitle"))?no_esc}
    <#elseif section = "form">
        <div id="kc-error-message" class="omnia-error">
            <p class="omnia-lead">${kcSanitize(message.summary)?no_esc}</p>
            <#if traceId??>
                <p class="omnia-hint" id="traceId">${msg("traceIdSupportMessage", traceId)}</p>
            </#if>
            <#if skipLink??>
            <#else>
                <#if omniaNextcloudAccessDenied?? && omniaNextcloudAccessDenied
                    && omniaNextcloudAccessDeniedReturnUrl??
                    && omniaNextcloudAccessDeniedReturnUrl?has_content>
                    <a id="backToApplication" class="${properties.kcButtonPrimaryClass} ${properties.kcButtonBlockClass}"
                       href="${omniaNextcloudAccessDeniedReturnUrl}">${msg("omniaBackToOmniaTV")}</a>
                <#elseif client?? && client.baseUrl?has_content>
                    <a id="backToApplication" class="${properties.kcButtonPrimaryClass} ${properties.kcButtonBlockClass}"
                       href="${client.baseUrl}">${msg("backToApplication")}</a>
                <#else>
                    <a id="backToApplication" class="${properties.kcButtonPrimaryClass} ${properties.kcButtonBlockClass}"
                       href="${msg('omniaHomeUrl')}">${msg("omniaBackToOmniaTV")}</a>
                </#if>
            </#if>
        </div>
    </#if>
</@layout.registrationLayout>
