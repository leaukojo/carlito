# Handling

The body on its wheels: inertia, pitch, steering geometry, the understeer balance, aero balance,
crosswind and stability control. The wheel, tyre and brake models underneath: `docs/vehicles.md`;
the measured tables: `docs/vehicle_measurements.md` (§ Cornering, § Step steer, § Sine with dwell,
§ Wind); sources: `docs/sources.md` (§ Roll steer, § Linear understeer, § Aero balance,
§ Crosswind, § Stability control). Rules:
`src/vehicles/CLAUDE.md` § Physics.

## Anti-roll latch

Wheels tick in array order; a live read gave the first wheel of each pair a partner one tick
staler than the second's, a phantom damper of `rate / 60` N·s/m on the left wheels only, which the
open split turned into drift past the grip peak (1.07 m over 200 m on `hatchback-sports`). With the
shared latch every bar-carrying body tracks 0.000 m, the semis 0.05 m. Ruled out as tracking causes:
the COM heights, `mu_lat` and the axle pairing; body asymmetry; `load_scaled_mu`; a bar-driven
load-transfer loop. An unloaded partner reads at its hang (`RayWheel.bar_force`'s comment). A bar
gated on the partner's contact instead hands the
outer a lift no tyre carries while the partner touches at no load, then drops it in one tick: the
lifting wheel chatters (the laden semi's inner front, five lifts in a second).

## Inertia

Moving a sedan's `com_y` traces a parabola in the roll and pitch moments, with its
minimum at the hull's own mass centroid, while yaw barely stirs: the parallel-axis shift. The
tensor also scales exactly with a runtime `mass` write. Roll and pitch stay Jolt's, computed from
the shapes about the COM. Yaw is declared (`yaw_dynamic_index`, `Iyy = index · m · a · b`, a and b
the COM-to-axle distances; Jolt's per-axis override keeps the other two computed), because the
toy-length hull's uniform-density boxes read ~1.42 on the `sedan`, over every measured car. The
index is the min-max band of NHTSA's measured vehicles (SAE 1999-01-1336; driver only, no
outriggers, IPMD v5 / VIMF): cars 0.93-1.20, median 1.03 (n 35), shipped on `CAR_BASE`; SUVs
0.91-1.19 (44); vans 1.5-2.5 t 0.84-1.17 (29), `VAN_BASE` 0.91 (an estimate off the E-series vans);
pickups 0.85-1.02, median 0.94 (36), shipped on `pickup*`. No measured open-wheeler, heavy truck or
tractor was found, so those stay computed: `race` 1.00, `garbage-truck` 1.64, `firetruck` 1.56, the
tractor 0.96.
A carried implement reaches the tensor only through the COM it moves (`M d'²` about the shapes,
not its own lever `m_t m_i / M · D²`), a COMPROMISE at `TractorVehicle._apply_implement_mass`:
raised, Jolt carries 57-86 % of the composite's yaw (plough 57, mower 72, harrow 79, spreader 86),
60-82 % of its pitch and 92-118 % of its roll (`measure_vehicles -- tractor-kenney 20 hitch`).
Guards: `test_body_inertia`, and `test_kenney_variants` holds every declared index inside its band.
A body with its COM off z 0 reads its yaw ~5 % apart over 1 m of COM height in the principal frame
(the `I_yz` product), parallel axis, not an engine effect.

## Resistance balance

Resistance applies what `0.5*rho*Cd*A*v^2 + crr*N` owes to within a
newton, and summed tyre force matches `axle_torque / r` to within two. The `balance` line in
`measure_vehicles` (`tyres - resistance + rake`) closes on the measured acceleration to a newton
or two; a gap means a new force is unaccounted for. `Wheel.contact_normal` is diagnostic only;
`Wheel.force_long` feeds only the next tick's link force (§ Pitch), and `force_lat` only the next
tick's compliance steer through the bar's latch (§ Balance). `rake` reads ~0 only on the
flat.

## Pitch

The Kenney wheelbases are toy-scale (1.58 m on `suv`, ~2.8 m on a real one) under real
masses and COM heights, and pitch goes as `m a h / (k L²)`, so pitch is judged per g against the
body's own `h / L` and the springs-and-links prediction (the launch trace's `pitch` line: measured
beside predicted), never a full-size degree figure. Two honest models carry it:
- springs sized to a ride frequency per axle (`ride_hz`, `_derive_springs`), so every car and van
  stands level at one sag (0.128 m car, 0.152 m van) instead of a heavy axle sitting in its bump
  travel;
- link geometry (`anti_dive_slope` / `anti_squat_slope`, 40 % / 50 % of `h / L`), a force along the
  contact normal proportional to the tyre's own drive or brake force. The tyre still carries the
  whole transfer, so grip and the brake split do not move; only the springs deflect less.

What stays is front lift: the front links push down only in proportion to the FRONT drive force, so
a rear-driven or rear-biased body lifts its nose on springs alone (the front axle's low and its
gap under predicted transfer: the launch trace's `front axle` gate). The trucks keep hand-tuned springs (no
`ride_hz`) and carry anti-squat only. The front axle unloads fully at `g * front_share * L / h`,
past what the rear tyres push in gear 1 (`garbage-truck`'s threshold on its sourced
`front_weight` sits well above it); where that falls short, the levers are the weight split and the start gear,
not a lower COM. Guard: the tracking pass's front-lift check.

*The front-axle gap* (the launch trace's `front split` line, `_gap_split`). Steady transfer is
counted since parked. A coupled rig settles on the foot brake with its two bodies pushing on the
coupling, a load the parked front already carries (the trace header's `coupled` line prints it;
the farm tipper's drawbar holds about twice the semis' plate). The front
axle's load under what steady transfer `m a h / L` predicts closes, to under a point on every body
without a trailer, as the sum of:
- road resistance at the COM (~1 point);
- the trace's acceleration, a tick late (large only at a take-up's spike);
- heave;
- the body's pitch accelerating (the overshoot);
- **lean**: the loads' moment from their patches sitting off their stations on the pitched body.
  Each patch stays under its hub (`RayWheel.patch_offset`, the hub's disk on the contact's plane), so
  it moves `(h - r) sin θ`.

The lean is a negative pitch stiffness `m g (h - r)` against the springs' pitch rate, which is why
measured pitch per g reads over the springs-and-links prediction: -1 to +10 % on every body without
a trailer, and +5 % on the coupled rigs: `semi` and `semi-conventional` with the box,
`tractor-kenney` with the farm tipper (`-- all 45 trace` prints each body's `pitch` line).

The `front axle` gate judges the overshoot alone (the gap less the other three)
per event (the launch, then each shift's settle) against what a body damped at 0.3 of critical,
the road band's low end, overshoots a step of that event's swing (`exp(-ζπ/√(1-ζ²))`, 37 %), never
under 5 points. A launch swings from parked; a shift, the larger of the steady share's rise through
its handover and cut and its fall since. So a short, tall body is not failed for its footprint: the
laden `semi`'s launch swings ~47 points and overshoots 6, `sedan-sports`' 50 and 12.

Cars, Kenney trucks and both semis pass; `delivery`/`delivery-flat` FAIL by 0.1. The AMT's cut
returns over `shift_torque_ramp_s`, so its drive does not step into the pitch mode.

The tractor's launch and floored skip-shifts fail, and the gate is a report: the powershift reduces
no torque (`docs/drivetrain.md` § The shift's handover), so the crank's inertia reaches the wheels;
the launch's close hands it over and drops it on the lock tick. Bobtail, the launch overshoots 20.5
points of a 16.4 allowance, D7>D12 19.9 of 5.4, D12>D15 9.1 of 5.0; with the tipper, D6>D10 11.7
of 5.0 (`-- tractor-kenney 60 trace trailer=bobtail` / `trailer=farm_tipper`). The 0.3 reference
is the road band's; no tractor pitch damping is sourced (below).

The bobtail semis are where the gate reads the steer axle's damping and the contact itself:
- The cab-over's launch is the shortest wheelbase's largest swing, and its overshoot is the nose
  rising on the front rebound damper. Its front block (`semi_spec.tres`, shared by
  `semi-conventional`) holds the road band's ends, 0.30 / 0.40 of critical, at the bobtail steer
  corner, and the launch passes (`-- semi 45 trace trailer=bobtail`). At 0.35 rebound it overshoots the allowance;
  the bump side and the rear dampers do not move it.
- A one-tick spike of the steer axle's load at a steady pull (up about ten points of parked, then
  down as far) is the contact query's, not the body's: a sweep stop the rest test reads clear
  (`docs/vehicles.md` § Physics derivations and figures, *Contact*). The trace's `contact` flag prints each wheel's
  load, compression, patch, normal and collider under its lines to find one.

Of the coupled rigs, beyond the powershift's skip-shifts above, one event fails: `tractor-kenney`
+ farm tipper's launch from its D6 start (its `trace` run's `per event` line).
- The cause is the trailer's brake model, not the tractor's pitch: a one-tick jolt, back then
  forward, as the tipper's service brakes finish venting (`TowedBody.BRAKE_RELEASE_S`) under a
  floored pull-away.
- Vented in three fifths of that time, the launch passes.
- No tractor pitch damping is sourced. `GroundDriveSpec`'s rear fallback keeps the front's ζ at
  the front's corner mass: ≈ 0.31 bump / 0.38 rebound on the 2.17 t rear corner, against the
  front's 0.39 / 0.48. No failure traced here points at it.

## Steering geometry

`max_steer_deg` (the garage's "Max steer"), the speed taper and guidance
(`steer_angle_from_curvature`) set the bicycle (mean) angle `δ`; `WheelDrive.ackermann_angle`
splits it per steered wheel off its lateral offset `x` (+ = right), the wheelbase `L` and the spec's
fraction `f` (`GroundDriveSpec.ackermann`): `tan δ_w = tan δ / (1 + f x tan δ / L)`. At `f = 1` every
steered wheel's axis meets one turn centre (`cot δ_o - cot δ_i = t / L`); at any `f` the two wheels'
cotangent mean is `cot δ`, so the turn centre `δ` asks for is kept, and a reading of "the" steer
angle takes `mean_steer_angle()`, never the wheels' average. The lock limits `δ`, not the inner
wheel: the lock figures are recipe feel numbers, and limiting the inner wheel would widen every
turning circle (`sedan` 2.02 → 2.65 m at the rear axle) or relabel every lock. So the inner wheel
turns past the lock at full lock (`max_steer_deg`; `test_vehicle_catalog` asserts it). The law holds while `tan δ < L / (f |x|)`, past every lock at `f = 1`
(`test_vehicle_catalog`). Each wheel's angle is its split plus its roll steer and compliance steer (§ Balance), which
`mean_steer_angle()` leaves out: guidance, ISOBUS and the step pass read the driver's angle.

Every wheeled family ships `f = 1.0` (`CAR_BASE`, `TRUCK_BASE`, `VAN_BASE`, `TRACTOR_BASE`, both
semis), each an **estimate**: road cars run partial Ackermann (~40-60 %, a patent claim, not a
textbook figure) for the loaded outer tyre at high g; trucks set close to full for steer-tyre wear
(SAE 861975 and 912693, no figure); no ag-tractor figure was found. Here the low-speed scrub is the
point: at road speed the split is second order (a fraction of a degree on `sedan`'s step at road
speed). Trailers and the plane have no steered pair. The pause menu's SANDBOX ▸ STEERING: PARALLEL
drives any body at `f = 0` (`WheelDrive.ackermann_fraction`; `docs/systems.md` § Input pipeline).

Full lock at crawl speed (`circle`), parallel steer → `f = 1`: the radius driven at the rear
axle over `L / tan δ`, and the inner / outer front slip angles (+ = the wheel points further into
the turn than it travels). Parallel, the two fronts fight; at `f = 1` both carry the same small slip
the cornering force needs.

| Body | Radius / law |
| --- | --- |
| `sedan` | 2.39 → 2.13 m / 2.10 |
| `suv` | 2.65 → 2.48 m / 2.43 |
| `tractor-kenney` | 3.80 → 3.63 m / 3.57 |
| `delivery` | 4.33 → 4.23 m / 4.21 |
| `semi` (bobtail) | 9.01 → 8.76 m / 8.50 |

## Balance

Axle roll stiffness is `(spring_rate / 2 + bar) * track^2`. The roll axis is at ground level
except at a free swinging front axle, where it passes through the pivot. Below peak grip the
shipped curves give side force = cornering stiffness × slip. Yaw damping adds its own moment.

Tyre load laws, bar split and roll steer set the balance. `RayWheel.reference_load` fixes the
even corner load at spawn (bogie load for trailers), so hitch and hopper loads move the tyre
along its curve. `BalanceModel` reports K, LLTD, roll and limit margin (rear/front capacity
minus one, positive for front-first). The springs carry `m a h + m g h phi`, giving ~9 % more
roll than side force alone. Below the limit, measured roll steer is within ~2 % of prediction
and corner roll within 0.2 deg (`suv-luxury` 0.4 over). At settled steps the corner model uses
measured g, speed rate and patch arms about the rolled COM. K agrees within 0.02 deg/g at
10 % lock and reads up to 0.08 under at higher sub-limit locks. Linear K (`understeer_gradient`)
reads 0.16–0.31 under because it omits diffs and fore-aft forces across the track.
Sources (`c = PKY2 * Fz0 / ref`, `s` = mu lost per doubling): passenger 205/60R15 (Pacejka 2nd
ed. Table A3.1: PKY2 2.13, Fz0 4 kN, 15 %) -> `CAR_BASE` c 2.56, s 0.10; van 185/80R14 (projectchrono `mf_185_80R14.tir`: 1.39, 3.8 kN,
19 %) -> c 1.92 (estimate), s 0.08; truck 315/80R22.5 (projectchrono `CityBus_Pac02Tire.tir`:
3.33, 35 kN, 10 %) -> c 3.33, s 0.08; ag radial has no open set -> c 3.0, s 0.12 (estimates).
Tractor `rear_tyre_rating` 1.557: rated rear / front (650/65R38 / 540/65R28), its side laws' `Fz0`.
- **Roll steer.** Each axle steers `roll_steer_front` / `_rear` deg per deg of its own suspension
  roll, `atan((c_right - c_left) / track)` off the bar's latch (`RayWheel.roll_steer`), never the
  world roll (a bank moves no link). + = toward understeer: front out of the turn, rear into it.
  Shipped (`docs/sources.md` § Roll steer): front 0.10 on the car family; rear 0.036 twist beam on
  the FWD saloons, 0.05 multi-link on the RWD / AWD cars, 0.10 leaf on `van`, the pickups,
  `VAN_BASE`, `TRUCK_BASE` and the semis; 0 on open-wheelers, tractor. The slowest step reads the
  cars and both Kenney trucks inside their K bands, the laden semis under.
- **Compliance steer.** A rear steers `compliance_steer_rear` deg per kN at each patch (+ =
  understeer), both wheels off half the axle's latched side force (a both-wheels K&C figure as
  published). Only `CAR_BASE`'s twist beam ships one (`docs/sources.md` § Compliance steer); every
  other rear is 0, its reason in the recipe; its angle reads its preds within 1 %. Both steers are
  wheel angles after the Ackermann split, never a grip: K gains each `*_steer_gradient`, not `limit`.
- **The 60 Hz loop.** Per tick, roll steer's gain is ~`eps C h dt^2 / I_roll` (~0.007 on `sedan`),
  compliance steer's `coeff * C_patch` (~0.02; under 0.27, `test_vehicle_catalog`). `chatter_runs`
  (three consecutive flips, each past 1 % of the angle) reads 0 on every run but two decaying
  roll-steer transients (`police` at onset; `pickup`, ~0.005 deg); 10x roll steer, no ringing.
- **Angular damping is declared** (`VehicleMath.declare_angular_damp`): every wheeled body and
  trailer REPLACEs the default with `VehicleSpec.angular_damping` (0), so rotation bleeds through the
  tyres and dampers alone. The default 0.1 /s would add 0.10-0.20 deg/g of K at the slowest step;
  without it `police` and `suv-luxury` spin the fastest lifted 30 % step (accepted).
- **The corner pass has its own prediction** (`BalanceModel.corner_limit`), steered, on its speed
  hold: the front's force by its cosine, the drive in the driven axle's ellipse, a driven front's
  tilt, a TC hold, each wheel's roll and compliance steer, the air at its centre. Its leading axle is
  the pass's first on every Kenney body; past `tip_g` no turn is steady (the bobtail semis tip first).
  At saturation the rest is K's residual and the ramp's lag (`ramp=`).
- **Stated shortfall: linear K.** Under a real car's 2-4 deg/g: roll camber (1.2 of an illustrative
  4.1 deg/g budget), aligning torque (0.4), front and aligning-torque compliance steer, and every rear
  left at 0, against roll steer's 1.0 (SAE 760713; `docs/sources.md` § Linear understeer).
- **COMPROMISE:** `suv` keeps even bars, the law off and `rear_lat_grip` 1.08 (recipe comment): on
  equal tyres with the law on, no split keeps its slowest K inside the band without lifting a wheel
  in a held step. Undoing it needs roll camber, not modelled. The semis keep the
  law off for their trailers' roll (`semi_spec.tres`). Equal tyres, the law on: `sedan-sports` 15 / 5,
  the pickups 19.6 / 8.4, `suv-luxury` 27 / 9; with ESC off a lifted 100 km/h step spins the first
  three (1-2 cells each).

## Aero balance

Downforce acts at the point between the axle stations that puts `downforce_front`
of it on the front (`VehicleMath.downforce_point`), so the split depends on axle geometry and never
on the live COM. The open-wheelers run their centre of pressure just behind the CG: `downforce_front`
a little under `front_weight` (`gen_kenney_vehicles.gd`, `docs/sources.md` § Aero balance), so the
rear gains load faster than the front as speed rises and the limit stays front-first.
`BalanceModel.axles(spec, speed)` carries each axle's share as `aero`: grip, stiffness, sag and the
lift cap read `load + aero`; the side force an axle must make, and every g, stay over the weight.
`test_vehicle_catalog.test_a_winged_body_stays_front_first_at_any_speed` holds the margin from rest
to the top end. Drag at `aero_centre` adds a pitch moment: above the COM it lifts the nose. The
measured balance at speed: `measure_vehicles -- race 90 step speeds=150,200`, its `pred` beside it.

## Crosswind

The wheeled bodies read the level's wind (`WindField.at`, as the boat and the flight
bodies do), so SANDBOX's WIND LIGHT and STRONG reach car, truck and tractor (`WorldConditions.WIND_FAMILIES`;
the train has no aero term). `level_6` authors its own breeze, so a car there feels it at LEVEL.
`VehicleMath.air_force` reads the air in the body frame: drag on its along-nose part, side force
`Cy*A` on its across part, both scaled by the air speed, so the side term is `q * Cy*A * sin(yaw)`
and one `side_area` is both the broadside figure and the small-yaw slope (`docs/sources.md`
§ Crosswind). A headwind or tailwind moves `engine_load`, fuel and top speed by drag's
`0.5 rho CdA ((v ± w)^2 - v^2)`. A crosswind pushes the body downwind and, acting ahead of the COM,
yaws it downwind too (`docs/vehicle_measurements.md` § Wind). A parked body is pushed as well: the
force reads the air, and the static hold resists it (`measure_grade -- <v> park=16.7 cross
wind=0:13` holds every `doc=park` body under a millimetre but the `semi`, whose known cross-slope
creep grows). In a slide the across-air part takes `Cy*A` instead of drag's `Cd*A`, about seven
times more on a car, at a point ahead of the COM. That lowers the step pass's steady K (`docs/vehicle_measurements.md` § Step steer) a little in
its fastest row and tips its three largest lift-off overshoots there into spins.

## Stability control

Every road body with ABS carries ESC (`GroundDriveSpec.esc_equipped`; not `race`, `race-future` or
the tractors). `StabilityControl` reads only what a real unit senses: speed, the mean steer, yaw
rate and a bank-compensated lateral acceleration, with body slip estimated from them. The yaw it
asks is the bicycle model's on the body's own steady K (`esc_reference_k`, the corner model's K
against g; the refuse truck's per hopper level, `esc_laden_k`), bounded by the measured g plus a margin. Past a dead-band
it brakes one wheel (the outer front against oversteer, the inner rear against understeer) inside
the spin step with ABS on, and trims the delivered fuel in proportion. On the trucks it adds roll
stability: past `ROLL_SHARE` of the measured first lift at the load (`esc_roll_lift_g`: a semi's
parked coupled load, a rigid truck's live mass), or as the steer asks that g, it brakes every wheel and a semi's trailer and cuts
the fuel, the unit's own wheels through its chambers' fill (`roll_chamber_step`); the yaw torque keeps its priority on a wheel (`corner_torques`).
- **Switch and lamps.** `esc_off` (the bridge, or SANDBOX ▸ STABILITY CONTROL) takes TC with it;
  `tcs_off` leaves ESC on. Status bits 7 and 9-11 report it (a truck's VDC1, `docs/truck.md`); the
  ESC lamp is steady while off and flashes while ESC acts. Only roll stability past `LAMP_DECEL`
  lights the brake lamp and opens the lock-up (bit 8; R13: yaw braking is selective braking). The
  handbrake leaves it on: a J-turn still turns, tamer, and ESC catches the spin at its end.
- **Measured** (sine with dwell: `docs/vehicle_measurements.md` § Sine with dwell). The step
  pass's lifted spins go with ESC on; the accel and
  cruise tables do not move. ESC's inner-rear brake turns a ploughing car in (corner peaks rise);
  the semis stop under their tip; near-limit steady step cells slow (the bobtail's most).
- **Chassis tables stay ESC-off.** `doc=steer`, `doc=cornering` and `doc=tyres` set `noesc`: K,
  the balance and the corner limit are the chassis's. ESC retires no handling COMPROMISE: the
  lift-off `rear_lat_grip` patch on `suv` stands for unmodelled roll camber and is judged with it off.
- **Limits.** Flat past the table's end (K is two-valued at the limit: `BOUND_MARGIN_G` caps it); a
  tyre swap keeps the stock table, a coupled semi its unit's K (under the dead-band off the limit).
  Dead-band, gains, rates, `ROLL_SHARE`: estimates (`docs/sources.md` § Stability control).
- **The semi-trailer's own.** The four semi-trailers (`trailer_roll_equipped`; not `farm_tipper`)
  carry R13's roll-over control in their EBS (`StabilityControl.trailer_roll_step`), off their own
  sensors: lateral g (`TowedBody.accel_lat`), each side's wheel speed, the bogie load against their
  own measured first lift (`trailer_roll_lift_g`). Past the threshold a test pulse; inside wheels
  slowing under it, the full application on the outside ones; a rapid rise skips the pulse; no
  reaction raises the threshold. Each side brakes the higher of the tractor's demand and its own,
  through the chambers' lag, ABS and the heat model; `trailer_vdc` reads the full application, and
  `esc_off` never reaches it. Alone it holds the slow wind-ons but only delays a step's tip, as
  NHTSA found trailer-only systems weaker [184]; with the tractor's ESC nothing tips, though one
  step cell lifts a trailer wheel and the corner pass rings once (both accepted;
  `docs/vehicle_measurements.md` § Trailer roll-over control). Its threshold, pulse and learning are
  estimates.
