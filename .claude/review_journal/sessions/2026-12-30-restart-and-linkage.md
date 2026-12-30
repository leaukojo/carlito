# Challenge restart, saved ties and linkage motion

Baseline c43fcc1 on review/gear-only-arbitration. Partial first-pass work.
The user approved [both result proposals](2026-12-30-challenge-results.md).

## Challenge results (11, 12, 19)

663bf32 closes the old result and restores touch RETRY and INFO when
Boot observes the runner back in RUNNING. It uses the shell's existing
frame callback so the panel stays during a terminal state or a missing
course. No new signal, retry trigger or respawn rule. The test checks
a pass followed by the ordinary respawn action and a failure followed
by an automatic fall reset. The machine stays the same, the result is
queued for deletion, and the recorded best survives. Existing panel
RETRY still creates a fresh machine and CHALLENGES exits.

c4c3be7 requires a time strictly below the previous best minus 1 ns.
No rounding of the stored seconds or file migration. The new scratch
tests repeat 59 and 7200 summed ticks on reload, compare adjacent ticks
and check 0.5, 1 and 1.1 ns improvements at 120 seconds.

Before the fixes, running the progress and shell suites individually
with `bash tools/review_tests.sh` failed two reload assertions and six
panel assertions respectively (both exit 100). After the fixes the
following passed 112/112.

```sh
bash tools/review_tests.sh tests/test_challenge_progress.gd tests/test_shell_menus.gd tests/test_challenge_runner.gd tests/test_challenge_attempt.gd
```

The temporary time trace from the diagnosis passed 4/4 and was removed.
All twelve tied replays were rejected on reload and every one-tick
improvement counted. Viewport respawn after pass and pause respawn
after timeout each resumed with touch challenge mode on and no current
result. The previous node still exists until Godot drains queue_free.
A missing course kept its failure panel on respawn and after retry.

## Tractor linkage (7, 19)

836763f adds two tests. The production linkage already clears the
drawn motion rate on an instantaneous pose. Physics reads the commanded
pose separately, as in the [partial lift check](2026-12-29-partial-lift.md).
The linkage tests cover closure across catalog mast offsets and the
clearance solve. The catalog tests check declared ground support and
carried share. The hitch tests exercise actual ground following. The
missing transition was a moving linkage returning to a snapped pose.

- Temporarily omit the rate reset. All 105 original cases passed. Drop
  the rising harrow one tick after its roller sees a 5 cm rise. On the
  next tick the bare mount stood at 0.217821 m instead of the fresh
  0.210142 m. The physics hitch point still matched. New case failed.
- Omit the reset only at full lift. A downward approach missed this
  fault because the stop already clips negative rates. Lower for 45
  ticks, raise for 20 and respawn during upward motion. One tick into
  the next lowering stroke the mount stayed at 0.779936 m instead of
  the fresh 0.779571 m. The stronger case failed.

Both mutations were restored after each trial. Both failures exited 100.
Unmodified tractor source passed all 107 cases, exit 0. No change to
physics, ground float, implement selection or sensors.

```sh
bash tools/review_tests.sh tests/test_three_point_hitch.gd tests/test_hitch_linkage.gd tests/test_implement_catalog.gd tests/test_tractor.gd
```

## Measurement selection (16a, 16c, partial)

Read the arm and hitch stage loops and traced the plough implement
selection, sampling and governor gate through the host. The simulated
runs used the pinned binary via the wrapper with no doc preset.

```sh
for name in harrow mower harow; do
  node tools/godot_run.mjs -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- tractor-kenney 60 plough governor "trailer=$name" strict
done
```

At 836763f the harrow gave 7.3 km/h, 1973 rpm, 521 rpm PTO against
a 504.7 floor and a passing droop gate. Mower (real, no draft) and
harow (typo) gave neither a held sample nor a droop verdict. All three
printed “all vehicles tracked straight” and exited 0. The typo also
claimed measurement on the spawn attachment. The generic host message
does not prove tracking was tested or the requested measurement ran.

MeasureVehicles._apply_trailer warns on unknown names but keeps the
filter. PloughPass.start requires a name match AND draft_relevant().
An empty list finishes immediately in _next_plough_implement, bypassing
the gate. The host prints its tracking summary from failure counts.
No change here to CLI success semantics. Propose rejecting an explicit
nonmatching plough filter before the run, naming eligible implements.
Use the existing catalog and draft declarations. Preserve unfiltered,
course default, legitimate per-family skips and all valid measurements.
Recheck the three cases, both tractors and default plough. Stop if this
affects unrelated passes, generated tables or the tracking CI invocation.
Review misleading generic completion text separately across pass types.

## Verification

Godot 4.7.1, `bash tools/review_tests.sh` passed 2637/2637 across 110
suites, exit 0. Zero errors, failures, flaky cases, skips or test orphans.
Existing debugger and negative-fixture diagnostics remain. Focused
tractor runs also log shutdown diagnostics. Headless simulation only.
No player files, live connections, browser rendering, guide changes,
merge or deployment. Documentation guard, links and commit ids checked.
