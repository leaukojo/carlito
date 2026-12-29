# Proposals

Changes that need the user's decision. One entry each: what, evidence, cost, risk. An approved
entry moves to the Queue in `summary.md`; a refused one is deleted.

## Clear chassis ESC highlights when the remaining torque is negligible

Use `not is_zero_approx(_esc_brake[_corner[i]])` in `WheelDrive.esc_brakes`, read only
by ChassisReading. Leave the chamber, physics, dashboard and status bits untouched.
The firetruck still flagged four wheels after ten seconds with no brake reaction or
ABS/TC hold. The disposable trial cleared them by four seconds and preserved the
measured braking and status readings (`sessions/2026-12-28-roll-release.md`).
Cost is one predicate and a regression covering pressure decay. The tradeoff is that
the purple mark also ignores genuine commands below Godot's approximate-zero tolerance
in N·m. This affects only the ESC highlight, not whether a normal slip bar is drawn.

## Release a trailer test pulse when lateral g drops below the release level

In StabilityControl.trailer_roll_step, check release before a wheel-speed reaction
during PULSE. When both arrived together on the box trailer, the outside brake
command jumped from 0.15 to 1 for one tick below release and vdc_active went true.
The control with unchanged wheel speeds released immediately. See
`sessions/2026-12-29-stability-control-4b.md` for the sensor replay.

Cost is a branch reorder, a regression for both turn directions and a rerun of
the trailer roll passes. A brief dip in measured g could discard a genuine lift
reaction. This changes braking and the timing of trailer_vdc. Frequency in free
driving is unknown.

## Correct the free-fall example in the acc_vert description

The contract says “a craft in free fall reads 0 as well.” Describe the
existing kinematic signal instead. Hover reads zero. In free fall a level
craft reads −g along body up. A tilted body projects that acceleration
onto several axes, as measured in `sessions/2026-12-29-body-4c1.md`.

Only the description needs changing. Keep the calculation, units, range
and wire format. Even a text edit requires a contract version bump, paired
sloppyCAN regeneration and compatibility checks. Updating one side alone
risks a version mismatch.
