# Slice 2 — Touch polish for the cheat overlay

## Scope

Make the Slice 1 overlay comfortable to use directly with a finger (touchscreen PC handhelds, or the mouse-as-touch path that already feeds `ctrl.overlay_mouse`).

## In scope

- Hit-target sizing: cheat/game rows and the master/save/close buttons at least ~56 virtual px tall (960x544 space) so fingers work; focus ring still visible for gamepad.
- Tap behavior: single tap toggles a cheat / activates a game row directly (no "move focus then press" step); tap on the master/save/close buttons works without changing gamepad focus state.
- Touch scrolling: drag-flick or edge-scroll on the game and cheat lists if the built-in element scrolling doesn't already cover drag; verify mouse wheel maps to list scroll (pinch code in `CtrlKeyboardFilter` already normalizes wheel into virtual coords).
- Scrollbar/indicator visible during touch scroll so the user knows the list is longer.
- Re-check text contrast/scale at 720p/1080p windows (overlay renders virtual 960x544, confirm readability on a handheld screen through Big Picture).

## Out of scope
- Memory search tab (Slice 3).
- Android-specific layout; Android already gets the overlay for free but tuning its DPI is separate.

## Demo steps
1. Launch a game with several cheats; open the overlay with the hotkey.
2. On a touchscreen (or with the mouse), tap rows to toggle cheats, tap Save, tap Close; no keyboard or gamepad used.
3. Drag/flick a long cheat list; confirm scroll indicator.
4. Confirm gamepad focus behavior from Slice 1 is unchanged.

## Acceptance criteria
- All overlay actions reachable by touch alone, with comfortable targets.
- No regression in gamepad navigation.
- Mouse wheel and drag both scroll lists.
