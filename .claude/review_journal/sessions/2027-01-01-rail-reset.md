# Railway reset and reverser

Partial 8b/26 at 02f6a5c. Pinned Linux Godot, checked-in Level 5
scene (compared bytewise), disposable project. Synthetic bridge
dictionaries only. No hardware, external sender, graphics or scene edits.

## Reproduction

In a temporary GdUnit suite instantiate Boot as in test_shell_menus,
add it to the tree, call _on_level_drive_chosen with
LevelRegistry.home_of("train"), "bullet", null. Check _has_rail.
Set Bridge._active, call Boot._on_gearbox_picked(true) and check
InputRouter.manual_gearbox() is still false. For each row respawn
through Boot, supply Bridge._inbound with key 3, pantograph 1, doors 1,
accel 100 and the indicated gear unless overridden. Advance InputRouter
then the vehicle via _physics_process(1.0 / 60.0) for 90 ticks.
Read gear through Bridge._telem.to_bridge_dict(), current in amps,
and signed head velocity from TrainSim in m/s. Then run 30 ticks
with key 3, pantograph 0, doors 1, brake 100 and gear 0 before repeating.

| Input | Engaged on first tick | First current | Head velocity after 90 ticks |
| --- | ---: | ---: | ---: |
| D1 | 1 | 1000 | 1.2141 |
| R | 255 | 1000 | −1.6874 |
| Explicit 0 | 1 | 1000 | 1.2141 |
| Gear absent | 1 | 1000 | 1.2141 |
| D1, key 2 | 1 | 0 | −0.2233 |
| D1, pantograph 0 | 1 | 0 | −0.2233 |
| Explicit 0, force manual in router as control | 0 | 0 | −0.2233 |

The unpowered consist rolls on the grade. Check traction using current
and gear, not motion alone. Each brake run vented the pipe below 5 bar
and cut current. Every respawn restored the loco transform, all five
speeds to zero, the cached telemetry instance with zero motor current
and coupler force, and a charged 5 bar pipe. BaseVehicle samples motion
before TrainVehicle advances the consist. At tick six in D, the doors
still reported open at the sampled 0.272 m/s while the new head speed
was 0.327 m/s. The door bit agreed with the published speed and closed
on crossing 0.3 in that reading. No separate timing change recommended.

## Decision

[Rail rules](../../../docs/rail.md) say a bridge N with accelerator
held pulls nothing. test_train._bridge_traction forces manual. In play
FamilyGearbox excludes the train, so Boot always picks automatic.
BridgeSource.poll defaults absent gear to zero. InputRouter.arbitrate_bridge
then treats zero as no opinion and requests D1 under accelerator. The
reverser correctly obeys the already engaged D1. Changing only the
force model would leave the dashboard and gear output wrong.

[Decision needed](../proposals.md). Preserve the raw presence distinction
if correcting the request. Confirm sender semantics first. Gear alone
without a driving control still goes through blend_local_driving.

Ran bash tools/review_tests.sh with tests/test_{train,rail,input_arbitration}.gd
and the temporary probe, 162/162 exit 0. The probe asserted reset,
reader identity, gearbox gating and braking and logged the table.
No failing test committed. Stop here on train controls. The remaining
[inventory](2026-12-31-vehicle-regen.md) is partial. Repeating nominal
runs looks low yield. Prefer checking that a clean checkout can run
the core regressions reproducibly when infrastructure work is in scope.
