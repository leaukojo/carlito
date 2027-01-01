# Hatchback pilot — who owns converter torque?

Runtime and tests `4968126` from `197c529` on `review/gear-only-arbitration`. The [architecture assessment](2026-12-29-architecture.md)
calls for one change with observable consequences. The [private 1.0 / 2.0 hatch pair](hatch-converter.md)
already exercises two consumers of one ratio, traction control and the coupled solve.

## Boundary

On the hatch, `Drivetrain` constructs one `TorqueConverter` at spawn
and again on respawn. The converter owns the capacity coefficient, idle band, tick-start
torque ratio and held-turbine bound. The engine curve, idle and redline
determine the calibration. Changing those still requires a rebuild.
`prepare` reads the current stall ratio and both initial shaft speeds once.
TC uses the bound from the initial free crank prediction. Each fuel probe
keeps that ratio and solves against the wheels' response at the trial torque.
The static brake check also uses the ratio law at zero turbine speed.

`Drivetrain` selects the gear, commands lock-up,
chooses the fuel probe and commits the result inside `WheelDrive.tick`.
Reading the converter only while `converting` removes two separate resets
of a fluid bound, including one in the CVT path. This matters at handover.
The stock hatch first reports LOCKED at tick 76 with a 138.49 rpm gap and
the fluid path still active. At 108 the D2 inertia phase uses the gearbox
clutch. A shift below the launch line or under braking can still use fluid.
The state label or gear change alone cannot select the path.

No demonstrated stock fault. Keep the 1.0 default, wheel and brake hardware,
engine, control laws, solve order and authored ESC tables. Other converter
bodies share the implementation. No variant switch or family edits.
The trial changes only a private spec before construction. A fresh body
restores stock. Respawn retains its build and resets the existing wheels.

## Evidence

Linux Godot 4.7.1 stable, 60 Hz, before and after. Use the same pinned
`GODOT_BIN` for the [replay and stall commands](hatch-converter.md#reproduce)
and these runs. For exact comparison add
`print("binary ", run, " ", var_to_bytes(row).hex_encode())` after the row
print and compare the lines starting with `binary ` using `cmp`.

- All 1,170 rows match byte for byte across revisions. Both stock runs
  match within each revision. The first 108 launch ticks have TC active
  for 93 stock and 99 trial ticks. Both peak at 0.12 slip and relock at 121.
- Stock holds 0.000 m at 2,375 rpm. Trial creeps 2.753 m in 10 s at a
  brake margin of 0.773. Both commands exit 0. The failed hold remains
  a private counterexample, with no new compatibility policy.
- Full printed traces match apart from rebuild and runner times. Hatch
  0–100 km/h takes 6.82 s, front overshoot 3 points, 200 m tracking passes.
  Sedan-sports exercises a multiplying production converter and also
  passes at 6.13 s and 12 points.
- The new checks pass on the original solver (187/187 in measure selection
  and drivetrain). Prepare both hatches before coupling either. The trial
  scales both TC allowance and axle torque by 2 at stall and 1.5 at speed
  ratio 0.45 after respawn. A locked fixture checks that only clutch capacity
  remains. The private check holds shaft speed fixed. The replay uses the
  full wheel model.

```bash
for v in hatchback-sports sedan-sports; do
  node tools/godot_run.mjs -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- "$v" 20 trace
done
bash tools/review_tests.sh
node --test tests/*.test.mjs
mkdir -p build/web
node tools/godot_run.mjs -- --headless --path . --export-release Web build/web/index.html
```

## Through the Web entry point

Both release exports reach savepack DONE. Using Playwright 1.62.1 and
Chromium 156 with software rendering, serve the export and an iframe
parent on two loopback origins as in [the bridge check](../../../tools/check_bridge_demo.cjs).
Here the temporary parent speaks v69 directly. Load
`index.html?level=flatland&vehicle=hatchback-sports`, confirm the exact
variant in the boot log and read actual `carlitoOutput` packets.

On both builds, focus the canvas, hold W through the first upshift and
send `carlitoInput` every 25 ms with the contract stamp, key 3, gear 1,
brake 0 and accel 0. Routed throttle drops from 100 to 0 with W held.
Release W and press Backspace. Speed falls below 1 km/h and odometer
below 0.001 km. Change accel to 75 and check throttle 75, speed above
5 m/s and rpm above 1,500. Stop sending, hold W and check local 100
again. The rebuilt hatch reports D2 at 42.8 km/h on W and 18.6 km/h
on the bridge relaunch. All observed samples have six gears and positive
rpm. Browser scheduling varies. These are transition checks, with no
timing or producer freshness claim.

The [paired Demo evidence](2027-01-01-bridge-baseline.md) stays separate.
No peer checkout, hardware, live CAN, deployment, GPU performance,
authoring-host bakes or new tractor measurements. The paired attempt
lifetime decision and known tractor gates stay open.

## Checkpoint

Full suite 2,710/2,710 across 112 suites, exit 0, no skips, flaky cases
or script errors. The port 0 debugger diagnostics, negative fixtures
and 20 stack-frame index errors in the missing-level exercise remain.
Node 8/8. Head include, text, orphan, documentation and staged checks pass.

Roughly nine minutes wall time, including about three for the full suite.
The useful gain is a single place to check what torque the wheels may
receive across TC and repeated limiter probes. No performance claim.
Stop at this boundary. Before enlarging it, identify a second change
that actually needs different calibration, then trace construction,
first use and respawn with both builds. Live edits can still mix cached
and current values. Decide how to treat failed builds before exposing
overrides. No need to split the gearbox to answer either question.
