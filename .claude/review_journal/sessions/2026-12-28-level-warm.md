# Unit 13, outstanding variant loads

Picked the recurring 16-object warning at a894328 to distinguish a simulator
fault from runner noise. Godot 4.7.1 with --verbose reported 16 RefCounted
objects with reference count 0 after 2589 passing tests, none after the
49 vehicle math tests. Frame-by-frame allocation IDs placed the biggest
cluster in the drone-to-sedan swap.

Without gdUnit, add a Level with a VehicleSpawn and initial_variant "sedan"
to the tree, save its 14 _warming paths and free it immediately. Quit after
40 process frames. All 14 objects leaked. Each request was LOADED and
collecting each with load_threaded_get before quitting left zero leaks.
Level._process stops collecting when the level leaves the tree.

1960755 hands the remaining paths to a static cleanup on tree exit. It
waits for unfinished requests on subsequent frames without retaining the
level or blocking the next spawn. This assumes the tree continues running.
The spawn regression injected one request before removing the level.
Status stayed LOADED (3) before the fix and became INVALID_RESOURCE (0)
afterwards. The standalone reproduction now exits cleanly.

Godot 4.7.1 headless passed 2590 tests in 109 suites with zero orphans
and no ObjectDB warning. The full run still logged two DummyMesh RID
leaks. Before the fix the focused spawn suite logged "Attempting to
initialize the wrong RID" in Level._spawn_vehicle during
test_has_spawn_for_any_type_spawn_accepts_every_family. After the fix
the same error appeared in LampSet._bind on the tractor swap during
test_boot_vehicle_and_attachment_keys_are_inert_behind_an_overlay while
car variants were loading. A repeat of challenge_runner, drone_vehicle,
level_vehicle_spawn and shell_menus passed all 121 without either warning.
The renderer issue is intermittent and its cause remains open.

Flatland smoke, docs, text, orphan, head include and pre-commit checks
passed. Runtime level.gd is outside the bake hash. Existing ignored island
1/3/4 outputs mismatched the branch manifests. Rebuilding reproduced the
other branch's output hashes even after reimporting wheel-racing.obj
(which reports a missing .mtl here). Preserved the generated files outside
the level folders in reports/, kept tracked manifests intact and verified
4 fresh, 3 unbuilt, 0 stale. No asset changes in this review.
