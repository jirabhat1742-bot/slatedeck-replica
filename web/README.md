# SlateDeck browser demo

This dependency-free web demo provides a simulated desktop and virtual trackpad.
It is a separate preview from the SwiftUI iOS app: it does not connect to an iPhone,
detect an external display, or send real HID input.

## Run locally

From the repository root, start a static server:

```sh
python3 -m http.server 8000 --directory web
```

Then open <http://localhost:8000> in a browser. Stop the server with `Ctrl+C`.

The demo supports moving and tapping at the desktop pointer with mouse, touch, or arrow keys;
adding, dragging, maximizing, minimizing, restoring, and closing windows; and
adjusting simulated display scale, refresh rate, and connection state.

## Open on iPhone without a Mac

The intended URL is
<https://jirabhat1742-bot.github.io/slatedeck-replica/>. It will serve the `web/`
directory only after a successful deployment. **One-time setup by a repository
owner is required before the workflow can deploy:**

1. Open the repository's [Pages settings](https://github.com/jirabhat1742-bot/slatedeck-replica/settings/pages).
2. Under **Build and deployment**, set **Source** to **GitHub Actions** and save.
3. Run **Actions → Deploy browser demo to GitHub Pages → Run workflow**, or push a
   change under `web/` to `main`.

The workflow deliberately does not try to create or enable the Pages site. The
`GITHUB_TOKEN` has no repository-administration permission, so attempting automatic
enablement fails with **“Resource not accessible by integration”**. If
**Configure GitHub Pages** reports **“Not Found”**, the one-time setup above has not
been completed (or Pages is unavailable for the repository's plan).

This repository is private, so public Pages hosting depends on the repository owner's
GitHub plan. If Pages is unavailable for a private repository, use a separate static
host for `web/` rather than making the entire source repository public.
