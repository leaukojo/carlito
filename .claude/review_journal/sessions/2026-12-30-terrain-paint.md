# Terrain brush saves and undo

Started at `06b5041` on review/gear-only-arbitration. Partial units 13–15.
Linux Godot 4.7.1, isolated project copy, no edits to level sources or tracked bakes.

## Save timing and retry

The two working images survived a two-stamp stroke and the real editor
undo and redo byte for byte. On the first save both PNGs matched too.
But the serialized scene omitted the new splatmap2. Reopening in a fresh
editor lost the green weight at the centre, leaving both layers zero there.
EditorPlugin._save_external_data ran after the scene was packed.

A second test used two existing layers and forced just the second PNG write
to fail. The editor reported a file error yet save_scene returned OK. Both
dirty flags were cleared. After making the destination writable, a second
save without a stroke left the wrong bytes on disk.

The brush now listens for a terrain's editor pre-save notification while
it has a session. Assigning each imported texture clears that image's dirty
flag through the existing replacement callback. Missing paths, failed
writes and null loads leave the image pending. The brush keeps the preview
until both paint layers are clean. A save in one scene no longer flushes
other open scenes. The explicit no-argument flush_all remains available.
No changes to weights, shader, terrain generation, physics or asset formats.

## Reproduction

In a disposable copy with the kit plugin enabled, open a minimal Node3D
scene containing a HeightmapTerrain child with a ShaderMaterial, 32 m sides,
a 32×32 red RGBA PNG as splatmap and no splatmap2. Use a black 32×32
heightmap for the combined case. Run the following twice with a temporary
deferred callback in the kit plugin, first to edit and then to inspect.
Wait for EditorInterface.get_edited_scene_root() before accessing the terrain.

```sh
node tools/godot_run.mjs --timeout=55 -- --headless --editor --path . res://probe.tscn --quit-after 80
```

- Set the plugin brush target, PAINT, channel 5, strength 1 and radius 5.
  Begin at zero, apply at zero and (5,0,5), end. Compare get_data() on
  both _work_for images before and after undo/redo using the scene root's
  EditorUndoRedoManager history. For the combined case also RAISE at zero.
- Call EditorInterface.save_scene(). Check the ext_resource assignment,
  decode the two PNGs and compare their RGBA8 bytes with the stroke.
  Undo and redo after save also restored both snapshots. A fresh process
  decoded both PNGs exactly, including (0,1,0,0) in the second layer.
- With both sources assigned, paint channel 2. In a fixture subclass
  return a missing parent path for png_path_for("splat2") on the first
  save only. The second dirty flag and preview now survive. The retry
  restores both files byte for byte and clears both flags and the preview.

The dummy renderer logged a null texture_2d_get on save in both versions.
The probe's direct PNG reads also warned about export. No graphical preview,
export, failure on close or atomic multi-file recovery was verified.
A failed write still requires a successful retry before closing.

## Adjacent cases still open

**Auto-splat with unsaved paint.** Use the same stroke on the four-channel
fixture, undo any height change, press the terrain's Auto-splat tool button,
undo and redo that action, save and reopen. The centre was (0,0,1,0)
plus (0,1,0,0), total weight 2. Reproduced at the baseline after two
saves and after this fix in one. The earlier missing reference hid the
second layer on the first reload. _auto_splat only clears layer two if
the exported texture exists. The pending image is still in the brush,
dirty with a live preview. _commit_generated snapshots the exported
texture, so simply clearing that session loses information needed by undo.
See [proposal](../proposals.md). Save the scene first as a workaround.

**Converted height source.** Raise at zero on black RGBA8, save, wait 40
frames, raise at (-10,0,-10) with radius 2 and save again. At the baseline
and with the change the first disk image matched all 1024 L8 bytes and
a fresh editor saw 12/255 at centre. In the same headless editor the
re-decoded texture differed at 61 pixels, including a zero at centre.
The second save lost the first peak. Starting with the kit's native L8
kept 12/255 at both peaks. A temporary trial restoring the just-written
height image in the session after assignment also kept both peaks on RGBA.
That trial would retain images in sessions and could mask reimport problems.
No such workaround committed. Check on a real rendering backend before
changing cache lifetime. Compare texture, collision, working copy and disk
after the first save, after a second disjoint stroke and after replacing
the source externally. Stop if confined to the dummy renderer.

## Verification of 539a1f0

```sh
bash tools/review_tests.sh tests/test_terrain_brush.gd tests/test_brush_ops.gd tests/test_heightmap_terrain.gd tests/test_splat_paint.gd tests/test_terrain_gen.gd
bash tools/review_tests.sh
```

101/101 focused, 2688/2688 across 112 suites. New tests simulate the pre-save
notification with in-memory texture assignment, including an untouched second
terrain and one failed layer. Real editor probes above exercised actual file IO.
The [existing Linux output differences](2026-12-29-bake-hashes.md)
on islands 1, 3 and 4 reproduced. Moved only those newly generated ignored
files to reports/paint-bakes.nqzFK4 with hashes, restoring initial local state.
Pre-commit passed with 4 fresh, 3 unbuilt, 0 stale, 5 skipped.
