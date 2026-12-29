# First-pass inventory and tanker timing

At 3f89c12 the four targeted checks have evidence of their own. The broader
review remains open. A blank Reviewed at means no complete read recorded.
Use the [unit map](../summary.md#unit-map) and skip paths already supported by
the linked evidence. A passing suite alone does not complete a unit.

- 1–4e2 have recorded reads. Keep the existing decisions and deferred work.
- 5–9 and 11–13 have partial reads. Include the touch lock and retry work
  when scoping 10. Unit 7's targeted pass leaves the hitch and catalog tests
  to reconcile. In 9 use local simulated data only. Defer paired changes.
- 14 and 18 have narrow bake or startup evidence. Keep host-dependent checks
  separate. 15, 16a–f and 17 still need reads. Include
  `src/vehicles/vehicle_catalog.gd` with 17, outside the family directories.
- 19–22 stay open. Read current supporting docs alongside code. Leave guide
  prose untouched. Exclude the Godot 3 backup and third-party code.
- 23–26 remain open after eligible land work, including simulated BETA
  telemetry. No sensor changes. Revisit the [sensor report](2026-12-29-sensor-fidelity.md)
  before programmable ECU work.

## Unit 19 cross-check

Of 110 tracked `tests/test_*.gd` suites, 43 fall outside the unit map's
explicit filenames and globs. Suggested companion reads below use stems
without `test_` or `.gd`. Cross off prior evidence before reading. These are
ownership hints, not 43 confirmed gaps.

- 7 — `hitch_linkage`, `implement_catalog`, `three_point_hitch`.
- 8–11 — `action_registry`, `chassis_view`, `debug_overlay`, `pad_diagram`, `pad_layer`, `preview_framing`, `shell_menus`, `touch_controls`, `ui_glyphs`, `user_settings`.
- 12 — `car_arena_briefings`.
- 13 — `carlito_groups`, `collision_layers`, `current`, `infinite_world`, `level_packs`, `level_shot`, `level_vehicle_spawn`, `rough_ground_layout`, `shader_warmup`, `surface`, `wind`, `world_bounds`, `world_conditions`.
- 14–15 — `brush_ops`, `card_import`, `heightmap_terrain`, `paint_asphalt`, `road_ports`, `road_terrain`, `scatter`, `splat_paint`, `terrain_gen`.
- 17–18 — `export_filter`, `family_content`, `project_settings`, `tool_scripts`.
- 25–26 — `plane`, `rail`, `train`.

Pair the four helpers in tests with their callers too. They are
`catalog_specs.gd`, `level_fixtures.gd`, `router_fixtures.gd` and
`trailer_swing.gd`.

## Units 5 and 6, tanker

The old tests reject using lateral acceleration for surge, but they supply
longitudinal acceleration directly or preload the displaced mass. Moving
`tick_body(delta)` just before the speed difference in `TowedBody.tick_towed`
let all 179 towing cases pass with a one-tick delay.

79112ad exercises the real tanker on a quarter-turn heading at 60 Hz.
Scripted forward speeds of 0.2, 0.2 and 0.1 m/s give physical COM offsets
of +1.061, 0 and −1.061 mm along local Z. Reset and one idle tick give zero.
With the ordering fault the first offset was zero and all three moving
checks failed (trailer suite exit 100). Both temporary mutations restored.
No production defect reproduced. This isolates tick order without a road
stop, live connection or hardware validation.

Godot 4.7.1, `bash tools/review_tests.sh tests/test_tow_host.gd tests/test_trailer.gd tests/test_drawbar_trailer.gd`
passed 180/180, exit 0, zero test orphans. Existing debugger, invalid-scene
and shutdown diagnostics remain (178 ObjectDB instances, 119 resources).
No runtime changes or full suite run.
