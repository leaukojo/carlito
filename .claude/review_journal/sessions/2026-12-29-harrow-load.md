# Unit 7, harrow draft and PTO load

At 308e393 a spawned tractor with the power harrow at its lower stop
crossed synthetic full FIELD soil at 7 km/h in each direction. The test
sets chassis velocity and calls TractorVehicle._tick_extras at 1/60 s.
With the PTO switched off, forward draft reads −8570 N and crank
accessory torque drops to zero. In reverse with the PTO on, draft reads
+8570 N and crank load is 165.165 N·m for 31.8 kW at rated speed through
90% efficiency. Both directions report 38% on the plough scale.

Immediately after respawn, draft_force and accessory_torque read zero
but draft_applied still read 8569.999932 N. This was the sole failed
assertion. The raw value feeds tools/measure_vehicles_plough.gd until
the next tick overwrites it. f7188da clears it in reset_session_state.
No force law, control, gauge or bridge signal changes.

The fixture checks the load handed to the drivetrain. It does not
measure the subsequent crank response or reproduce a driving course.
Resume Unit 7 with the three-point linkage's ground support and carried
mass at intermediate lift, including the distinction between the drawn
pose and the pose used for loads.

## Checks

Godot 4.7.1 via `bash tools/review_tests.sh tests/test_tractor.gd tests/test_implement_catalog.gd`
passed 69 cases with zero orphans and exit 0. Both focused runs logged
debugger connection errors and resource and allocator diagnostics at exit.

Full `bash tools/review_tests.sh` passed 2609 cases in 110 suites with
zero orphans and exit 0. Godot logged the debugger connection errors
at startup and one leaked ObjectDB instance at shutdown.
