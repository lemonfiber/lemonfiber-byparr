# Changes to Byparr in this image

This is Byparr 3.1.1 as its image `ghcr.io/thephaseless/byparr:3.1.1` ships it, modified by
lemonfiber on 2026-12-26 with `quiet.patch`:

- `src/utils.py`: the browser Byparr starts no longer asks GitHub for the file its maker counts
  launches by, reports to Mozilla, looks up the region and city it is in, or fetches Mozilla's
  studies, the new tab page's stories, advertisements, weather and picture, or the listings of
  its own add-ons.
- `src/utils.py`: Byparr no longer looks up the public address of the house where
  `BROWSER_TIMEZONE` and `BROWSER_LOCALE` are set and no proxy is.

The image's health check asks Byparr for the description of its API, where Byparr's own opens
google.com in its browser. The browser itself is not modified.

Byparr, and this modified version of it, is licensed under the GNU General Public License,
version 3: see `LICENSE` beside this file. Byparr's source is at
<https://github.com/ThePhaseless/Byparr>, and the Dockerfile and the patch this image is built
from are at <https://github.com/lemonfiber/lemonfiber-byparr>.
