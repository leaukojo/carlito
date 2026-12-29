# Unit 4b, stability control

At 1e3026a, the first open land unit with a headless sensor question.
The queued renderer control awaits a newer engine. Read StabilityControl,
both named test suites and docs/handling.md. Ran Godot 4.7.1 at 60 Hz.

## Body slip

Temporarily passing 0 instead of _slip_est to intervention in WheelDrive.esc_step
left all 208 stability, laden table and wheel tests green. The pure tests feed
slip directly, and the slide tests already have yaw error. Restored immediately.

With the display-only sedan upright, yaw and steer zero, set velocity at tick i
to (−5i/60, 0, −20) m/s and call esc_step once per sample, starting at i = 0.
At tick 22 the velocity pointed 5.237° left of the nose, the estimate was
4.771° and there was no brake. At tick 24 the estimate reached 5.162° and
the left rear requested 18.42 N·m, fuel cap 0.950. Mirroring X moved the
request to the right rear. The replay prescribed the sensor inputs.

04fca38 exercises this path on the wheel bench. Repeating the disconnection
failed the new case at both assertions (left rear 0 and cap 1). Restored,
209/209 passed.

The comment “β̇ = a_y / v − r” uses the level left axis of the nose in
VehicleMath.level_lateral_accel. The left normal to the path in forward/left
coordinates is (−sin β, cos β), so its dot product with acceleration divided
by speed gives the planar course rate. Subtract yaw for the slip rate.
Ending at (−10, 0, −√300) m/s after 4 m/s² of braking along the nose for
one tick, zero yaw, the course moved +0.09522° while the estimate from zero
stayed zero. Keep the small-slip estimate and leak. No handling change.

“Only roll stability past LAMP_DECEL” omitted the lower release threshold.
See brake_light_request and the packed transition in test_esc_laden_table.

## Resistance balance

“Summed tyre force matches `axle_torque / r`” assumes steady wheel speed,
one drive radius and no brake. During launch wheel inertia takes torque
(RayWheel._integrate_spin and the crawl and push tests in test_wheel_spin).
The tool sums force_long minus force_roll to count resistance once.
“Wheel.contact_normal is diagnostic only” and “feeds only” are stale.
RayWheel applies suspension along that normal, size_cap_masses and
WheelDrive.hold_step use it, and ChassisReading reads both tyre forces.

`measure_vehicles.tscn -- sedan 120` at fixed 60 fps reached settled speed.
“tyres 1660 N - resistance 1622 N (declared 1622) + rake 0 N = 38 N”,
“a 0.0331 m/s^2 vs 0.0334 measured”. The printed balance checks force
closure. Axle torque was not measured directly. Tracking passed with zero drift.

0d57d07 corrects these descriptions, including the estimator and lamp thresholds.
The roll_retardation COMPROMISE remains. Summing trailer brake force and mass
would require the coupled body's inputs. No driving or contract edits.

## A wheel reaction on the trailer's release tick

The PULSE branch of trailer_roll_step checks the speed ratio before checking
release, despite “Non-critical before the read ended: no verdict, nothing learned.”
On the box trailer scene, supply _roll_control_step the shipped lift table
(0.342 g), wheel speeds of 25 m/s on both sides and _last_fwd_speed 25.
Start from trailer_roll_state(). Set accel_lat to G times the following g.
Ticks 0–9 at 0.235 g, 10–17 at 0.241 g, 18–19 at 0.200 g. Release is 0.2052 g.
Use the same speeds throughout for the control, then repeat with the left wheels
at 22.5 m/s from tick 18.

| Tick | Control command | Slower left wheels | vdc_active on repeat |
|---|---|---|---|
| 17 | (0.15, 0.15) | (0.15, 0.15) | false |
| 18 | (0, 0) | (0.15, 1) | true |
| 19 | (0, 0) | (0, 0) | false |

TowedBody.tick_towed rate-limits that command before applying it.
Semi reads vdc_active for trailer_vdc. The FULL command lasts one
tick. Chamber pressure rises gradually. The replay cannot establish
how often the readings coincide during driving. Proposed separately for approval.

## Verification

`node tools/godot_run.mjs --tests -- --headless --ignoreHeadlessMode --fixed-fps 60 -a tests`
passed 2,592 cases in 109 suites, zero skipped, flaky or orphaned. The failed
threaded load regression passed. Its deliberately missing scene triggered
20 empty stack_frames index errors in script_backtrace.cpp while reporting
the failure. The runner's port 0, negative fixtures and headless input warning
also appeared. No wrong RID, ObjectDB leak or GDScript runtime error in this run.
No visual or hardware checks. Docs, GDScript text and orphan guards passed.

The journal retention rule retired seven older unreferenced sessions.
They remain available at 0d57d07. All session links in summary and proposals resolve.
