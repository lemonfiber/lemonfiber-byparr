#!/usr/bin/env bash
# Starts the image on a network with no way out, whose resolver answers every name with one
# server and writes each down, and holds it to what it promises: nothing asked for while it
# starts and reports healthy, and while its browser holds a page open for a minute, no name
# but that page's and the ones left on.
# Usage: tests/quiet.sh <image>
set -euo pipefail

image=$1
run=lfbyparr-$$
net=$run-net
names=$run-names
byparr=$run-byparr
tools=alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
page=page.test
held=60
# What the browser still asks for by itself, each kept for the reason README.md gives. The
# last three are the Widevine module's, which only the amd64 browser asks for.
left_on='
firefox.settings.services.mozilla.com
firefox-settings.mozilla-backup.org
firefox-settings-attachments.cdn.mozilla.net
content-signature-2.cdn.mozilla.net
safebrowsing.googleapis.com
aus5.mozilla.org
aus5.mozilla-backup.org
ciscobinary.openh264.org
push.services.mozilla.com
firefox-portal-detection.com
example.org
cloudflare-dns.com
ipv4only.arpa
update.googleapis.com
edgedl.me.gvt1.com
www.google.com'
failed=0

cleanup() {
    docker rm -fv "$names" "$byparr" >/dev/null 2>&1 || true
    docker network rm "$net" >/dev/null 2>&1 || true
}
trap cleanup EXIT

pass() { echo "ok: $*"; }
fail() { echo "FAILED: $*"; failed=1; }
check() {
    local what=$1
    shift
    if "$@"; then pass "$what"; else fail "$what"; fi
}

asked() {
    docker logs "$names" 2>&1 | sed -n 's/.*query\[[A-Z0-9]*\] \([^ ]*\) from .*/\1/p' | sort -u
}

healthy() {
    for _ in $(seq 1 90); do
        [[ "$(docker inspect -f '{{.State.Health.Status}}' "$byparr")" == healthy ]] && return 0
        sleep 2
    done
    return 1
}

nothing_asked() { [[ -z "$(asked)" ]]; }

page_loaded() { [[ "$answer" == *'"status":200'* && "$answer" == *'held open'* ]]; }

page_asked() { asked | grep -x "$page" >/dev/null; }

unexpected() { asked | grep -vxF -e "$page$left_on" || true; }

nothing_unexpected() { [[ -z "$(unexpected)" ]]; }

docker network create --internal "$net" >/dev/null
docker run -d --name "$names" "$tools" sleep 3600 >/dev/null
docker exec "$names" apk add -q dnsmasq busybox-extras
docker network connect "$net" "$names"
address=$(docker inspect -f "{{(index .NetworkSettings.Networks \"$net\").IPAddress}}" "$names")
docker exec "$names" sh -c '
    mkdir -p /www/cgi-bin
    echo "<!doctype html><p>held open</p><script>onload = () => fetch(\"/cgi-bin/never\")</script>" > /www/index.html
    printf "#!/bin/sh\nsleep 3600\n" > /www/cgi-bin/never
    chmod +x /www/cgi-bin/never
    httpd -p 80 -h /www'
docker exec -d "$names" sh -c "dnsmasq -k -q --log-facility=- --no-resolv --no-hosts --address=/#/$address >/proc/1/fd/1 2>&1"

docker run -d --name "$byparr" --network "$net" --dns "$address" \
    --cap-drop ALL --security-opt no-new-privileges:true \
    -e BROWSER_TIMEZONE=Europe/Amsterdam -e BROWSER_LOCALE=en-US \
    -e STEALTHFOX_GEOIP_MMDB=/nonexistent/geoip.mmdb "$image" >/dev/null

check "healthy with no way out" healthy
check "nothing asked for while it started" nothing_asked

answer=$(docker exec "$byparr" curl -s -m $((held + 60)) -H 'Content-Type: application/json' \
    -d "{\"cmd\":\"request.get\",\"url\":\"http://$page/\",\"maxTimeout\":${held}000}" \
    http://127.0.0.1:8191/v1) || true
check "the browser loads the page it is handed" page_loaded
check "the resolver writes down what the browser asks for" page_asked
check "nothing asked for beside the page and what is left on" nothing_unexpected
[[ -z "$(unexpected)" ]] || echo "not expected: $(unexpected | tr '\n' ' ')"

echo "asked for:"
asked
exit "$failed"
