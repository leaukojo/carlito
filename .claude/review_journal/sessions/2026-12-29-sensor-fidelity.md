# What would the sensor actually measure?

**1 January qualification.** The [Web regression](2027-01-01-bridge-baseline.md)
found a finite but unmeasured origin and zero gear count on the road
path. Bridge now skips publication until the first completed sample
after spawn or reset. For a consumer, check the first received position
and attempt together. A 20 Hz slot can be empty and a paused sample can
repeat. The speed and specific-force distinctions below still apply.

Carlito `review/gear-only-arbitration` at `ec0969d`, [sloppyCAN](https://github.com/leaukojo/sloppyCAN/tree/079d1a8/js)
`review/astra` at `079d1a8` (read only). Screened v69's 114 outputs across
seven families and traced selected high-consequence paths. This supplements the
[architecture critique](2026-12-29-architecture.md). It leaves the land review
closed and the BETA units open. No implementation or metadata change is approved.

**Give a student both the instrument and the answer to check it against.**
Keep existing motion values for scoring and comparison. Give a future ECU
only the instruments appropriate to its lesson. The biggest losses here are
measuring the wrong quantity, losing validity and using information a sensor
couldn't supply. Random noise would leave all three problems intact.

## 1. First priority — an accelerometer a student can tilt

`BaseVehicle._update_telemetry` calls `VehicleTelemetry.body_accel` to divide
the change in world velocity by the tick duration and project the result
onto the current forward, right and up axes.
Gravity already contributes to velocity. The v69 free-fall sentence contradicts
the code and [the tilted fall](2026-12-29-body-4c1.md). All families have
`accLong` and `accLat`. Only plane and drone publish `acc_vert`.

At the same point, an ideal accelerometer measures **specific force**.
Subtract the gravity vector acting over that interval **in world axes** before
projecting. These examples use the game's 9.8 m/s² and its display signs.
The fall assumes gravity alone. A descending craft under drag can read a force.
[IMU driver conventions, draft REP 145](https://raw.githubusercontent.com/ros-infrastructure/rep/master/rep-0145.rst)
and [rest and free fall](https://developer.android.com/develop/sensors-and-location/sensors/sensors_motion)
give independent checks.

| Condition | Current forward, right, up | Ideal forward, right, up (m/s²) |
|---|---|---|
| Level, supported or hovering | 0, 0, 0 | 0, 0, +9.8 |
| Level, falling freely | 0, 0, −9.8 | 0, 0, 0 |
| Supported, right side down 30° | 0, 0, 0 | 0, −4.90, +8.49 |
| Falling freely at that roll | 0, +4.90, −8.49 | 0, 0, 0 |
| Supported, nose up 10° | 0, 0, 0 | +1.70, 0, +9.65 |

Adding a constant to Z fails both tilt tests. For a six-axis lesson choose
one right-handed sensor frame, e.g. forward/right/**down**, with explicit
conversion at display and protocol boundaries. Level rest then reads −9.8
on Z. The existing body angular-velocity projections already give useful
ideal gyro channels (roll right, pitch up, yaw left positive, negate yaw
for down). Body rates need not equal Euler angle derivatives. Heading,
pitch and roll come straight from pose, with no drift or estimation.

### What would change downstream?

- **Carlito.** `ChassisReading` supplies the acceleration arrow in `ChassisView`.
  `ChallengeRunner` reads the dictionary after each physics tick.
  `car_corner_budget.tres` caps absolute lateral acceleration at 4 m/s².
  The supported tilt above alone exceeds that cap under an in-place switch.
  This is a sensitivity example, not a claim about the course's banking.
  `impact` separately gates and holds the velocity-change magnitude.
  Native `WheelDrive.esc_step` independently computes level-left acceleration.
  Drone stabilization reads the body's basis and rates directly.
- **sloppyCAN.** `carlito.js` displays the bridge values and maps car yaw
  and acceleration to 0x522 (0.001 rad/s and 0.01 m/s²). The vertical
  channel lives in 0x52A when the generic map owns it. `carriesFor` removes
  fields served elsewhere. Air-braked truck VDC2 in `j1939-flavor.js`
  negates lateral and reverses longitudinal sign for negative speed.
  `tools/challenge_solvers/carlito_can.py` decodes 0x522 into `acc_lat`.
  The supplied Corner Budget script follows a route at fixed target speed.
  It relies on heading, position and speed, with the game judging the limit.
- **Flight frames.** With plane `flaps_actual=0`, `canaerospace.js` sends
  300–302 in g. With drone `esc_rpm=[0,0,0,0]` and publishing enabled,
  `dronecan-core.js:dcAhrsFrames` sends Solution 1000, Z down, float16.
  Feeding the level fall to the packers gives **−0.99932 g** on 302
  and **+9.796875 m/s²** on Solution Z. The rolled fall gives Y/Z
  **+4.8984375/+8.484375** in Solution. Level hover gives zero on both.
  A +0.5 rad/s yaw gives −28.648°/s on 305 and −0.5 rad/s in Solution.
  Unit and sign conversions preserve the kinematics. The
  [CANaerospace table](https://studylib.net/doc/25879953/can-aerospace-v.1.17)
  and [Solution definition](https://raw.githubusercontent.com/dronecan/DSDL/master/uavcan/equipment/ahrs/1000.Solution.uavcan)
  alone don't settle gravity treatment. Avoid claiming a protocol violation.

**Separate paired plan.** Start with a body-aligned IMU at the velocity
reference point on one aircraft. Compare against unchanged kinematics.
An additive stream costs bytes and routing work but allows direct comparison.
Changing existing fields would silently reinterpret old logs, thresholds
and third-party readers. Computing in JS alone loses the physics interval,
actual gravity and, on land, tilt. Consider [RawIMU 1003](https://raw.githubusercontent.com/dronecan/DSDL/master/uavcan/equipment/ahrs/1003.RawIMU.uavcan)
as a distinct carrier after checking codec support, version stability and
frame budget. Even the present Solution takes five classic CAN frames per sample.
Decide explicitly what 300–302 and Solution mean before migrating either.
Pair any contract revision, generation, fixtures and compatibility checks.

Require the table above, mirrored turns, steady cornering, first valid
sample after respawn/swap, and offline/recovery through decoded frames.
Stop if existing scoring, motion or legacy readings change unexpectedly.
Defer offset mounts (rotational acceleration), bandwidth, saturation,
seeded bias and noise until the lesson needs them.

## 2. Before a road ECU — decide what speed means

`speed` is the forward velocity projection. `kmh` is its absolute value
times 3.6 and `odo` integrates its magnitude. Sideways travel can register
zero. None observes a wheel. [Bosch's wheel sensor](https://www.bosch-mobility.com/en/solutions/sensors/wheel-speed-sensor/)
measures rotation. [FMS CCVS, SPN 84](https://www.fms-standard.com/Truck/down_load/fms%20document_v_05_vers.07.07.2024.pdf)
derives speed from wheels or tailshaft.

**A reproducible mismatch.** Tractor `_tick_extras` and
`TractorTelemetry.wheel_kmh` use absolute mean rear spin × radius.
`ground_speed` equals `kmh`. Feed a slow tick with `speed=3`, `status=7`,
`kmh=ground_speed=10.8`, `wheel_speed=18`. This represents 40% drive slip.

| Packer | PGN | Bytes | Decoded speed |
|---|---|---|---|
| `isobus.js:ibWbsd` | 65096 | 88 13 FF FF FF FF FF F5 | 5 m/s wheel |
| `isobus.js:ibGbsd` | 65097 | B8 0B FF FF FF FF FF FD | 3 m/s ground |
| `j1939-flavor.js:jfCcvs` | 65265 | FF CD 0A FF FF FF FF FF | 10.8008 km/h “wheel-based” |

The tractor panel keeps the distinction. CCVS reads chassis `kmh` on
both tractor and truck. Reverse only `speed` to −3 and both ISO direction
pairs stay forward. Set the reverse gear bit (`status=15`) and both flip.
`ibSpeedBody` uses gear, so rollback can disagree with travel. Wheel
direction is already lost in the absolute mean. Test coast in neutral,
rollback, spin and locked wheels before changing sources. The tractor has
a wheel proxy today. A truck needs a defined axle or shaft observation.
Review carrier ownership and readers of the displaced `kmh` together.

For the [hatch limiter](2026-12-29-architecture.md), 0x520 is useful
with an explicitly ideal speed input. For ABS/ESC, budget a separate plan.
[A real ESP example](https://www.bosch-mobility.com/en/solutions/braking-systems/electronic-stability-program/)
uses individual wheel rotation and steering angle. `wheel.gd` and
`WheelDrive.fill_slip` average combined longitudinal/lateral magnitudes
per axle. 0x523 clips at 2.54. Sign and corner identity are gone even
before packing. Tractor `wheel_slip` also floors braking slip at zero.
`steer` is slewed percent. Lock varies with speed and guidance, native
ESC reads the previous applied angle, and VDC2 handwheel angle comes
from demo controls when available. Compare signed corner speeds and a
calibrated angle against truth on split grip. Keep pedal, delivered fuel,
engine torque estimate and applied brake feedback distinct.

## 3. Navigation — validity matters more than decimal places

`VehicleTelemetry.gps_lat/gps_lon` map world coordinates around Paris.
The car solver inverts this mapping. The drone adds 16 fixed sky rays,
four refreshed per tick, and a count-based fix. `DroneVehicle` debounces
fix for mode changes while feeding position control exact world state.
With GNSS online, zero satellites, fix 0 and position 48.8566°, 2.3522°,
100 m, decoded Fix2 still gives that position, status 0, both heights
100000 mm and unavailable velocity. Offline GNSS sends no Fix2.
An ECU must check fix dimension, age and presence. Keep truth available
for plotting and separate from the receiver's usable solution.

**The precision indicator can improve when information is lost.**
`DroneSensors.hdop` uses 0.372 divided by one minus the length of the
mean visible direction. `dcBuildFrames` puts that horizontal proxy in
the 3D [Fix2 PDOP field](https://raw.githubusercontent.com/dronecan/DSDL/master/uavcan/equipment/gnss/1063.Fix2.uavcan).
Reproducing `sky_pattern(16,80)` in NumPy, take one row [x,y,z,1] per
visible ray, equal independent range errors, Y up. For Q = inverse(GᵀG),
use √(Qxx+Qzz) and √(Qxx+Qyy+Qzz) respectively.
[ESA GNSS Data Processing I, §6.1.3](https://gssc.esa.int/navipedia/GNSS_Book/ESA_GNSS-Book_TM-23_Vol_I.pdf#page=161)

| Synthetic visibility mask | Carlito proxy | Geometry HDOP | Geometry PDOP |
|---|---:|---:|---:|
| 0xFFFF, all | 0.902 | 0.651 | 1.242 |
| 0xFFFE, lose the highest ray | 0.850 | 0.653 | 1.334 |
| 0xF000, only lowest four | 0.597 | 1.097 | 8.792 |

`test_hdop_only_worsens_as_the_sky_is_taken_away` keeps the highest
rays. The opposite mask reverses the lesson. No frequency in shipped
levels is implied. For unit 24 compare these masks and rank loss before
choosing a geometry solve on mask changes or keeping a labelled spread
indicator out of PDOP. [GNSS Auxiliary](https://raw.githubusercontent.com/dronecan/DSDL/master/uavcan/equipment/gnss/1061.Auxiliary.uavcan)
distinguishes HDOP and PDOP. Check unknown-value handling and warning
thresholds before a paired change. Fix status currently depends on count,
so changing the indicator alone won't improve the controller.

**A vertical ray and a mounted beam hit different places.** At 10 m over
flat ground, 30° roll gives an 11.55 m slant and a hit 5.77 m to the side.
Multiply slant by cos(roll) × cos(pitch) for vertical separation to that
hit. A roof edge, slope or range limit breaks the equivalence to a ray
under the craft. `DroneSensors.measure_agl` casts world down to 100 m.
Keep that useful AGL for landing. A [mounted range sensor](https://raw.githubusercontent.com/dronecan/DSDL/master/uavcan/equipment/range_sensor/1050.Measurement.uavcan)
would need a separate beam and validity tests.

**Loss of publication and loss of control differ.** With `node_online=0x2F`
the enabled drone packer omits Solution, Fix2 and Measurement. Its carrier
claims still suppress generic attitude and position replacements.
`DroneSensorSuite.publish` sets offline AGL to −1 while the landed check
uses the local measurement. Online no-return gives undefined/NaN in 1050.
sloppyCAN `drone.js:NODE_HELP` promises a frozen AGL, but the panel formats
the incoming value directly. Offline POWER and individual ESC readouts
really do hold while the underlying models continue. `DroneArming`
blocks arming without AHRS. Once airborne, losing AHRS alone leaves
the attitude loop on body truth. Check before-arm versus mid-flight loss
in unit 24. Clarify the panel separately. Making flight depend on a
failed estimator would change behavior and requires its own plan.

## 4. Other readings worth preserving or qualifying

- **Plane (25).** `plane.gd` uses air-relative velocity for lift and
  publishes spooled prop RPM. CANaerospace 337 uses body longitudinal
  ground velocity, 320 uses world height as corrected barometric altitude,
  and 314 uses world climb rate. Test a headwind at fixed ground speed
  before teaching stalls. [Pitot airspeed](https://www1.grc.nasa.gov/beginners-guide-to-aeronautics/pitot-static-tube-speedometer/)
  needs a different observation. The drone's `DroneAirData` already shows
  how drifting pressure and port error separate barometric from world
  height. Its bus carries pressure so listeners can solve height themselves.
- **Boat (23).** `boat.gd` keeps horizontal speed through water, ground
  track, heading and apparent wind separate. True wind and current come
  straight from the environment. Depth samples terrain under the probe.
  `nmea2000.js` preserves invalid depth as unavailable, yet packs
  `flow_toward`'s stationary course as valid 0° true in 129026 (observed
  FF FC 00 00 00 00 FF FF). Ignore course at zero speed. Check heel
  before treating negated body yaw in 127251 or the pilot's damping term
  as heading rate. At constant 30° heel and zero pitch a pure world turn
  projects only 0.866 of its rate on body up.
- **Loads and auxiliaries (4–7).** `truck.gd` and `semi.gd` turn live
  spring force into equivalent axle kg. Weight transfer moves the reading.
  Weighbridge scores that value locally while J1939 serves it on request.
  PTO speed is geared RPM, also scored. Reservoir pressure gates the
  spring brakes. Keep trailer demand and lagged application separate.
  Hottest brake temperature, fuel integration, coolant slew and lamp-load
  voltage are useful model readouts. They provide no individual temperature
  sensor dynamics, fuel starvation or alternator diagnosis.
- **Train (26).** `train.gd:_tick_extras` advances the consist after
  base motion sampling. Compare successive ticks before correlating speed
  with head coupler force. Grade comes from the track, motor current from
  traction force and line sag from current. One pipe state drives braking.
  A lesson about propagation along the train needs its own model.

## Before programmable consumers

`Bridge._publish` filters declared finite values at 20 Hz, including under
menus. `carlito.js:acceptTelemetry` passes raw values to panels and, when
forwarding, packs fast/every-other samples plus protocol timers. A 60 Hz
challenge can see a one-tick peak the 20 Hz stream misses. Solution time
is zero. RAMN 0x039 is latched pedal input, independent of actual
acceleration. Require acquisition tick, session, age and validity for the
experimental loop. Compare raw, decoded and scored values through pause,
swap, loss and recovery. A faster JS timer cannot recover missed samples.
Keep that work with the ECU clock and authority plan.

## Checks and limits

- `node tools/gen_js_contract.mjs --check-required` matches v69,
  `bb226818481f`, 163 signals. Godot 4.7.1,
  `bash tools/review_tests.sh tests/test_{telemetry,contract,challenge_constraints,drone_sensors,drone_air_data,drone_arming,drone_vehicle}.gd`
  passes 216/216 including the rolled fall. Two startup errors concern
  the remote debugger on port 0. Exit 0, no test errors or skips.
- Node 24, in-memory classic scripts in bridge order (registry, contract,
  J1939 helpers, DroneCAN core, ISOBUS, J1939 flavor, NMEA 2000,
  CANaerospace). Called registered `pack(values, slow)` with synthetic
  inputs. Decoded multi-frame DroneCAN with the same module's `dcDecode`
  after stripping tails and transfer CRC. This verifies mapping. Independent
  codec conformance remains untested. Geometry comparisons use the source equations.
- No full suite, browser delivery or timing measurements, live maneuvers,
  hardware, external consumers or standards certification. Resume the
  remaining source review at the [unit map](../summary.md#unit-map).
