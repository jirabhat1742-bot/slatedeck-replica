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

The demo supports moving the desktop pointer with mouse, touch, or arrow keys;
adding, dragging, maximizing, minimizing, restoring, and closing windows; and
adjusting simulated display scale, refresh rate, and connection state.
