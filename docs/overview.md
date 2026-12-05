# Carlito — Architecture Overview

Start with the [project rules](../.claude/CLAUDE.md) and the owning directory's `CLAUDE.md`.
For setup see [Machine setup](machine_setup.md). The backlog is in [TODO](TODO.md).
For vehicle figures see [Measurements](vehicle_measurements.md) and
[Sources](sources.md). Serve the [player guide](guide/index.md) with `npx serve docs/guide`.

## The big idea: one contract, everything flows through it

`contract/carlito_contract.json` defines the signals. The Contract autoload validates them,
the dashboard builds lamps and bars from them, and the bridge publishes telemetry by name.
sloppyCAN consumes a generated JS copy. See [Signal contract](systems.md#signal-contract).

## Runtime data flow

```
sloppyCAN (browser JS)                         Godot game (wasm)
     |  postMessage {carlitoInput}                  |
     v                                              v
window.__carlito stash  --poll 60 Hz-->  Bridge autoload
                                              |
                                        InputRouter  <-- keyboard / touch / gamepad
                                              |   (ALL input arbitration lives here, pure + tested)
                                              v
                                        one VehicleInput
                                              |
                                        BaseVehicle (RigidBody3D)
                                              |
                                        VehicleTelemetry (read from the sim, never faked)
                                              |
Bridge --publish 20 Hz--> window.__carlito.publish() --> postMessage {carlitoOutput}
```

See [Runtime systems](systems.md) for input ownership and transport.

## Vehicles

- A variant can reuse its family's behavior with a spec and a scene. The shared framework
  lives in `src/vehicles/base/`. [Vehicle framework and family references](vehicles.md)
- `BaseVehicle` is family-agnostic; `WheelDrive` is the wheeled ground-drive half it owns.
  Subclasses hook `_make_telemetry()`/`_tick_extras(input, delta)`: `TractorVehicle`,
  `TruckVehicle`/`SemiTractor` (J1939), `BoatVehicle` (buoyancy), `DroneVehicle` (DroneCAN),
  `PlaneVehicle` (CANaerospace), `TrainVehicle` (rail spline).
- `VehicleCatalog` maps variants onto families (V cycles variants, E cycles
  attachments via `cycle_implement()`); contract/dashboard/bridge see only the family. Tire
  grip is per-surface via `Surface` (`HeightmapTerrain.channel_surface`).

### The tractor and the truck

Tractor (20 ISOBUS signals) and truck (J1939 chassis; per variant a CANopen body network, an
ISO 11992 trailer bus, or none): `docs/tractor.md`, `docs/truck.md`.

## Levels and the authoring kit

- A level is a `Level` script + `LevelInfo` resource (allowed vehicles) + `VehicleSpawn`
  markers, registered in `LevelRegistry.LEVELS`; the shell (`boot.gd`) boots straight into one.
- Authored with the kit (`kit/` + `addons/carlito_kit`): heightmap terrain with color-splat
  ground, GridMap palettes, `KitPiece` prefabs, seeded scatter, spline `RoadPath` roads
  (rails via `RailProfile`). Walkthrough: `docs/guide/making-a-level.md`; reference:
  `docs/level_kit.md`.
- The bake tool merges render meshes per chunk and welds drivable geometry into one
  level-wide collision body, input-hash-stamped; CI fails on stale bakes. `Level` loads
  `<level>.baked.scn` at runtime; an export plugin strips authoring content.

## Testing & CI

- gdUnit4 covers the pure logic (rule 8). For commands, see [Running](../.claude/CLAUDE.md#running).
- Shared fixtures: `tests/catalog_specs.gd`, `tests/level_fixtures.gd`, `tests/router_fixtures.gd`;
  per-key bridge mirrors are table rows (`tests/test_input_arbitration.gd`). A test reading a real
  `.baked.scn` says so in its header and failure message; geometry pins golden values.
- [Deployment](deploying.md) covers CI, the web export and promotion. The Godot 3 backup lives at
  `../_old/CARLITO_SLOPPYCAN_V1_BACKUP/carlito/`.
