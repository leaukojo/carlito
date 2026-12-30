# Fitted controls and road tyre configuration

Baseline bb99495 on review/gear-only-arbitration. Partial first-pass work.
The user approved the [local implement proposal](2026-12-30-attachment-controls.md).

## New local presses (6, 7, 8b, 10, 11)

ecbed27 shares the shell's chassis and attachment capability union with
InputRouter. Only new local PTO, hitch and refuse presses consult it.
A bare tractor still has its own lift. A box cannot arm a future tipper
and X cannot command the tipper directly from neutral. Valid settings
still follow the driver across swaps, including an existing refuse setting.
Bridge commands retain their Lift/Dump compatibility mapping.

On the baseline the new tow cases produced ten failures (exit 100).
The arbitration suite passed all 108 including simulated bridge drive and
fallback. After the fix, real vehicle fixtures cover box to tipper, bare
tractor to spreader, retained settings and the refuse stalk. Focused run
before the final positive garbage PTO assertion passed 356/356.

```sh
bash tools/review_tests.sh tests/test_input_arbitration.gd tests/test_tow_host.gd tests/test_action_registry.gd tests/test_touch_controls.gd tests/test_pad_layer.gd tests/test_tractor.gd tests/test_truck.gd
```

A temporary headless key replay (test_attachment_gate_probe.gd, 1/1,
removed) repeated the nine cases from the trace. Box P+I with and without
park, both split orders, tipper P+X, P alone and no input left valve,
bed lift and cap at zero. P+I while fitted, both directly and retained
through a box and back, gave valve 1, bed fraction 0.00277778 and cap
5 km/h. Synthetic input only. No hardware, live bridge or browser check.

## First road tyre tick (11, 13, 17, 19)

8261e93 extends the shell test only. Traced level spawn, Boot's variant
and challenge handlers, UserSettings, BaseVehicle and WheelDrive fitting,
RayWheel reset and gearbox rolling resistance in hold_step. Check each
wheel's grip and resistance before advancing physics, then the drivetrain
after one tick. The winter sedan survives respawn and a round trip via
the summer sports variant. Unknown selection falls back to all-season.
car_blind_stadium fits stock all-season and preserves the sports car's
summer choice for exit. No production tyre defect reproduced.

Temporarily zeroing rolling_crr in RayWheel.reset escaped all 238 existing
wheel and shell cases. The expanded shell test caught all four wheels at
zero instead of 0.0126 on winter respawn (exit 100). Restored the source
before verification. The final focused run passed 361/361.

```sh
bash tools/review_tests.sh tests/test_wheel_spin.gd tests/test_shell_menus.gd
bash tools/review_tests.sh tests/test_shell_menus.gd
bash tools/review_tests.sh tests/test_input_arbitration.gd tests/test_shell_menus.gd tests/test_tyre_class.gd tests/test_wheel_spin.gd
```

## Verification and restart

`bash tools/review_tests.sh` passed 2629/2629 in 110/110 suites, exit 0.
No test errors, failures, flaky cases, skips or orphans. The Godot log
still includes debugger diagnostics and deliberate invalid fixture loads.
`node tools/check_docs.mjs`, journal link checks and commit lookups passed.

Next compare Garage and level-load attachment choices to E cycling.
Boot binds the HUD immediately after _fit_next_attachment. Semi can defer
coupling until attachment_spawn_ready and returns no attachment controls
before coupling. Check refresh timing with an actual spawn before drawing
a conclusion. No change to that lifecycle in this batch.
