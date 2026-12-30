# Seven approved grade corrections

Unit 16e partial. Started at 725790d on review/gear-only-arbitration.
9905823 addresses the seven approved proposals from [tractor modes](2026-12-30-tractor-modes.md),
[grade reports](2026-12-30-grade-reports.md) and [parking and creep](2026-12-30-park-creep.md).
Pinned Godot 4.7.1 on Linux, simulated vehicles only.

```sh
node tools/godot_run.mjs --timeout=180 -- --headless --fixed-fps 60 --path . res://tools/measure_grade.tscn -- <arguments>
```

## Completed stops only

- `semi stops=2 kmh=85 decel=0.01` previously listed 1938.1 and
  1938.0 m as stops. It now ends at trial 1 after 120 s, reporting
  35.5 km/h against a target below 1.08 km/h. No second run-up,
  completed stop, energy verdict or heat comparison. Exit 0 as before.
- `sedan stops=2 kmh=100 decel=0.5` still reports 78.6 and 78.4 m.
  `sedan stops=1 kmh=100 decel=0.4 to=5` also matched throughout.
  The target is checked before the timeout, including on the final tick.
- In a scratch copy only, add a timeout at 0.1 s on the second
  brake application of the same sedan series with stops=3. The
  first 78.6 m remained in the table, the second ended at 99.7 km/h
  and no third trial started. To exercise both document guards,
  set _dsc_doc or _dsc_check at entry to _incomplete_series and
  substitute writer markers for all DocRegion.write calls. Both
  branches reported the skipped table and neither reached a writer.
  A failed flat run-up also sets this guard. No real guide writes.

## Cold and coupled comparisons

- `sedan descent mode=foot km=0.16 kmh=60` formerly lost a cold
  hold at 483 m in 29 s. It now covers 503 m in 30 s, giving
  15.9 m cold beside the unchanged 16.1 m hot. At km=0.01 the
  hot section also matched after removing the new cold annotation.
  Hot timeouts retain their existing distance rule. The cold hold
  checks for a return behind the start immediately and requires
  at least one third of nominal progress at its timed endpoint.
- Enlarging the shared ramp and moving all cold starts kept the
  km=0.17 report but changed velocities by tick 3. Preserve the
  old origin wherever the previous time budget could reach 30 s,
  extending the ground downhill. Newly viable cold jobs have
  space for run-up, timed travel and runout. Hot starts stay fixed.
  In an isolated copy logged mode, phase, time, longitudinal and
  vertical velocity, gear, rpm and first wheel brake temperature
  at _descent_step. All 2631 cold and 1435 foot samples matched
  the original at km=0.17. The km=0.2 report also matched.
- `semi stops=1 kmh=60 decel=0.2` measured 25.94 K front rise.
  Subtracting 2254.6 kJ of trailer friction work from the rig
  residual before applying the powered unit's split changes the
  estimate from 57.56 to 26.25 K. At full pedal (omit decel)
  1686.8 kJ gives 31.63 K instead of 55.06 K against 32.41 K
  measured. This estimate depends on measured trailer work.
  The separate whole-rig energy lines and all measured values
  matched. The unhitched partial stop retained 44.87 K expected.

## Request boundaries

- `sedan climb grade=8 pedal=0` now goes 4.0 m back instead
  of 370.1 m up. `sedan rollback grade=10 pedal=0` rolls
  back 4016.4 mm without moving forward. Both previously
  matched omission exactly. Omission still gives full pedal.
  Empty, malformed and out-of-range values fail before driving.
  The approval covered climb and rollback. Ramp mode is separate.
  Its six-surface sedan sweep with pedal=0 matched and
  `sedan asphalt hold=5 pedal=0 tc` still uses slip control.
- `tractor-kenney,semi,sedan rollback grade=10 tipper` exits 1
  naming semi and sedan before any trial. Both farm tractors
  ran with the drawbar trailer (`rollback grade=10 tipper verbose`).
  The Kenney run matched its previous output. The guard uses
  the tractor catalog family and the spawn path checks TractorVehicle.
- `sedan park=5.7 rolled` with hand or cross exits 1. The
  isolated writer-marker copy rejected `doc=park rolled` as well.
  Rolled alone and pawl rolled still match their baseline.
- `sedan climb grade=-8` exits 1 instead of a one-tick PASS.
  Grade 0 and 8 controls matched. The existing fallback gate
  still describes undone shifts only. It does not certify ascent.
- Comparisons exclude runner elapsed time. No production vehicle,
  contract, guide or hardware changes. No live doc preset run.

## Regression runs

- `tractor-kenney stops=2 kmh=90` retained the genuine run-up
  timeout at 38.3 km/h after 120 s. No stop entered the table.
- `bash tools/review_tests.sh` passed 2679 cases in 111 suites,
  no errors, failures, skips or orphans. It started before the
  final origin adjustment. Repeated the affected checks at 9905823
  with `bash tools/review_tests.sh tests/test_measure_descent.gd tests/test_brake_thermal.gd tests/test_tool_scripts.gd`.
  All 38 passed. The usual localhost port 0 debugger warnings
  appeared. No manual driving or live connections.
- The 170 m frame comparison used the final origin adjustment.
  Also replayed 160 m and 200 m, the semi 0.2 g estimate, both
  zero commands and invalid inputs on the final tool.

## Follow-up

The seven decisions are resolved. Unit 16e remains partial for
the successful document paths. Reserve another measurement batch
for cases where a failed settle, bad reference or wrong sampling
window can reverse a conclusion. Start with wind isolation and
lateral stability gates. Repeating nominal sweeps has lower value
than reconciling the remaining towing, input and family reads
with the vehicle catalog, generated specs and spawn fixtures.
Keep [the broader inventory](2026-12-29-first-pass.md) open.
