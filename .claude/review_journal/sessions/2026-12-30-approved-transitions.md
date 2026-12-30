# Approved transitions, wind timing and tyre pads

Started on review/gear-only-arbitration at `5f1a505`. The interrupted
[road placement](2026-12-30-road-placement.md) repeat had passed, recorded
at `c91f698`. User approved the three outstanding changes from
[wind](2026-12-30-wind-and-mounts.md) and [level transitions](2026-12-30-level-transitions.md).
Linux Godot 4.7.1. Partial units 5, 7, 11, 13, 14 and 16b.

## Crosswind (5e9ccc5)

The two comparisons now allow 1 ns of clock roundoff. Tests check both
sides of the tolerance and ticks 59, 60, 119 and 120 after a nonzero
start. No change to the wind vector, PI or other windows.

Use the following scene with arguments `sedan 80 cruise headtail xwind`
and separately `doc=wind`. The latter writes a report, so use only an
isolated checkout with a copy of docs/vehicle_measurements.md.

```sh
node tools/godot_run.mjs --timeout=480 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- doc=wind
```

The instrumented sedan trace and raw result matched the approved trial
byte for byte. Crosswind ended on tick 120. The first mark occurred on
tick 60. Holding the other code fixed and comparing the tool at
`c91f698` with the correction changed just the four crosswind rows.
The displayed base, head and tail pedal/load pairs all matched.
Both preset runs exited 0. The repository report still contains the
earlier measurements. Leave its refresh for the documentation pass.

| Body | Drift at 1 s, m | Drift at 2 s, m |
| --- | ---: | ---: |
| Sedan | -0.53 → -0.51 | -2.43 → -2.39 |
| Delivery | -0.43 → -0.42 | -2.18 → -2.14 |
| Refuse truck | -0.11 → -0.10 | -0.62 → -0.60 |
| Semi | -0.07 → -0.07 | -0.30 → -0.29 |

## Vehicle changes (df1bb83)

Boot applies the gearbox preference to the newly spawned family before
binding the HUD. The garage regression caught four wrong router or
touch states on the original code. The actual LOAD confirmation from
Open Sea now restores manual on the conventional semi and removes it
on the boat. Also exercised AUTO and MANUAL with level picks, same-level
pickup, both opposite-mode challenges and exit in scratch tests. The
local gear_auto flag and shift visibility followed the active mode.

Both chassis use release_level_items to call TowHost.uncouple before
the next placement ray. No new hook or collision mask. The synchronous
regression caught six failures before the change. Repeated the original
garage test after physics frames with the box and farm tipper, at both
4 m and 8 m offsets. The old trailers were queued and outside the tree.
All four sedans spawned and respawned at 0.12848 m. Also checked both
bobtails, a detached CVT and a powershift with spreader. Existing tests
exercise E cycling, the countdown and full level teardown.

## Pad surfaces

Through Boot in Car Arena, use memory-only settings and move the same
sedan with _on_spawn_picked through indices 1, 2, 3, 2, 1. For each
wheel wait for in_contact, then compare surface_grip at its first
actual patch with Surface.grip_in for the expected id. Generator strips
use channels 6, 4, 5. RayWheel selects the nearest terrain in reach
and HeightmapTerrain blends both maps at the contact point.

| Tyre | Asphalt | Wet | Snow |
| --- | ---: | ---: | ---: |
| Stock | 1 | 0.75 | 0.34 |
| Summer | 1.10 | 0.825 | 0.187 |
| Winter | 0.97 | 0.7275 | 0.39576 |

All 60 observations agreed. The 40 summer/winter contacts also matched
Surface.drag and the F3 surface name. No carryover found. This covers
the centres of those strips, not mixed paint at the edges.

## Checks

```sh
bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_shell_menus.gd tests/test_tow_host.gd tests/test_level_vehicle_spawn.gd
bash tools/review_tests.sh
```

Focused run passed 179 tests, exit 0. Full run passed
2,686 cases across 111 suites with zero errors, failures, skips,
flaky tests or orphans, exit 0. The runner logs port-zero diagnostics
and deliberate invalid fixtures. No repeat of the earlier RID issue
in the full run. Flatland smoke passed for semi-conventional and
tractor-cvt at 60 Hz, 120 frames each, through godot_run and the
error verdict. No live bridge, hardware, browser or rendered UI test.

The runner filled the three missing local island builds in scratch
and copied the ignored scenes back for tests. The [known mismatch](2026-12-30-level-transitions.md)
on 1/3/4 recurred. Preserved those outputs in local reports/approved-bakes.eakckF
and restored the starting state. The final bake check found four fresh,
three unbuilt and zero stale. Matching output for those three remains
unverified. No tracked scene, manifest or guide change.

Next follow the paired terrain paint maps through undo and persistence
in an isolated fixture. Keep host-specific editor verification distinct.
