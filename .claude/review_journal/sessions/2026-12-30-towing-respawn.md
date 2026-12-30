# Units 5–7, brake load after respawn

Diagnosis at 360f303. In tests/test_tow_host.gd use _rig and _spawn on
both KINDS, display_only with synthetic input, set_attachment(r.tip_id).
At exactly BaseVehicle.FALL_RESPAWN_Y (−20 m) only the trailer is at the
boundary. Neither rig resets. Move it 0.1 m lower and tick the vehicle.
Each emits respawned once. The listener sees the same trailer re-laid at
the coupled pose of the translated, yawed spawn. Bed, valve and PTO reset.
Two more synchronous ticks give no repeat (66/66 including the probe).

## Matched controls

Use fresh rigs at identity for each combination of family, bed and reset.
With ignition and handbrake, set PTO, hitch_request 0 and SCV 1 for up,
or PTO off, hitch_request 1 and SCV 0 for down. Call _physics_process
at 1/60 s, then trailer.tick_body(7.0) to finish the stroke in isolation.
For fall set trailer.global_position.y to −20.1 before the next vehicle
tick. For manual leave the trailer in place and call respawn after that
tick. Confirm bed down. Release handbrake and drives, request down, set
30% brake and Vector3.FORWARD * 8 m/s. Tick synchronously twice without
advancing Jolt. Read drive.brake_load_kg before each tick, then wheel
brake_spin / spin_compliance (semi 0, tractor −1).

| Before reset | Load override kg, first → second | Command N·m, first → second |
| --- | --- | --- |
| Semi down | 13122.69 → 13122.69 | 2799.86 → 2799.86 |
| Semi up | 9834.23 → 13122.69 | 1696.39 → 2799.86 |
| Tractor either | 0 → 0 | 6488.30 → 6488.30 |

Both reset routes give these figures. Equality within 0.01 N·m fails
only for the raised semi on both routes. Godot 4.7.1 via
`bash tools/review_tests.sh tests/test_tow_host.gd`, exit 100. Removed
temporary probes. This is a command comparison at imposed speed. A real
respawn starts stopped. Road stopping distance and driver impact unknown.

TowHost.respawn_relay resets the trailer COM. WheelDrive.respawn keeps
brake_load_kg. WheelDrive.tick consumes that old sample before
SemiTractor._tick_extras recomputes it. Zero would incorrectly select
the bare unit. The tractor already selects its own mass by design.

Pending [approval](../proposals.md). Restore these controls and refresh
the active load override from the reset coupling in TowHost.respawn_relay
after reset_at, before listeners. Keep the tractor override zero. Compare
both reset routes, tanker surge, bare unit, successful swap and drop.
Stop if ordinary coupled timing, roll load, gearing or other wheel ticks
change. No changes to the solver, joint or brake law.
