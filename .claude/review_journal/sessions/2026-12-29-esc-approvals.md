# Approved chassis and trailer corrections

Baseline 8a19840. Replay the firetruck chamber decay and box trailer reaction at release.

## Chassis ESC marks, 48f9478

Approved follow-up to 2026-12-28-roll-release.md. The firetruck test now follows
the packed status transition through venting. At 32 ticks the status mask was
clear and the four chassis flags still on. At tick 242 all four were still on
before the fix, now all four clear. Chamber pressure and the sampled front
torque remain positive. Only ChassisReading calls esc_brakes. Approximate zero
can also omit a genuine tiny torque from the purple highlight. The brake,
status and other slip marks are unchanged. No visual check.

## Trailer pulse release, 0369bd0

Approved follow-up to 2026-12-29-stability-control-4b.md. Replayed the box's
0.235 / 0.241 / 0.200 g sequence at 25 m/s with a 10% inside wheel slowdown
on tick 18. Before the fix the commands were (0.15, 1) left turn and (1, 0.15)
right turn. Both reported active VDC. Both now go directly from the symmetric
0.15 pulse to (0, 0), IDLE, no learning and inactive VDC. Only PULSE below
release with simultaneous lift evidence changes. A genuine lift coincident
with a dip below release will also be discarded. The full application when
still above release remains covered in both directions.

Godot 4.7.1 headless at fixed 60 fps. Both regressions failed before the fixes.
All 200 focused cases passed afterward (ESC laden table, trailer, stability
control, chassis reading and view, telemetry).

## Driving passes and full suite

In separate project copies at 8a19840 and with both changes, ran
`measure_vehicles.tscn -- doc=trailer_roll` and
`measure_semi_launch.tscn -- semi doc=trailer_roll` headless at fixed 60 fps.
Generated tables matched byte for byte across four ESC / trailer control
combinations, each with one corner, 18 steps and one P7 full-lock step.
With both systems on, the corner held at 0.28 g with 2.60 s VDC, 0/18 step
overturns with 7.15 s VDC, P7 held at 0.57 g with 0 s VDC. One tractor
chatter event with trailer control off was present on both builds. The
published 2026-11-20 tables differ from the fresh baseline and were left
alone. These runs do not establish the free-driving frequency of the trigger.

Full suite at 0369bd0 passed 2,596/2,596 in 109 suites, zero flaky, skipped
or orphaned. The negative load fixture still logs empty stack_frames errors.
Docs and pre-commit checks passed. Both approvals resolved. The acc_vert
description and pending guide work remain deferred.
