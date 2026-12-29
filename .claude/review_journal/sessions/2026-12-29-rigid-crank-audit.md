# Rigid crank plan audit at 73afb0c

Recommendation: defer the cleanup. No shipped fault or measured performance
benefit. The broad plan conflates an unused producer with useful test inputs.
This follows up 2a finding 2 and 2b Deferred in the journal at 7d98c6f.

## Shipped path

- BaseVehicle._physics_process only passes Drivetrain.process's return to
  WheelDrive.tick. Driven vehicles return zero and get real torque from
  Drivetrain.couple. Boats, drone and train have no WheelDrive. The plane
  has undriven landing gear. Its returned torque cannot push a wheel or
  size a driven differential. It does reach _drive_torque and next tick's
  hold_step, but plane_spec inherits hill_hold NONE.
- drive_omega averages driven wheels only. With none, the input is zero.
  The rigid limiter compares zero in gear or idle in neutral/park against a
  higher line on shipped specs. crank_forward is true. WheelDrive.esc_step
  resets esc_cap to 1 on the unequipped plane. Without WheelDrive it stays
  at 1. This is conditional on the specs. A supplied lower ESC cap changes
  applied_throttle, and a free-rev limit at idle can trip the open-box cut.
- Keep limiter_line for the free-rev RPM target, gear selection, governor,
  drag_fuel, shift cut and restore. BaseVehicle reads RPM, gear and delivered
  fuel for telemetry and heat. Boat oil pressure reads RPM. Train direction
  and plane reverse thrust read gear. Wheel-driving limiter and ESC stay live.

## Why preserve the tests

test_wheel_spin.gd injects known torque through WheelDrive.tick without an
engine. Its crawl case feeds 1,080 N·m and requires over 95% of the 3 kN rim
force at the driven contacts. The mud case checks the grip bound. These isolate
tyre physics. Keep the torque input and differential probes. Keep wheel_torque
for stall sizing and overrun_torque for tools/measure_vehicles.gd. The rigid
tests also protect free-rev speed, burn and shifts.

If revisited with approval, isolate only the unused production torque return
first. Preserve the test input and compare gear, RPM, delivered fuel, telemetry,
wheel forces and hill hold tick by tick. Stop on any difference. Reconsider the
limiter and ESC separately only with an explicit decision on supported specs.

Baseline only, Godot 4.7.1 via bash tools/review_tests.sh tests/test_drivetrain.gd
tests/test_wheel_spin.gd tests/test_plane.gd passed 346/346, exit 0. The usual
debugger connection to 127.0.0.1:0 failed. No removal or before/after trial.
