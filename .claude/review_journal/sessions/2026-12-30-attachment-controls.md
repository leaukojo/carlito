# Units 6, 8b, 10 and 11, commands without a fitted consumer

At 6a1b83b, Boot._capabilities combines chassis and attachment capabilities.
With the semi and box, TouchControls hides PTO, TIP and BODY. The registry
resolves L1 + Circle, Square and Cross to camera, lights and handbrake.
With a tipper the first two resolve to PTO and hitch. BODY stays hidden.
LocalSource.poll reads P, I and X from the global input map regardless.
InputRouter._local_tick toggles the three stored controls on those edges.
Even the box configuration reports chassis PTO on after P.

The comments in arbitrate_local calling the hitch tractor-only and the
refuse command garbage-only are misleading. SemiTractor._tick_extras
uses the same hitch field inverted, plus Lift or Dump from body_cmd.
The latter is also the existing bridge compatibility path. The UI hiding
a button cannot prevent an unrelated local key from setting its state.

## Reproduction and controls

Temporary `bash tools/review_tests.sh tests/test_attachment_gate_probe.gd`,
Godot 4.7.1. Boot on Flatland, select semi, hold the chassis still and
step the spawn countdown. Fresh RouterFixtures.idle_router per row with
the same semi registered. Fit via Boot._on_attachment_picked, respawn,
refresh controls and inspect touch gate visibility and pad_press results.
Send synthetic physical key events via Input.parse_input_event and flush,
tick router, release keys, give its VehicleInput to the display-only
chassis for one 60 Hz tick. Wait two process frames for the edges to
expire. Fit the tipper and step again with Space held unless specified.

| Local presses | First tipper tick |
| --- | --- |
| None | Down |
| P + I with box, no further implement key | Raises |
| P with box, I on tipper | Raises |
| I with box, P on tipper | Raises |
| P + I with box, parking brake released | Down |
| P + I on tipper | Raises |
| P + I on tipper, swap to box and back | Raises |
| P alone on tipper | Down |
| P + X on tipper | Raises with hitch_request still 1 and body_cmd 1 |

Raise means valve 1, bed fraction 0.002778 (one tick of six seconds),
cap 5 km/h. Down means all three zero. Two runs exited 100 against the
hypothesis that unavailable local presses have no effect. The first
caught box P + I and tipper P + X. The second caught both split orders
and the paired box input. Removed fixture. No physical pad, browser,
road run or live bridge. Existing handbrake and PTO interlocks work.

## Decision boundary

[Proposal](../proposals.md). Gate new local edges before toggling.
Preserve deliberate driver settings made while available. Retention
across swaps is a separate decision. Do not infer PTO capability from
the trailer alone because the garbage truck owns its pump. Keep bridge
decoding and body_cmd compatibility unchanged. Check held and fresh
presses and keyboard, touch and pad parity. Stop if a live consumer
loses control, a valid retained setting changes or a paired contract
edit becomes necessary.
