"use strict";

const surface = document.querySelector("#desktop-surface");
const content = document.querySelector("#desktop-content");
const windowLayer = document.querySelector("#window-layer");
const pointerElement = document.querySelector("#desktop-pointer");
const trackpad = document.querySelector("#trackpad");
const gestureLabel = document.querySelector("#gesture-label");
const scaleControl = document.querySelector("#scale-control");
const scaleValue = document.querySelector("#scale-value");
const fpsControl = document.querySelector("#fps-control");
const fpsReadout = document.querySelector("#fps-readout");
const connectionToggle = document.querySelector("#connection-toggle");
const connectionIndicator = document.querySelector("#connection-indicator");
const connectionLabel = document.querySelector("#connection-label");
const connectionDetail = document.querySelector("#connection-detail");
const hudStatusLabel = document.querySelector("#hud-status-label");
const disconnectOverlay = document.querySelector("#disconnect-overlay");
const dock = document.querySelector("#desktop-dock");
const windows = new Map();

let connected = true;
let scale = Number(scaleControl.value);
let zIndex = 0;
let nextWindowNumber = 1;
let nextWindowId = 1;
let pointerPosition = { x: 0, y: 0 };
let trackpadPointerId = null;
let lastTrackpadPoint = null;
let trackpadMoved = false;
let keyboardPointerHeld = false;
let touchScrollActive = false;

function logicalSize() {
  return {
    width: surface.clientWidth / scale,
    height: surface.clientHeight / scale
  };
}

function clamp(value, min, max) {
  return Math.max(min, Math.min(max, value));
}

function updateDesktopScale() {
  const width = surface.clientWidth;
  const height = surface.clientHeight;
  content.style.width = "100%";
  content.style.height = "100%";
  content.style.transform = `scale(${scale})`;
  scaleValue.value = `${Math.round(scale * 100)}%`;
  scaleValue.textContent = scaleValue.value;
  scaleControl.style.background = `linear-gradient(90deg, var(--accent) ${((scale - 0.75) / 0.5) * 100}%, #383e49 ${((scale - 0.75) / 0.5) * 100}%)`;
  pointerPosition.x = clamp(pointerPosition.x, 0, width / scale);
  pointerPosition.y = clamp(pointerPosition.y, 0, height / scale);
  updatePointer();
  for (const windowState of windows.values()) {
    clampWindow(windowState);
  }
}

function updatePointer() {
  pointerElement.style.left = `${pointerPosition.x}px`;
  pointerElement.style.top = `${pointerPosition.y}px`;
}

function setGesture(message) {
  gestureLabel.textContent = message;
}

function updateConnectionState() {
  connectionLabel.textContent = connected ? "Demo display connected" : "No display connected";
  connectionDetail.textContent = connected ? "Browser simulation" : "Preview paused";
  hudStatusLabel.textContent = connected ? "Connected" : "Disconnected";
  connectionIndicator.classList.toggle("is-disconnected", !connected);
  pointerElement.classList.toggle("is-hidden", !connected);
  connectionToggle.setAttribute("aria-label", connected ? "Disconnect simulated display" : "Connect simulated display");
  disconnectOverlay.hidden = connected;
  surface.classList.toggle("is-disconnected", !connected);
  setGesture(connected ? "Ready" : "Display off");
  if (!connected) {
    keyboardPointerHeld = false;
    touchScrollActive = false;
    trackpadPointerId = null;
    lastTrackpadPoint = null;
    trackpad.classList.remove("is-active");
  }
}

function setWindowFrame(windowState, frame) {
  const bounds = logicalSize();
  const width = Math.min(frame.width, Math.max(230, bounds.width - 16));
  const height = Math.min(frame.height, Math.max(160, bounds.height - 52));
  windowState.x = clamp(frame.x, 8, Math.max(8, bounds.width - width - 8));
  windowState.y = clamp(frame.y, 43, Math.max(43, bounds.height - height - 8));
  windowState.width = width;
  windowState.height = height;
  windowState.element.style.left = `${windowState.x}px`;
  windowState.element.style.top = `${windowState.y}px`;
  windowState.element.style.width = `${windowState.width}px`;
  windowState.element.style.height = `${windowState.height}px`;
}

function clampWindow(windowState) {
  if (windowState.maximized || windowState.minimized) return;
  setWindowFrame(windowState, windowState);
}

function bringToFront(windowState) {
  zIndex += 1;
  windowState.element.style.zIndex = String(zIndex);
}

function createWindow(title, welcome = false) {
  const bounds = logicalSize();
  const width = Math.min(welcome ? 500 : 420, bounds.width - 32);
  const height = Math.min(welcome ? 315 : 270, bounds.height - 64);
  const count = windows.size;
  const windowState = {
    id: `window-${nextWindowId}`,
    title,
    x: 0,
    y: 0,
    width,
    height,
    minimized: false,
    maximized: false,
    restoreFrame: null,
    element: document.createElement("article")
  };
  nextWindowId += 1;
  windowState.element.className = "floating-window";
  windowState.element.setAttribute("aria-label", title);
  windowState.element.innerHTML = `
    <div class="window-titlebar">
      <div class="window-lights">
        <button class="window-light close" type="button" data-action="close" aria-label="Close ${title}" title="Close"></button>
        <button class="window-light minimize" type="button" data-action="minimize" aria-label="Minimize ${title}" title="Minimize"></button>
        <button class="window-light maximize" type="button" data-action="maximize" aria-label="Toggle maximize ${title}" title="Maximize"></button>
      </div>
      <span class="window-title"></span>
    </div>
    <div class="window-body"></div>
  `;
  windowState.element.querySelector(".window-title").textContent = title;

  if (welcome) {
    windowState.element.querySelector(".window-body").innerHTML = `
      <div class="welcome-content">
        <div class="welcome-icon" aria-hidden="true">▣</div>
        <h2>Your desktop, extended.</h2>
        <p>Move the pointer with the virtual trackpad, or drag this window by its title bar.</p>
        <div class="mini-cards" aria-hidden="true">
          <div class="mini-card"><span>⌘</span>Control</div>
          <div class="mini-card"><span>▤</span>Windows</div>
          <div class="mini-card"><span>↗</span>Display</div>
        </div>
      </div>
    `;
  } else {
    windowState.element.querySelector(".window-body").innerHTML = `
      <div class="placeholder-content" aria-hidden="true">
        <div class="placeholder-heading"></div>
        <div class="placeholder-row"></div>
        <div class="placeholder-row"></div>
        <div class="placeholder-row"></div>
      </div>
    `;
  }

  windowState.element.addEventListener("pointerdown", () => bringToFront(windowState));
  windowState.element.querySelector(".window-titlebar").addEventListener("pointerdown", (event) => startWindowDrag(event, windowState));
  windowState.element.addEventListener("click", (event) => {
    const action = event.target.closest("[data-action]")?.dataset.action;
    if (!action) return;
    event.stopPropagation();
    if (action === "close") closeWindow(windowState);
    if (action === "minimize") minimizeWindow(windowState);
    if (action === "maximize") toggleMaximize(windowState);
  });

  windows.set(windowState.id, windowState);
  windowLayer.append(windowState.element);
  setWindowFrame(windowState, {
    x: Math.max(8, bounds.width * 0.09 + (count % 5) * 22),
    y: Math.max(48, bounds.height * 0.2 + (count % 5) * 19),
    width,
    height
  });
  bringToFront(windowState);
  renderDock();
}

function startWindowDrag(event, windowState) {
  if (event.button !== 0 || event.target.closest("button")) return;
  if (windowState.maximized) return;
  event.preventDefault();
  bringToFront(windowState);
  const startX = event.clientX;
  const startY = event.clientY;
  const initialX = windowState.x;
  const initialY = windowState.y;
  const dragBar = event.currentTarget;
  dragBar.setPointerCapture(event.pointerId);

  const move = (moveEvent) => {
    if (moveEvent.pointerId !== event.pointerId) return;
    // Convert screen-pixel delta to logical (unscaled) coordinates using
    // the *current* scale, so the window tracks the finger 1:1 even if
    // the user changes the scale slider mid-drag.
    const currentScale = Number(scaleControl.value);
    setWindowFrame(windowState, {
      ...windowState,
      x: initialX + (moveEvent.clientX - startX) / currentScale,
      y: initialY + (moveEvent.clientY - startY) / currentScale
    });
  };
  const end = (endEvent) => {
    if (endEvent.pointerId !== event.pointerId) return;
    dragBar.removeEventListener("pointermove", move);
    dragBar.removeEventListener("pointerup", end);
    dragBar.removeEventListener("pointercancel", end);
  };
  dragBar.addEventListener("pointermove", move);
  dragBar.addEventListener("pointerup", end);
  dragBar.addEventListener("pointercancel", end);
}

function closeWindow(windowState) {
  windowState.element.remove();
  windows.delete(windowState.id);
  renderDock();
}

function minimizeWindow(windowState) {
  windowState.minimized = true;
  windowState.element.hidden = true;
  renderDock();
}

function restoreWindow(windowState) {
  windowState.minimized = false;
  windowState.element.hidden = false;
  bringToFront(windowState);
  renderDock();
}

function toggleMaximize(windowState) {
  if (windowState.maximized) {
    windowState.maximized = false;
    setWindowFrame(windowState, windowState.restoreFrame);
    windowState.restoreFrame = null;
    return;
  }
  windowState.restoreFrame = {
    x: windowState.x,
    y: windowState.y,
    width: windowState.width,
    height: windowState.height
  };
  windowState.maximized = true;
  const bounds = logicalSize();
  setWindowFrame(windowState, {
    x: 10,
    y: 42,
    width: bounds.width - 20,
    height: bounds.height - 52
  });
}

function renderDock() {
  dock.replaceChildren();
  for (const windowState of windows.values()) {
    if (!windowState.minimized) continue;
    const button = document.createElement("button");
    button.className = "dock-item";
    button.type = "button";
    button.textContent = windowState.title;
    button.title = `Restore ${windowState.title}`;
    button.addEventListener("click", () => restoreWindow(windowState));
    dock.append(button);
  }
}

function handleTrackpadMove(event) {
  if (event.pointerId !== trackpadPointerId || !lastTrackpadPoint || !connected) return;
  const trackpadRect = trackpad.getBoundingClientRect();
  const bounds = logicalSize();
  const deltaX = event.clientX - lastTrackpadPoint.x;
  const deltaY = event.clientY - lastTrackpadPoint.y;
  lastTrackpadPoint = { x: event.clientX, y: event.clientY };
  if (Math.abs(deltaX) + Math.abs(deltaY) > 1) trackpadMoved = true;
  pointerPosition.x = clamp(pointerPosition.x + deltaX * (bounds.width / trackpadRect.width) * 0.74, 0, bounds.width);
  pointerPosition.y = clamp(pointerPosition.y + deltaY * (bounds.height / trackpadRect.height) * 0.74, 0, bounds.height);
  updatePointer();
  setGesture("Moving");
}

trackpad.addEventListener("pointerdown", (event) => {
  if (!connected || (event.pointerType === "mouse" && event.button !== 0)) return;
  event.preventDefault();
  trackpadPointerId = event.pointerId;
  lastTrackpadPoint = { x: event.clientX, y: event.clientY };
  trackpadMoved = false;
  trackpad.classList.add("is-active");
  trackpad.setPointerCapture(event.pointerId);
  setGesture("Tracking");
});

trackpad.addEventListener("pointermove", handleTrackpadMove);

function endTrackpad(event) {
  if (event.pointerId !== trackpadPointerId) return;
  trackpadPointerId = null;
  lastTrackpadPoint = null;
  trackpad.classList.remove("is-active");
  if (!trackpadMoved) {
    activatePointerTarget();
  }
  setGesture(trackpadMoved ? "Drag" : "Tap");
}

function activatePointerTarget() {
  if (!connected) return;
  const surfaceRect = surface.getBoundingClientRect();
  const clientX = surfaceRect.left + pointerPosition.x * scale;
  const clientY = surfaceRect.top + pointerPosition.y * scale;
  const target = document.elementFromPoint(clientX, clientY);
  if (!target) return;

  const windowElement = target.closest(".floating-window");
  if (windowElement) {
    const windowState = [...windows.values()].find((item) => item.element === windowElement);
    if (windowState) bringToFront(windowState);
  }

  const clickable = target.closest("button, [role='button'], .dock-item");
  if (clickable) clickable.click();
}

trackpad.addEventListener("pointerup", endTrackpad);
trackpad.addEventListener("pointercancel", endTrackpad);
trackpad.addEventListener("keydown", (event) => {
  const movement = 18;
  const keys = {
    ArrowUp: [0, -movement],
    ArrowDown: [0, movement],
    ArrowLeft: [-movement, 0],
    ArrowRight: [movement, 0]
  };
  const delta = keys[event.key];
  if (connected && (event.key === "Enter" || event.key === " ")) {
    if (!keyboardPointerHeld) {
      keyboardPointerHeld = true;
      event.preventDefault();
      activatePointerTarget();
      setGesture("Tap");
    } else {
      event.preventDefault();
    }
    return;
  }
  if (!delta || !connected) return;
  event.preventDefault();
  const bounds = logicalSize();
  pointerPosition.x = clamp(pointerPosition.x + delta[0], 0, bounds.width);
  pointerPosition.y = clamp(pointerPosition.y + delta[1], 0, bounds.height);
  updatePointer();
  setGesture("Keyboard");
});
trackpad.addEventListener("keyup", (event) => {
  if (event.key === "Enter" || event.key === " ") {
    keyboardPointerHeld = false;
    if (connected) setGesture("Ready");
  }
});
trackpad.addEventListener("touchstart", () => { touchScrollActive = true; }, { passive: true });
trackpad.addEventListener("touchend", () => { touchScrollActive = false; }, { passive: true });
trackpad.addEventListener("touchmove", (event) => {
  if (touchScrollActive && trackpadPointerId !== null) event.preventDefault();
}, { passive: false });
trackpad.addEventListener("blur", () => {
  keyboardPointerHeld = false;
  touchScrollActive = false;
});

scaleControl.addEventListener("input", () => {
  scale = Number(scaleControl.value);
  updateDesktopScale();
});

fpsControl.addEventListener("change", () => {
  fpsReadout.textContent = fpsControl.value;
});

connectionToggle.addEventListener("click", () => {
  connected = !connected;
  updateConnectionState();
});

document.querySelector("#add-window").addEventListener("click", () => {
  createWindow(`New Window ${nextWindowNumber}`);
  nextWindowNumber += 1;
});

window.addEventListener("resize", () => {
  updateDesktopScale();
});

updateDesktopScale();
pointerPosition = {
  x: logicalSize().width / 2,
  y: logicalSize().height / 2
};
updatePointer();
updateConnectionState();
createWindow("Welcome to SlateDeck", true);
