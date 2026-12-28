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
