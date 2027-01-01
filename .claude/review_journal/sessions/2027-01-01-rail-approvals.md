# Railway approvals and CI test discovery

Partial units 8b, 17, 18 and 26 at fad8f15. Both Railway decisions approved.
No shared contract, generated assets or guide changes.

## Reverser

[Baseline shell trace](2027-01-01-rail-reset.md). Read the sender in
[sloppyCAN](https://github.com/leaukojo/sloppycan/blob/dev/js/carlito.js)
on dev and the default branch. The gear source returns undefined when
ramnSeen('gear') is false. The uplink omits undefined signals. The gear
display's fallback zero does not go on the wire. Contract v69 defines N as 0.

7735642 keeps the normal numeric fallback and records source presence
inside BridgeSource. Only a registered TrainVehicle uses it in automatic
arbitration. The new Boot test failed eight assertions on the baseline.
After each selector preference, switch from D to explicit N, omit the
gear, command R, then N again, all under full pedal. The engaged bytes
are 1, 0, 1, 255, 0. Both N readings give zero motor current. The other
three give positive current. Gear alone leaves local driving in control.
A float zero and an absent gear both give road automatic D1. Malformed
gear still defaults to zero and reports no source. Synthetic input only.

## Start markers

[Baseline replay](2026-12-31-legend-and-replay.md#railway-marker-drift).
b46ed05 replaces the road search and plane placement with the authored
transforms. Keep both under review if the terrain changes.

In a disposable clone run pwsh -NoProfile -File tools/rebuild_level.ps1
-Level level_5 on the old and new generators from the same authored
inputs. PowerShell 7.4.19 extracted outside the project and checked
against Microsoft's package index. In fresh processes load the level
off tree, call Level.pick_spawn and compare serialized Transform3D
values with the checked-in scene. Sample Island.height_at in tree.
The road families share Spawn, 0.737 m above the 36 m terrace.
PlaneSpawn sits 1.439 m above that terrace. Both match the authored
transforms exactly. WaterSpawn also matches at (270, 1.3, 0).

Only the two transform lines differ between generated scenes. Both
terrain PNGs, LevelInfo and rail curve match the previous replay byte
for byte. The bake input stamp changes with the scene. Raw baked
binaries differ, but the canonical output hash (7f0378aa) and all
stats match the previous replay. The pre-existing scene and curve
differences against the authored checkout persist. Keep the replay
outputs disposable. Level 5 is fresh after replay. The warm registry
still flags islands 1, 3 and 4. The clean import pre-commit gate on
identical generator and recipe files reported 7 unbuilt, 0 stale,
5 skipped. No freshness changes.

## CI

cc18469 applies the [Linux verdict](2027-01-01-review-tests.md) to
the direct gdUnit step. The old command returned 0 with an empty tests
directory. Running the updated YAML step locally in a disposable clone
rejected that directory, passed 50/50 vehicle math cases and propagated
exit 100 from an intentional failing test. No hosted CI, deployment,
live device, browser or visual check.

## Checks

Pinned Godot 4.7.1 via bash tools/review_tests.sh passed 278/278
in shell_menus, input_arbitration, rail, train, terrain_gen and
tool_scripts. The no-argument run passed 2,704/2,704 across 112
suites with no skips or script errors. Node verdict tests passed 3/3.
Docs and pre-commit checks passed. Pause here pending new evidence.
