#!/bin/sh
# Fails where the browser Byparr starts would ask again for what quiet.patch turns off:
# where Byparr starts it in another place, where the preferences it is started with leave
# a switch on, or where the browser has no such switch or counts its launches another way.
# Usage: quiet.sh <Byparr's directory> <the browser's cache>
set -eu
cd "$1"
.venv/bin/python - "$2" <<'PY'
import asyncio
import pathlib
import sys

from src import utils

COUNTED = "invisible_firefox.usage_ping.enabled"

# The new tab page gives some of its preferences their defaults in a table of its own.
NEW_TAB = "browser.newtabpage.activity-stream."


class Stopped(Exception):
    """Raised where a browser would have been started."""


class Composed(utils.InvisiblePlaywright):
    """The session Byparr starts, stopped once its preferences are composed."""

    async def __aenter__(self):
        composed.update(self._build_prefs())
        raise Stopped


async def answered():
    return utils.BrowserGeo("UTC", "en-US")


async def warmed():
    return None


def fail(why):
    sys.exit(f"quiet.sh: {why}")


def once(what, times, held, text):
    found = held.count(text.encode())
    if found != times:
        fail(f"{what} is there {found} times, not {times}")


byparr = b"".join(path.read_bytes() for path in [pathlib.Path("main.py"), *pathlib.Path("src").rglob("*.py")])
once("a start of Byparr's browser", 1, byparr, "InvisiblePlaywright(")

composed = {}
utils.InvisiblePlaywright, utils.get_browser_geo, utils.warm_up = Composed, answered, warmed
try:
    asyncio.run(anext(utils.get_browser(None, None, None)))
except Stopped:
    pass
if composed.get(COUNTED) is not False:
    fail("the browser is started with the count of its launches on")
for name, value in utils.ASKED_BY_ITSELF.items():
    if composed.get(name) != value:
        fail(f"the browser is started with {name} at {composed.get(name)!r}, not {value!r}")

browser = b"".join(path.read_bytes() for path in pathlib.Path(sys.argv[1]).rglob("omni.ja"))
for name in utils.ASKED_BY_ITSELF:
    default = f'pref("{name}", '
    if name.startswith(NEW_TAB) and default.encode() not in browser:
        default = f'\n    "{name.removeprefix(NEW_TAB)}",\n    {{\n'
    once(f"the browser's own {name}", 1, browser, default)
once("the browser's reading of the switch of its count", 1, browser, f'getBoolPref("{COUNTED}", true)')
once("the address of the browser's count", 2, browser, "/usage-counter/")
once("an address of the browser's maker", 2, browser, "github.com/feder-cr/")
PY
