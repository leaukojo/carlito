# Baked road placement and repeat respawn

Partial units 13/14, baseline `61e0c79`, pinned Linux Godot 4.7.1.
Only test change `5f1a505`. No trailer in these trials.

Level adds the baked scene before selecting the first accepting marker.
The baker's welded road body uses the DRIVABLE layer, included in the
SOLID placement ray. For the sedan, the wheel anchors, axle radii and
unloaded spring length give a rest height of 0.128480 m above that hit.

Run through `node tools/godot_run.mjs -- --headless --path .` with
`res://tools/check_bakes.tscn` and separately with
`--fixed-fps 60 --quit-after 120 -- --level=level_2 --vehicle=sedan`.
Bake and error verdicts passed. Boot reported Level 2, sedan, baked.
Four fresh including both samples, three previously unbuilt, zero stale.

In an isolated gdUnit fixture instantiate each scene with initial_variant
sedan. Query from 5 m above Spawn to 50 m below, excluding the car.
Read on entry, after 30 physics frames and immediately after respawn_at
on the same marker. Both rays hit Baked/Drivable throughout. Initial
and reset positions agreed within 1 mm, with marker orientation at reset.

| Metres Y | Marker | Hit | Initial | After 30 frames | Reset |
| --- | ---: | ---: | ---: | ---: | ---: |
| Level 2 | 53.27523 | 52.86730 | 52.99578 | 52.84266 | 52.99578 |
| Car Arena | 6.60000 | 6.00000 | 6.12848 | 5.97659 | 6.12848 |

Settling did not alter the stored placement. No runtime fix indicated.

The pause menu test previously checked only X/Z. In a scratch copy,
assign the raw marker transform in Level.respawn_at. The old test
passed. The updated test uses the generator's plateau and the body's
rest height, catching a 0.471519 m error both when picking PadSnow and
on the next ordinary respawn. Restored level.gd and verified the test
passed. Used the existing isolated checkout to avoid regenerating
unrelated missing island outputs. Compared both scenes, their bakes
and manifests, runtime level, generator and changed test with the branch.

`bash tools/review_tests.sh tests/test_shell_menus.gd tests/test_level_vehicle_spawn.gd`
passed 84 cases, exit 0, zero orphans. The first run also logged null
material parameters, an already initialized RID in the outstanding
requests test and one DummyMaterial RID leaked at exit. A repeat passed all
84 cases again without those renderer diagnostics.
No full suite or rendered browser check for this test-only change.
