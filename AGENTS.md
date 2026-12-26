# AGENTS.md — lemonfiber-byparr

> **Start at the roadmap and board on [lemonfiber.app](https://lemonfiber.app),
> rendered from the report of where every unreleased version stands. Then the
> rules** every repository shares:
> [working in the repositories](https://github.com/lemonfiber/spec/blob/main/50-governance/working-in-the-repositories.md)
> and [the rules for agents](https://github.com/lemonfiber/spec/blob/main/50-governance/ai-contributors.md).
> This file holds only what is true of this repository.

## What this repo is

The image of the offered challenge solver: `ghcr.io/lemonfiber/byparr`, which
`lemonfiber-plugins/byparr` runs as its upstream (`OPS-R93`). See the spec:
[`30-repos/lemonfiber-byparr.md`](https://github.com/lemonfiber/spec/blob/main/30-repos/lemonfiber-byparr.md).

## The rules you cannot break

- **The browser's launches are never counted.** `quiet.patch` starts the browser with
  `invisible_firefox.usage_ping.enabled` false, in the one place Byparr starts it. Nothing
  here turns it on again.
- **`quiet.sh` fails the build, and is never loosened to pass it.** It composes the
  preferences Byparr itself would start its browser with and holds each to the patch, and
  holds the browser's own files to the switches and the addresses of its maker they had.
  Where a Byparr bump fails it, read what the browser does now before changing a number.
- **A page must not be able to tell.** Byparr passes a challenge by looking like a Firefox a
  person uses. Turn off only what no page can see, prove it by comparing what a page reads
  with the same seed before and after, and solve a real challenge with the built image.
  README.md names what stays on, and why.
- **The patch is applied with `git apply` in a build stage.** A Byparr bump whose code the
  patch no longer fits fails the build: refresh the patch against the new release's file.
  The final image takes only the file the patch names from that stage.
- **`tests/quiet.sh` holds the two tables in README.md.** A change to what is turned off or
  left on changes both; run it with `bash tests/quiet.sh <image>` after `docker build`.
- **No house's address in a file or a log.** Write `203.0.113.7` where one is needed.
- **GPL-3.0, as Byparr.** The patch is a modification of Byparr, so this repository and the
  image are under Byparr's licence. `NOTICE.md` names the file the patch changes and the date
  it was changed, and goes into the image beside Byparr's `LICENSE`: change it with the patch.
- **Every base image is pinned by tag and digest** (ADR-0025). The last `FROM` is Byparr's,
  and its tag is the `built_on.release` `lemonfiber-plugins/byparr`'s manifest declares.
- **The manifest is `lemonfiber-plugins/byparr`'s.** Its posture, its recordings and its adapter
  live there, and a change here is proved against that manifest's `main`.
