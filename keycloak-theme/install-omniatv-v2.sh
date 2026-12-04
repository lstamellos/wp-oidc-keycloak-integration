#!/usr/bin/env bash
# Installs the omniatv-v2 Keycloak login theme and switches it on step by step.
#
#   sudo ./install-omniatv-v2.sh install          copy the theme, restart Keycloak
#   sudo ./install-omniatv-v2.sh test-client [id] use omniatv-v2 only for one client (default: account-console)
#   sudo ./install-omniatv-v2.sh status           show which login theme the realm and the test client use
#   sudo ./install-omniatv-v2.sh promote          use omniatv-v2 for the whole realm
#   sudo ./install-omniatv-v2.sh rollback         back to omniatv-theme-dev everywhere
#
# Settings (environment):
#   KC_HOME        Keycloak install dir            (default /opt/keycloak-26.7.2)
#   KC_SERVICE     systemd unit                    (default keycloak)
#   KC_PUBLIC_URL  public URL, used for the check  (default: hostname= from conf/keycloak.conf)
#   KC_ADMIN_URL   URL kcadm talks to              (default http://127.0.0.1:8180)
#   KC_ADMIN_USER  master realm admin user         (asked if empty; password is always asked)
#   KC_REALM       realm                           (default omniatv)
#   OLD_THEME      current theme, source of fonts/logo and rollback target (default omniatv-theme-dev)
#
# The fonts (Cera GR) and the logo are not in this public repository. They are
# copied from the current theme on the server.
set -euo pipefail

THEME=omniatv-v2
SRC="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/$THEME"
KC_HOME="${KC_HOME:-/opt/keycloak-26.7.2}"
KC_SERVICE="${KC_SERVICE:-keycloak}"
KC_PUBLIC_URL="${KC_PUBLIC_URL:-}"
KC_ADMIN_URL="${KC_ADMIN_URL:-http://127.0.0.1:8180}"
KC_ADMIN_USER="${KC_ADMIN_USER:-}"
KC_REALM="${KC_REALM:-omniatv}"
OLD_THEME="${OLD_THEME:-omniatv-theme-dev}"
THEMES="$KC_HOME/themes"
DEST="$THEMES/$THEME"
OLD="$THEMES/$OLD_THEME"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${BACKUP_DIR:-/root/keycloak-theme-backups}"
KCADM_CONFIG=''

say()  { printf '\n==> %s\n' "$*"; }
die()  { printf '\nERROR: %s\n' "$*" >&2; exit 1; }
cleanup() { [ -n "$KCADM_CONFIG" ] && rm -f "$KCADM_CONFIG"; return 0; }
trap cleanup EXIT

need_root() { [ "$(id -u)" -eq 0 ] || die "run with sudo"; }

public_url() {
    if [ -z "$KC_PUBLIC_URL" ] && [ -f "$KC_HOME/conf/keycloak.conf" ]; then
        KC_PUBLIC_URL="$(sed -n 's/^[[:space:]]*hostname[[:space:]]*=[[:space:]]*//p' "$KC_HOME/conf/keycloak.conf" | tail -n1)"
        case "$KC_PUBLIC_URL" in ''|http://*|https://*) ;; *) KC_PUBLIC_URL="https://$KC_PUBLIC_URL" ;; esac
    fi
    [ -n "$KC_PUBLIC_URL" ] || die "set KC_PUBLIC_URL=https://<keycloak host>"
    KC_PUBLIC_URL="${KC_PUBLIC_URL%/}"
}

confirm() {
    local answer
    read -r -p "$1 [y/N] " answer
    [[ "$answer" =~ ^[YyΝν] ]] || die "stopped, nothing more was changed"
}

find_asset() { # name pattern → first match inside the old theme
    find "$OLD" -type f -iname "$1" 2>/dev/null | sort | head -n1
}

wait_for_keycloak() {
    public_url
    local url="$KC_PUBLIC_URL/realms/$KC_REALM/.well-known/openid-configuration" i
    for i in $(seq 1 90); do
        if curl -fsS -o /dev/null --max-time 5 "$url"; then
            echo "Keycloak answers again after ~$((i * 2))s"
            return 0
        fi
        sleep 2
    done
    die "Keycloak did not answer within 3 minutes. Check: journalctl -u $KC_SERVICE -n 100"
}

# ---------------------------------------------------------------- install
cmd_install() {
    need_root
    [ -f "$SRC/login/theme.properties" ] || die "theme sources not found at $SRC"
    [ -d "$THEMES" ] || die "no $THEMES (set KC_HOME)"
    [ -d "$OLD" ] || die "no $OLD (set OLD_THEME)"

    local regular black logo favicon owner
    regular="$(find_asset 'CeraGR-Regular.otf')"
    black="$(find_asset 'CeraGR-Black.otf')"
    logo="${OMNIA_LOGO:-$(find_asset 'logo.svg')}"
    [ -n "$logo" ] || logo="$(find_asset 'omniainvert.svg')"
    favicon="$(find_asset 'favicon.ico')"
    [ -n "$logo" ] && [ -f "$logo" ] || die "logo not found in $OLD (set OMNIA_LOGO=/path/to/logo.svg)"
    [ -n "$regular" ] && [ -n "$black" ] || echo "WARNING: Cera GR fonts not found in $OLD, the page will use the system font"
    owner="$(stat -c '%U:%G' "$OLD")"

    echo "Theme source : $SRC"
    echo "Destination  : $DEST (owner $owner)"
    echo "Logo         : $logo"
    echo "Fonts        : ${regular:-none} ${black:-}"
    echo "Favicon      : ${favicon:-none}"
    echo "Keycloak ($KC_SERVICE) will restart. Logins pause for up to a minute; signed-in users stay signed in."
    confirm "Continue?"

    mkdir -p "$BACKUP_DIR"
    if [ -d "$DEST" ]; then
        say "Backing up the existing $THEME"
        tar -C "$THEMES" -czf "$BACKUP_DIR/$THEME-$STAMP.tar.gz" "$THEME"
        echo "Backup: $BACKUP_DIR/$THEME-$STAMP.tar.gz"
    fi

    say "Copying the theme"
    local tmp="$THEMES/.$THEME.new-$STAMP"
    rm -rf "$tmp"
    cp -a "$SRC" "$tmp"
    find "$tmp" -name '.gitignore' -delete
    find "$tmp" -name 'README.md' -delete
    mkdir -p "$tmp/login/resources/fonts" "$tmp/login/resources/img"
    install -m 0644 "$logo" "$tmp/login/resources/img/omniatv-logo.svg"
    [ -n "$favicon" ] && install -m 0644 "$favicon" "$tmp/login/resources/img/favicon.ico"
    [ -n "$regular" ] && install -m 0644 "$regular" "$tmp/login/resources/fonts/CeraGR-Regular.otf"
    [ -n "$black" ] && install -m 0644 "$black" "$tmp/login/resources/fonts/CeraGR-Black.otf"
    chown -R "$owner" "$tmp"
    find "$tmp" -type d -exec chmod 0755 {} +
    find "$tmp" -type f -exec chmod 0644 {} +
    rm -rf "$DEST"
    mv "$tmp" "$DEST"

    say "Restarting Keycloak (themes are cached)"
    systemctl restart "$KC_SERVICE"
    wait_for_keycloak

    say "Done. Nothing uses $THEME yet. Next: sudo $0 test-client"
}

# ---------------------------------------------------------------- kcadm
kcadm_login() {
    local kcadm="$KC_HOME/bin/kcadm.sh"
    [ -x "$kcadm" ] || die "no $kcadm"
    [ -n "$KC_ADMIN_USER" ] || read -r -p "Keycloak admin user (master realm): " KC_ADMIN_USER
    KCADM_CONFIG="$(mktemp)"
    say "Signing in to $KC_ADMIN_URL as $KC_ADMIN_USER (the password is asked by kcadm)"
    if ! "$kcadm" config credentials --config "$KCADM_CONFIG" --server "$KC_ADMIN_URL" \
            --realm master --user "$KC_ADMIN_USER"; then
        die "kcadm sign-in failed (an admin with OTP cannot use kcadm). Try KC_ADMIN_URL=... or do the step in the admin console (see README)."
    fi
}

kc() { "$KC_HOME/bin/kcadm.sh" "$@" --config "$KCADM_CONFIG"; }

client_uuid() {
    local id
    id="$(kc get clients -r "$KC_REALM" -q "clientId=$1" --fields id --format csv --noquotes)"
    [ -n "$id" ] || die "client $1 not found in realm $KC_REALM"
    printf '%s' "$id"
}

client_theme() { # clientId → login_theme attribute or empty
    kc get "clients/$(client_uuid "$1")" -r "$KC_REALM" \
        | sed -n 's/.*"login_theme" *: *"\([^"]*\)".*/\1/p'
}

set_client_theme() { # clientId value
    kc update "clients/$(client_uuid "$1")" -r "$KC_REALM" -s "attributes.login_theme=$2"
}

realm_theme() {
    kc get "realms/$KC_REALM" --fields loginTheme | sed -n 's/.*"loginTheme" *: *"\([^"]*\)".*/\1/p'
}

require_installed() {
    [ -f "$DEST/login/theme.properties" ] || die "$THEME is not installed yet. Run: sudo $0 install"
}

# ---------------------------------------------------------------- commands
cmd_test_client() {
    need_root; require_installed
    local client="${1:-account-console}"
    kcadm_login
    set_client_theme "$client" "$THEME"
    say "Client $client now uses $THEME (realm still uses $(realm_theme))."
    if [ "$client" = account-console ]; then
        public_url
        echo "Try it in a private window: $KC_PUBLIC_URL/realms/$KC_REALM/account"
    fi
    echo "Undo: sudo $0 rollback"
}

cmd_status() {
    need_root
    kcadm_login
    echo "Realm $KC_REALM loginTheme: $(realm_theme)"
    local c
    for c in account-console omniatv-wordpress omniatv-peertube nextcloud; do
        echo "Client $c login_theme: $(client_theme "$c" 2>/dev/null || true)"
    done
}

cmd_promote() {
    need_root; require_installed
    kcadm_login
    echo "Realm $KC_REALM now uses $(realm_theme). Every login page (WordPress, PeerTube, Nextcloud, Discourse) will switch to $THEME."
    confirm "Switch the whole realm?"
    kc update "realms/$KC_REALM" -s "loginTheme=$THEME"
    set_client_theme account-console ''
    say "Realm $KC_REALM uses $THEME. Undo: sudo $0 rollback"
}

cmd_rollback() {
    need_root
    kcadm_login
    kc update "realms/$KC_REALM" -s "loginTheme=$OLD_THEME"
    local c
    for c in account-console "$@"; do
        set_client_theme "$c" ''
    done
    say "Realm and test client use $OLD_THEME again. The $THEME files stay in $DEST and are unused."
}

case "${1:-}" in
    install)     cmd_install ;;
    test-client) shift; cmd_test_client "$@" ;;
    status)      cmd_status ;;
    promote)     cmd_promote ;;
    rollback)    shift; cmd_rollback "$@" ;;
    *) sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
