# Unit 5, first wheel tick after a manual drop at d09c678

Focused temporary regression in tests/test_tow_host.gd, using _rig and _spawn
for both KINDS. Use display_only to supply a fixed _display_input.brake of
0.30, linear_velocity = Vector3.FORWARD * 8, and call _physics_process(DELTA)
synchronously without advancing the world. Run two bare ticks, set_attachment
to _press_before(r, r.bare_id), run two coupled ticks, cycle_implement and
verify the host goes from coupled to uncoupled. Compare each of the next two
ticks to the bare control. Read drivetrain.load_mass_kg after the tick and
wheel.brake_spin / wheel.spin_compliance (N·m) on semi wheel 0 and tractor
wheel -1. The latter measures commanded torque, not road deceleration.

| Measurement | Bare | Coupled | Drop tick 1 | Drop tick 2 |
| --- | ---: | ---: | ---: | ---: |
| Semi + flatbed, gearbox kg | 8000 | 22000 | 22000 | 8000 |
| Semi front wheel N·m | 1185.24 | 2319.35 | 2319.35 | 1185.24 |
| Tractor + farm tipper, gearbox kg | 7000 | 17000 | 17000 | 7000 |
| Tractor rear wheel N·m | 6488.30 | 6488.30 | 6488.30 | 6488.30 |

TowHost.uncouple removes the joint and trailer synchronously. WheelDrive.hold_step
still adds cached towed_kg to live mass before Drivetrain.process. WheelDrive.tick
maps the pedal using the semi's previous brake_load_kg (11774.62 kg on entry).
Both families refresh towing loads in _tick_extras after the wheels. The tractor
keeps brake_load_kg at zero, selecting its own live mass throughout.

Godot 4.7.1 via bash tools/review_tests.sh tests/test_tow_host.gd. Three
assertions failed as predicted (both first masses and semi torque, 0.01 N·m
tolerance). Removed the temporary case pending approval. Restored suite 57/57,
exit 0, existing debugger, invalid scene and shutdown diagnostics. No handling
changes. Fit refusal and replacement were outside this probe.
