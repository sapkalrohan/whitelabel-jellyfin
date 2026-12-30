#!/bin/sh
# Puts your own name, icons and menu links into Jellyfin's web client.
#
# The web client lives inside the Docker image, so every update and every recreated container starts with the
# original again. Compose runs this script after each start (post_start), so nobody has to think of it.
#
# Settings (environment):
#   BRAND        the name to show, for example: My Movies
#   MENU_LINKS   links for the side menu, one per line: Name | https://address | icon
#                Icons are Material Icons names. Without one it is "link".
#   ICONS, WEB   folder with the icons, folder of the web client (the defaults fit the official image)
#
# It only changes plain html, json, png and ico files, never programs or script bundles. A file that isn't there
# is skipped, so a new Jellyfin version can lose a logo here, but it can't stop the container from starting.
set -u

WEB=${WEB:-/jellyfin/jellyfin-web}
ICONS=${ICONS:-/branding/icons}
IDX=$WEB/index.html

log() { echo "branding: $*"; }

[ -n "${BRAND:-}" ] || { log "BRAND isn't set, nothing to do"; exit 0; }
[ -f "$IDX" ] || { log "no web client in $WEB, nothing to do"; exit 0; }

html() { printf %s "$1" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g'; }
json() { printf %s "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }
safe() { printf %s "$1" | sed 's/[&|\\]/\\&/g'; }      # for the right side of sed's s|…|…|
trim() { printf %s "$1" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'; }

NAME_HTML=$(html "$BRAND")
NAME_JSON=$(json "$BRAND")

if grep -qF "<title>$NAME_HTML</title>" "$IDX"; then   # restarted, not recreated
    log "already done"
    exit 0
fi

# ---- icons ----
n=0
put() {  # source, then every name it replaces. A name with a * only counts if such a file exists.
    src=$ICONS/$1; shift
    [ -f "$src" ] || { log "no $src, skipped"; return; }
    for t in "$@"; do
        case $t in
            *'*'*) for f in "$WEB"/$t; do [ -f "$f" ] && cp -f "$src" "$f" && n=$((n+1)); done ;;
            *) cp -f "$src" "$WEB/$t" && n=$((n+1)) ;;
        esac
    done
}
# Some names carry a code that can change with a new version (favicon.bc8d51….ico). The * finds them.
H='[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]*'
mkdir -p "$WEB/favicons"
put favicon.ico                favicon.ico "favicon.$H.ico"
put favicon-32x32.png          favicon.png "notificationicon.$H.png"
# touchicon.png isn't in the official image. custom.css shows it next to the name.
put apple-touch-icon.png       touchicon.png favicons/touchicon.png "touchicon.$H.png"
put touchicon72.png            touchicon72.png favicons/touchicon72.png
put touchicon114.png           touchicon114.png favicons/touchicon114.png
put touchicon144.png           touchicon144.png favicons/touchicon144.png "touchicon144.$H.png"
put android-chrome-512x512.png touchicon512.png favicons/touchicon512.png "banner-light.$H.png" "banner-dark.$H.png" "icon-transparent.$H.png"

# ---- name of the app people install from the browser ----
if [ -f "$WEB/manifest.json" ]; then
    s=$(safe "$NAME_JSON")
    sed -i -e "s|\"name\": *\"Jellyfin\"|\"name\": \"$s\"|" -e "s|\"short_name\": *\"Jellyfin\"|\"short_name\": \"$s\"|" \
        -e "s|\"description\": *\"The Free Software Media System\"|\"description\": \"$s\"|" "$WEB/manifest.json"
fi

# ---- side menu ----
# Only an empty menuLinks is filled, so links you put there yourself stay.
links=$(printf '%s\n' "${MENU_LINKS:-}" | while IFS='|' read -r name url icon; do
    name=$(trim "$name"); url=$(trim "$url"); icon=$(trim "$icon")
    [ -n "$name" ] && [ -n "$url" ] || continue
    printf '{"name":"%s","url":"%s","icon":"%s"},' "$(json "$name")" "$(json "$url")" "$(json "${icon:-link}")"
done)
if [ -n "$links" ] && [ -f "$WEB/config.json" ]; then
    sed -i "s|\"menuLinks\"[[:space:]]*:[[:space:]]*\[[[:space:]]*\]|\"menuLinks\": [$(safe "${links%,}")]|" "$WEB/config.json"
fi

# ---- the page itself, last: its title is the sign that everything above is done ----
# Jellyfin sends config.json without a word about caching, so browsers keep the old menu for hours or days, and
# what the page asks for doesn't change that. index.html is always fetched fresh, so from here the page asks for
# config.json under a new address every time. New menu links show up on the next load, without clearing anything.
FRESH='<script>(function(o){XMLHttpRequest.prototype.open=function(m,u){if(u==="config.json")arguments[1]=u+"?v="+Date.now();return o.apply(this,arguments)}})(XMLHttpRequest.prototype.open)</script>'
grep -qF 'u==="config.json"' "$IDX" || sed -i "s|</head>|$FRESH</head>|" "$IDX"
s=$(safe "$NAME_HTML")
sed -i -e "s|href=\"manifest\.json[^\"]*\"|href=\"manifest.json?v=$(date +%s)\"|" \
    -e "s|name=\"application-name\" content=\"[^\"]*\"|name=\"application-name\" content=\"$s\"|" \
    -e "s|<title>[^<]*</title>|<title>$s</title>|" "$IDX"

log "done: \"$BRAND\", $n icons"
exit 0
