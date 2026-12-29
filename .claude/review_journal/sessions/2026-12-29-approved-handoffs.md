# Approved corrections to checks 2 and 3

Baseline 6db9c78 includes the architecture critique. With the new tests,
`bash tools/review_tests.sh tests/test_touch_controls.gd tests/test_tow_host.gd`
exits 100 with seven failed assertions across two cases.

## Raised tipper · ef9c632

[Garage diagnosis and controls](2026-12-29-garage-cap.md). TowHost.uncouple
clears the drivetrain cap with the three wheel load caches on a completed
drop. Direct replacement and tree teardown bypass the reset.

For each variant, compare two rigs with identical raised, rolling history.
Only the reference explicitly zeros its cap after dropping. Before the fix
all three test rigs retain 5 km/h. First-tick applied throttle is 0.071437
on the semi and 0.112903 on tractor-kenney versus 1 on each control.
The CVT ratio is 0.334001 versus 0.342573. After the fix the entry cap is
zero and both fuel and ratio match the controls within 0.000001.

## Touch parking brake · f1c45f1

[Boot diagnosis and controls](2026-12-29-hand-lock.md). HAND is still
pending on unlock at baseline. TouchControls now clears only that queued
edge on entry to driving lock. No extra poll. The regression keeps a
queued lights tap, checks that held GAS releases on hide and verifies
that the next HAND tap produces exactly one edge.

## Verification

Godot 4.7.1, headless at 60 Hz. The same focused command with
`tests/test_input_arbitration.gd` added passes 180/180, exit 0.
Full suite passes 2,623/2,623 across 110 suites with zero skips, flaky
cases or orphans.

Two disposable Boot replays passed. Garage drops on all three variants
enter the first tick uncapped with full applied throttle, as do bare and
bed-down controls. Retention keeps 5 km/h. Semi replacement enters at 5
and clears after the tick. Prior loading still affects engine load and CVT
history, hence the matched rigs above. On challenge return, pending,
absent and previously consumed HAND taps all give handbrake 0 then 1
then 1 and status 0 then 32 then 32 over three ticks.

Controlled velocities and synthetic input only. Browser event timing and
driving feel remain unverified. The remote debugger connection to port
zero failed, but the headless runner completed both cases with exit 0.
