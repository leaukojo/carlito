# Held pad legend and safe level generation

Started at `0325536` on review/gear-only-arbitration. Partial units
8b, 10, 11, 13, 17 and 18. Linux Godot 4.7.1, isolated copies of
the project. No changes to authored scenes, input rules or contracts.

## Held L1 (ad67eb3)

User approved the [ownership refresh](2026-12-31-save-and-bridge.md#held-l1-availability).
Boot remembers bridge activity and driving ownership when it builds
the held layer. While that layer is visible, a change in either flag
refreshes it. The hint, hidden legend and overlays stay separate.

The new test in test_shell_menus failed against the original shell
(exit 100). Keep L1 down on tractor-kenney and alternate local,
fallback with pto_mode alone and local again. Driving ownership
remains local throughout. The PTO speed row now mutes and unmutes
on the same transitions where the R1 action becomes unavailable
and available. A second process frame preserves the label instance.

In a disposable shell test, keep the bridge active and alternate
fallback, gear 1 with accel 20, fallback. Confirm the layer rebuilds
once per change, no PTO mode press appears, the menu hides it through
disconnect and closing the menu restores the local legend. This checks
node state and synthetic input only. No live bridge, pad or pixels.

## Generator failures (da44fb1)

[Earlier reproduction](2026-12-31-lane-dashboard.md#generator-failure-to-resume).
Use only disposable copies. Run via
`node tools/godot_run.mjs -- --headless --path .` with the following arguments.

| Arguments | Block separately | Compared files on success |
| --- | --- | ---: |
| res://tools/gen_rough_ground.tscn | Info, scene | 5 |
| res://tools/gen_car_arena.tscn -- scaffold | Info, scene | 11 |
| res://tools/gen_skyport.tscn -- scaffold | Info, wind, current, scene | 12 |
| --script res://tools/gen_rail_level.gd | Height PNG, splat PNG, info, scene | 5 |

Replace the target with a directory and leave sentinel text in downstream
text files. Previously all three Node tools returned 0 and replaced the
scene despite failing to open the info file. The active Level 5 script
also printed done and exited 0 on all four failures. Its assertions
logged script errors, which the PowerShell wrapper detects, but only
after later writes had run. Leave the force-only island templates alone.
They explicitly discard hand edits and were not invoked.

The text writer checks open and store results and compares bytes after
close. All affected callers propagate failure. Railway uses the existing
checked PNG writer too. All twelve blocked cases exited 1, none printed
done and downstream sentinel text survived. The 33 successful output
files matched their respective baseline runs byte for byte by SHA-256.
Earlier writes are not rolled back. No disk exhaustion was induced.

### User entry point

Extracted Microsoft's Linux PowerShell 7.4.19 package temporarily
outside the project, checking its hash against the Microsoft package
index. Used `pwsh -NoProfile -File tools/rebuild_level.ps1 -Level NAME`.
For rough_ground, car_arena, level_6 and level_5, blocking the final
scene stopped the wrapper at step 1 with exit 1, before import.

All four manifests missed the generated LevelInfo file. With an added
comment in rough_ground_info.tres, the old manifest reported a fixed
point after overwriting that edit. The new snapshot preserved the
original bytes and the report identified the changed file. Also checked
the snapshot against the marked originals on Car Arena and Skyport.
Preserve a needed snapshot before retrying because a new replay replaces
it. Successful end-to-end runs covered Rough Ground and Railway. For the
other two, successful comparisons cover scaffold only.

### Railway marker drift

The unchanged generator output is not identical to the authored level.
A complete level_5 replay reported scene and rail curve changes. Its
two PNGs and LevelInfo matched. Load the scene before and after in fresh
processes, instantiate off tree and call Level.pick_spawn for each family.
These are authored marker origins in metres, before vehicle placement.

| Selected marker | Checked in | Rebuilt |
| --- | --- | --- |
| Spawn for car, truck and tractor | (−38.781, 36.737, −31.916) | (70.902, 25.500, −31.916) |
| PlaneSpawn | (49.897, 37.439, 19.077) | (98, 37.3, −2) |
| WaterSpawn for boat | (270, 1.3, 0) | unchanged |

Road forward changes from roughly +X to −Z. Plane forward changes from
roughly −Z to +X. The generator searches for a road position and hardcodes
a plane transform. Both differences predate the write checks. No spawn
change applied. See [decision](../proposals.md).

## Checks and stopping point

`bash tools/review_tests.sh tests/test_{shell_menus,pad_layer,action_registry,terrain_gen,tool_scripts,input_arbitration}.gd`
passed 280/280. Full suite passed 2702/2702, exit 0, on the final gameplay code before the Railway script and snapshot additions. Repeated all 280 focused tests on the final combined changes after resumption on January 1. All passed.
The later Railway tool change was separately exercised with the final
generator tests, compile sweep and two temporary probes, 36/36.
The rail replay changed bake inputs in the scratch copy. Restored its
original scene and curve for the tests, then ran the full replay above.
The debugger port 0 warning and the [known generated output differences](2026-12-29-bake-hashes.md)
remain. Branch pre-commit checked four fresh, three unbuilt, zero stale.

The [inventory](2026-12-31-vehicle-regen.md) remains partial. No fresh
evidence for another broad round of driving, measurement or UI tests.
Resolve the marker decision before relying on Railway replay. Reopen
other completed checks for concrete reports or changed inputs. A later
clean-environment test pass would be useful for reproducibility.
