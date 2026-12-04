# omniatv-v2 Keycloak login theme

Login theme for the OmniaTV realm, built for Keycloak 26.7 with `keycloak.v2` (PatternFly 5) as parent.

- One card in the middle of the page, OmniaTV top bar with the logo and an ΕΛ/EN switch, footer with terms, privacy and contact links.
- Light and dark versions that follow the device setting (`darkMode=true`).
- Turnstile in "interaction-only" mode: it appears only when Cloudflare needs a check. The submit button waits for the token instead of failing, and shows a clear message if the check fails.
- Pages: `login.ftl`, `register.ftl`, `login-reset-password.ftl`, `error.ftl`. Every other page (OTP, update password, verify email, passkeys) is the stock `keycloak.v2` page with the OmniaTV layout and colours.
- Greek and English texts in `login/messages/`. The `omniaContinue_<clientId>` keys name the app the visitor returns to.

## Not in this repository

The Cera GR fonts (commercial) and the OmniaTV logo are not committed. `install-omniatv-v2.sh install` copies them on the server from the current theme (`omniatv-theme-dev`). Without the fonts the page falls back to the system font.

## Install

On the Keycloak server, from a checkout of this repository:

```sh
sudo ./keycloak-theme/install-omniatv-v2.sh install       # copy theme + assets, restart Keycloak
sudo ./keycloak-theme/install-omniatv-v2.sh test-client   # only account-console uses the theme
# try <keycloak>/realms/omniatv/account in a private window
sudo ./keycloak-theme/install-omniatv-v2.sh promote       # whole realm
sudo ./keycloak-theme/install-omniatv-v2.sh rollback      # back to omniatv-theme-dev
```

`install` backs up an existing `omniatv-v2` folder to `/root/keycloak-theme-backups/` and restarts Keycloak, because production caches themes. The other commands use `kcadm.sh` and ask for the master realm admin password; they do not restart anything. Settings such as `KC_HOME`, `KC_ADMIN_URL` and `KC_PUBLIC_URL` are listed at the top of the script.

`kcadm` cannot sign in to an admin account that requires OTP. In that case, or without `kcadm`, make the same switch in the admin console: Clients → account-console → Settings → Login settings → Login theme.

## Local preview

```sh
bin/kc.sh start-dev --http-port=8180 --spi-theme--cache-themes=false --spi-theme--cache-templates=false
```

with `themes/omniatv-v2` linked to this folder and the realm or a client set to `omniatv-v2`.

## WordPress language

The MU-plugin adds `ui_locales=el|en` to the authorization URL, so English WordPress pages open the login page in English.
