# Grade measurement reporting

Started at 3a56ddd on review/gear-only-arbitration. Unit 16e partial.
Pinned 4.7.1, simulated vehicles only. Kept the [missed stop
proposal](2026-12-30-tractor-modes.md) pending. No timer, sequence,
physics, exit status, contract or guide edits.

## Run-up and endpoint checks

```sh
node tools/godot_run.mjs --timeout=120 -- --headless --fixed-fps 60 --path . res://tools/measure_grade.tscn -- <arguments>
```

a74696f preserves earlier console samples if a later **run-up**
fails before the next brake application. A missed stop after the
brakes are applied is a separate decision. Presets keep their
previous handling of incomplete series. No doc presets executed.

- `tractor-kenney stops=2 kmh=90` reached 38.3 km/h at 120 s and
  produced no stop row, unchanged. `sedan stops=2 kmh=100 decel=0.5`
  kept both 78.6 and 78.4 m readings.
- To isolate the second run-up, in a scratch project set
  `_dsc_speed = 400.0 / 3.6` immediately after
  `if _dsc_stop < _dsc_stops:` in _end_stop and replay the sedan.
  The second run-up reached 221.7 km/h at timeout. The first 78.6 m
  reading was printed live but absent from the final table. After the
  fix the table retained exactly that row. No target injection in the
  checkout. No naturally occurring second-run failure established.
- `sedan descent mode=foot km=0.2 kmh=60` matched throughout. With
  `to=45` the previous hard-coded zero now reports 44.5 and 44.7 km/h.
  With `decel=0.3 to=45` both ended at 44.9 km/h, distances 21.6 and
  21.9 m. The header identifies the actual control and target.
- With `km=0.01` the 10 m hold ended inside the first second, before
  the sampling window for gears. The tool previously showed D25-D0
  from untouched extrema. Now it shows n/a. At `km=0.02` it keeps D6.
  Both headers previously rounded the requested distance to 0.0 km.
  Missing cold stops display as none in place of a numerical NaN.

Compared all eight before/after logs excluding runner time and the
specific corrected fields above. The remaining lines matched.

## Cold comparison timing, unchanged

A cold stop is scheduled after a 30 s hold, but _descent_step first
applies the distance-based stall limit of three times the requested
hot distance divided by speed. At 60 km/h a healthy cold run with
`km=0.16` was discarded at 483 m after 29 s, still at 60.0 km/h.
With `km=0.17` it completed after 30 s at 503 m. The same issue
explains the missing cold references at 10 and 20 m. Any correction
must retain the off-ramp and real stall checks, account for the cold
run in ramp sizing, and leave valid hot runs unchanged.

## Coupled brake heat, diagnosis only

The flat stop check predicts front rise using front_brake_share of
the powered vehicle times the whole rig's residual brake energy,
less front cooling, divided by front thermal capacity. For the semi,
two front wheels out of four equal tractor brakes give 50%. That
calculation omits six trailer brakes. The thermal simulation uses each
wheel's own reacted work. A disagreement here does not establish a
problem with the simulation.

In a scratch copy split the existing _ledger_tick friction work
(`work * w.brake_friction_share`) into three sums by `towed`, then
`w.is_rear`. Log them with `check["left"]`, _dsc_front_loss and
front capacity in _end_stop. Restored the copy after running.

| Arguments | Front kJ | Rear kJ | Trailer kJ | Residual kJ | Front rise K | Tool expectation K |
|---|---:|---:|---:|---:|---:|---:|
| semi stops=1 kmh=60 decel=0.2 | 936.0 | 947.3 | 2254.6 | 4148.7 | 25.94 | 57.56 |
| semi stops=1 kmh=60 | 1167.6 | 1069.1 | 1686.8 | 3965.7 | 32.41 | 55.06 |
| sedan stops=1 kmh=100 decel=0.4 to=5 | 358.3 | 54.3 | 0 | 415.3 | 44.35 | 44.87 |

At 0.2 g, (936.04 − 2.05) kJ / 36 kJ/K gives 25.94 K, confirming
the thermal result. Simply adding the trailer's rated torque to the
denominator gives a nominal share of 31000 / (62000 + 6 × 12517).
It predicts 26.00 K here but only 24.89 K at full pedal. The measured
front work fraction rises from 22.6% to 29.8%. Do not fit one constant
to both. Subtracting the trailer's measured friction work before using
the tractor split gives 26.25 and 31.63 K. This loses some independence
as a check. Using measured front work on both sides would be circular.
Keep the whole-rig energy check and the unhitched sedan comparison.

## Below-ambient brake readings

`sedan descent mode=foot km=0.2 kmh=60 t0=10` reported peak and
end at 20 °C despite a front mean of 17.8 °C. Logged each wheel's
brake_temp plus the ambient shift at entry to _track for each foot
hold tick in a scratch copy. All 711 samples of four wheels stayed
below 20 °C. Maximum and final hottest were 17.812790 °C. The
thermal model allows brakes to start below ambient. _track seeded
both maxima with ambient, thereby inventing a hotter reading.

f5427c3 seeds the instantaneous maximum from a wheel and the running
peak from the first observation. Replaying the command changed only
the detailed and summary temperature fields, now 18 °C. With t0=20
every output line matched apart from runner time. A regression with
a shifted ambient and a cooling second sample failed all three
assertions before the fix and passed after it.

## Verification

- At a74696f, `bash tools/review_tests.sh tests/test_measure_descent.gd tests/test_tool_scripts.gd`
  passed 15 cases. `bash tools/review_tests.sh` passed 2649 cases in
  111 suites without failures, skips or orphans.
- After the final temperature reporting fix,
  `bash tools/review_tests.sh tests/test_measure_descent.gd tests/test_brake_thermal.gd tests/test_tool_scripts.gd`
  passed 28 cases. Linux headless only. No second full run.
- Next read parking and creep. Leave stop sequencing, cold timing and
  the independent coupled heat comparison pending.
