# Ramp boundaries, level surveys and the simulated air-loss gate

Baseline 6228302 on review/gear-only-arbitration. Linux, pinned Godot
4.7.1, synthetic inputs only. No guide presets, game changes or changes
to any of the seven pending decisions.

```sh
node tools/godot_run.mjs --timeout=120 -- --headless --fixed-fps 60 --path . res://tools/measure_grade.tscn -- <arguments>
```

## Ramp and level reports (16e)

1561610 corrects four reporting problems and avoids starting the
gameplay vehicle in a survey. The ramp still uses a fresh body,
a held launch and displacement along the ramp. The measured limit
is the highest successful sample, conditional on monotone behavior
over the searched angles. It is not a continuous maximum.

- `sedan asphalt verbose` climbed 25.3125° and failed 25.6640625°.
  Individual `hold=25.3125 verbose` and `hold=25.6640625 verbose`
  agreed, gaining 4.28 m and 0.03 m. The latter and `hold=35`
  used to report the same measured 0° as a successful `hold=0`.
  Failures now print the attempted angle and no measured grade.
  The ordinary bisection still reports 25.3° (47.3%).
- `sedan asphalt hold=5 pedal=0.4 tc` claimed slip control even
  though the positive pedal branch takes precedence after the
  initial full command. Only the header changed for throttle.
- Compare `semi ice hold=20 verbose` with `semi asphalt ice hold=20 verbose`.
  Ice launched sliding at −3.90 m/s. Its theoretical traction used
  to be 0.0° alone or 1.1° after asphalt. At 10° it was 0.0° or
  1.2°. The drive-axle fraction was only written on a successful
  settle. Each trial now starts without a reading and the estimate
  stays unavailable on a failed settle. The held asphalt estimate
  at 10° remains 11.7°. Also checked `sedan,semi ice hold=20 verbose`.
- Replayed those 11 commands through the wrapper in an isolated
  project. All exited 0. All 209 detailed motion and wheel lines in
  the eight verbose runs matched the baseline exactly.
- `level=level_4` includes a bridge. Bare samples used to add zero
  to the grip sum. Use reference asphalt and zero added drag like
  RayWheel, accumulating over the same intervals as the denominator.
  Mean grip changed from 0.01 to 0.99, added crr stayed 0.001.
  Grade, band lengths and descent matched for levels 1, 2 and 4.
- Levels 1 and 2 printed a complete report then hit ambulance scene
  parse errors during shutdown (wrapper 125). Level._ready spawns a
  vehicle and starts threaded family loading. Detach the Level script
  only on this temporary instance. Terrain still decodes its paint.
  Replayed levels 1 through 6, all exit 0. Level 3 has no road paths.
  No claim about custom scenes that depend on root startup. Samples
  are still every 4 m on the authored path, omitting any shorter
  trailing interval. This does not measure a driven contact trace.

## Simulated air loss (16f)

```sh
node tools/godot_run.mjs --timeout=120 -- --headless --fixed-fps 60 --path . res://tools/measure_air_loss.tscn -- all strict
```

Read the complete air probe and its CI verdict. Kept the earlier
[secondary-circuit coverage](2026-12-29-truck-air.md). The queued
park, floor and roll jobs assume a truck. The common selector accepts
every known name in explicit lists. With `sedan strict`, casting the
spawned body to TruckVehicle gave null, slope placement errored and
the physics loop waited until the 8 s wrapper timeout. Reject a
non-truck anywhere in the list before spawning. Both `sedan strict`
and `semi,sedan strict` now exit 1 listing the four trucks.

In a scratch project only, set
`_car.get_node("FifthWheel")._coupled_once = true` just after spawning
in the probe, suppressing delayed coupling. With `semi strict` the bare
unit passed all three jobs, including a 14.2 m stop at 2.56 m/s².
The motion thresholds cannot establish that the trailer participated.
Check for a coupled host on a SemiTractor after settling and at pass
completion. Repeating the mutation now gives three failures and exit
1. Restored the scratch tool. No physical brake thresholds changed.

245943b contains those air-probe checks. Non-strict mode still
printed the three failures and exited 0 in the mutation. With normal
coupling, `semi,firetruck strict` passed six jobs and `all strict`
passed twelve. In both the checkout and scratch copy, the latter matched the
baseline line for line except for runner timing. This verifies
presence at both checks, not trailer identity or individual brake
torques throughout each pass.

## Verification and next read

- `bash tools/review_tests.sh tests/test_measure_descent.gd tests/test_tool_scripts.gd`
  passed 21 cases. At 1561610, `bash tools/review_tests.sh` passed
  2655 cases in 111 suites, zero failures, errors, skips or orphans.
  Godot reported one DummyMaterial RID leaked at exit, origin unknown.
- At 245943b, `bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_measure_descent.gd tests/test_tool_scripts.gd`
  passed 32 cases. The runner's port-zero debugger diagnostics
  persist. No shutdown leak in this run. No second full run for the
  standalone probe.
- Resume 16f at measure_semi_launch.gd. P4 announces recoupling
  from the requested id. Check the observed rig before trusting
  the P6 steer-load verdict. Explicit bobtail is valid in that tool.
  No changes to launch or rough-ground probes in this batch.
