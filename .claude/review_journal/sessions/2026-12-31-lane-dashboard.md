# Road lane heights, dashboard and generator handoff

Started at `ac80d2b` on review/gear-only-arbitration. Partial units
6, 9, 10, 13, 14, 17 and 18. Pinned Linux Godot 4.7.1 in a disposable
copy with the existing import cache. No gameplay or level edits.

## Bounded clipping check

[Spawn tests](2026-12-30-road-placement.md) only checked the placement
ray. For the report of occasional clipping without an exact location,
check one plausible cause, terrain rising through the driving strip.
In a temporary gdUnit case instantiate the original Level 2 and Car
Arena scenes off tree. Move Island into the test tree at its authored
transform. For each RoadPath directly under AuthoringRoot take
_build_curve_surfaces()[RoadProfile.SLOT_SURFACE] through
RoadBuilder.faces_from_surfaces. Apply the road and authoring transforms.
For all three vertices and the centroid of every triangle inside the
terrain compare HeightmapTerrain.height_at with the triangle point's Y.

| Road | Samples including repeats | Least clearance, m |
| --- | ---: | ---: |
| Level 2 RoadPath | 4040 | 0.00819 |
| Car Arena Strip | 432 | 0.20000 |
| Corners | 960 | 0.20000 |
| Winding | 816 | 0.20000 |
| Ridge | 672 | 0.06790 |
| Causeway | 304 | 0.20000 |
| IceRoad | 224 | 0.20000 |

All 7,448 samples were above the bilinear height query. Closest at
(−33.99924, 69.0272, 197.803) on Level 2. This cannot exclude clipping
between samples, on shoulders, at joins, with other meshes or in the
renderer. No specific scene or symptom to pursue further. Stop here
unless a concrete example emerges. No geometry changes.

## Dashboard bindings (b049928)

In a temporary gdUnit case instantiate boot.tscn. Use _on_vehicle_picked
to switch sedan → tractor-kenney → semi → garbage-truck → sedan-sports.
At each step confirm identity with the spawned body's telemetry. Pin
FULL → COMPACT → FULL on the same dashboard. Give each scalar bar's
telemetry field a different integer marker. Process the panel and compare
every bar against its own to_bridge_dict value. FULL counts were 4, 12,
14, 14 and 4, COMPACT always zero. The tractor chip read Fertilizer
for class 5 in both layouts. HRS and RATIO dropped off on the return to
car. The full readouts gave LIM ---, 40, 90, 85 and --- respectively.

TruckVehicle._tick_body reports the chassis interlock even while the
refuse body is offline. As documented in [Truck](../../../docs/truck.md),
BODY BUS already explains that state so INHIB is suppressed. Preserve
the outgoing value. In the scratch copy invert just the bus condition
in Dashboard._process. All 46 prior dashboard cases passed. With the
new lower-level test the mutation failed six assertions across both
densities, exit 100. Restored the file and compared source and new test
with the branch. The test also checks an online body with no interlock.

Both temporary probes passed via `bash tools/review_tests.sh` separately.
`bash tools/review_tests.sh tests/test_{dashboard,truck,contract,road,road_terrain}.gd`
passed 256/256, exit 0. The usual debugger port 0 diagnostic and known
[Linux bake differences](2026-12-29-bake-hashes.md) in the isolated copy
remain. No full run for test-only changes. No graphical, hardware or
live bridge validation. Held L1 decision unchanged.

## Generator failure to resume

In the copy only run
`node tools/godot_run.mjs -- --headless --path . res://tools/gen_rough_ground.tscn`.
Control wrote all files and exited 0. Move rough_ground_info.tres
outside the project and create a directory at that exact path. Repeat.
The tool printed cannot write for the info file, wrote rough_ground.tscn,
printed done and exited 0. The three PNGs were already written.
LevelGenIO.write_text returns void even on open failure and ignores the
store result. The same pattern appears in the car arena and skyport
scaffold paths. Eight calls in three generators. rebuild_level.ps1
uses the tool exit code for these failures. PowerShell was not run.

Treat as a separate generator batch. Propagate open and write failures
at every call site, stop later writes and suppress success on failure.
Keep the generator manifests paired per src/levels/CLAUDE.md. Compare
successful output bytes before and after in isolated directories and
exercise blocked intermediate and last files. Stop on any content
change. No transaction or rollback of earlier writes proposed.
