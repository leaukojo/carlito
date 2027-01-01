# Shaft speed in road measurements

At 4a6c1c8 the full bash tools/review_tests.sh run passes 2,705/2,705
in 112 suites, exit 0, no skips or script errors (Linux Godot 4.7.1).
The [coupling change](2027-01-01-coupling.md) has modest value. It removes
a result permutation and checks torque balance through the limiter handoff.
WheelDrive restores trial couplings and runs the downstream solve again
with the selected torque. Keep this boundary. No evidence warrants a
new solver or moving state resets across the tick.

## A measurement that disagrees with the shaft

At a prescribed 8 m/s without slip on tractor-kenney, the 0.537 m front
wheels turn faster than the 0.805 m rears. Applying the foot brake engages
the front axle. The common shaft must still turn at 8 / 0.805 rad/s.
The launch tool's raw mean reads 12.417734 instead of 9.937888 on that
sample. The baseline test against _driven_omega fails (exit 100). The
standard launch run alone does not expose the error.

Use one read-only MeasureRig.shaft_omega for trace slip, launch stall time
and descent driveline work. Scale each driven spin by its shaft ratio,
as the descent ledger already does. Re-running WheelDrive.drive_omega
would engage axles again. The limiter reads the actual crank on these
vehicles. A reflected wheel speed is only a comparison. No changes to
physics, calibration, telemetry, contracts or authored reports.

The regression checks reflected D1 rpm before, during and after brake
engagement. Focused follow-up passes 292/292 in eight suites, exit 0.
The full run above covers the preceding checkpoint. Preserve earlier
evidence and leave the partial first-pass inventory open.

```sh
bash tools/review_tests.sh tests/test_measure_*.gd tests/test_wheel_spin.gd tests/test_tractor.gd
node tools/godot_run.mjs -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- tractor-kenney 20 trace
node tools/godot_run.mjs -- --headless --fixed-fps 60 --path . res://tools/measure_grade.tscn -- tractor-kenney descent mode=foot grade=7 km=0.1 kmh=25
```

Both reports match their 4a6c1c8 outputs except runner time. Both exit 0.
Keep the 20-point front axle overshoot for hands-on discussion. Tracking
skips below 60 km/h. The short descent hold reads 1.000 but both stop
energy ratios read 1.097 outside the ±5% gate before and after. Cause
unverified. No tuning, browser, export or manual driving checks.
