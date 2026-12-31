# Road and tile paint, outgoing telemetry and held controls

Started at `3075732` on review/gear-only-arbitration, Linux Godot
4.7.1. Partial units 8b–15. No gameplay, contract or transport changes.

## Approved paint guard (574fdbd)

The [original probe](2026-12-31-road-tile-writes.md) lost upper-layer
paint even away from a road or tile. Both commands now check terrains
with pending paint first. Run the normal rasterizer on isolated images
for those terrains. A nonempty footprint with a writable target path
warns and returns before any commit. Empty footprints drop out. The
other terrains keep their original order and their existing decode,
PNG and per-terrain undo paths. A height edit alone still blocks
Auto-splat, which reads height, but allows road and tile paint.
This protects against pending paint loss. It does not roll back I/O
errors during writes.

The new test in test_terrain_brush uses a GridMap, two terrain nodes and
a commit spy. It failed against the original scripts (exit 100) for both
lower and upper paint. On the corrected code neither target commits.
Moving the dirty second target outside the footprint allows the first
through with its height edit still pending.

In a disposable checkout run the plugin probe from the original session
via `node tools/godot_run.mjs --timeout=55 -- --headless --editor --path . res://probe.tscn --quit-after 180`.
Native L8 only. After the refused paints, save and reopen in another
process. All three pads retained upper green 255 and height 12 at (7,7).

For the multi-terrain case take the same pads at X 0, 100, 200. Draw
from X −10 to 110 at Z 0 and put one 8 m box tile on each of the first
two centers. Give Pad0 a height edit only and paint Pad1 and Pad2 as
before. Clear selection. Each command named Pad1 and left the scene
history version, both layers' working and source bytes, and PNG checksums
unchanged across all three. Save, edit height on Pad0 and paint only
Pad2, then retry. Both commands wrote two undoable actions, preserving
Pad2. No broad bounds approximation or second rasterization.

For each saved-first command separately compare against the original
scripts. All 18 sampled hashes (working bytes, file checksum and source
bytes per layer per pad) and their deltas after two undos agreed. **Undo
parity is not proof of restoration.** On this dummy renderer the baseline
and final code both left painted pixels on existing textures after undo.
Undo of a newly created layer cleared its assignment and left the PNG.
Duplicating even clean images in an exploratory version changed immediate
texture readback despite identical PNGs. Restrict isolation to preflight.
Scene saves also logged the existing dummy texture_2d_get error. Verify
undo and redo on a graphical editor before changing that independent path.

## Bake and regression checks

RoadPath is a dependency of six levels. In separate copies use
`node tools/godot_run.mjs -- --headless --path . res://tools/bake_levels.tscn`
in registry order before and after. Both reported 7 baked, 5 skipped,
0 failed. Compare generated manifests with only input_hash excluded.
All seven canonical output hashes and stats matched between runs.
Refresh only the six changed input hashes from the corrected bake.
Keep the tracked output hashes, including the [known Linux differences](2026-12-29-bake-hashes.md)
for 1, 3 and 4. No binary equality or authoring-host reproduction claimed.

`bash tools/review_tests.sh tests/test_{terrain_brush,heightmap_terrain,road,road_terrain,splat_paint,paint_asphalt,bake,boot_params,contract}.gd`
passed 258/258. Final `bash tools/review_tests.sh` passed 2699/2699, zero
skipped, exit 0. The runner logged the usual localhost port 0 debugger
diagnostic. With generated test copies present, check_bakes flagged the
same three outputs. Moved only those new ignored binaries aside under
reports/paint-guards.sJz0ru with checksums. The pre-commit gate verified
the original layout with four fresh, three unbuilt, zero stale and five
skipped. No output hash or validation rule changed.

## Outgoing simulated bridge

Read Bridge, its contract parser and head include alongside Boot's
load, bind, replacement, retry and end paths. Vehicle replacement
synchronously emits vehicle_changed. Boot binds again after the new
spawn, clears telemetry before removing a level and clears the challenge
before ending its runner. The reference is resolved once at bind. The
family used for filtering comes from GameState at publish time.

In a disposable copy replace only the final JavaScript call in _publish
with a capture of both JSON arguments, cleared before each call. Add
one probe to test_shell_menus using its _booted and _run_challenge.
Run the suite via godot_run.mjs --tests with --headless
--ignoreHeadlessMode --fixed-fps 60 and -a tests/test_shell_menus.gd.
81/81 passed. No live transport. The malformed course intentionally
logged the load error. In every bound case the telemetry reference
was the active body's.

| First sample | Out fields | km/h | Challenge |
| --- | ---: | ---: | --- |
| Truck home level, default car, set speed marker | 28 | 71 | false |
| set_vehicle semi-conventional | 47 | 0 | false |
| Set truck marker 72, start car_start_up | 28 | 0 | running at 0 |
| Advance runner 0.25 s | 28 | 0 | running at 0.25 |
| Start a duplicate def with missing user://absent_course.tscn | 28 | 0 | failed at 0, did not start |
| End challenge | 28 | 0 | false |
| Unbind HUD | no publish | — | — |

`node tools/check_head_include.mjs` passed. One compatibility caveat
for future paired work. Evaluate the head script in Node's vm with a
stub window.addEventListener and parent. Feed valid carlitoInput objects
with values {accel:10}, initially unstamped, then version 69 and a
64-character dummy hash, then version alone, then neither. Observed
0/empty then 69/dummy three times. Missing fields retain earlier
metadata. A peer changing stamp conventions within one page could
misattribute a warning. No evidence the current peer does this. Check
whether stamps are per message or per session before any paired change.
No live browser, peer or physical bus verified.

## Held L1 availability

The dashboard's AUTO HOLD lamp deliberately checks any live bridge,
including fallback, matching InputRouter._apply_auto_hold. The held
pad legend has a different problem. PadLayer resolves presses against
current ownership. Boot rebuilds PadLegend on layer changes, menu return,
device and vehicle changes but misses bridge transitions.

In a disposable gdUnit suite instantiate boot.tscn, pick tractor-kenney
and call _pad._set_l1(0, true). Read the PTO speed Label's
theme_type_variation and ActionRegistry.pad_press("r1", true,
boot._pad._context(), false) after three process frames per step.
Set Bridge._active and _inbound to true and {"pto_mode":1} for
fallback, false and {} for local. InputRouter.bridge_drives stayed false.

| Step | Action | Label variation | Trial |
| --- | --- | --- | --- |
| Local | pto_mode | default | default |
| Fallback, still held | none | default | Muted |
| Release and press again | none | Muted | Muted |
| Disconnect, still held | pto_mode | Muted | default |
| Release and press again | pto_mode | default | default |

The [proposal](../proposals.md) trial refreshed only a visible held
legend when either ownership flag changed. Actions were identical.
The probe plus test_pad_layer and test_action_registry passed 58/58
via review_tests.sh in the copy. Label state only, no graphical or
physical controller check. No trial edits retained on the branch.
