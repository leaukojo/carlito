# Level transitions, vehicle controls and pending loads

Started at `b610670`, review/gear-only-arbitration, Linux Godot 4.7.1.
Partial reads of units 11 and 13 with the garage and input consumers.
No crosswind, contract, guide or hardware changes.

## Home-level attachment check

LevelRegistry sends both towing families to Flatland. LevelInfo allows
by family and Flatland has a spawn for each. The selector takes the
chosen id from its preview, the level accepts the initial variant and
Boot consumes the pending attachment after the level's synchronous
spawn. No supported combination required a fallback to another family.
Do not add another catalog gate for an invented mismatch.

In an isolated headless gdUnit run, add boot.tscn, use memory-only
UserSettings, pick manual on the default car, then open the garage via
`_open_vehicle_select`. Use the selector family, variant and attachment
handlers, emit DRIVE and confirm LOAD. Visit boat-speed-a on Open Sea,
semi-conventional with tipper on Flatland, the boat again and tractor-cvt
with farm_tipper on Flatland. Select MANUAL wherever offered. Both
attachments survived and after SPAWN_COUPLE_TICKS the semi supplied
PTO and lift and the farm tractor supplied SCV and lift. The family
allow-list and spawn checks also run in test_shell_menus.

## Gearbox decision pending

On each transition call `InputRouter._local_tick(1.0 / 60.0)` and
`boot._touch._process(0.0)`. Read gear_auto and visibility of the
gated shift row. Keep MANUAL selected throughout. The first car was
manual. The first boat was also manual with shift controls shown.
Both returning road vehicles were automatic with the shifts hidden,
including after coupling. The second boat correctly used automatic.
Choosing Open Sea then Flatland via `_on_level_chosen` also left the
car in automatic despite the retained manual preference.

Garage confirmation emits the gearbox choice before loading the home
level. Boot applies it to the outgoing family. The new level spawns
before Boot connects vehicle_changed, so the usual family check never
runs. In a scratch copy, a call to `_apply_gearbox()` just before
`_bind_hud()` in `_finish_load` corrected all six failing observations
(including repeated checks after coupling). The boat had no shift
controls and the truck, tractor and returning sedan were manual.
Restored the scratch file. See [proposal](../proposals.md) before
changing local or simulated bridge gear interpretation. No behavior
change committed. A second isolated run also passed AUTO and MANUAL
on a same-level pickup swap, Open Sea and Flatland level picks, and
the opposite transmission in car_start_up or car_manual_gearbox with
the preference restored on exit. No live bridge was used.

## Outgoing trailer decision pending

The garage can place the new body on the old trailer. In Flatland
start with a semi and box or tractor-cvt and farm_tipper. Await
SPAWN_COUPLE_TICKS + 3 physics frames. To reproduce a rig stopped
across the marker, subtract 4 m from the chassis spawn Z and respawn
the rig, then wait four physics frames. Through Boot's garage select
car, sedan, DRIVE. After a process frame and a physics frame, respawn
the sedan and compare Y with a fresh rest transform at the marker.
Repeat with 8 m as a clear control.

| Outgoing rig | Stored and repeated Y at 4 m | Clear at 8 m | Fresh ground Y |
| --- | ---: | ---: | ---: |
| Semi and box | 2.850195 | 0.128480 | 0.128480 |
| CVT and farm tipper | 1.986141 | 0.128480 | 0.128480 |

The departing chassis leaves the tree immediately. TowHost exits
with uncouple(false), queuing its sibling trailer for deletion while
the trailer is still in the tree. The ground ray includes VEHICLE and
excludes only the replacement body. Its first result becomes the saved
pose. Both 4 m controls failed with the cache fix present. In isolated
trials override release_level_items on each towing chassis to uncouple
its non-null host before Level removes the chassis. The trailer was
then outside the tree and queued, and all four placements and repeated
respawns gave 0.128480 m. Restored trial files. The imposed poses test
placement, not stopping or driving physics. A preliminary isolated
direct swap terminated on a resource-load error during shutdown.
The garage runs explicitly drained the pending loads before exiting
and gave the expected assertion failures then clean passes.
See [proposal](../proposals.md).

## Shell fixture (9608ba0)

The fixture assumed every load waited on a rendered frame. With the
headless runner, Boot already completed the initial load. Count direct
Level children excluding those queued for deletion. The old helper
left two active on entry and three after starting car_start_up.
The helper now lets Boot perform headless loads and only completes
a pending load directly on the rendered path. The challenge tests
use the real start handler, including their custom definition, and
the trailer test uses the home-level callback. Assertions check one
active level at entry, after replacement and after a challenge load.
The focused suite passed 102 cases before the cache regression.

## Pending variant scenes (314815b)

In an isolated Flatland instance, record the initial pending paths,
call `set_vehicle("tractor-cvt")` before the first process frame, then
allow frames until the pending list empties. Before, all 14 pending
cars entered the cache alongside the other tractor. After, only the
other tractor remained. This measures references retained by Level,
not total process memory or frame rate. The isolated probe logged
shutdown warnings on both versions (179/178 ObjectDB instances and
119 resources).

The list of outstanding requests still owns every matching get, including
on exit. Only the current family's requested paths have slots in the
warm cache. A switch back can reuse a pending path. The regression
explicitly requests a sedan and a tractor even on a warm runner, then
checks both loader statuses and which scene survived. Removing only
the current-path check in an isolated copy failed just this test.
The single-threaded web exclusion is unchanged.

## Verification

```sh
bash tools/review_tests.sh tests/test_level_vehicle_spawn.gd tests/test_shell_menus.gd tests/test_boot_params.gd tests/test_level_packs.gd
bash tools/review_tests.sh
```

Focused run passed 103 cases with zero orphans and exit 0. The runner
logs the port-zero diagnostic and deliberate missing scene and marker
errors. Full run passed 2,683 cases in 111 suites with zero skips,
flaky tests or orphans, exit 0. Flatland startup passed 120 headless
frames through godot_run and the error verdict.

The pre-commit bake check found the [known output mismatch](2026-12-28-level-warm.md)
on ignored island 1/3/4 scenes. These files were present during the
tests. Runtime level.gd is outside the bake inputs. Preserved the
three generated files and hashes locally in reports/transition-bakes.d9ql1Z
and left tracked assets and manifests intact. The check then reported
4 fresh, 3 unbuilt, 0 stale and 5 skipped. This does not establish
reproducible island outputs. No browser or rendered-path verification.
Next use a fresh, matching road scene for the placement check in the
[queue](../summary.md).
