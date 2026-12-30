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
directory only after a successful deployment. Before the first deployment, the
repository owner must enable Pages in **Settings → Pages → Build and deployment
→ Source → GitHub Actions**. The `Deploy browser demo to GitHub Pages` workflow
publishes on changes to `web/` on `main`; it can also be started manually from the
Actions tab.

This repository is private, so public Pages hosting depends on the repository owner's
GitHub plan. If the workflow stops at **Configure GitHub Pages**, check that Pages
is available for the plan and enabled with the source above. If Pages is unavailable
for a private repository, use a separate static host for `web/` rather than making
the entire source repository public.
