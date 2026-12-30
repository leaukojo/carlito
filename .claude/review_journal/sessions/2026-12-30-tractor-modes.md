# Tractor tool modes and stopping checks

Started at 3fdf432 on review/gear-only-arbitration. Units 16a, 16c
and 16e, partial. Both [tractor selection proposals](2026-12-30-report-writes.md)
approved. Pinned Godot 4.7.1, simulated vehicles only.

## Approved selections

e3287e1 rejects course plus governor at plough selection and checks a
hitch filter before spawn. The same carried predicate is used for the
menu of eligible names and the per-tractor queue. The host still
normalizes the last trailer value. Both tractors currently share
ImplementCatalog. Revisit validation if they gain separate catalogs.

```sh
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- tractor-kenney 60 <flags>
```

- `plough governor course strict` and `plough course governor` exited 1
  before the strip and advised running separately. `hitch trailer=farm_tipper`
  and `hitch trailer=mowre strict` exited 1 and listed spreader, plough,
  harrow, mower and both bare aliases.
- Seven valid console logs matched before and after, excluding runner
  and stock rebuild timings. Hitch with none and bobtail gave only
  bare. Empty trailer= ran the full hitch cycle. Mower alone repeated
  the three stages. With `tractor-kenney,tractor-cvt`, the final
  `trailer=MOWER` overrode `trailer=farm_tipper` on both. The other
  controls were `plough course` and `plough governor trailer=harrow strict`.
  The focused suite also checks course with plain PTO.

## Draft STOP

Used the same tool with `tractor-kenney,tractor-cvt 60 plough` under
a 180 s wall limit. In an isolated project copy logged cumulative time,
dwell timer, longitudinal speed and the stashed brake command after
each STOP drive call. Restored the copy afterward. All four runs reached
the standing start, brake command 100% throughout STOP.

| Tractor | Implement | Entry m/s | Last reset s | STOP duration s |
|---|---|---:|---:|---:|
| Kenney | Plough | 2.011 | 0.800 | 2.817 |
| Kenney | Harrow | 2.779 | 0.733 | 2.750 |
| CVT | Plough | 2.051 | 0.850 | 2.867 |
| CVT | Harrow | 2.612 | 0.650 | 2.667 |

Each stayed below 0.05 m/s for the last 120 ticks. No evidence to
change the dwell or add a timeout for these loads. Other tunings
remain untested.

## Grade and descent, diagnosis only

Same pinned wrapper, isolated project, unchanged measure_grade.gd.
No doc presets. Use a 90 s external wall limit per command.

```sh
node tools/godot_run.mjs --timeout=90 -- --headless --fixed-fps 60 --path . res://tools/measure_grade.tscn -- semi stops=1 kmh=85 decel=0.01
```

The semi was still moving at 35 km/h at the simulated 120 s cutoff.
Yet the table reported 1938.1 m in the stop column with energy ratio
0.999. The ratio checks energy balance over the interval. It cannot
certify the endpoint. Adding `to=45` gave a genuine partial-speed
measurement of 1635.5 m in 92.9 s.

Controls with the same scene:

- `sedan stops=2 kmh=100 decel=0.5` gave 78.6 and 78.4 m.
  At 0.05 g it gave 764.8 and 765.0 m. The latter exceed the 300 m
  sizing estimate per cycle, but the collision plane extends beyond
  the visible mesh. Do not infer a lost ramp from the estimate alone.
- `sedan stops=1 kmh=180 decel=0.01` reached the threshold in
  113.1 s at 1953.4 m. A distance cap would misclassify this case.
- `sedan descent mode=foot km=0.2 kmh=60` held 60.8 km/h on average
  over 200 m. It stopped in 16.0 m against 15.9 m cold.

In _descent_step, reaching the target and reaching DESCENT_RUNUP_S
both lead to _end_stop. Only the post-descent path rechecks the speed.
The flat series immediately appends a completed sample, including
front heat, and can initiate another run-up. _print_descent and
check_verdict then consume those samples as stops. No evidence that
a shipped doc preset has timed out.

With `semi stops=2 kmh=85 decel=0.01`, both intervals timed out at
35 km/h and the table listed 1938.1 and 1938.0 m. The second run-up
took 33.4 s from the moving start against 41.9 s for the first.
Recommend ending the series on the first missed target. Preserve
earlier completed samples, exclude the incomplete interval from stop
and heat comparisons, and diagnose elapsed time, actual speed and
target. Guard any dependent doc writer against publishing a partial
series. Stop if this requires a format change or affects valid rows.
This would change repeat sequencing and incomplete-run handling,
so it remains a proposal.

## Verification

`bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_tool_scripts.gd`
passed 10 cases. `bash tools/review_tests.sh` passed 2646 cases across
111 suites without errors, failures, skips or orphans (exit 0).
Rechecked the completed log and seven valid comparisons on resume.
Linux headless only. No grade changes or generated guide updates.
