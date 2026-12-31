# Vehicle regeneration and remaining first pass

Unit 17 partial. Baseline `464bf1e`, fix `5f5bbf6`. Linux Godot 4.7.1.
The [road and tile diagnosis](2026-12-31-road-tile-writes.md) remains
a separate decision. No terrain changes in this batch.

## Nested authored nodes

The existing Kenney round-trip test catches differences in the shipped
scenes. All 19 road bodies reproduced on the baseline. In a disposable
copy, add a direct Node3D SightBase to the sedan, Marker3D SightTip under
it and another marker Aim under SightTip. Both descendants disappeared
on the first run even though it reported 19/19 success.

VehicleGenIO.existing_children instantiates the old scene with edit state.
Removing an extra child also clears ownership on every descendant owned
by the vehicle. Reattaching just the top node leaves those descendants
out of PackedScene.pack. Record the exact vehicle-owned nodes before
detaching, then restore their owner after reparenting. Both body generator
callers use the same helper. Avoid a blanket recursive ownership rewrite
because that would also claim the private nodes of instanced components.
No changes to recipes, generated models, collision generation or handling.

A regression builds a mount with a positioned marker and a nested scene
instance. Running its old reattachment loop yielded two packed nodes
instead of four. Both the marker and the instance were missing. With
the fix the marker kept its position and the instance kept its scene
path and ownership of its internal child.

## Verification

Run generators only in disposable copies, using the original project
inputs and warm imports. The first two commands rewrite assets.

```sh
node tools/godot_run.mjs -- --headless --path . res://tools/gen_kenney_vehicles.tscn
node tools/godot_run.mjs -- --headless --path . res://tools/gen_boat_variants.tscn
bash tools/review_tests.sh tests/test_kenney_variants.gd tests/test_vehicle_catalog.gd tests/test_boat_variants.gd
```

The altered sedan kept all three added nodes and was byte-identical on
the second generation. Restore the original sedan in the disposable copy,
then compare both complete output directories to the checkout after
each of two runs. All 19 road and 3 watercraft variants reproduced byte
for byte both times. Focused tests passed 92/92. No runtime changes or
full rerun. The [known island 1, 3, 4 bake differences](2026-12-29-bake-hashes.md)
recurred. Only runner-created ignored outputs were moved to
reports/regen-bakes.tVxdFR with hashes. Restored check reported 4 fresh,
3 unbuilt, 0 stale, 5 skipped. No authored assets staged.

## Finite review boundary

The first pass is still open. Keep the [unit map](../summary.md#unit-map)
as the boundary. The [earlier inventory](2026-12-29-first-pass.md)
covered 110 suites. The two added suites bring that to 112 at this
checkpoint. Pair test_measure_selection with 16 and test_terrain_brush
with 15. A test count cannot establish source coverage.

- Units 1–4 and 8a have recorded reads. For 5–7 and 8b–13 reconcile
  remaining active code against the targeted sessions before more probes.
  Prioritize command ownership, displayed values, lifetime and reset
  boundaries. Leave physical tuning, sensors and paired decisions alone.
- 14–16 have strong targeted evidence. Stop recurring nominal sweeps.
  Reopen a covered path only with a specific uncovered failure or changed
  input. Host-only checks stay separate. Review uncovered code on its own
  merits, especially authoring operations that can overwrite work.
- 17–19 still need active generator, build and test-helper coverage beyond
  this transplant check. In 20–22 check current instructions and claims
  against code when they affect reproducibility or teaching. Leave guide
  prose untouched. Defer obsolete paths with a recorded reason.
- 23–26 stay open after land. Review existing simulated code only. No
  hardware, new features or drone expansion. The generator replay above
  checks a shared helper and says nothing about boat dynamics.

Close when every eligible area has source evidence or a specific justified
disposition and no independent first-pass work remains. Keep partial reads
labelled as such. Separate outstanding decisions and host-dependent checks
from that completion call. Do not use every new finding as a reason to
restart the inventory.
