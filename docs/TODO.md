# TODO

## Web startup with a custom Godot template

Revisit lazy compilation of instanced color shaders in Godot 4.7.1's WebGL Compatibility
renderer. In `drivers/gles3/shader_gles3.cpp`, the prototype leaves the scene shader's
instanced color variant empty in `ShaderGLES3::_initialize_version`. The existing bind path
compiles the full shader on first use. Instanced depth variants keep their eager initialization.

On an RTX 4080 SUPER, three alternating fresh Chrome launches per template with the same game
pack cut median Flatland startup by 36.8% (default sedan-sports, navigation to overlay
dismissal). Seven unused program links disappear. Wheel dust and City's baked MultiMesh
scenery render correctly. The two builds match on the longest first-wheelspin, vehicle-swap
and night-transition frames and on sustained-slip p95.

Before adopting, repeat the first-use frame checks on a physical phone and weigh the startup
gain against maintaining a pinned Godot web template in CI across engine upgrades. Local
prototype artifacts, including the patch, individual timings, traces and paired screenshots,
are in `%TEMP%/carlito-gles3-471/`.

## Tractor: an R-4 industrial tyre class
A TRACTOR-fit `TyreCatalog` class beside `ag_lug.tres` (the picker shows from two): better on
asphalt/gravel, worse in field/mud; factors estimated (`docs/vehicles.md` § Tyres and surfaces).

## Tractor: moving off with the hand throttle
The powershift tractor waits for the foot pedal to move off even when the hand throttle is set
and a gear is selected. The [New Holland geared tractor procedure](https://manualzz.com/doc/54221377/new-holland-boomer-41--boomer-47-operator-s-manual)
allows the operator to set the hand throttle and then engage the clutch to move. Check how to
model that drive engagement for the powershift tractor. Review the CVT’s travel control separately.

## Investigate semi-truck gearing on loaded hill starts
Both semis use a narrower ratio spread than the Volvo ATO2612 they draw on
(6.50 to 0.69 versus 11.73 to 0.79, [source 94](sources.md)). Does this limit
their ability to pull away uphill with the loaded box trailer? Compare wheel force
and the steepest grade each can start on against a real rig at a similar gross weight.
Account for engine torque, final drive, tyre radius, clutch slip and available grip.
Use the [launch and gradeability measurements](vehicle_measurements.md) as a baseline.

## Truck: the tipper trailer's own bridge command
Over the bridge, a semi's tipper borrows the refuse body's `body_cmd` (Lift/Dump raise, contract
v69; `semi.gd`'s spool). Better design: a truck `tip_cmd` "in" signal (Lower / Hold / Raise, a
body-builder control on the chassis network), with its own sloppyCAN panel row, read by
`semi.gd` in place of `body_cmd`; drop the borrowed sentence from `body_cmd`'s description.

## Touch: the engaged DIFF LOCK caption overflows its pad
"DIFF LOCK ON" is 104 px in Barlow at `UiTheme.FS_BODY`, over the 96 px `BTN_SIZE` pad
(`touch_controls.gd`, `_show_on`); a wider pad or a shorter engaged caption.

## Guide, forces widget: the sedan tips forwards at full brake

At 90 % brake or more the page lifts the `sedan`'s rear wheels ("close to tipping over
forwards"). The game doesn't: its full-pedal stop (`docs/vehicle_measurements.md` § Braking)
stays just under the rear's lift point, the rear barely loaded. The Kenney body's rear unloads at
(CoM-to-front-axle / CoM height) times g, about its tyres' grip (CoM 0.63 m behind the front
axle, 0.61 m high, 1.58 m wheelbase; a real sedan's point is about twice its grip, from memory).
The game's `load_sensitivity` (`RayWheel.load_scaled_mu`) keeps the loaded fronts under that
line; the page leaves load sensitivity out and brakes past it. The same short body exaggerates the
"Braking in a turn" example. Investigate: port `load_scaled_mu` into `docs/guide/widgets/forces.js`'s
tyre model, re-check every example (each must still show what its name says) and the arrow
sums, drop load sensitivity from the page's "What this page leaves out", and consider one
sentence on the Kenney cars' short wheelbases.

## RAMN firmware: gear bytes past 6 (outside this repo)

Carlito's `gear` byte runs D1-D24 (contract v52), and sloppyCAN reads its top off the contract
(`docs/vehicles.md`, `Drivetrain`). RAMN's shift joystick stops at `MAX_GEAR_VALUE` 0x06 (`../RAMN/firmware/RAMNV1/Core/Inc/ramn_vehicle_specific.h`).
Raise it to 0x18, then check the joystick step and top clamp (`ramn_sensors.c`), the random shift
(`ramn_simulator.c`), SPN 525 / 523's +125 offset (`ramn_can_database.c`), the DBC ranges
(`misc/busmaster_ramn*.dbc`), and the CARLA scripts' `control.gear` (`scripts/carla/`).

Flash it only after Carlito's gear contract is on stable: an older Carlito reads a manual-mode
drive byte past 6 as N (`Drivetrain.normalize_byte`).

## Truck trailer bus (ISO 11992-2, sloppyCAN side)

ISO 11992-2 is paywalled, so EBS21 (PGN 768) and EBS22 (PGN 65220) come from secondary sources
only, and the trailer's axle load and brake demand aren't sent: no open source gives their scaling.
