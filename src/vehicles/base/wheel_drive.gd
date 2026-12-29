class_name WheelDrive
extends RefCounted
## The wheeled ground drive: RayWheels, visuals, torque split, brakes, diff lock, resistance,
## downforce, slip telemetry and wheel-slip dust. Owned and ticked by BaseVehicle like Drivetrain,
## a RefCounted rather than a child node since wheel positions are spec data. Data lives on
## `spec.ground_drive`; `steer_speed` stays on the core spec since it also slews a rudder and yaw.

const WHEEL_VISUAL_NAMES: PackedStringArray = ["WheelFL", "WheelFR", "WheelRL", "WheelRR"]

## Wheel-slip dust emitter, built in code.
const DUST_SLIP_MIN := 0.2      ## rear slip ratio where dust starts
const DUST_SLIP_FULL := 0.6     ## rear slip ratio for full emission
## m/s the body, or a rear tread over the road, must pass: a gripping pull-away's slip at a crawl
## stays clean; a wheelspin launch or a brake-stand burnout smokes.
const DUST_MOVING := 1.0

## Foot-brake application against pedal travel, anchored per body: half pedal asks
## BRAKE_HALF_PEDAL_G of deceleration on every body, full pedal the hardware's whole capacity
## (`BrakeSizing.capacity_g`, past the tyre: a lock, or ABS at the peak). So the feel per pedal
## travel is the same from the saloon to the semi, and only the last part of the travel reaches each
## body's reserve (`brake_application`).
const BRAKE_HALF_PEDAL_G := 0.5
## Road speed (m/s) under which a gearbox in P drops its pawl into the parking gear; above it the
## pawl ratchets over the teeth, so P holds nothing at speed.
const PAWL_ENGAGE_SPEED := 1.0
## Spin (rad/s) under which every wheel the pawl locks reads as stopped while the pawl holds: the
## lock lands the driven wheels' mean on the case, and an axle coupling solved after the centre
## (the one pass) can still leave a wheel turning against its partner. 3.5 mm/s at a car's tread,
## inside a parking gear's backlash; a wheel an open diff counter-rotates off its lost grip turns
## rad/s.
const LOCK_STUCK_SPIN := 0.01

var wheels: Array[RayWheel] = []
## Rear diff state as actually run this tick, not the request bit; `diff_lock_state` reads this.
var rear_diff_locked := false
## Front diff state as actually run this tick: the LAB's LOCKED on a driven front pair.
var front_diff_locked := false
## Each differential under the gearbox output as it ran this tick, x the front axle's, y the rear
## axle's, z the centre: its capacity (shaft N·m; 0 open, INF locked or rigid) and the torque it
## moved between its outputs (shaft N·m; + = from the axle's first wheel to its second, from the
## rear axle to the front). NAN where none ran: an undriven, unlocked axle, an axle of other than
## two wheels, a body not driving both axles (`_couple_downstream`).
var diff_capacity := Vector3(NAN, NAN, NAN)
var diff_moved := Vector3(NAN, NAN, NAN)
## Retarder torque actually applied this tick (Nm), summed over driven rear wheels.
var retarder_torque_applied := 0.0
## Spring-brake application on the rear wheels, 0..1, set by the owner for the next tick (a truck's
## air gate, `TruckVehicle`): `handbrake_torque`, applied like a pulled handbrake.
var spring_brake := 0.0
## The gearbox sits in P (`Drivetrain.GEAR_P`), set by the owner before each tick: the pawl locks
## the gearbox output to the case below PAWL_ENGAGE_SPEED (`_couple_differentials`).
var park_engaged := false
## The transmission's own hold on its output (N·m at the drive axle), set by the owner before each
## tick like `park_engaged`: a CVT's active standstill (`Drivetrain.standstill_hold`), which locks
## the driven wheels as the pawl does, at its relief. 0 = none.
var standstill_lock := 0.0

var _applied_steer := 0.0  ## steer angle applied to steered wheels this tick (rad)
var _driven_count := 0     ## driven wheels as drive_omega() counted them THIS tick
var _axle_diff := VehicleInput.AxleDiff.STOCK  ## `axle_diff_mode` as latched by `_couple_differentials`
var _dust: CPUParticles3D  ## rear-slip dust; null until build_dust(), and on a drive with no wheels
## The wheels of each axle (indices into `wheels`), split once by `RayWheel.is_rear`: the
## differentials couple within and between these. Whether an axle is DRIVEN is read per tick (MFWD
## engages at runtime).
var _front := PackedInt32Array()
var _rear := PackedInt32Array()
## Torque (N·m) the differentials pass each wheel this tick, accumulated by `_couple_differentials`
## and handed to `RayWheel.settle_spin`.
var _coupling := PackedFloat64Array()
## The park pawl's part of `_coupling` (N·m), which the brake holds with, never against
## (`RayWheel.settle_spin`).
var _lock_coupling := PackedFloat64Array()
## Each wheel's gearing to the shaft, `wheel_radius / GroundDriveSpec.drive_radius()`
## (`shaft_frame`): exactly 1 on equal radii.
var _ratio := PackedFloat64Array()
## Front-to-rear anchor distance (m), body space; 0 if the spec declares no front/rear pair
## (never happens for a real wheeled body). Cached once in _init since wheel_positions is data.
var _wheelbase := 0.0
## Body-space point (from the origin) the downforce acts at (`GroundDriveSpec.downforce_front`,
## `VehicleMath.downforce_point`); NAN x = through the live COM. Cached in _init like the wheelbase.
var _downforce_at := Vector3(NAN, 0.0, 0.0)
## Full-pedal foot-brake torque at one front / rear wheel (`GroundDriveSpec.axle_brake_torque`),
## cached in _init like the wheelbase.
var _brake_front := 0.0
var _brake_rear := 0.0
var _retarder_rating := 0.0  ## Nm a driven wheel (`Drivetrain.retarder_rating`), cached in _init
## Load (kg) the pedal map anchors on (`pedal_application`), 0 = the body's live mass. A towing
## unit with EBS sets its coupled static load each tick (its mass plus what the trailer puts on the
## coupling): EBS load sensing, so half pedal asks the rig what it asks the bare unit.
var brake_load_kg := 0.0
## Load (kg) roll stability's lift table reads (`esc_roll_lift_g`), 0 = `brake_load_kg`'s. A towing
## unit sets its parked coupled load each tick: a load model's shift under the rig's own braking
## must not lower the threshold it is braking for.
var roll_load_kg := 0.0
var _brake_force := 0.0  ## full-pedal foot-brake force (N) over every wheel, cached in _init
var _live_mass := 0.0    ## the body's mass (kg), kept by `set_corner_mass_from`
## The hill hold applies more than the driver's pedal this tick (`hold_step`).
var hill_holding := false
## Mass (kg) a coupled trailer hangs on the body, set by the owner each tick like `brake_load_kg`
## (`TowHost.towed_mass_kg`): the hill hold and the gearbox's load weigh the grade with it.
var towed_kg := 0.0
## `HillHold.step`'s state: the held application and the seconds held.
var _hold := Vector2.ZERO
## Axle torque (N·m, + = forward) the engine passed the driven wheels last tick, which the hill hold
## weighs against the grade.
var _drive_torque := 0.0
## The tyre class on the wheels (`fit_tyre`): the spec's stock until another is fitted. A session
## choice, not state: a respawn keeps it.
var tyre: TyreClass
var _crr := 0.0  ## the fitted class's hard-road rolling resistance (`rolling_resistance`)
## Yaw or roll intervention requested this tick. Roll chambers can keep venting after it ends.
var esc_active := false
## Which controller requested braking (a truck's VDC1 YC / ROP),
## and whether a fitted ESC is switched off (`esc_off`; VDC1 SPN 1814 not fully operational).
var esc_yaw_active := false
var esc_roll_active := false
var esc_switched_off := false
## Roll stability's stop-lamp request this tick (`StabilityControl.brake_light_request`); the yaw's
## selective braking never sets it.
var brake_light_request := false
## Roll stability's application this tick, 0..1 of every wheel's declared brake
## (`StabilityControl.roll_application`); a towing unit sends its trailer at least as much.
var _roll_app := 0.0
## What the unit's own brake chambers hold of it, 0..1 (`StabilityControl.roll_chamber_step`): the
## share its wheels brake with.
var _roll_chamber := 0.0
## The yaw and roll torques per corner as `tick` adds them to the pedal's
## (`StabilityControl.corner_torques`).
var _esc_brake := Vector4.ZERO
## The yaw controller's brake torque (N·m) per corner, FL, FR, RL, RR, its rate-limited state
## (`StabilityControl.intervention`); each wheel's corner (0-3) in `_corner`, by axle and side.
var _esc_torque := Vector4.ZERO
var _corner := PackedInt32Array()
## The K table `esc_step` reads: the spec's `esc_reference_k`, or a laden one (`set_esc_mass`).
var esc_reference_k := PackedVector2Array()
## ESC's body-slip estimate (rad, `StabilityControl.slip_step`).
var _slip_est := 0.0
## The body's velocity at the last `esc_step` (NAN: none since a respawn), its accelerometer.
var _esc_velocity := Vector3(NAN, NAN, NAN)
## Half the track and the wheel radius per axle (x front, y rear; m), for ESC's torque.
var _half_track := Vector2.ZERO
var _axle_radius := Vector2.ZERO
## The oscillating front axle's stop (rad, `GroundDriveSpec.front_axle_swing_deg`); 0 = none.
var _swing_stop := 0.0
## The beam's turn (rad) into the last tick, which `RayWheel.swing_step` credits back.
var _swing_turn := 0.0


## Build the wheels and their visuals.
func _init(body: Node3D, spec: VehicleSpec) -> void:
	var gd := spec.ground_drive
	# Per-corner mass share; a runtime `mass` write re-shares it (BaseVehicle.set_live_mass).
	var corner_mass := spec.mass / maxf(1.0, gd.wheel_positions.size())
	for i in gd.wheel_positions.size():
		var pos := gd.wheel_positions[i]
		var front := not RayWheel.is_rear_z(pos.z)
		var driven := (front and gd.driven_front) or (not front and gd.driven_rear)
		var visual: Node3D = null
		# Drawn at the axle's physics radius (`GroundDriveSpec.axle_radius`).
		var vis_radius := gd.axle_radius(not front)
		if i < WHEEL_VISUAL_NAMES.size():
			visual = body.get_node_or_null(NodePath(WHEEL_VISUAL_NAMES[i]))
			# No authored wheel mesh; instance the spec's under the expected name.
			var scene: PackedScene = gd.wheel_scene
			if not front and gd.wheel_scene_rear != null:
				scene = gd.wheel_scene_rear
			if visual == null and scene != null:
				visual = scene.instantiate()
				visual.name = WHEEL_VISUAL_NAMES[i]
				# Radius-normalized model, scaled to vis_radius; right wheels flip to face out
				# (rim on one face). The flip is Vector3.RIGHT, not UP: local Y is the axle in
				# RayWheel's root basis. Flip and scale ride the child; RayWheel overwrites the root.
				for child in visual.get_children():
					if child is Node3D:
						var b := (child as Node3D).basis.scaled(Vector3.ONE * vis_radius)
						(child as Node3D).basis = Basis(Vector3.RIGHT, PI) * b if pos.x > 0.0 else b
				body.add_child(visual)
		var wheel := RayWheel.new(pos, front, driven, visual, corner_mass)
		wheel.apply_suspension(gd)
		_ratio.append(wheel.wheel_radius / gd.drive_radius())
		# Brakes are solved with the differentials (`_couple_differentials`).
		wheel.coupled_spin = true
		if wheel.is_rear:
			_rear.append(wheels.size())
		else:
			_front.append(wheels.size())
		wheels.append(wheel)
	_coupling.resize(wheels.size())
	_lock_coupling.resize(wheels.size())
	if gd.has_anti_roll_bar() or gd.has_roll_steer() or gd.has_compliance_steer():
		RayWheel.pair_axles(wheels)
	var stations := _axle_stations()
	_wheelbase = stations.y - stations.x if is_finite(stations.x) and is_finite(stations.y) else 0.0
	if gd.downforce_front >= 0.0 and _wheelbase > 0.0:
		_downforce_at = VehicleMath.downforce_point(stations.x, stations.y, gd.downforce_front)
	_brake_front = gd.axle_brake_torque(false)
	_brake_rear = gd.axle_brake_torque(true)
	_axle_radius = Vector2(gd.axle_radius(false), gd.axle_radius(true))
	for w in wheels:
		var axle := 1 if w.is_rear else 0
		_corner.append(2 * axle + (0 if w.anchor.x < 0.0 else 1))
		_half_track[axle] = maxf(_half_track[axle], absf(w.anchor.x))
	# The beam's pivot: mid-track on the front pair's anchor line (`front_axle_swing_deg`).
	if gd.has_swing_axle() and _front.size() == 2:
		_swing_stop = deg_to_rad(gd.front_axle_swing_deg)
		var a := wheels[_front[0]].anchor
		var b := wheels[_front[1]].anchor
		for i in _front:
			wheels[i].on_beam = true
			wheels[i].swing_pivot = (a + b) / 2.0
	_retarder_rating = Drivetrain.retarder_rating(spec)
	_brake_force = BrakeSizing.brake_force(gd)
	_live_mass = spec.mass
	esc_reference_k = gd.esc_reference_k
	fit_tyre(gd, gd.tyre)


## Fit `cls` on every wheel; one that is null or not made in the body's `tyre_fit` reads as the
## stock class. Moves only the class's factors on mu and crr: brakes and every fitment figure stay
## the body's. True when `cls` itself was fitted.
func fit_tyre(gd: GroundDriveSpec, cls: TyreClass) -> bool:
	var fitted := cls != null and cls.fits_body(gd.tyre_fit)
	tyre = cls if fitted else gd.tyre
	for w in wheels:
		w.apply_tyre(tyre, gd.tyre)
	_crr = gd.rolling_resistance * TyreClass.crr_scale(tyre, gd.tyre)
	for w in wheels:
		w.rolling_crr = _crr
	return fitted


## Hard-road rolling resistance coefficient of the fitted tyre (`GroundDriveSpec.rolling_resistance`
## is the stock's).
func rolling_resistance() -> float:
	return _crr


## Share of the foot brake's capacity a pedal at `pedal` (0..1) applies on a body whose full pedal
## makes `capacity_g`: `pedal ^ k`, with `k` putting half pedal at BRAKE_HALF_PEDAL_G. A body with
## no more capacity than that is linear (k = 1), never regressive.
static func brake_application(pedal: float, capacity_g: float) -> float:
	var k := 1.0
	if capacity_g > BRAKE_HALF_PEDAL_G:
		k = log(BRAKE_HALF_PEDAL_G / capacity_g) / log(0.5)
	return pow(clampf(pedal, 0.0, 1.0), k)


## One wheel's cold service-brake torque (N·m): the pedal's `application` of its declared
## `hardware`, plus ESC's `esc_t` on the same hydraulics, the two capped at the hardware. With no
## ESC torque, exactly the pedal's.
static func service_torque(application: float, hardware: float, esc_t: float) -> float:
	var torque := application * hardware
	if esc_t > 0.0:
		torque = minf(torque + esc_t, hardware)
	return torque


## This body's `brake_application` of the foot pedal, its capacity read on `brake_load_kg` (or its
## live mass); what a towing unit also sends its trailer.
func pedal_application(pedal: float) -> float:
	return brake_application(pedal, _brake_force / (maxf(_load_kg(), 1e-6) * BrakeSizing.G))


## The load (kg) the brakes are sensed on: `brake_load_kg`, or the body's live mass.
func _load_kg() -> float:
	return brake_load_kg if brake_load_kg > 0.0 else _live_mass


## Roll stability's application this tick (`esc_step`), what a towing unit's trailer demand takes
## at least.
func roll_application() -> float:
	return _roll_app


## The service level the brake chambers hold this tick, 0..1: each wheel's cold `service_torque`
## over its hardware, meaned over the wheels. The foot pedal's application plus stability
## control's corner torques (roll's every-wheel share, the yaw's selective one), as `tick` applies
## them. What a truck's air draws on (`TruckTelemetry.air_step`).
func service_level(input: VehicleInput) -> float:
	return mean_service_level(pedal_application(foot_pedal(input)), _esc_brake, _corner,
			Vector2(_brake_front, _brake_rear))


## `service_level`'s pure half: `corner` is each wheel's corner (0-3: FL, FR, RL, RR), `hardware`
## the front and rear wheel's declared brake (N·m). Meaned over the braked wheels only: an axle
## with no brake has no chamber to fill.
static func mean_service_level(application: float, esc_brake: Vector4, corner: PackedInt32Array,
		hardware: Vector2) -> float:
	var sum := 0.0
	var braked := 0
	for c in corner:
		var hw := hardware.y if c >= 2 else hardware.x
		if hw > 0.0:
			sum += service_torque(application, hw, esc_brake[c]) / hw
			braked += 1
	return sum / braked if braked > 0 else 0.0


## The park pawl's rating (Nm) per driven wheel: `park_pawl_torque` while the gearbox is in P and
## the body under PAWL_ENGAGE_SPEED (above it a real pawl ratchets over the parking gear's teeth),
## else 0. The lock on the gearbox output holds that times the driven wheels, reaching each wheel
## through the diffs (`_couple_differentials`). A mechanical hold, never under ABS.
static func pawl_torque(in_park: bool, gd: GroundDriveSpec, ground_speed: float) -> float:
	if not in_park or absf(ground_speed) >= PAWL_ENGAGE_SPEED:
		return 0.0
	return gd.park_pawl_torque


## Parking-brake torque (Nm) at one rear wheel: the lever (`handbrake01`) or a truck's spring
## brakes (`spring01`), whichever applies more. Both act on the same hardware, `handbrake_torque`.
static func parking_torque(handbrake01: float, spring01: float, gd: GroundDriveSpec) -> float:
	return parking_application(handbrake01, spring01) * gd.handbrake_torque


## Parking-brake application, 0..1: the lever or the spring brakes, whichever applies more. What a
## towing unit also hands its trailer (`TowHost.tick_towing`'s `parking01`).
static func parking_application(handbrake01: float, spring01: float) -> float:
	return clampf(maxf(handbrake01, spring01), 0.0, 1.0)


## Re-share the body's LIVE mass over the corners. The three one-tick RayWheel clamps are sized
## off `corner_mass`, so BaseVehicle.set_live_mass (the refuse truck's hopper) calls this, or the
## clamps stay sized for the empty vehicle and bite on forces the laden body legitimately makes.
## The tyre laws' `reference_load` stays the spec's. The pedal map anchors on the live mass
## (`pedal_application`).
func set_corner_mass_from(live_mass: float) -> void:
	_live_mass = live_mass
	var corner_mass := live_mass / maxf(1.0, wheels.size())
	for w in wheels:
		w.corner_mass = corner_mass


## Point ESC at the K table baked nearest the live mass `kg`: `gd.esc_reference_k` at the spec's
## `spec_kg`, else the `esc_laden_k` of the closest `esc_laden_kg`. Never built here: a build costs
## up to ~50 ms on the web.
## COMPROMISE: picked by mass alone, never the COM: the refuse hopper, the one ESC body whose mass
## steps, moves no COM, so every in-game load is exact; an off-level mass (a measure tool's `mass=`)
## reads its nearest level's, off by up to half a level. A load with its own COM needs its tables
## keyed by it too.
func set_esc_mass(gd: GroundDriveSpec, spec_kg: float, kg: float) -> void:
	esc_reference_k = gd.esc_reference_k
	var best := absf(kg - spec_kg)
	for i in mini(gd.esc_laden_kg.size(), gd.esc_laden_k.size()):
		var off := absf(kg - gd.esc_laden_kg[i])
		if off < best:
			best = off
			esc_reference_k = gd.esc_laden_k[i]


## Wheel-slip dust, built separately so the emitter keeps its place in the body's child order.
func build_dust(body: Node3D, gd: GroundDriveSpec) -> void:
	if gd.wheel_positions.is_empty():
		return
	_dust = _build_dust()
	body.add_child(_dust)


## The foot pedal the brakes apply this tick, 0..1: the driver's, or the hill hold's application
## where that is more (`hold_step`). What a towing unit also sends its trailer
## (`pedal_application`), so the rig holds as one.
func foot_pedal(input: VehicleInput) -> float:
	return maxf(input.brake, _hold.x)


## The hill hold's tick (`GroundDriveSpec.hill_hold`, `HillHold`), before `drive_omega` and the
## drivetrain, which read `foot_pedal`. The grade is read off the mean contact normal of the wheels
## on the ground, the gear's direction off the byte the box engaged last tick, and the drive off
## what the coupling passed last tick. It also hands the gearbox the rig's mass and the load it
## stands under there (`Drivetrain.standing_load`: the grade, the tyres' rolling resistance and the
## soil's drag under them), what the shift policy's start gear and road load read, and, standing
## with the pedal up (before a launch moves load between the axles), what its driven tyres put down
## (`Drivetrain.drive_grip_n`, `static_drive_grip`), held until the next stand.
func hold_step(body: RigidBody3D, gd: GroundDriveSpec, input: VehicleInput,
		drivetrain: Drivetrain, ground_speed: float, delta: float) -> void:
	var dir := Drivetrain.drive_sign(drivetrain.gear_byte)
	var normal := Vector3.ZERO
	var soil := 0.0
	var touching := 0
	for w in wheels:
		if w.in_contact:
			normal += w.contact_normal
			soil += w.surface_drag
			touching += 1
	var in_gear := dir != 0.0 and drivetrain.running and normal != Vector3.ZERO
	var mass := _live_mass + towed_kg
	var pull := 0.0
	var at_rest := absf(ground_speed) < HillHold.REST_SPEED
	if at_rest and touching > 0 and absf(input.throttle) <= 0.0:
		drivetrain.drive_grip_n = static_drive_grip(gd, input.fwd_drive)
	drivetrain.load_mass_kg = mass
	drivetrain.rolling_crr = _crr
	drivetrain.standing_load = 0.0
	if normal != Vector3.ZERO:
		var gravity := body.get_gravity()
		var forward := -body.global_transform.basis.z
		var lever := mass * gd.drive_radius()
		pull = HillHold.pull_torque(gravity, normal.normalized(), forward, lever)
		drivetrain.standing_load = ShiftPolicy.standing_load(gravity, normal.normalized(), forward,
				_crr + soil / touching, lever)
	var kind := hill_hold_kind(gd, input)
	_hold = HillHold.step(kind, gd.hill_hold_s, _hold.x, _hold.y, input.brake,
			absf(input.throttle), at_rest, in_gear,
			HillHold.drive_holds(dir, _drive_torque, pull), delta)
	# ASSIST only adds braking after release. Its float32 latch can round above the pedal.
	hill_holding = _hold.x > input.brake and (kind != HillHold.Kind.ASSIST or input.brake == 0.0)


## Whether the anti-lock modulates the foot brake: fitted, and not switched off by the LAB switch
## (`VehicleInput.abs_off`). Pure, so the switch never writes the shared spec.
static func anti_lock_on(gd: GroundDriveSpec, input: VehicleInput) -> bool:
	return gd.abs_equipped and not input.abs_off


## The hill hold this tick: the spec's, or none while a fitted ABS is switched off (it holds through
## the ABS modulator). A body without ABS keeps its own hold (the tractor's STANDSTILL).
static func hill_hold_kind(gd: GroundDriveSpec, input: VehicleInput) -> HillHold.Kind:
	return HillHold.Kind.NONE if gd.abs_equipped and input.abs_off else gd.hill_hold


## The driven axles' diffs this tick (`VehicleInput.axle_diff`, the LAB switch): the request, or
## STOCK on a body with its own rear lock (the tractors' DIFF LOCK key). Pure, so the switch never
## writes the shared spec.
static func axle_diff_mode(gd: GroundDriveSpec, input: VehicleInput) -> VehicleInput.AxleDiff:
	return VehicleInput.AxleDiff.STOCK if gd.rear_diff_lockable else input.axle_diff


## A driven axle's bias ratio under `mode` (`Differential.bias_capacity`): open (1) under OPEN, else
## the spec's `stock`. LOCKED is the unbounded coupling, never a ratio (`_couple_downstream`).
static func axle_bias(stock: float, mode: VehicleInput.AxleDiff) -> float:
	return 1.0 if mode == VehicleInput.AxleDiff.OPEN else stock


## The Ackermann fraction this tick (`VehicleInput.parallel_steer`, the LAB switch): 0 under
## PARALLEL, else the spec's. Pure, so the switch never writes the shared spec.
static func ackermann_fraction(gd: GroundDriveSpec, input: VehicleInput) -> float:
	return 0.0 if input.parallel_steer else gd.ackermann


## Whether the LAB's diff switch has an axle diff to act on: a driven two-wheel axle, on a body
## without its own lock.
func lab_axle_diff_fitted(gd: GroundDriveSpec) -> bool:
	return not gd.rear_diff_lockable and ((gd.driven_front and _front.size() == 2)
			or (gd.driven_rear and _rear.size() == 2))


## Stability control's tick (`StabilityControl`), before the drivetrain, which reads its fuel cap
## (`Drivetrain.esc_cap`): off the sensors a real unit has (speed, the mean steer applied last
## tick, yaw rate, and a lateral acceleration off the body's velocity change, gravity-free as a
## bank-compensated reading is), one wheel's brake torque, which `tick` adds to the pedal's; with a
## roll table, roll stability's application on every wheel, its threshold read on `roll_load_kg`.
## Off (not fitted, or `esc_off`) it brakes nothing, caps nothing and forgets its slip estimate.
## Signs + = left. The speed is the ground-plane velocity's whole magnitude, signed by the nose
## (`ground_speed`): its forward part alone drops under MIN_SPEED in a spin ESC must catch. The
## lateral axis is level (up × the nose), so a rolled body's heave never reads as side force.
## The yaw inertia is the solver's, read each tick: a body's mass can move.
func esc_step(body: RigidBody3D, gd: GroundDriveSpec, input: VehicleInput,
		drivetrain: Drivetrain, ground_speed: float, delta: float) -> void:
	var velocity := body.linear_velocity
	var prev_velocity := _esc_velocity
	_esc_velocity = velocity
	if not gd.esc_equipped or input.esc_off or esc_reference_k.is_empty():
		_clear_esc()
		esc_switched_off = gd.esc_equipped and input.esc_off
		drivetrain.esc_cap = 1.0
		return
	esc_switched_off = false
	var basis := body.global_basis
	var gravity := body.get_gravity()
	var level_up := VehicleMath.level_up(gravity)
	var lat_acc := VehicleMath.level_lateral_accel(velocity, prev_velocity, basis, gravity, delta)
	var yaw_rate := body.angular_velocity.dot(basis.y)
	var speed := signf(ground_speed) * (velocity - level_up * velocity.dot(level_up)).length()
	_slip_est = StabilityControl.slip_step(_slip_est, lat_acc, yaw_rate, speed, delta)
	var k := StabilityControl.reference_k(esc_reference_k, lat_acc / StabilityControl.G)
	var ref := StabilityControl.reference_yaw(speed, _applied_steer, _wheelbase, k, lat_acc)
	var inverse := VehicleMath.inverse_moment(body, basis.y)
	var out := StabilityControl.intervention(speed, ref, yaw_rate, _slip_est,
			1.0 / inverse if inverse > 0.0 else 0.0, _half_track, _axle_radius,
			Vector2(_brake_front, _brake_rear), _esc_torque, delta)
	_esc_torque = out["torques"]
	# Roll reads the larger of the measured g and the g the steer asks: it acts off the steering,
	# before the body builds the g.
	var roll_g := maxf(absf(lat_acc) / StabilityControl.G,
			StabilityControl.asked_lat_g(speed, _applied_steer, _wheelbase, k, lat_acc))
	_roll_app = StabilityControl.roll_application(speed, roll_g,
			StabilityControl.roll_lift_g(gd.esc_roll_lift_g,
			roll_load_kg if roll_load_kg > 0.0 else _load_kg()), _roll_app, delta)
	_roll_chamber = StabilityControl.roll_chamber_step(_roll_chamber, _roll_app, delta)
	_esc_brake = StabilityControl.corner_torques(_roll_chamber, _esc_torque,
			Vector2(_brake_front, _brake_rear))
	esc_yaw_active = _esc_torque != Vector4.ZERO
	esc_roll_active = _roll_app > 0.0
	esc_active = esc_yaw_active or esc_roll_active
	brake_light_request = StabilityControl.brake_light_request(StabilityControl.roll_retardation(
			_esc_brake, _esc_torque, _corner, _axle_radius, _load_kg()), brake_light_request)
	drivetrain.esc_cap = minf(out["throttle_cap"], 1.0 - _roll_app)


## Stability control braking nothing, with no slip estimate (`esc_step` off, `respawn`).
func _clear_esc() -> void:
	_esc_torque = Vector4.ZERO
	_slip_est = 0.0
	_roll_app = 0.0
	_roll_chamber = 0.0
	_esc_brake = Vector4.ZERO
	esc_active = false
	esc_yaw_active = false
	esc_roll_active = false
	brake_light_request = false


## Chassis highlight for yaw or roll braking. Ignore the venting chamber's negligible
## torque tail here only. The wheel still takes the full command in `tick`.
func esc_brakes(i: int) -> bool:
	return not is_zero_approx(_esc_brake[_corner[i]])


## What the axles the body drives put down (N): each wheel's peak longitudinal force at its load
## this tick, as its tyre solve scales it (`RayWheel.long_budget`). Read at
## rest, that is the static share with the coupled load on it: the gearbox's grip (`hold_step`). The
## front counts when the spec or the MFWD switch drives it, never the brake's engagement of it.
func static_drive_grip(gd: GroundDriveSpec, fwd_drive: bool) -> float:
	var grip := 0.0
	for w in wheels:
		var driven := gd.driven_rear if w.is_rear else (gd.driven_front or fwd_drive)
		if not w.in_contact or not driven:
			continue
		grip += w.long_budget(gd)
	return grip


## Mean spin speed of the driven wheels in the shaft frame (`shaft_frame`: each `n * omega`), which
## the drivetrain uses for gear pick and torque-curve placement. Called before Drivetrain.process;
## the driven count latched here is reused by tick() for the torque split.
func drive_omega(gd: GroundDriveSpec, input: VehicleInput) -> float:
	# MFWD: the tractor front axle engages at runtime, so `driven` is not fixed at _ready. The foot
	# brake engages it too where declared, the hill hold's included: the rigid shaft then carries the
	# rear brakes' torque to the front wheels (`_couple_differentials`).
	if gd.front_axle_engageable:
		var braking := gd.brake_engages_front_axle and foot_pedal(input) > 0.0
		for w in wheels:
			if not w.is_rear:
				w.driven = input.fwd_drive or gd.driven_front or braking  ## can only ADD drive

	_driven_count = 0
	var omega := 0.0
	for i in wheels.size():
		if wheels[i].driven:
			_driven_count += 1
			omega += _ratio[i] * wheels[i].omega
	return omega / maxf(1.0, _driven_count)


## The foremost front and rearmost rear anchor z (x front, y rear; m, body space), from the built
## wheels. INF front, -INF rear on a side with no wheel (never a real wheeled body).
func _axle_stations() -> Vector2:
	var front_z := INF
	var rear_z := -INF
	for w in wheels:
		if w.is_rear:
			rear_z = maxf(rear_z, w.anchor.z)
		else:
			front_z = minf(front_z, w.anchor.z)
	return Vector2(front_z, rear_z)


## Pure: ISOBUS curvature (1/km, + = right) to wheel angle (rad, same sign; the caller negates it
## for `_applied_steer`'s convention, as the plain `steer` path does). Returns the bicycle (mean)
## angle; `ackermann_angle` splits it per wheel. `angle = atan(wheelbase * curvature)`, clamped to
## the mechanical lock, never the speed-tapered one.
static func steer_angle_from_curvature(curvature_per_km: float, wheelbase: float,
		max_steer_deg: float) -> float:
	var max_rad := deg_to_rad(max_steer_deg)
	var angle := atan(wheelbase * (curvature_per_km / 1000.0))
	return clampf(angle, -max_rad, max_rad)


## Pure: a steered wheel's angle (rad, + = left) off the bicycle angle `mean`, the wheel's lateral
## offset (m, + = right) and the wheelbase: `tan δ_w = tan δ / (1 + f x tan δ / L)`. The two wheels'
## cotangent mean is `cot δ`, so the turn centre the bicycle angle asks for is kept. `f = 0` or
## `x = 0` returns `mean` exactly. Valid while `tan δ < L / (f |x|)` (`test_vehicle_catalog`).
static func ackermann_angle(mean: float, lateral_x: float, wheelbase: float,
		fraction: float) -> float:
	if fraction == 0.0 or lateral_x == 0.0 or wheelbase <= 0.0:
		return mean
	var t := tan(mean)
	return atan(t / (1.0 + fraction * lateral_x * t / wheelbase))


## The bicycle (mean) steer angle applied this tick (rad, + = left); each steered wheel's own angle
## is `ackermann_angle` of it.
func mean_steer_angle() -> float:
	return _applied_steer


## Wheel `w`'s angle this tick (rad, + = left): its Ackermann split (`fraction`,
## `ackermann_fraction`) of `mean_steer_angle` if it is steered, plus its roll and compliance steer
## off the shared latch (`RayWheel.roll_steer`, `RayWheel.compliance_steer`) on every axle.
## `mean_steer_angle` stays the driver's angle, without either.
func wheel_steer_angle(w: RayWheel, fraction: float) -> float:
	return (ackermann_angle(_applied_steer, w.anchor.x, _wheelbase, fraction)
			if w.steered else 0.0) + w.roll_steer() + w.compliance_steer()


## Pure: the hand-steering lock (deg) at `ground_speed` (m/s): `max_steer_deg` with the high-speed
## falloff toward `min_steer_frac` by `steer_falloff_speed` (min_steer_frac == 1.0 disables it).
static func steer_lock_deg(gd: GroundDriveSpec, ground_speed: float) -> float:
	var steer_falloff := 1.0
	if gd.steer_falloff_speed > 0.0:
		steer_falloff = lerpf(1.0, gd.min_steer_frac,
				clampf(absf(ground_speed) / gd.steer_falloff_speed, 0.0, 1.0))
	return gd.max_steer_deg * steer_falloff


## The guidance path's slew TARGET, in the unit of `input.steer` ([-1, 1], + = right): the
## untapered lock angle for the commanded curvature over that lock, so `BaseVehicle` slews it at
## `spec.steer_speed` like hand-steering. NAN with no guidance command or no wheelbase, so the
## caller falls back to `input.steer`.
func guidance_steer_unit(input: VehicleInput, gd: GroundDriveSpec) -> float:
	if input.guidance_curvature == VehicleInput.GUIDANCE_CURVATURE_NONE or _wheelbase <= 0.0:
		return NAN
	var max_rad := deg_to_rad(gd.max_steer_deg)
	return steer_angle_from_curvature(input.guidance_curvature, _wheelbase, gd.max_steer_deg) \
			/ max_rad


## Statement order is load-bearing: the differentials settle every wheel's spin and brake off its
## step, so they must follow spin integration. `axle_torque` is the rigid crank's (`Drivetrain.process`): 0 where the
## engine drives wheels, whose drive arrives through `drivetrain`'s coupling inside the solve.
func tick(body: RigidBody3D, spec: VehicleSpec, input: VehicleInput, steer: float,
		axle_torque: float, ground_speed: float, delta: float,
		grip_terrains: Array[Node], drivetrain: Drivetrain = null) -> void:
	var gd := spec.ground_drive
	if input.guidance_curvature != VehicleInput.GUIDANCE_CURVATURE_NONE and _wheelbase > 0.0:
		# `steer` (already slewed from guidance_steer_unit) is in mechanical-lock units: no speed
		# taper, so the driven radius tracks the command at any speed.
		_applied_steer = -steer * deg_to_rad(gd.max_steer_deg)
	else:
		_applied_steer = -steer * deg_to_rad(steer_lock_deg(gd, ground_speed))

	var space := body.get_world_3d().direct_space_state
	retarder_torque_applied = 0.0
	var pawl := maxf(pawl_torque(park_engaged, gd, ground_speed),
			standstill_lock / maxf(1.0, _driven_count))
	# The driven wheels, which the pawl locks while it is in. The pawl is quoted at the drive radius,
	# so a wheel geared at `n` sees `n` times it.
	var locked := PackedInt32Array()
	for i in wheels.size():
		wheels[i].lock_torque = pawl * _ratio[i] if wheels[i].driven else 0.0
		if wheels[i].lock_torque > 0.0:
			locked.append(i)
	if _swing_stop > 0.0:
		_step_swing(gd, delta)
	RayWheel.size_cap_masses(wheels, body, gd)
	# One anti-roll, roll- and compliance-steer snapshot for the whole body before any wheel ticks
	# (`RayWheel.anti_roll_partner`).
	for w in wheels:
		w.latch_bar()
	# Traction control rides the drive alone, a hold each wheel latches and the differentials settle
	# with its brake, bounded by its share of what the coupling may pass; `tcs_off` (bridge or local
	# setting) switches it off.
	var tcs_slip := RayWheel.TCS_SLIP if gd.tcs_equipped and not input.tcs_off else 0.0
	var tcs_drive := drivetrain.tcs_drive_torque() / maxf(1.0, _driven_count) \
			if drivetrain != null and Drivetrain.drives_wheels(spec) else 0.0
	var pedal := pedal_application(foot_pedal(input))
	var fraction := ackermann_fraction(gd, input)
	for i in wheels.size():
		var w := wheels[i]
		w.steer_angle = wheel_steer_angle(w, fraction)
		# The nominal equal split (open-diff law) of the shaft torque, geared to the wheel;
		# `_couple_differentials` adds what a biasing, locked or rigid diff moves on top, once every
		# wheel has integrated.
		var drive_t := axle_torque / _driven_count * _ratio[i] if w.driven else 0.0
		# The service brake fades with its temperature (`RayWheel.brake_fade`); the pedal map stays
		# on the cold capacity, so a faded brake asks more pedal for the same deceleration.
		var brake_t := service_torque(pedal, _brake_rear if w.is_rear else _brake_front,
				_esc_brake[_corner[i]]) * w.brake_fade()
		var friction_t := brake_t
		# Anti-lock rides the foot brake and the retarder; a handbrake or spring brake is a
		# mechanical hold no ABS modulates, so a wheel under one brakes without.
		var abs_slip := RayWheel.ABS_SLIP if anti_lock_on(gd, input) else 0.0
		if w.is_rear:
			# The same lining as the foot brake: it heats the brake and fades with it.
			var parking := parking_torque(input.handbrake, spring_brake, gd) * w.brake_fade()
			brake_t += parking
			friction_t += parking
			if parking > 0.0:
				abs_slip = 0.0
			# Retarder (truck only): a brake on the driven axle, never a separate model. Its slip cap
			# reads last tick's compliance (a free wheel's `delta / I` before the first tick).
			# COMPROMISE: on the tick a gripping wheel leaves the ground the cap is up to
			# `1 + reaction_stiffness` too generous and the retarder can stop the lifted wheel; ABS
			# lets it spin back up on landing. Exact needs the cap solved inside RayWheel's step.
			if gd.retarder_equipped and w.driven:
				var compliance := w.spin_compliance if w.spin_compliance > 0.0 \
						else delta / w.wheel_inertia
				var ret := Drivetrain.retarder_torque(
						input.retarder, ground_speed, w.omega, w.wheel_radius, compliance,
						_retarder_rating)
				brake_t += ret
		w.brake_friction_share = friction_t / brake_t if brake_t > 0.0 else 1.0
		w.tick(body, gd, space, drive_t, brake_t, delta, grip_terrains, abs_slip,
				tcs_slip if w.driven else 0.0, tcs_drive * _ratio[i] if w.driven else 0.0)

	var coupled := drivetrain if drivetrain != null and Drivetrain.drives_wheels(spec) else null
	_couple_differentials(gd, input, axle_torque, locked, pawl * locked.size(), coupled)
	# The body takes each tyre's force at its settled spin (`RayWheel.apply_patch`); the controller
	# reads the slip that leaves.
	for w in wheels:
		w.apply_patch(body)
	if coupled != null:
		_report_to_controller(gd, input, coupled)
	# ABS can reduce the combined brake. Split the settled torque by the commanded shares
	# for both the retarder readout and lining heat.
	for w in wheels:
		retarder_torque_applied += w.brake_reacted * (1.0 - w.brake_friction_share)
		w.heat_brake(ground_speed, delta)
		w.update_visual(gd, delta)
	_apply_resistance(body, gd, delta)
	_apply_downforce(body, gd)


## The oscillating front axle's beam, stepped once off last tick's front contact forces before any
## wheel ticks (`RayWheel.swing_step`): both front wheels take the one angle.
func _step_swing(gd: GroundDriveSpec, delta: float) -> void:
	var a := wheels[_front[0]]
	var b := wheels[_front[1]]
	var moment := RayWheel.swing_moment(PackedVector3Array([a.patch_point, b.patch_point]),
			PackedVector3Array([a.patch_force, b.patch_force]), a.swing_pivot)
	var theta := RayWheel.swing_step(a.swing, moment, _swing_turn, gd.spring_rate,
			(gd.damper_bump + gd.damper_rebound) / 2.0, _half_track.x, delta, _swing_stop)
	_swing_turn = theta - a.swing
	a.swing = theta
	b.swing = theta


## The declared differentials, as coupling torques solved off each wheel's own spin step with every
## wheel's holds inside each solve, then every wheel settled (`RayWheel.settle_spin`). Solved in the
## shaft frame (`shaft_frame`): every torque here is the shaft's, and a wheel geared at `n` takes
## `n` times it. `locked` / `lock_capacity`: the park pawl's driven wheels; `drivetrain`: the crank
## in D or R.
## Order: gearbox output, centre, each axle, settle. The gearbox output is solved over the
## couplings under it: the pawl's lock always, the crank above a rigid one (`_rigid_downstream`).
## COMPROMISE: each axle after the centre, so an axle coupling moves a mean the centre balanced;
## exact needs each axle solved inside the centre's solve. docs/vehicles.md, "The solve order".
func _couple_differentials(gd: GroundDriveSpec, input: VehicleInput, axle_torque: float,
		locked := PackedInt32Array(), lock_capacity := 0.0, drivetrain: Drivetrain = null) -> void:
	_coupling.fill(0.0)
	_lock_coupling.fill(0.0)
	var front_driven := _axle_driven(_front)
	var rear_driven := _axle_driven(_rear)
	# A lock is one rigid shaft whether or not the axle is driven this tick; the LAB's locks only
	# the axles the spec drives.
	_axle_diff = axle_diff_mode(gd, input)
	var lab_locked := _axle_diff == VehicleInput.AxleDiff.LOCKED
	front_diff_locked = lab_locked and gd.driven_front and _front.size() == 2
	rear_diff_locked = ((gd.rear_diff_lockable and input.diff_lock) or (lab_locked and gd.driven_rear)) \
			and _rear.size() == 2
	var shaft_torque := axle_torque
	_drive_torque = axle_torque
	var lock_holds := false
	if not locked.is_empty() and lock_capacity > 0.0:
		# Torque the case takes off the output, split over the driven wheels like a drive torque:
		# it is what the diffs carry in P, so it sizes a biasing diff's capacity too. Solved over
		# them: it stops the output once the couplings under it have moved the driven wheels' mean.
		var base := shaft_torque
		var lock := Differential.falling_root(
				func(t: float) -> float: return -_settled_drive_spin(gd, locked, base, t,
						front_driven, rear_driven),
				lock_capacity)
		lock_holds = absf(lock) < lock_capacity
		_share(locked, lock)
		for i in locked:
			_lock_coupling[i] = lock / locked.size() * _ratio[i]
		shaft_torque += lock
	if drivetrain != null:
		# In N or P the crank settles free and passes nothing (`Drivetrain.couple`).
		var driven := PackedInt32Array()
		for i in wheels.size():
			if wheels[i].driven:
				driven.append(i)
		var drive := 0.0
		if _rigid_downstream(gd, front_driven, rear_driven):
			var base := shaft_torque
			var spin_at := func(torque: float) -> float:
				return _settled_drive_spin(gd, driven, base, torque, front_driven, rear_driven)
			drive = drivetrain.couple(
					func(spin: float, compliance: float, capacity: float) -> float:
						return Differential.falling_root(
								func(t: float) -> float: return spin - t * compliance - spin_at.call(t),
								capacity),
					spin_at)
		else:
			# The turbine's side, read only while a converter slips.
			var held: Array = _outputs(driven) if drivetrain.converting else []
			drive = drivetrain.couple(
					func(spin: float, compliance: float, capacity: float) -> float:
						return -_coupling_torque(driven, PackedInt32Array(), capacity, spin, compliance),
					func(torque: float) -> float:
						return Differential.settled_mean_spin(held[0], held[1], held[2], held[3],
								held[4], held[5], held[6], torque))
		_drive_torque += drive
		if drive != 0.0:
			_share(driven, drive)
			shaft_torque += drive
	_couple_downstream(gd, shaft_torque, front_driven, rear_driven)
	for i in wheels.size():
		wheels[i].settle_spin(_coupling[i], _lock_coupling[i])
	# The pawl holds the whole driveline still, or none of it: one wheel turning is the lock slipping
	# or an open diff counter-rotating off it.
	if lock_holds:
		for i in locked:
			if absf(wheels[i].omega) > LOCK_STUCK_SPIN:
				return
		for i in locked:
			wheels[i].hold_by_lock()


## The couplings under the gearbox output, `shaft_torque` (N·m) through them: the centre whenever
## both axles are driven, then each axle, its capacity sized off the torque it received.
func _couple_downstream(gd: GroundDriveSpec, shaft_torque: float, front_driven: bool,
		rear_driven: bool) -> void:
	var per_wheel := shaft_torque / maxf(1.0, _driven_count)
	var front_in := per_wheel * _front.size() if front_driven else 0.0
	var rear_in := per_wheel * _rear.size() if rear_driven else 0.0
	# The lock's and the crank's solves probe this pass before its last call: that call's readout
	# stands.
	diff_capacity = Vector3(NAN, NAN, NAN)
	diff_moved = Vector3(NAN, NAN, NAN)
	if front_driven and rear_driven:
		var centre_cap := INF if gd.centre_diff_rigid \
				else Differential.bias_capacity(shaft_torque, gd.centre_diff_bias)
		# Positive moves torque from the rear axle to the front one.
		var t := _coupling_torque(_rear, _front, centre_cap)
		diff_capacity.z = centre_cap
		diff_moved.z = t
		if t != 0.0:
			_share(_rear, -t)
			_share(_front, t)
			rear_in -= t
			front_in += t
	if front_diff_locked:
		_couple_axle(_front, INF, 0)
	elif front_driven:
		_couple_axle(_front, Differential.bias_capacity(front_in,
				axle_bias(gd.diff_bias_front, _axle_diff)), 0)
	if rear_diff_locked:
		_couple_axle(_rear, INF, 1)
	elif rear_driven:
		_couple_axle(_rear, Differential.bias_capacity(rear_in,
				axle_bias(gd.diff_bias_rear, _axle_diff)), 1)


## A rigid coupling sits under the gearbox output: MFWD's centre, or an axle lock on a driven axle.
## The one-pass order shares the output's torque equally (the open-diff law) and lands the crank on
## the driven wheels' arithmetic mean; a rigid coupling then re-lands them on its compliance-weighted
## mean. A light, free wheel beside a loaded one (the tractor's fronts on a steep grade) sits far
## above it in the first, so a locked clutch would hold its crank at up to 3x its wheels' spin, every tick
## (docs/vehicles.md, "The solve order"). A biasing coupling moves no more than its capacity.
func _rigid_downstream(gd: GroundDriveSpec, front_driven: bool, rear_driven: bool) -> bool:
	return (front_driven and rear_driven and gd.centre_diff_rigid) \
			or (front_driven and front_diff_locked) or (rear_driven and rear_diff_locked)


## The driven wheels' mean spin in the shaft frame (rad/s) once `torque` (N·m) more is shared over
## them and the couplings under the gearbox output have solved on it (`_couple_downstream`, the
## shaft carrying `base + torque`), each wheel settled on its holds: what the gearbox output turns
## at. Nondecreasing in `torque`; every coupling solved here is undone.
func _settled_drive_spin(gd: GroundDriveSpec, driven: PackedInt32Array, base: float,
		torque: float, front_driven: bool, rear_driven: bool) -> float:
	var saved := _coupling.duplicate()
	_share(driven, torque)
	_couple_downstream(gd, base + torque, front_driven, rear_driven)
	var sum := 0.0
	for i in driven:
		var w := wheels[i]
		# `settled_spin` is positively homogeneous: gearing the settled spin settles the geared one.
		sum += _ratio[i] * RayWheel.settled_spin(w.omega + _coupling[i] * w.spin_compliance,
				w.brake_spin, w.abs_floor, w.tcs_spin, w.tcs_ceiling, w.roll_spin)
	_coupling = saved
	return sum / maxf(1.0, driven.size())


## What the transmission controller reads off the driven wheels for its next tick: ABS holding one
## of them (`Drivetrain.abs_release`), and engine braking slipping their mean past the traction
## control's floor (`Drivetrain.drag_control`, where TC is fitted and on).
func _report_to_controller(gd: GroundDriveSpec, input: VehicleInput,
		drivetrain: Drivetrain) -> void:
	var abs_held := false
	var slip_sum := 0.0
	var n := 0
	for w in wheels:
		if w.driven:
			abs_held = abs_held or w.abs_active
			slip_sum += w.long_slip
			n += 1
	drivetrain.abs_release = abs_held
	var dir := Drivetrain.drive_sign(drivetrain.gear_byte)
	drivetrain.drag_control = gd.tcs_equipped and not input.tcs_off and drivetrain.overrun \
			and n > 0 and dir * slip_sum / n < -RayWheel.TCS_SLIP


## Couple the two wheels of one axle through a diff of `capacity` (shaft torque); only a two-wheel
## axle is a differential. Records it in `diff_capacity` / `diff_moved` at `k` (0 front, 1 rear).
func _couple_axle(axle: PackedInt32Array, capacity: float, k: int) -> void:
	if axle.size() != 2:
		return
	diff_capacity[k] = capacity
	diff_moved[k] = 0.0
	if capacity <= 0.0:
		return
	var t := _coupling_torque(axle.slice(0, 1), axle.slice(1, 2), capacity)
	diff_moved[k] = t
	_coupling[axle[0]] -= t * _ratio[axle[0]]
	_coupling[axle[1]] += t * _ratio[axle[1]]


## Torque (N·m) a coupling of `capacity` moves from `side_a`'s wheels to `side_b`'s, each wheel
## entering with what the diffs passed it so far this tick and its latched holds (brake, traction
## control). A `far_spin` adds to side b one more output with that spin (rad/s) and
## `far_compliance`, which holds nothing: the gearbox case under the pawl (0, 0), or the crank
## behind its coupling (`Drivetrain.couple`).
func _coupling_torque(side_a: PackedInt32Array, side_b: PackedInt32Array, capacity: float,
		far_spin := NAN, far_compliance := 0.0) -> float:
	if capacity <= 0.0:
		return 0.0
	var outputs := _outputs(side_a + side_b)
	var omega: PackedFloat64Array = outputs[0]
	var compliance: PackedFloat64Array = outputs[1]
	var can_take: PackedFloat64Array = outputs[2]
	var stop_at: PackedFloat64Array = outputs[3]
	var tcs_share: PackedFloat64Array = outputs[4]
	var tcs_at: PackedFloat64Array = outputs[5]
	var roll_take: PackedFloat64Array = outputs[6]
	if not is_nan(far_spin):
		omega.append(far_spin)
		compliance.append(far_compliance)
		can_take.append(0.0)
		stop_at.append(0.0)
		tcs_share.append(0.0)
		tcs_at.append(0.0)
		roll_take.append(0.0)
	return Differential.braked_coupling_torque(omega, compliance, can_take, stop_at, tcs_share,
			tcs_at, roll_take, side_a.size(), capacity)


## The wheels at `indices` as a solve's outputs in the shaft frame (`shaft_frame`), each entering
## with what the diffs passed it so far this tick: [spin, compliance, `brake_spin`, `abs_floor`,
## `tcs_spin`, `tcs_ceiling`, `roll_spin`].
func _outputs(indices: PackedInt32Array) -> Array[PackedFloat64Array]:
	var omega := PackedFloat64Array()
	var compliance := PackedFloat64Array()
	var can_take := PackedFloat64Array()
	var stop_at := PackedFloat64Array()
	var tcs_share := PackedFloat64Array()
	var tcs_at := PackedFloat64Array()
	var roll_take := PackedFloat64Array()
	var ratios := PackedFloat64Array()
	for i in indices:
		var w := wheels[i]
		omega.append(w.omega + _coupling[i] * w.spin_compliance)
		compliance.append(w.spin_compliance)
		can_take.append(w.brake_spin)
		stop_at.append(w.abs_floor)
		tcs_share.append(w.tcs_spin)
		tcs_at.append(w.tcs_ceiling)
		roll_take.append(w.roll_spin)
		ratios.append(_ratio[i])
	var outputs: Array[PackedFloat64Array] = [omega, compliance, can_take, stop_at, tcs_share, tcs_at,
			roll_take]
	shaft_frame(outputs, ratios)
	return outputs


## Re-states a solve's wheel-side outputs (`_outputs`' arrays, in place) as the shaft sees them,
## wheel `i` geared to it at `ratios[i]` = `wheel_radius / GroundDriveSpec.drive_radius()`, so
## wheels on one road speed share one shaft spin `n * omega`. A gear of ratio `n` reflects spin x n,
## torque / n and so compliance (spin per torque) x n²; the holds are spins, x n.
## `RayWheel.settled_spin` is positively homogeneous (`move_toward`, min / max), so settling in this
## frame is settling the wheel and gearing the result: `Differential.braked_coupling_torque` is
## exact in it. A shaft torque `T` reaches the wheel as `n * T` (`_share`). Within one axle `n` is
## shared, so an axle diff sees no change; on equal radii every `n` is exactly 1, the identity.
static func shaft_frame(outputs: Array[PackedFloat64Array], ratios: PackedFloat64Array) -> void:
	for k in outputs.size():
		var values := outputs[k]  # a packed array is shared, so this scales the caller's
		for i in ratios.size():
			values[i] *= ratios[i] * ratios[i] if k == 1 else ratios[i]


## Shaft torque into an axle, split equally over its wheels (the open-diff law) and geared to each.
func _share(axle: PackedInt32Array, torque: float) -> void:
	var share := torque / maxf(1.0, axle.size())
	for i in axle:
		_coupling[i] += share * _ratio[i]


func _axle_driven(axle: PackedInt32Array) -> bool:
	for i in axle:
		if wheels[i].driven:
			return true
	return false


## Aero drag and side force against the level's wind (`WindField.at`); the drag, with each
## wheel's rolling moment (`RayWheel.tick`), sets top speed. Both act at the declared
## aero centre: its height gives drag a pitch moment and the side force a roll moment, its z the
## side force a yaw moment. Inert when no drag area is declared.
func _apply_resistance(body: RigidBody3D, gd: GroundDriveSpec, delta: float) -> void:
	if gd.drag_area <= 0.0:
		return
	apply_at(body, VehicleMath.air_force(body.linear_velocity, WindField.at(body),
			body.global_basis, gd.drag_area, gd.side_area, body.mass, delta), gd.aero_centre)


## Downforce down the body's own up axis so it follows roll and pitch, split between the axles by
## `downforce_front` (`_downforce_at`), else through the live COM. Not gated on ground contact.
func _apply_downforce(body: RigidBody3D, gd: GroundDriveSpec) -> void:
	if gd.downforce_area <= 0.0:
		return
	var force := -body.global_basis.y * VehicleMath.aero_downforce(body.linear_velocity.length(),
			gd.downforce_area)
	if is_nan(_downforce_at.x):
		body.apply_central_force(force)
	else:
		body.apply_force(force, body.global_basis * _downforce_at)


## `force` at the body-space point `at` (from the origin, `GroundDriveSpec.aero_centre`); ZERO =
## through the live COM. `apply_force` takes the offset from the origin in global orientation.
static func apply_at(body: RigidBody3D, force: Vector3, at: Vector3) -> void:
	if at == Vector3.ZERO:
		body.apply_central_force(force)
	else:
		body.apply_force(force, body.global_basis * at)


## Per-axle slip telemetry; clears `ground` if any wheel is off the road.
func fill_slip(t: VehicleTelemetry) -> void:
	var slip_sum := [0.0, 0.0]
	var count := [0, 0]
	for w in wheels:
		var axle := 1 if w.is_rear else 0
		slip_sum[axle] += w.slip_size
		count[axle] += 1
		if not w.in_contact:
			t.ground = false
	t.slip_front = slip_sum[0] / maxi(1, count[0])
	t.slip_rear = slip_sum[1] / maxi(1, count[1])


## Brake temperature telemetry: the hottest of this drive's own wheels (a trailer's are its own).
func fill_brake_temp(t: VehicleTelemetry) -> void:
	var hottest := BrakeThermal.AMBIENT_C
	for w in wheels:
		hottest = maxf(hottest, w.brake_temp)
	t.brake_temp = hottest


## Total suspension force carried by the rear axle this tick (N): what `axle_load` reads.
func rear_suspension_force() -> float:
	var total := 0.0
	for w in wheels:
		if w.is_rear:
			total += w.suspension_force
	return total


## Rear-slip dust, scaled by rear slip, world-space so the plume stays where kicked up.
func update_dust(t: VehicleTelemetry) -> void:
	if _dust == null:
		return
	var midpoint := Vector3.ZERO
	var rear_contacts := 0
	var slide := 0.0
	var slip_sum := 0.0
	var rear_count := 0
	for w in wheels:
		if w.is_rear:
			slip_sum += w.slip
			rear_count += 1
		if w.is_rear and w.in_contact:
			midpoint += w.contact_point
			rear_contacts += 1
			slide = maxf(slide, w.slide_speed)
	var intensity := 0.0
	if rear_contacts > 0 and maxf(absf(t.speed), slide) > DUST_MOVING:
		_dust.global_position = midpoint / rear_contacts
		var rear_slip := slip_sum / rear_count
		intensity = clampf(
				(rear_slip - DUST_SLIP_MIN) / (DUST_SLIP_FULL - DUST_SLIP_MIN), 0.0, 1.0)
	# The initial ramp is sampled once per birth. Its white fraction sets the density
	# without resizing the emitter or changing the fade of puffs already in flight.
	if intensity > 0.01:
		if not is_equal_approx(_dust.color_initial_ramp.get_offset(1), intensity):
			_dust.color_initial_ramp.set_offset(1, intensity)
		_dust.show()
	_dust.emitting = intensity > 0.01


## The wheel and dust half of BaseVehicle.respawn, avoiding a suspension spike and a dust streak.
func respawn() -> void:
	# Respawn listeners can read the drive before the next tick rewrites these values.
	_applied_steer = 0.0
	front_diff_locked = false
	rear_diff_locked = false
	retarder_torque_applied = 0.0
	park_engaged = false
	standstill_lock = 0.0
	_hold = Vector2.ZERO
	hill_holding = false
	_drive_torque = 0.0
	_clear_esc()
	_esc_velocity = Vector3(NAN, NAN, NAN)
	esc_switched_off = false
	_swing_turn = 0.0
	diff_capacity = Vector3(NAN, NAN, NAN)
	diff_moved = Vector3(NAN, NAN, NAN)
	for w in wheels:
		w.reset()
	if _dust != null:
		# A visible CPU emitter spawns its first puff inside restart().
		_dust.hide()
		_dust.restart()
		_dust.emitting = false


func _build_dust() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	# Spans the rear track so the dust reads as coming from both wheels.
	var half_track := maxf(0.6, _half_track.y)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(half_track, 0.1, 0.25)
	p.direction = Vector3.UP
	p.spread = 40.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 2.2
	p.gravity = Vector3(0.0, -1.0, 0.0)
	p.damping_min = 1.0
	p.damping_max = 2.5
	p.scale_amount_min = 0.35
	p.scale_amount_max = 0.7
	p.angle_min = -180.0
	p.angle_max = 180.0
	var scale_curve := Curve.new()
	scale_curve.add_point(Vector2(0.0, 0.5))
	scale_curve.add_point(Vector2(1.0, 1.0))
	p.scale_amount_curve = scale_curve
	var grad := Gradient.new()
	grad.set_color(0, Color(0.92, 0.90, 0.85, 0.5))
	grad.set_color(1, Color(0.92, 0.90, 0.85, 0.0))
	p.color_ramp = grad
	var density := Gradient.new()
	density.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	density.set_color(0, Color.WHITE)
	density.set_color(1, Color.TRANSPARENT)
	p.color_initial_ramp = density

	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = _soft_dot_texture()
	quad.material = mat

	p.name = "DustEmitter"
	# Keep the same local visibility box as the GPU plume, including its light overlap.
	p.visibility_aabb = AABB(Vector3(-4, -4, -4), Vector3(8, 8, 8))
	p.local_coords = false
	p.amount = 24
	p.lifetime = 0.9
	p.mesh = quad
	p.emitting = false
	# A new CPU emitter can submit its empty MultiMesh until its first emission cycle.
	p.hide()
	return p


## Soft round alpha mask (radial white to transparent) so dust quads read as puffs, not squares.
func _soft_dot_texture() -> Texture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	return tex
