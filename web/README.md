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

GitHub Pages publishes only the `web/` directory at
<https://jirabhat1742-bot.github.io/slatedeck-replica/>. The `Deploy browser demo to
GitHub Pages` workflow enables Pages if needed and publishes on changes to `web/`
on `main`; it can also be started manually from the Actions tab.

This repository is private, so public Pages hosting depends on the repository owner's
GitHub plan. If automatic enablement fails, confirm that Pages is available for the
repository's plan and set **Settings → Pages → Build and deployment → Source** to
**GitHub Actions**. If Pages is unavailable for a private repository, use a separate
static host for `web/` rather than making the entire source repository public.
