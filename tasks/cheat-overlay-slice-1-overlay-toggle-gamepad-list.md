# Slice 1 — Cheat overlay skeleton + gamepad-navigable cheat list

## Scope

One demoable vertical slice: while a game is running, the cheats hotkey (default F10) opens a native in-frame overlay instead of the Qt window. The user can browse cheat files and cheats, toggle them, toggle the cheat master switch, and save — entirely with gamepad (or mouse-as-touch). Closing releases game input.

## In scope

### New files
- `vita3k/overlay/include/overlay/cheats_overlay.h`
- `vita3k/overlay/src/cheats_overlay.cpp`
- Register `cheats_overlay` in `vita3k/overlay/CMakeLists.txt` (verify target layout).

### Toggle plumbing (follow the pause_overlay pattern exactly)
- Add an atomic flag on the renderer host / emuenv state next to `paused` (renderer.cpp reads it each frame).
- In `renderer/src/renderer.cpp`, in the same block that creates/removes `pause_overlay`: if the flag is set and not paused, `create<overlay::cheats_overlay>()`; else `remove<overlay::cheats_overlay>()`.
- Re-route `MainWindow`'s `CtrlKeyboardFilter::cheats_requested` lambda (from the local hotkey commit): if a game is running (game window active/booted) flip the overlay flag; otherwise keep opening the Qt `CheatsDialog` as today.
- `cheats_overlay` must be able to close itself (clear the flag) when the user presses the close affordance.

### Overlay UI (hand-coded layout, RPCS3 element style — see `pause_overlay.cpp` / `common_dialog.cpp` as templates)
- Header row: title "Cheats", master-enable state (toggle with Triangle), close hint.
- Left pane: list of cheat files (game entries), one row per game with cheats, running game highlighted. D-pad up/down or left-stick scrolls; A/Cross enters the pane or a game.
- Right pane: cheats of the focused game. D-pad up/down scrolls, focus element visible; **Cross toggles the focused cheat live** (same path as the Qt dialog's `set_cheat_enabled`, with the `invalidate_jit_cache` callback).
- Buttons row: **Save (Square)** — `cheat::save(emuenv.cheat)` for the running game (mirrors `is_live` branch in `CheatsDialog::on_save`); **Close (Start or the hotkey again)**.
- In-overlay toast line for save success/failure, same wording style as the Qt dialog's inline notification (auto-fades after a few seconds; error text stays longer).

### State ownership
- While the overlay exists, it owns cheat edits. `MainWindow::open_cheats_for` (Qt dialog path) must not be reachable for a running game while the overlay flag is set; the dialog calls `reload()` on show so it never edits stale data afterwards.

### Threading rules
- Overlay update/input runs on the overlay input thread + render thread. Cheat file IO on save happens on the overlay's thread; guard with the same assumptions the Qt dialog already relies on (one writer). No new mutexes unless a race is actually demonstrated.

## Out of scope
- Memory search UI (Slice 3), touch-specific sizing (Slice 2), Android UI changes, editing cheat code text in-game, per-game files for non-running games in the overlay (v1: show all files, but only toggle-and-save for the running game; other games' toggles stay read-only in the overlay until Slice 2/3 decides their fate).

## Demo steps (manual verification)
1. Build for desktop (GL and Vulkan), launch a game that has a `.psv` cheat file in the cheats folder.
2. Press F10 (or the bound key): overlay appears **over the game**; game input (d-pad moves nothing in-game) is blocked — check the `[CTRL] game input blocked by a native overlay` log line.
3. Gamepad: scroll games, enter, scroll cheats, Cross-toggle a cheat, verify the game reacts live; Triangle toggles master enable.
4. Square: toast shows "Cheats saved to ..."; reopen the Qt dialog afterwards and confirm the saved state matches.
5. Start (or F10 again) closes it: game input returns immediately.
6. Repeat in exclusive fullscreen / under Steam Big Picture: the overlay renders with the game frame (no window switch needed).
7. With no game running, F10 still opens the Qt dialog as before.

## Acceptance criteria
- Overlay visible in the game frame on both backends; no Qt window involved while a game runs.
- Full browse/toggle/save/close loop achievable with gamepad alone.
- Game input cleanly intercepted and released (log-verified).
- Qt dialog never sees stale toggles: after overlay save, the dialog shows the saved state.
- No changes to renderer/display architecture beyond the create/remove block.

## Effort estimate
~500–900 lines new C++. Main risk: unfamiliarity with the element layout API — mitigate by copying `pause_overlay` (simple) then `common_dialog` savedata-list (scrolling list with focus) as starting points.
