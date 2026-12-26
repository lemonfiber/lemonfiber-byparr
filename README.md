# lemonfiber-byparr

The image of the offered challenge solver in a [lemonfiber](https://github.com/lemonfiber/lemonfiber)
stack: Byparr, with its browser's launch counter off. The browser Byparr starts fetches a file
from GitHub at every launch, so that the browser's maker can count launches worldwide, and
Byparr has no setting for it. GitHub sees the house's address each time. Here that file is
never asked for, and neither are the other things the list below names.

This repository builds `ghcr.io/lemonfiber/byparr`. You do not run it yourself:
[`lemonfiber-plugins/byparr`](https://github.com/lemonfiber-plugins/byparr) runs it as the upstream its
adapter speaks lemonfiber's `indexer.proxy` contract for, and pins it by digest.

## What it no longer asks for

| Asked for | From | How it is off |
| --- | --- | --- |
| The file the browser's launches are counted by, at every launch | `github.com` | `invisible_firefox.usage_ping.enabled` |
| Firefox's technical and daily reports | `incoming.telemetry.mozilla.org` | The two preferences its settings page writes when a person unticks them |
| The region the browser is in, at every launch | `location.services.mozilla.com` | An empty lookup address |
| Mozilla's studies | `normandy.cdn.mozilla.net` | `app.normandy.enabled` |
| The new tab page's stories and advertisements | `ads.mozilla.org`, `merino.services.mozilla.com` and others | `browser.newtabpage.activity-stream.discoverystream.enabled` and `browser.topsites.contile.enabled` |
| The city the house is in, and its weather and a picture for the new tab page | `merino.services.mozilla.com` | `browser.newtabpage.activity-stream.showWeather`, and empty addresses for the city and the picture |
| The listings of the browser's own add-ons | `services.addons.mozilla.org` | `extensions.getAddons.cache.enabled` |
| The house's public address, when Byparr starts | `api.ipify.org`, `icanhazip.com` or `checkip.amazonaws.com` | Not looked up where `BROWSER_TIMEZONE` and `BROWSER_LOCALE` are set and no proxy is: nothing uses the answer |
| A page, by the image's health check | `google.com` | The health check asks Byparr for the description of its API |

## What it still asks for

Each of these keeps the browser safe on the pages it is sent to, or is something a page may
notice missing:

| Asked for | From | Why it stays |
| --- | --- | --- |
| Firefox's settings | `firefox.settings.services.mozilla.com` and the hosts beside it | They hold revoked certificates and the repairs Firefox makes to sites |
| The lists of dangerous sites | `safebrowsing.googleapis.com` | They protect the browser on the sites it opens |
| The H.264 codec | `aus5.mozilla.org`, `ciscobinary.openh264.org` | A page can ask which codecs a browser has |
| The Widevine module, amd64 only | `update.googleapis.com`, `edgedl.me.gvt1.com`, `www.google.com` | A page asking for protected playback (`requestMediaKeySystemAccess`) is told at once where it is off; Firefox has none for Linux on arm64 |
| A push connection | `push.services.mozilla.com` | A page can ask for a push subscription |
| Whether the network is up, and over what | `firefox-portal-detection.com`, `example.org`, `cloudflare-dns.com`, `ipv4only.arpa` | What a site sees of a connection without these checks is not measured |

Byparr also downloads a GeoIP database from GitHub when it starts, unless
`STEALTHFOX_GEOIP_MMDB` names a file, as `lemonfiber-plugins/byparr`'s manifest does.

## What is here

| Path | What it is |
| --- | --- |
| `Dockerfile` | The image, from Byparr's own pinned by tag and digest |
| `quiet.patch` | The change to Byparr's `src/utils.py`, applied with `git apply` in a build stage, so a Byparr whose code it no longer fits fails the build |
| `quiet.sh` | Run in the same stage: it composes the preferences Byparr starts its browser with, and fails the build where one is not as the patch sets it, or where the browser no longer has the switch or names another address of its maker |
| `tests/quiet.sh` | Starts the image on a network with no way out and holds it to the two tables above |
| `NOTICE.md` | What the image changes in Byparr, copied into the image beside Byparr's own licence |

## How it is published

Every commit on `main` that changes what the image is built from builds `linux/amd64`
and `linux/arm64` under one index, tagged `main-<commit>`, and moves `lemonfiber-plugins/byparr`'s pin
to it on a pull request there. The release train never tags this repository:
`lemonfiber-plugins/byparr`'s release pins the image its `main` holds. The specification has the
details: [`30-repos/lemonfiber-byparr.md`](https://github.com/lemonfiber/spec/blob/main/30-repos/lemonfiber-byparr.md).

## Contributing and security

Read the [contributing guide](https://github.com/lemonfiber/spec/blob/main/50-governance/contributing.md)
before opening a pull request. Report a vulnerability as the
[security policy](https://github.com/lemonfiber/.github/blob/main/SECURITY.md)
describes, not in a public issue.

## Licence

Byparr is under the [GNU General Public License, version 3](LICENSE), and so is this
repository and the image it builds: the patch is a modification of Byparr. A contribution
here ships under that licence.
