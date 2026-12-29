# Carlito

An ultra-lightweight, general-purpose vehicle simulator that runs in a web browser.

**Try it:** [leaukojo.github.io/carlito](https://leaukojo.github.io/carlito/)

**Mechanics guide:** [leaukojo.github.io/carlito/guide](https://leaukojo.github.io/carlito/guide/)

<table>
<tr>
<td><img src="docs/img/screenshot_1.jpg" alt="Carlito screenshot 1"></td>
<td><img src="docs/img/screenshot_2.jpg" alt="Carlito screenshot 2"></td>
</tr>
<tr>
<td><img src="docs/img/screenshot_3.jpg" alt="Carlito screenshot 3"></td>
<td><img src="docs/img/screenshot_4.jpg" alt="Carlito screenshot 4"></td>
</tr>
<tr>
<td><img src="docs/img/screenshot_5.jpg" alt="Carlito screenshot 5"></td>
<td><img src="docs/img/screenshot_6.jpg" alt="Carlito screenshot 6"></td>
</tr>
</table>

## Why

Open-source vehicle simulations like [CARLA](https://carla.org/) and [AWSIM](https://github.com/tier4/AWSIM) require installing heavy software on a PC with good specs. Sometimes you just want a quick simulator in a web browser, for classrooms, workshops or competitions. Carlito targets 60 fps in a smartphone's web browser, with no install necessary.

It is built with the open-source game engine Godot using CC0 assets, so levels and vehicles are easy to add.

## Instrumentation

Carlito can interact with external tools using a JavaScript bridge.
The main use case of Carlito is to help people learn standard CAN-based (Controller Area Network) protocols (J1939, ISOBUS, NMEA2000, etc.).
You can interact with simulated CAN buses using [sloppyCAN](https://github.com/leaukojo/sloppycan) or [RAMN](https://github.com/ToyotaInfoTech/RAMN), directly from your web browser (links below). Carlito features some simple CAN challenges (e.g., accelerate to reach the finish line, maintain a fixed speed, follow a GPS route).

## Deployed builds

| | URL |
|---|---|
| Stable | [leaukojo.github.io/carlito](https://leaukojo.github.io/carlito/) |
| Dev | [leaukojo.github.io/carlito/dev](https://leaukojo.github.io/carlito/dev/) |
| SloppyCAN (no hardware required) | [leaukojo.github.io/sloppycan](https://leaukojo.github.io/sloppycan/) |
| RAMN Bridge (hardware required) | [leaukojo.github.io/sloppycan/carlito-bridge.html](https://leaukojo.github.io/sloppycan/carlito-bridge.html) |


## Supported vehicles

| Vehicle | Details | Targeted CAN traffic |
|---|---|---|
| Car | Sedan, sports, SUV, van, pickup, race | RAMN |
| Truck | Tractor unit with coupled semi-trailers: box, flatbed, tanker, tipper | J1939, ISO 11992-2, CiA 413, CiA 422 (CleANopen)|
| Tractor | Three-point hitch with four ISOBUS implements: plough, harrow, mower, spreader | ISO 11783 (ISOBUS) |
| Boat | Buoyancy, pitch and roll, and rudder | NMEA2000 |
| Drone | In development (Self-levelling quadcopter) | DroneCAN |
| Plane | In development (Throttle, elevator and flaps, airframe) |  CANaerospace |
| Train | In development (Rail-guided on a closed loop) | CiA 421 |



## Building from source

On Windows, use Godot 4.7.1-stable and follow the [per-clone setup](docs/machine_setup.md). Setup imports the assets and bakes the island levels. Open the project in Godot and press F5 to drive.

For a local web build, install the matching Godot web export templates and create the `build/web/` directory. Export the main game and the island packs together, then serve that directory over HTTP. Flatland loads from the main pack alone. Select an island to check that its pack loads too. [Local web export commands](docs/deploying.md#level-packs)

If you want to contribute, see `docs/TODO.md` for a list of current issues. If you want to make a new level, or understand how the game is built, see the guide's [Inside the project](https://leaukojo.github.io/carlito/guide/#how-its-built) pages (`docs/guide/how-its-built.md`, `docs/guide/making-a-level.md`).

## Working on Carlito

Start with the [project rules](.claude/CLAUDE.md) and the `CLAUDE.md` files along the path you change.
For “continue reviewing”, follow the [review procedure](.claude/skills/review-continue/SKILL.md)
and [journal](.claude/review_journal/summary.md). These are ordinary Markdown files. No assistant plugin is required.

## Credits

- [**Kenney**](https://kenney.nl) (CC0) for almost all of the art: City Kit (Roads,
  Suburban, Commercial, Industrial), Racing Kit, Watercraft Pack, Nature Kit props, Train
  Kit, and the Car Kit.
- [**Godot Engine**](https://godotengine.org) (MIT), including the web export template that
  makes the no-install part possible at all.
- [**gdUnit4**](https://github.com/MikeSchulze/gdUnit4) (MIT), vendored at
  `addons/gdUnit4/`, running the pure-logic test suite in CI.
- [**Dechode/Godot-Advanced-Vehicle**](https://github.com/Dechode/Godot-Advanced-Vehicle) and
  [**Tobalation/GDCustomRaycastVehicle**](https://github.com/Tobalation/GDCustomRaycastVehicle)
  (both MIT), studied as references for the raycast suspension, slip-curve tires and
  drivetrain in `src/vehicles/base/`. No code was copied.

## License

Code is MIT, see [LICENSE](LICENSE). Bundled art and audio assets are CC0.
