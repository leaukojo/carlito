# Terrain selection during a stroke

Started at `04e5bf6` on review/gear-only-arbitration, fixed in `701b5fb`.
Partial units 13 and 15. Auto-splat and stale scatter additions remain pending.

## Reproduction and outcome

Use the [isolated kit setup](2026-12-30-terrain-paint.md) with a temporary
deferred plugin callback and two root-owned 32 m HeightmapTerrain nodes.
Use 32×32 in-memory textures. Start with a red-channel splat and black
height on A, blue-channel splat and white height on B. Compare full bytes
of the brush's height, splat and splat2 working images on each.

```sh
node tools/godot_run.mjs --timeout=55 -- --headless --editor --path . res://probe.tscn --quit-after 180
```

1. Select A through EditorInterface, use Paint channel 5, radius 3,
   strength 1. Send a left press at viewport centre through handle_input
   with a camera at (0,20,0) facing down. Confirm A changes.
2. Select B and wait a frame. Move the camera 8 m along X and send
   mouse motion with left held, then release. Undo and redo through the
   scene's editor history. Repeat for Raise.
3. At baseline the held motion painted B. Undo restored neither terrain
   for both modes. The original before image was being written into B.
   The fix ends the live stroke on A before selection changes the target.
   Both modes left B identical across motion, release, undo and redo.
   Undo restored A's initial bytes and redo restored its edited bytes.
4. Separately open a second scene with EditorInterface.open_scene_from_path
   before release. The baseline left the drag active with no undo on return.
   Simply ending the drag in set_target recorded the action on the new tab.
   The detached terrain and its owner both reported history 0 instead of
   history 1. The editor had switched active roots before selection cleared.
   Capture only the edited regions and register their action once when the
   detached node re-enters. Both modes left the second history empty and
   restored the initial pixels on undo after returning. Sculpt redo also
   matched the edited snapshot.

This preserves edits already applied by the brush. Scatter differs because
a [scatter drag](2026-12-30-scatter.md) has only a temporary preview.
There is no new cancellation policy. Registration waits until re-entry for
an inactive scene. Closing it without returning was not verified. No
graphical viewport inspection or unsaved-close guarantee.

## Checks

```sh
bash tools/review_tests.sh tests/test_terrain_brush.gd tests/test_brush_ops.gd tests/test_scatter.gd tests/test_heightmap_terrain.gd tests/test_splat_paint.gd
```

The baseline regression caught both the incorrect target and changed
second image. The final tests intercept only history registration and
simulate projection and target availability. They also switch brushes
between detach and return and check repeated entry records only once.
101/101 passed on Linux Godot 4.7.1. No full rerun for addon-only edits.
The [known bake differences](2026-12-29-bake-hashes.md) recurred on
islands 1, 3 and 4. Set aside only newly generated ignored copies with
hashes in reports/terrain-switch.d4bhdL. Restored check reported 4 fresh,
3 unbuilt, 0 stale and 5 skipped. No level or manifest edits.
