# Terrain and scatter authoring guards

Started at `8d8ac7f` on review/gear-only-arbitration. Both proposals approved.
Partial units 13–15. Linux Godot 4.7.1. No level, manifest, baker or shared
format changes. The interrupted run left the source edits locally. Both
editor probes completed and their logs survived.

## Auto-splat

Use the [terrain paint fixture](2026-12-30-terrain-paint.md) in a disposable
copy. The original sequence could leave total weight 2. The terrain now
queries its own brush session before generating, including height and both
paint images. It warns to save first when any of the three is pending.
A partial write failure still blocks generation until the failed layer
succeeds. Replacement clears the corresponding flag. Teardown detaches
the query. Other terrains keep independent state.

Paint channel 5 over a red base, raise then undo the sculpt. Call the
Auto-splat tool button. Both working images, base file bytes and undo
version stayed identical. The guard still reported pending edits. After
EditorInterface.save_scene() returned OK the guard cleared. Repeating
the button ran Auto-splat and the upper PNG was all zero. Undo recovered
both painted PNGs byte for byte, redo cleared the upper layer again.
The same dummy renderer null texture_2d_get logged at save as in the
baseline. No graphical preview or converted-heightmap claim.

## Scatter

Repeat the [scatter fixture](2026-12-30-scatter.md) after raising terrain
3 m. Use Paint radius 2 and a 2 m rectangle centred at (6,3,0). Check
the canvas against live ground once at edit start, before entering live
preview or changing history. Refused additions prompt Re-snap to ground.
No automatic relocation. Both commands kept the two transforms, ground
hash and undo version unchanged. Erase still removed one instance and
kept the warning. Real Re-snap restored both heights, then Paint and Rect
reached 13 and 5 instances respectively from the same starting pair.
An empty canvas accepted both and reached 12 and 4. Undo restored each
prior state, including the hash. The committed input regression exercises
the chassis sending its first dab even when the stroke was declined.

Both temporary editor callbacks used the following command.

```sh
node tools/godot_run.mjs --timeout=55 -- --headless --editor --path . res://probe.tscn --quit-after 180
```

## Road point and port checks

Use the same editor entry point. Add a RoadPath with its generated Path,
turn off port and angle snapping for the arc checks and use the plugin's
Arc click router. Compare all local positions, in/out handles and tilts
before and after editor undo and redo, plus the action name and point count.

| Click case | Points before → after | Result |
| --- | --- | --- |
| Untouched starter, first point (2,0,3) | 2 → 1 | Exact undo and redo |
| Tangent toward (2,0,10), end (22,0,23) | 1 → 2 | Exact undo and redo |
| Shaped end, +Z tangent, 200° at 20 m radius | 2 → 5 | Exact undo and redo |
| Starter coordinates with edited handles and tilt | 2 → 1 before fix, 2 → 3 after | Undo lost edits before fix, both snapshots exact after |

The last case set point 0 in to (1,0,-4), point 1 out to (0,0,3) and
point 1 tilt to 0.25 before clicking (20,0,32). The old starter test
checked only the two handles facing the segment. It discarded the edited
road and Undo recreated a blank starter. The regression failed separately
for the two outer handles and both tilts. Only default point data now
qualifies for replacement.

For the port check, put two roads under the same authoring parent, no
GridMap. At X=Y=0, A runs from Z=10 to 30 and B from −20 to 0. Activate
Draw on A, select B directly, aim at Z=9. The cached port list still
included B itself and excluded A. The point landed at 9 and Draw stayed
active. Refreshing ports on active target change excluded B and captured
A at 10, ending Draw normally. The check reproduced both wrong port
lookups in gdUnit and used the editor selection signal for the click.
No per-frame port rescans, new snap rules or changes to baked geometry.

## Verification

The approved guards are in `2bba769`. The road addon fixes are in `37090db`.
The two separate road trials failed four point checks and two port checks
on the affected code. All 64 road cases passed after both corrections.
The full run covered the guards before the road addon changes. Final
focused coverage includes all changed code.

```sh
bash tools/review_tests.sh
bash tools/review_tests.sh tests/test_road.gd tests/test_scatter.gd tests/test_terrain_brush.gd tests/test_heightmap_terrain.gd tests/test_bake.gd
```

Full 2695/2695 in 112 suites. Final focused 182/182 in five suites.
The [known Linux output differences](2026-12-29-bake-hashes.md) recurred
on islands 1, 3 and 4. Set aside only those runner-generated ignored
copies under reports/guards.HNTkrb with hashes. The restored pre-commit
check reported 4 fresh, 3 unbuilt, 0 stale and 5 skipped.
