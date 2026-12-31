# Road and tile terrain writes

Diagnosis at `e3029bc`, partial units 13–15, Linux Godot 4.7.1.
Only the journal changed. Both the road and tile paint buttons can
discard unsaved brush work outside the paint footprint.

## Reproduction

In a disposable project copy enable the kit and open a scene with three
root-owned 64 m square HeightmapTerrain nodes at X=0,100,200. Use separate
65×65 black L8 and red RGBA8 PNGs, kit import settings, no second layer.
Use the authoring group on the root. Add a default RoadPath at (0,2,0)
and one GridMap box (8,0.2,8) centred at (100,2,0). Leave the third pad
clear. Use a temporary deferred kit callback after scene load.

```sh
node tools/godot_run.mjs --timeout=55 -- --headless --editor --path . res://probe.tscn --quit-after 180
```

1. On each terrain use the plugin brush at local XZ (−25,−25), radius 3,
   strength 1. Begin, stamp and end a Raise then a Paint stroke on channel 5.
   Sample pixel (7,7) of all three working images. Deselect the brush.
2. On the road call _conform_terrain then _paint_splat. On the tile call
   TileConform.conform_all then paint_all. For each operation check the
   action name, sample after commit and after scene-history Undo, then redo.
3. Save with EditorInterface.save_scene and reopen in a fresh process.
   Repeat with a save before step 2 and with black RGBA8 height input
   instead of L8. The first reload probe logged a type error after all three
   samples by continuing onto the road node. Restricting readback to the
   three terrains and repeating confirmed the same result without it.

## Observations

Both affected pads gave the same values. The control reloaded at height
12/255 and upper green 255/255 in every run. The sampled lower layer was
zero after brush paint. The two paint operations left it zero, so losing
upper green left the entire eight-channel pixel without weight.

| Inputs | Upper green after reload | Height byte after reload |
| --- | ---: | ---: |
| Pending, native L8 | 0 | 12 |
| Saved first, native L8 | 255 | 12 |
| Pending, converted RGBA8 | 0 | 0 |
| Saved first, converted RGBA8 | 255 | 0 |

Paint cleared both paint dirty flags. Undo did not bring back the pending
upper weight. RoadPath._paint_splat and TileConform.paint_all read the
exported textures. They create a blank upper image for channel 6 when
the terrain has no assigned second layer. HeightmapTerrain._commit_generated
snapshots only the assigned sources. Assignment invalidates the brush's
working copies. The pending upper image is absent from both snapshots.
See the [approval proposal](../proposals.md).

Conform cleared only height dirtiness. Both code paths read _read_image.
The [converted height anomaly](2026-12-30-terrain-paint.md) also affected
the untouched control's cached height immediately after saving. Only the
control kept its peak on disk after Conform ran elsewhere. A save-first
guard alone would not solve that. Keep the rendering-backend check open.
The dummy renderer logged its known texture_2d_get error during scene save.
No graphical claims. No confirmed L8 loss or change proposed for Conform.
