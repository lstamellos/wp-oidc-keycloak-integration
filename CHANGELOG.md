# Changelog

## 0.6.42 — 2026-12-12

- Keycloak login theme omniatv-v2: the "one account" line no longer mentions Cloud. It now reads "Ένας λογαριασμός για τον ιστότοπο, την κοινότητα και τα βίντεο του OmniaTV." (and the English equivalent), with each of those three words linking to the website, community and video sites. `scripts/validate.sh` allows the public video URL on that one message line only. The username hint on the register page now reads "Εμφανίζεται στα σχόλιά σας και αλλού. Δεν αλλάζει αργότερα." (English: "Shown in your comments and elsewhere. It cannot be changed later.").

## 0.6.41 — 2026-12-11

- Fix the WooCommerce email-verification sync on WooCommerce 11.3.0+. `EmailVerificationService::mark_verified()` now requires the proven email as its second argument and skips verification without it, so since 11.3.0 no Keycloak user was marked verified. Customers were asked on My Account > Orders to confirm their email with a WordPress password they do not have. The sync now passes the account email, so the standard verified event also links past guest orders.

## 0.6.40 — 2026-12-08

- Links to services with per-user access. Services are registered with the `wp_oidc_keycloak_services` filter (claim, optional required value, label, URL); each sign-in records network-wide which of them the account's claims grant, and the `wp_oidc_keycloak_user_service_links` filter returns the current user's links. Nothing changes until a service is registered.

## 0.6.39 — 2026-12-08

- Simplify the WooCommerce account form: the disabled email field and the long explanations are replaced by one line with the sign-in email and the password-change button.
- Drop "edit your password" from the WooCommerce My Account dashboard text (English and Greek), since passwords are changed in Keycloak.

## 0.6.38 — 2026-12-04

- Recognise `wp-login.php` on Multisite subdirectory sites (`/<site>/wp-login.php`) as the login surface. The path was compared with `/wp-login.php` only (and `$pagenow` with a misspelt value), so on those sites direct-login redirection never ran, native credential POSTs were not rejected early, and with 0.6.37's lazy login URLs the sign-in link showed the WordPress login form instead of Keycloak.

## 0.6.37 — 2026-12-04

- Lazy login URLs (`WP_OIDC_KEYCLOAK_LAZY_LOGIN_URLS`, enabled unless defined as false, active only with `WP_OIDC_KEYCLOAK_REDIRECT_DIRECT_LOGIN`): `wp_login_url()` returns the local `wp-login.php?redirect_to=…` dispatcher instead of a Keycloak authorization URL. Pages that show a sign-in link no longer create OIDC state while rendering, so page caches cannot serve one visitor's authorization request to others. Themes no longer need their own lazy sign-in endpoint.
- The default WooCommerce destinations (cart, My Account) are kept by putting them in the dispatcher's `redirect_to`.
- Logins started from the dispatcher return to the front end with a one-time `wp_oidc_auth_return` marker. That page is sent with no-cache headers and `DONOTCACHEPAGE`, and the marker is removed from the visible URL. The previous child theme's `_omniatv_auth_return` marker is handled the same way.
- The dispatcher's redirect to Keycloak is sent with no-cache headers.

## 0.6.36 — 2026-12-04

- Append the OIDC `ui_locales` parameter (`el` or `en`, from the WordPress locale) to Keycloak authorization URLs through the `openid-connect-generic-auth-url` filter, so English pages open the Keycloak login in English. Keycloak ignores `kc_locale` on the first authorization request. An existing `ui_locales` value is kept.

## 0.6.35 — 2026-12-04

- Fix the self-updater failing with "Release extraction failed: could not access filesystem" under WP-Cron and WP-CLI: `unzip_file()` needs the global `$wp_filesystem`, which those contexts never initialise, so no release since the updater was introduced could install unattended.
- Extract release archives with `ZipArchive` (rejecting absolute and `..` entry paths), falling back to an initialised `WP_Filesystem` + `unzip_file()` only when `ZipArchive` is unavailable.
- Because the faulty updater cannot install its own fix, deployments still on 0.6.34 or earlier need this release installed once manually (e.g. with `scripts/install.sh`).

## 0.6.34 — 2026-12-04

- Propagate a Keycloak "Remember me" login to WordPress: OpenID Connect Generic otherwise always issues a browser-session auth cookie with a 2-day session, forcing frequent re-login even while the Keycloak session is alive.
- Classify "Remember me" logins from the token response's `refresh_expires_in` and extend the auth cookie to `WP_OIDC_KEYCLOAK_REMEMBER_ME_DAYS` (default 365) only for those OIDC logins; native and ordinary OIDC logins are unchanged.
- Enabled by default via `WP_OIDC_KEYCLOAK_HONOR_REMEMBER_ME` (define as false to disable) and only active when upstream token refresh is enabled.

## 0.6.33 — 2026-08-29

- Add opt-in `WP_OIDC_KEYCLOAK_BLOCK_XMLRPC_AUTHENTICATION` enforcement through WordPress core's `xmlrpc_enabled` filter, disabling authenticated XML-RPC methods without removing the endpoint.
- Reject ordinary credential-bearing native `POST /wp-login.php` requests at `login_init` priority `-100`, before the WordPress/Wordfence password-authentication pipeline, while retaining the existing terminal `authenticate` blocker as defense in depth.
- Keep XML-RPC hardening disabled by default for generic deployments that intentionally depend on authenticated XML-RPC.

## 0.6.32 — 2026-08-13

- Re-audit the complete `0.6.29` → generic namespace migration as a compatibility migration rather than a textual rename.
- Add generic-first fallback for the five pre-generic authentication feature constants and the two updater configuration constants.
- Preserve existing `_omniatv_keycloak_*` user/order state through generic-first legacy-fallback reads, synchronized migration-window writes and dual-key deletion.
- Accept pre-generic account-action and contribution/account-link query parameters so links generated before the upgrade remain valid.
- Invoke the legacy checkout-registration filter before the canonical generic filter.
- Add a delayed `OmniaTV_Keycloak_Integration` class alias, legacy WP-CLI updater alias, old cron/lock handling, preserved machine-readable WP error codes, dual theme CSS classes, legacy DOM IDs and a legacy style-handle alias.
- Make the bootstrap installer fail closed on dependency/configuration problems, back up the full relevant MU-plugin state, switch legacy → generic files under maintenance mode, verify the live runtime and roll back on failure.
- Make the updater enforce `release.json` WordPress/PHP/OIDC requirements before file replacement and fix rollback for files newly created during a failed update.
- Make release checksum files portable by recording the release asset basename instead of the builder's absolute filesystem path.
- Strengthen validation so deployment-specific hosts/paths remain forbidden while only an explicit whitelist of migration aliases is allowed.

## 0.6.31 — 2026-08-12

- Rename runtime files, classes, hooks, options, CSS identifiers and WP-CLI command to the generic `wp-oidc-keycloak` namespace.
- Remove deployment-specific hostnames, identity-provider URIs, Unix home paths, users and filesystem ownership assumptions.
- Replace the hard-coded provisioner configuration path with `WP_OIDC_KEYCLOAK_PROVISIONER_CONFIG_PATH` (constant or environment variable).
- Generalize user-facing account and authentication wording while retaining **OmniaTV** only as the project author attribution.
- Declare `daggerhart-openid-connect-generic` with the WordPress `Requires Plugins` header.
- Add a runtime dependency guard for **OpenID Connect Generic Client >= 3.11.3**.
- Make the bootstrap installer verify that the OIDC dependency is installed, active and sufficiently recent.
- Add validation that rejects deployment-specific references from runtime/source files.
- Retain the dedicated GitHub Release MU updater with SHA-256 verification, atomic deployment and rollback.

## 0.6.29 — 2026-08-12

- Source release used as the verified account-authority baseline before repository generalization.
