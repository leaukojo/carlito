# Unit 4b, sideways ESC cutoff

Measured 3be221c on Godot 4.7.1 at 60 Hz. No handling defect established.
The original spin test covered 75 degrees and said ESC “stays on through the spin”.
WheelDrive.esc_step uses horizontal speed signed by the nose component. StabilityControl
explicitly excludes reverse and speeds below MIN_SPEED. Its yaw intervention releases at
once, roll_application releases at a limited rate and roll_chamber_step follows it.
Gear is not an input to this decision. The guide's “in reverse” was ambiguous.

## Sensor sweep

In a disposable project copy, call esc_step on the sedan and firetruck with centred steer,
D1, yaw +1 rad/s and horizontal speed 20 m/s. Set velocity to (sqrt(400−f²), 0, −f)
and prior velocity to current plus 0.6 g × tick along +X, a controlled lateral reading.
Step f through 3, 2, 1, 0.5, 0.1, 0.01, 0, −0.01, −0.1, −0.5, −1, −2, −3, 0.01 m/s.

At +0.01 the sedan requested 1012.68 N·m of yaw brake and capped throttle at 0.60.
At zero both yaw and slip estimate cleared and the cap returned to 1. At −0.01 they
stayed clear. Back at +0.01 yaw restarted at 168.78 N·m. The truck's roll command
went from 0.400 to 0.333 to 0.267, its chamber from 0.060 to 0.073 to 0.082.
The chamber can still be filling while its target falls. From reset, R at −20 m/s
with the same yaw gave no intervention. Keeping R but moving forward restored yaw braking.

## Free slide, both directions

On a horizontal 200 × 2 × 200 m box with its top at y=0, settle each display-only body at
rest ride height for 90 physics ticks. Tick BaseVehicle._physics_process manually once per
physics frame with automatic processing disabled. Start at (±sqrt(396), 0, −2) m/s with
yaw ±1 rad/s, wheel speeds 2/r, previous ESC velocity equal to current velocity and D1
requested. Let physics run for 22 ticks. No steering or pedal demand. The trace below uses
positive yaw. Mirroring both signs gave the same release tick and torque readings.

| Vehicle, tick | Nose m/s | Horizontal m/s | Yaw brake request N·m | Throttle cap | Roll request |
|---|---:|---:|---:|---:|---:|
| Sedan 6 | 0.071 | 19.223 | 1181.46 | 0.533 | 0 |
| Sedan 7 | −0.238 | 19.093 | 0 | 1 | 0 |
| Firetruck 6 | 0.061 | 19.472 | 10792.13 | 0.533 | 0.400 |
| Firetruck 7 | −0.256 | 19.381 | 0 | 0.667 | 0.333 |

Both remained in D1. The outer front mount still moved forward at tick 7 (0.38 and
0.41 m/s along the nose) but backwards at tick 9 (−0.23 and −0.22). Braking a wheel
rolling backwards can reverse the longitudinal contribution to yaw. A gear-only gate
or unsigned speed could keep applying a forward-motion correction well into backwards
travel. These traces do not establish any recovery benefit from extending intervention.
Keep the explicit direction limit. No handling change proposed.

a90a9e4 narrows the old comment, clarifies the driver guide and covers direction and
roll release in tests/test_wheel_spin.gd. All 161 wheel tests passed. The truck at
tick 12 had roll demand zero but normalized chamber pressure 0.0798. Review reporting
during that interval separately. The difference alone is expected from chamber lag.
Full headless run with --fixed-fps 60 passed all 2,582 cases. Docs, GDScript text and orphan checks passed.
