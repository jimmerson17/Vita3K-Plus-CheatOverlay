# Cheat Manager In-Game Overlay — Roadmap

## Goal

Manage cheats during gameplay **inside the game window's own rendered frame**, so the cheat UI is visible in Steam Big Picture / handheld mode without switching OS windows. Touch- and gamepad-friendly.

## Why an in-frame overlay

Big Picture presents only the active game window; separate top-level Qt windows (`CheatsDialog` is one) are invisible until the user alt-tabs. The only reliable UI surface in that mode is the game swapchain. The fork already ships an RPCS3-derived native overlay stack that renders at the Vita's virtual 960x544 through both GL and Vulkan overlay renderers, with gamepad + touch input, hit-testing, and game-input interception — the same stack used by `pause_overlay`, `common_dialog` (including the on-screen keyboard), and trophy notifications.

## Architecture anchors (current code, all verified in this repo)

- Overlay toolkit: `vita3k/overlay/` (`user_interface`, `overlay_element`, `display_manager` with its own input thread).
- Overlay renderers: `vita3k/renderer/src/gl/overlay_renderer.cpp`, `vita3k/renderer/src/vulkan/overlay_renderer.cpp`.
- Show/hide pattern: `renderer/src/renderer.cpp` (~line 125) creates/removes `overlay::pause_overlay` each frame based on an atomic `paused` flag.
- Input wiring: `vita3k/app/src/app_init.cpp` (~line 706) `set_input_callbacks` — gamepad poll (`poll_overlay_input`), game-input interception (`ctrl.native_overlay_intercepted`), mouse-as-touch (`ctrl.overlay_mouse`, fed by `CtrlKeyboardFilter`).
- Cheat API used by the Qt dialog: `cheat::save`, `cheat::save_cheat_file`, `cheat::set_enabled`, plus jit-cache invalidation callback via `emuenv.kernel.invalidate_jit_cache`.
- Hotkey plumbing (local, unpushed commit): `keyboard-gui-cheats` config entry → `CtrlKeyboardFilter::cheats_requested` → `MainWindow` toggle → `open_cheats_for`.

## Slices

1. `cheat-overlay-slice-1-overlay-toggle-gamepad-list.md` — overlay skeleton, hotkey routes to it while a game runs, gamepad-navigable cheat list with toggle / master enable / save.
2. `cheat-overlay-slice-2-touch-polish.md` — touch-friendly hit targets, tap/scroll behavior, layout polish.
3. `cheat-overlay-slice-3-search-overlay.md` — optional: memory search tab inside the overlay (uses existing OSK path).

## Global constraints

- While a game is running, the cheats hotkey opens the **overlay**, not the Qt dialog. The Qt `CheatsDialog` remains for browsing/managing cheats outside a running game (app list context menu keeps opening it).
- Single writer rule: when the overlay is open it owns cheat state. The Qt dialog reloads on show/close so the two never edit concurrently. Overlay and dialog must not save the same title at the same time.
- All new overlay code lives in `vita3k/overlay/`; no new dependencies; no changes to the display/renderer architecture.
- Work happens on the `all-enhancements` branch. Nothing is pushed without explicit approval.

## Definition of done (whole roadmap)

- Hotkey opens/closes the cheat overlay in-game on GL and Vulkan, in windowed and exclusive fullscreen, visible under Steam Big Picture.
- A gamepad user can browse, toggle, master-enable, and save cheats without a mouse or another window.
- Game input is blocked while the overlay is open, and released when it closes.
- Qt dialog behaviour is unchanged outside the hotkey-routing change.
