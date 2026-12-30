# Units 8b, 10 and 11, pending manual shift

At d21d27d the [HAND fix](2026-12-29-hand-lock.md) deliberately clears
only the parking toggle. A shift is another edge that can outlive the
machine it addressed. The router resets local manual gear to neutral,
but that does not clear the pad's pending request.

## Headless replay

Temporary gdUnit fixture, Godot 4.7.1. Instantiate boot.tscn on Flatland,
set an in-memory ChallengeProgress and call _on_gearbox_picked(true).
For each direction and row, _on_level_chosen with the default level,
then touch._process(0.0). Send an InputEventScreenTouch press and release
to the visible shift Pad._gui_input (child 0 up, 1 down). Before polling
local input, call Boot._start_challenge for car_start_up. Tick InputRouter
once at 60 Hz with no bridge, then _on_level_chosen back to Flatland.
Tick the router and the new car. Read gear_request and get_gear_byte.
Tap the same direction again and read the next request.

| Case | Down, first request and actual | Up, first request and actual | Fresh down / up request |
| --- | --- | --- | --- |
| Pending | R (255) | D1 (1) | R / D2 |
| Poll before challenge | N | N | R / D1 |
| Hidden local poll before return | N | N | R / D1 |
| No initial tap | N | N | R / D1 |

`bash tools/review_tests.sh tests/test_pending_gear_probe.gd` exited 100
with only the two pending neutral checks failing. Temporary suite removed.
No road movement measured. Synchronous headless loading permits zero
hidden local polls. Web loading awaits frame_post_draw and may drain the
tap. No browser or physical touch test.

## Decision

[Proposed](../proposals.md) for approval. Clear KEY_SHIFT_UP and
KEY_SHIFT_DOWN on entering TouchControls.set_driving_locked alongside
HAND. Preserve the other pending driver toggles, especially lights.
Avoid polling local sources during the lock. Require neutral on all rows
and R / D1 on the next fresh tap. Stop if the active manual gearbox,
held releases, challenge transmission or keyboard behavior changes.
