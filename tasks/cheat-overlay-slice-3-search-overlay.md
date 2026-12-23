# Slice 3 (optional) — Memory search inside the cheat overlay

## Scope

Bring the Qt dialog's Cheat Search tab into the overlay: search the running game's memory for a value, filter, apply, and add-as-cheat, without leaving the game frame.

## Prerequisites
- Slices 1–2 merged and usable.
- Decision on how much table UX is worth hand-coding in the overlay toolkit.

## In scope
- Search pane reachable from the overlay's game pane (only enabled for the running game).
- Value entry via the existing on-screen keyboard path used by `common_dialog` (IME/OSK already works inside overlays).
- New Search / Filter Results actions using the same `cheat::MemorySearch` the Qt dialog uses (`vita3k/cheat/include/cheat/search.h`).
- Results list with address + current value, throttled refresh like the dialog's `m_refresh_timer`.
- Selecting a result: Apply value now; and "add as cheat" via the same `cheat::add_cheat` path the dialog uses (inline toast on failure, matching the Qt-side notification change).

## Out of scope
- Result filtering by previous-value delta types beyond what `MemorySearch` supports.
- Clipboard/export features.

## Demo steps
1. Open the overlay in-game, go to Search, enter a known in-game value via OSK, New Search.
2. Change the value in game, Filter Results repeatedly until few results; apply a value; confirm in game.
3. Add as cheat; confirm it appears in the game's cheat list and in the cheat file after Save.

## Acceptance criteria
- Full search→filter→apply→add flow doable with gamepad + OSK.
- Qt dialog and overlay never both hold an active search against the running game.

## Effort estimate
Largest slice; heavy hand-coded list/table work. Consider shipping only "search + apply" first and leaving "add as cheat" as a follow-up commit if the pane gets crowded.
