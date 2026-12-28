class_name TowedBody
extends RigidBody3D
## A towed trailer (semi or drawbar): a RigidBody3D on a joint carrying unmodified RayWheels,
## undriven and braked. Not a BaseVehicle and never registers with InputRouter; brake demand
## arrives as a number, and `TowHost.tick_towing` ticks it to fix integration order. A body fitted
## with roll-over control (`GroundDriveSpec.trailer_roll_equipped`) also brakes itself off its own
## sensors, the higher of the two on each side.
##
## Geometry: origin at the kingpin, ground at y = -1.05, trailer-space z is distance back from
## the kingpin, wheel anchors at negative y. `consumers()` is declared in code, never exported
## data, so a scene edit cannot claim a connection the machine lacks. Payload load models reach
## the world only through `set_load_offset`, so axle loads follow as consequences.

## What a towed body can plug into on the towing unit, gated by TowHost. No data-bus entry: ISO
## 11992 belongs to the towing unit's ISO 7638 connector (VehicleSpec.trailer_bus_equipped).
## NOT ImplementBase.Connection, whose bits deliberately differ (PTO is 1 here, 4 there) and whose
## PTO and SCV are a different shaft and different plumbing. The only fact stated in both is the
## hose (HYDRAULIC here <-> Connection.SCV there), on FarmTipper alone, pinned by
## test_drawbar_trailer. Never mask one enum's value against the other's uses().
enum Consumer {
	PTO = 1,        ## driven off the towing unit's chassis PTO (a tipper's hydraulic pump)
	HYDRAULIC = 2,  ## fed by a proportional hydraulic valve on the towing unit
}

const Layers := preload("res://src/physics/collision_layers.gd")
const RAISE_SPEED_MS := 0.15  ## m/s; a genuine standstill, stricter than RefuseBody's arm
## Parking-brake application the raise interlock demands (`RefuseBody.PARK_BRAKE_MIN`'s rule).
const RAISE_PARK_BRAKE_MIN := 0.5

## Contacts reported at once; `body_is_colliding` only checks emptiness.
const MAX_CONTACTS_REPORTED := 4

## Seconds the service brake takes to travel its whole stroke, filling and venting. Air reaches a
## towed body's chambers behind the towing unit's, and that lag makes a rig "push" on the first
## application; venting is the slower. A rate limit, so a part application arrives proportionally
## sooner. The HANDBRAKE is not lagged: spring brakes are a mechanical lock applied BY the loss of
## air.
const BRAKE_APPLY_S := 0.35
const BRAKE_RELEASE_S := 0.5

## Scene node whose Node3D children are the wheel visuals, in the ground drive's wheel_positions
## order. A count mismatch is an authoring error and says so.
@export var wheel_root: NodePath = ^"Wheels"
@export var spec: VehicleSpec

var wheels: Array[RayWheel] = []

## The trailer's own lamps, resolved off its own spec and root, driven off the lamp bits already
## riding VehicleInput.
var _lamps := LampSet.new()

## PTO drive as the towing unit last handed it down; a trailer declaring no PTO reads a dead shaft.
var pto_on := false
var pto_rpm := 0
## Proportional valve opening as last handed down, 0..1. Gated at the coupling like the PTO.
var valve_flow := 0.0

## Longitudinal acceleration along this body's own forward axis (m/s^2, + = speeding up),
## differentiated from its velocity each tick. The tanker's surge model reads it.
var accel_fwd := 0.0

var _last_fwd_speed := 0.0
## Lateral acceleration on the level axis left of this body's nose (m/s^2, + = left): its EBS's
## sensor, gravity-free and bank-compensated as `WheelDrive.esc_step` reads the unit's. Roll-over
## control and its lift table (`measure_semi_launch`) read it.
var accel_lat := 0.0
## Last tick's velocity, NAN until a tick has one: a first difference off zero is a spike.
var _last_velocity := Vector3(NAN, NAN, NAN)
var _load_offset := Vector3.ZERO  ## metres the payload has moved from the spec's centre of mass
## Service-brake application the chambers have actually reached, 0..1, behind the commanded one.
var _brake_actual := 0.0
## Roll-over control's state (`StabilityControl.trailer_roll_step`) and the application each side's
## chambers have reached (x left, y right), 0..1 behind its command.
var _roll_state := StabilityControl.trailer_roll_state()
var _roll_actual := Vector2.ZERO


func _ready() -> void:
	# Same layer as the towing vehicle; set above the spec guards, which return early, so an
	# authoring-error trailer still collides.
	collision_layer = Layers.VEHICLE
	collision_mask = Layers.WORLD
	# Say what is missing rather than null-deref below.
	if spec == null:
		push_error("%s: no VehicleSpec — the trailer has no mass, wheels or brakes" % name)
		return
	if spec.ground_drive == null:
		push_error("%s: VehicleSpec declares no ground_drive — no wheels, suspension or brakes"
				% name)
		return
	mass = spec.mass
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	# Where it sits between kingpin and bogie is the load split (Articulation.kingpin_share).
	center_of_mass = spec.center_of_mass
	can_sleep = false
	# Drag is declared, never the engine default (src/vehicles/CLAUDE.md § Physics); not
	# a BaseVehicle, so nothing else clears it here.
	linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	linear_damp = 0.0
	# Angular damping is declared too: 0 is none (VehicleSpec.angular_damping).
	VehicleMath.declare_angular_damp(self, spec.angular_damping)
	# A heavy body off a kerb can cross thin terrain collision in one tick.
	continuous_cd = true
	# What TowHost's fit check reads (body_is_colliding). Cheap: normally no contacts at all.
	contact_monitor = true
	max_contacts_reported = MAX_CONTACTS_REPORTED
	var visuals: Array[Node3D] = []
	var root := get_node_or_null(wheel_root)
	if root != null:
		for child in root.get_children():
			if child is Node3D:
				visuals.append(child as Node3D)
	var gd := spec.ground_drive
	if visuals.size() != gd.wheel_positions.size():
		push_error("%s: %d wheel visuals for %d spec wheel positions" % [
				name, visuals.size(), gd.wheel_positions.size()])
	# Static per-corner share of this trailer's own mass (`RayWheel.corner_mass`, the clamps), and
	# of what its bogie carries, the coupling taking the rest (`RayWheel.reference_load`, the tyre laws).
	var corner_mass := spec.mass / maxf(1.0, gd.wheel_positions.size())
	var share := kingpin_share()
	if share >= 1.0:
		push_error("%s: centre of mass at or ahead of the kingpin, the bogie carries nothing:"
				% name + " reference_load 0 switches the tyre load laws off")
	var ref_load := corner_mass * (1.0 - share) * BrakeSizing.G
	for i in gd.wheel_positions.size():
		var visual: Node3D = visuals[i] if i < visuals.size() else null
		# Undriven and unsteered: a semi-trailer axle only ever brakes.
		var wheel := RayWheel.new(gd.wheel_positions[i], false, false, visual, corner_mass)
		wheel.reference_load = ref_load
		wheel.apply_suspension(gd)
		# A towed body keeps its stock tyre: no swap reaches it.
		wheel.apply_tyre(gd.tyre, gd.tyre)
		wheels.append(wheel)
	if gd.has_anti_roll_bar() or gd.has_roll_steer() or gd.has_compliance_steer():
		RayWheel.pair_axles(wheels)
	# LampSet tolerates every path missing: a lampless trailer binds nothing.
	_lamps.setup(self, spec)


## Mirror the rig's lamp state onto this trailer, called by TowHost. Not physics, so it runs even
## on a frozen showroom trailer. The contract has no trailer lamp signal: brake_lamp is one bit
## shown at both ends of the combination.
func apply_lamps(brake_on: bool, headlights: int, turn_left: bool, turn_right: bool) -> void:
	_lamps.apply(brake_on, headlights, turn_left, turn_right)


## One physics tick of the trailer's running gear. `brake01` and `handbrake01` are computed by the
## towing unit (`handbrake01` is its parking brake: the lever or its air gate). The parking brake is
## on every axle of the bogie, not a rear pair: the tractor's two driven wheels alone hold the 32 t
## rig on 18 % with a 1.2 margin, and only after it settles onto them (`box_spec.tres`). Roll-over
## control, where fitted, runs here on the trailer's own sensors; the towing unit's `esc_off` never
## reaches it (a trailer EBS is not switched from the cab).
func tick_towed(brake01: float, handbrake01: float, delta: float,
		grip_terrains: Array[Node]) -> void:
	# Empty means _ready found no spec, so roll along as dead weight rather than erroring at 60 Hz.
	if wheels.is_empty():
		return
	# Measured before the wheels integrate, so it is last tick's motion.
	if delta > 0.0:
		var fwd_speed := -global_transform.basis.z.dot(linear_velocity)
		accel_fwd = (fwd_speed - _last_fwd_speed) / delta
		_last_fwd_speed = fwd_speed
		_sense_lateral(delta)
	# The body model runs before the wheels, so a load shift this tick is under the springs now.
	tick_body(delta)
	var space := get_world_3d().direct_space_state
	var gd := spec.ground_drive
	_brake_actual = lagged_brake(_brake_actual, brake01, delta)
	var roll_cmd := _roll_control_step(gd, delta)
	_roll_actual = Vector2(lagged_brake(_roll_actual.x, roll_cmd.x, delta),
			lagged_brake(_roll_actual.y, roll_cmd.y, delta))
	# The service and parking terms push the same lining and fade with each wheel's brake
	# (`RayWheel.brake_fade`). Each side's service is the higher of the towing unit's demand and
	# roll-over control's own ([194], [195]).
	var parking := clampf(handbrake01, 0.0, 1.0) * gd.handbrake_torque
	# The trailer's own ABS modulates the service brake; spring brakes are a mechanical hold.
	var abs_slip := RayWheel.ABS_SLIP if gd.abs_equipped and handbrake01 <= 0.0 else 0.0
	RayWheel.size_cap_masses(wheels, self, gd)
	# One anti-roll, roll- and compliance-steer snapshot for the whole bogie before any wheel ticks
	# (`RayWheel.anti_roll_partner`).
	for w in wheels:
		w.latch_bar()
	for w in wheels:
		# Unsteered: a spec's roll and compliance steer are the only angles a trailer wheel takes (0
		# on every one).
		w.steer_angle = w.roll_steer() + w.compliance_steer()
		var own := _roll_actual.x if w.anchor.x < 0.0 else _roll_actual.y
		var service := maxf(_brake_actual, own) * gd.brake_torque
		w.tick(self, gd, space, 0.0, (service + parking) * w.brake_fade(), delta, grip_terrains,
				abs_slip)
		# Settled inside its own tick; no retarder, so `brake_friction_share` stays 1.
		w.heat_brake(_last_fwd_speed, delta)
	# Resistance is a sum, not a multiple: this trailer's own drag and side area against the level's
	# wind, at its own aero centre (the parent walk passes the towing vehicle to reach the level);
	# its bogie's rolling resistance is a moment on each wheel (`RayWheel.tick`).
	WheelDrive.apply_at(self, VehicleMath.air_force(linear_velocity, WindField.at(self),
			global_basis, gd.drag_area, gd.side_area, mass, delta), gd.aero_centre)


## The EBS's lateral sensor (`accel_lat`), one tick: this body's velocity differentiated on the level
## axis left of its nose.
func _sense_lateral(delta: float) -> void:
	var velocity := linear_velocity
	if is_finite(_last_velocity.x):
		var raw := VehicleMath.level_lateral_accel(velocity, _last_velocity, global_basis,
				get_gravity(), delta)
		accel_lat = raw
	_last_velocity = velocity


## Roll-over control's command this tick (x left, y right, 0..1 of the declared brake): off its own
## lateral g, the forward speed, each side's mean wheel ground speed (last tick's) and the bogie
## load its air springs sense, against its own lift table. Not fitted: 0 and idle.
func _roll_control_step(gd: GroundDriveSpec, delta: float) -> Vector2:
	if not gd.trailer_roll_equipped:
		# Idle, so vdc_active is false; reset only once, not a fresh state every tick.
		if _roll_state["stage"] != StabilityControl.TrailerStage.IDLE:
			_roll_state = StabilityControl.trailer_roll_state()
		return Vector2.ZERO
	var side_speed := Vector2.ZERO
	var side_count := Vector2.ZERO
	for w in wheels:
		var i := 0 if w.anchor.x < 0.0 else 1
		side_speed[i] += w.omega * w.wheel_radius
		side_count[i] += 1.0
	var lift_g := StabilityControl.roll_lift_g(gd.trailer_roll_lift_g,
			VehicleTelemetry.axle_load_kg(bogie_suspension_force()))
	var out := StabilityControl.trailer_roll_step(_roll_state, _last_fwd_speed,
			accel_lat / StabilityControl.G, lift_g, side_speed.x / maxf(side_count.x, 1.0),
			side_speed.y / maxf(side_count.y, 1.0), delta)
	_roll_state = out["state"]
	return out["cmd"]


## One step of the brake chambers toward `cmd`, at whichever of the two rates this direction
## takes. A rate limit, not a first-order lag: it never overshoots, so the towing unit's blend
## stays the ceiling on what the trailer brakes with.
static func lagged_brake(actual: float, cmd: float, delta: float) -> float:
	var target := clampf(cmd, 0.0, 1.0)
	var span := BRAKE_APPLY_S if target > actual else BRAKE_RELEASE_S
	return move_toward(actual, target, delta / span)


## What the trailer's service brakes are really applying, 0..1 — the lagged value, which is what
## `trailer_brake_applied` reports (`trailer_brake_demand` is what the towing unit sent).
func brake_applied() -> float:
	return _brake_actual


## Re-lay the trailer at `pose`, stopped; stale wheel compression or spin would read as a
## suspension spike.
func reset_at(pose: Transform3D) -> void:
	global_transform = pose
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	for w in wheels:
		w.reset()
	# A teleport differentiates into a colossal acceleration otherwise.
	accel_fwd = 0.0
	_last_fwd_speed = 0.0
	# Vent the chambers, or a respawn inherits the stop it was re-laid out of.
	_brake_actual = 0.0
	_roll_actual = Vector2.ZERO
	_roll_state = StabilityControl.trailer_roll_state()
	accel_lat = 0.0
	_last_velocity = Vector3(NAN, NAN, NAN)
	# Drop the previous coupling inputs before resetting the load model. TowHost
	# supplies current commands on its next tick, including any held controls.
	set_pto(false, 0)
	set_valve(0.0)
	set_load_offset(0.0)
	reset_body()
	reset_physics_interpolation()


## Which of the towing unit's connections this trailer plugs into, a bitwise OR of Consumer.
## TowHost gates real drive and flow on it.
func consumers() -> int:
	return 0


## True when this trailer uses `c`.
func uses(c: Consumer) -> bool:
	return (consumers() & int(c)) != 0


## PTO seam: `on` is engaged state, `rpm` the shaft speed. A trailer not declaring Consumer.PTO
## never sees drive, since TowHost gates it off at the coupling.
func set_pto(on: bool, rpm: int) -> void:
	pto_on = on
	pto_rpm = rpm


## Valve seam: `flow01` is the towing unit's proportional hydraulic opening, 0..1. The raise
## interlock is applied at the coupling, never here.
func set_valve(flow01: float) -> void:
	valve_flow = flow01


## One tick of whatever body this trailer carries, called by tick_towed before the wheels
## integrate. Public so a load model can be stepped in a test with no physics world.
func tick_body(_delta: float) -> void:
	pass


## Put the body back in its parked pose (subclass override), called from reset_at.
func reset_body() -> void:
	pass


## How far a tipping body is raised, 0..1. TowHost reads it for the raise interlock,
## the body-up notice and the speed cap. A shifting load alone does not raise the body.
func body_pos01() -> float:
	return 0.0


## Move this trailer's centre of mass `offset_z` metres rearward and `offset_y` metres up: the one
## mechanism every load model uses, so the springs feel it. Y is what a body tipping about its own
## hinge does to the load it is still carrying.
func set_load_offset(offset_z: float, offset_y := 0.0) -> void:
	var offset := Vector3(0.0, offset_y, offset_z)
	if spec == null or offset.is_equal_approx(_load_offset):
		return
	_load_offset = offset
	# A load model must not depend on _ready having run first; RigidBody3D rejects this write in
	# any other mode.
	if center_of_mass_mode != RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM:
		center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = spec.center_of_mass + offset


## Metres the payload is displaced rearward (negative = forward), 0 where the load cannot move.
## Test accessor, no runtime caller.
func load_shift_z() -> float:
	return _load_offset.z


## Metres the payload is displaced upward, 0 on every load model but the tipping bodies.
## Test accessor, no runtime caller.
func load_shift_y() -> float:
	return _load_offset.y


## Is this trailer's body touching anything? Normally nothing (RayWheels are raycasts, the tractor
## is excluded by the joint), so `true` right after coupling means it was laid inside the world.
func body_is_colliding() -> bool:
	return not get_colliding_bodies().is_empty()


## Every CollisionShape3D in this trailer as `{ "shape": Shape3D, "xf": Transform3D }`, transform
## accumulated to trailer space, usable on a scene not in the tree. An authoring accessor only;
## test_trailer is its consumer.
func collision_probes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	_gather_probes(self, Transform3D.IDENTITY, out)
	return out


func _gather_probes(node: Node, xf: Transform3D, out: Array[Dictionary]) -> void:
	for child in node.get_children():
		var n3 := child as Node3D
		if n3 == null:
			continue
		var here := xf * n3.transform
		var col := n3 as CollisionShape3D
		if col != null and col.shape != null and not col.disabled:
			out.append({"shape": col.shape, "xf": here})
		_gather_probes(n3, here, out)


## The body-raise interlock. Every argument is towing-unit state, evaluated by TowHost: a trailer is
## never asked whether it may lift itself. Raising a tipping body on the move ends on its side.
static func body_raise_allowed(speed_ms: float, parking_brake: float) -> bool:
	return parking_brake >= RAISE_PARK_BRAKE_MIN and absf(speed_ms) <= RAISE_SPEED_MS


## Bogie centre, distance back from the kingpin (m), measured off the spec's own wheel anchors.
func bogie_z() -> float:
	if spec.ground_drive.wheel_positions.is_empty():
		return 0.0
	var total := 0.0
	for p in spec.ground_drive.wheel_positions:
		total += p.z
	return total / float(spec.ground_drive.wheel_positions.size())


## Static share of this trailer's weight resting on the fifth wheel (0..1): the load the drive axle
## picks up on coupling. Read off the spec, so it is the parked figure the spring rates are sized
## from and does not move with the load model.
func kingpin_share() -> float:
	return Articulation.kingpin_share(spec.center_of_mass.z, bogie_z())


## The share right now, with the load model's centre-of-mass shift folded in. Tipping a body
## rearward drops it toward zero: the bogie takes the payload back off the drive axle.
func live_kingpin_share() -> float:
	return Articulation.kingpin_share(spec.center_of_mass.z + _load_offset.z, bogie_z())


## Total suspension force the bogie carries this tick (N), straight off the wheels; this is what
## trailer_axle_load is read out of.
func bogie_suspension_force() -> float:
	var total := 0.0
	for w in wheels:
		total += w.suspension_force
	return total


## Whether roll-over control is in its full application this tick, which trailer_vdc (EBS21 "VDC
## active") reads: never on the test pulse (R13 Annex 21 2.2.4), nor where it is not fitted.
func vdc_active() -> bool:
	return _roll_state["stage"] == StabilityControl.TrailerStage.FULL


## Whether the trailer's ABS held any wheel's brake back this tick, which trailer_abs (EBS22)
## reads. Any, not most: ABS is per wheel, so one wheel at its limit is the event.
func abs_active() -> bool:
	for w in wheels:
		if w.abs_active:
			return true
	return false
