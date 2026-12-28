class_name RayWheel
extends RefCounted
## One cast-suspension wheel: the tyre's cylinder swept down its travel, slip-based grip. Ticked by
## its owner (WheelDrive, TowedBody) each physics frame, casting the tyre, applying spring and damper
## force plus slip friction at the contact, and integrating spin from drive, brake and road-reaction
## torque.
##
## Tuned for the locked 60 Hz tick: the clamps below plus the semi-implicit spin step in
## _integrate_spin keep it stable (src/vehicles/CLAUDE.md § Physics). Retune
## GroundDriveSpec, never a clamp.

const Layers := preload("res://src/physics/collision_layers.gd")

## Slip-ratio denominator floor (m/s): keeps slip finite as speed -> 0. The least of a wheel's
## `slip_floor`.
const LOW_SPEED_FLOOR := 1.5

## How far above or below a terrain surface a contact may sit and still pick up its painted grip
## (m). Keeps a bridge or ramp over a painted patch from inheriting that grip.
const SURFACE_GRIP_REACH := 1.0

## Braking slip an anti-lock wheel holds at most (`GroundDriveSpec.abs_equipped`): the grip curve's
## peak, where the tyre brakes hardest; a locked wheel slides at the curve's tail, 0.8 of it. An
## honest model of an ideal ABS: it knows the true road speed and holds the slip without cycling.
## It buys steering too: a locked wheel's force opposes its whole slide (`combined_slip_force`).
const ABS_SLIP := 0.12

## Drive slip a traction-controlled wheel holds at most (`GroundDriveSpec.tcs_equipped`): ABS_SLIP's
## drive-side twin, the same peak. An ideal TC: it knows the true road speed, holds the slip without
## cycling, and only ever removes drive (`tcs_take`).
const TCS_SLIP := 0.12

## Rate (1/s) at which a wheel off the ground sheds spin to bearing, tyre and driveline losses (an
## honest model): what stops a lifted undriven wheel, or one in N. A driven wheel in gear turns
## with the crank through its coupling (`Drivetrain.couple`), so it never passes the limiter (the
## crank lands on the redline) and the engine's own overrun slows it. A 4 s time constant, well
## over a jump's air time, so landing spin-up is unaffected.
const FREE_SPIN_DECAY := 0.25

## Static friction (`stick_step`, `stick_stiffness`, `stick_saturate`): the contact patch's deflection (m) at which its
## spring carries the whole friction budget. ~2 cm puts a car corner near 175 kN/m, a real tyre's
## order. The slip force alone is viscous below LOW_SPEED_FLOOR (zero force at zero slide), so a
## held wheel would creep down any grade; this spring is what holds it.
const STICK_DEFLECTION := 0.02
## Ground speed (m/s) below which the patch spring fades in, full at rest. Above it the slip force
## is the whole tyre, so driving, braking and cornering figures never see the spring.
const STICK_SPEED := 0.5
## Relaxation length (m): a rolling patch takes in fresh, undeflected tread, so its deflection
## decays per metre rolled. Set so the rolling spring's steady force equals the grip curve's linear
## rise (budget / ABS_SLIP per unit slip), so blending the two leaves no step.
const STICK_RELAX := STICK_DEFLECTION / ABS_SLIP
## 60 Hz clamp on the patch spring: stiffness never above this fraction of `mass / delta^2`
## (omega * dt <= 0.5), so the spring cannot ring at the tick rate on the mass it moves.
const STICK_TICK_STIFFNESS := 0.25
## Share of its brake a held wheel's patch may load it to (`held_force_range`): just inside the
## settle's Coulomb check, and no more, since a held wheel's spare brake can be small beside its
## drive (an AWD centre passing the fronts most of their brake at stall).
const HELD_SHARE := 0.998
## Angle (deg) between a contact's normal and the wheel's travel past which the spring cannot
## carry it (`carries`): `BaseVehicle.OVERTURNED_DEG`, read per contact. COMPROMISE: no sidewall,
## so an overturned body lies on its hull with a wheel's side in the ground and a wheel's side
## passes into a wall as far as the hull lets it; a tyre that carries on its side is a collision
## shape per wheel.
const LYING_DEG := 70.0
## `_carried_sweep`'s query margin (m). `collide_shape` gives a contact as two points `depth +
## margin` apart along its normal, float32 in the world: the margin is the lever the normal is read
## over, and how far ahead of the tyre a probe sees a contact, so the sweep's step.
const PAIR_MARGIN := 0.05
const PAIR_MAX := 64  ## point pairs a probe asks for
const PAIR_SEAT := 1e-3  ## m a touching pair's ground point may sit off the tyre (`first_carried`)
## `_carried_sweep` stops after this many probes, or once two in a row agree to SWEEP_TOL (m of drop).
const SWEEP_PROBES := 16
const SWEEP_TOL := 1e-4

## Contact casts that started inside something, read as full bump (`_contact_query`), process-wide:
## a diagnostic the measure tools read (an attachment under a hub shows here).
static var start_overlaps := 0
## Contacts read by the sweep by contact (`_carried_sweep`), process-wide: a diagnostic the measure
## tools read (a wheel against a wall).
static var contact_sweeps := 0

var anchor: Vector3     ## hub anchor, body space
var steered: bool
var driven: bool
var is_rear: bool

var steer_angle := 0.0  ## rad, set by WheelDrive before tick
var omega := 0.0        ## wheel spin, rad/s, + = rolling forward
var compression := 0.0
var in_contact := false
var suspension_force := 0.0
var slip := 0.0         ## |longitudinal slip ratio|, for dust and the measure tools
var slip_size := 0.0    ## size of the (slip ratio, side slip) pair the tyre reads; contract 'slip'
## Length of the slip vector the grip curve read this tick, the side slip over its own peak
## (`combined_slip_force`'s); 0 off the ground. Past `peak_slip` the tyre slides (`past_peak`).
var combined_slip := 0.0
var long_slip := 0.0    ## signed longitudinal slip ratio this tick (+ = wheel faster than the road)
var slide_speed := 0.0  ## m/s the tread moves over the road along the wheel this tick (tyre smoke)
var abs_active := false ## the anti-lock held this wheel's brake back this tick
var tcs_active := false ## traction control held this wheel's drive back this tick
var force_long := 0.0   ## last tick's longitudinal tire force (N, +=forward); the next tick's link force reads it (`link_slope`)
## Last tick's rolling resistance of the tyre (N, + = forward): the torque the rolling moment
## reacted (`roll_reacted`) over the radius. A readout: the tyre's `force_long` carries it to the
## body.
var force_roll := 0.0
## Last tick's soil resistance (N, + = forward, `_soil_force`): a force on the body at the hub,
## beside the tyre's; 0 off a painted surface and off the ground.
var force_soil := 0.0
## Last tick's lateral tire force (N, post friction circle, + = right); the next tick's compliance
## steer reads it through the latch (`latch_bar`).
var force_lat := 0.0
## Last tick's whole force on the body at the wheel (N, world): suspension, tyre and soil; zero
## off the ground. A coupling's force reads off the bodies' balance with it (`measure_grade`).
var contact_force := Vector3.ZERO
## Hard-road rolling resistance coefficient of this wheel's tyre: the spec's stock
## (`apply_suspension`), or the fitted class's from its owner (`WheelDrive.fit_tyre`).
var rolling_crr := 0.0
var long_cap := 0.0     ## last tick's one-tick cap on the longitudinal slip force (N); diagnostic only
## The body's slip-denominator floor (m/s): the highest of its wheels' own (`slip_floor_for`) last
## tick, shared by `size_cap_masses`. A slip ratio's denominator is the road speed, one per body:
## each wheel's own floor would put its grip peak at its own slip velocity, and a driveline that
## turns the wheels together (a centre diff, a TC on the light axle) would hold the heavy ones under
## theirs. A wheel reads at least its own floor this tick.
var slip_floor := LOW_SPEED_FLOOR
var _own_slip_floor := LOW_SPEED_FLOOR
var contact_point := Vector3.ZERO  ## world-space patch, under the hub (`patch_offset`), while in_contact
var contact_normal := Vector3.UP  ## world-space contact normal while in_contact (the hill hold's grade)
## Instance id of the collider the contact query rests on, 0 when none answered; diagnostic only.
var contact_collider := 0
## The fitted tyre's grip per `Surface` id over the spec's mu (`apply_tyre`;
## `HeightmapTerrain.grip_at`'s response); empty reads each surface's `Surface.ref_grip`, the
## reference tyre.
var tyre_grip := PackedFloat32Array()
var surface_grip := 1.0  ## grip multiplier from the painted terrain under the contact (F3 readout)
var surface_drag := 0.0  ## added rolling-resistance coefficient of the painted terrain under the contact (F3 readout)
## Spin change per N·m of extra torque in this tick's step, `delta / (I * (1 + reaction_stiffness))`
## (rad/s per N·m), latched by `_integrate_spin`. The step is linear in the applied torque, so a
## coupling torque `T` applied after it as `omega -= T * spin_compliance` equals adding `T` to
## `drive_torque` inside it: how `Differential` couples wheels. A gripping wheel is stiff (small), a
## spinning or airborne one soft (`delta / I`).
var spin_compliance := 0.0
## This tick's brake, latched by `_integrate_spin` and applied by `settle_spin`: the spin (rad/s) it
## can take off (`brake_torque * spin_compliance`), and the signed spin ABS stops it at
## (`abs_floor_spin`; 0 = no floor, the brake may stop the wheel).
var brake_spin := 0.0
var abs_floor := 0.0
## Torque (N·m, >= 0) the brake actually reacted at the last settle: the spin it took off over
## `spin_compliance`, never more than commanded; a wheel it stopped reacts only what it took.
var brake_reacted := 0.0
## The spin (rad/s, >= 0) the brake left at the last settle, which `brake_reacted` works over: a
## locked or held wheel dissipates nothing. The settled spin, not the mean over the settle: the
## spin is the angle the wheel turns in the tick, so the brake's heat on it is the step's own work,
## and with the tyres' slip read on the same spin the ledger closes to second order. The mean also
## counts the spin the road lent the step and the brake took back, 5 % of an ABS stop's energy
## (`measure_grade` `stops`). Known edge: a wheel the brake stops off the ground inside one tick
## heats nothing.
var brake_settled_spin := 0.0
## The friction brakes' share of the brake commanded this tick, set by the owner before `tick`
## (foot and parking over the whole; a retarder's part heats nothing here, `heat_brake`).
var brake_friction_share := 1.0
## The spin (rad/s, >= 0) this tick's rolling moment can take off (`roll_torque * spin_compliance`),
## latched by `_integrate_spin` and applied by `settle_spin` as the settle law's first stage; 0 off
## the ground. `roll_reacted`: the torque (N·m, >= 0) it reacted there, a stopped wheel's only what
## it took.
var roll_spin := 0.0
var roll_reacted := 0.0
## This axle's friction-brake heat figures (`GroundDriveSpec.axle_brake_figures`, picked by
## `apply_suspension`) and its one lumped temperature (°C, `BrakeThermal`); the default is no model.
var brake_figures := BrakeThermal.Figures.new()
var brake_temp := BrakeThermal.AMBIENT_C
## This tick's traction-control hold, latched by `_integrate_spin` and applied by `settle_spin`
## before the brake: the drive's own share of the step (`drive_torque * spin_compliance`, rad/s,
## signed with the drive; 0 = no hold), the most it takes back, and the signed spin it holds the
## drive at (`tcs_ceiling_spin`; under overrun, the mirrored floor).
var tcs_spin := 0.0
var tcs_ceiling := 0.0
## The owner settles this wheel's spin in its differential solve (`WheelDrive._couple_differentials`
## calls `settle_spin` with the coupling torque), so the brake is solved with the diffs; false
## settles the brake alone at the end of the step (a trailer's wheels).
var coupled_spin := false
## Torque (N·m, + = with forward drive) the differentials passed this wheel at its last settle; the
## brake holds it as it holds the drive (`held_force_range`). 0 on a wheel nothing couples.
var coupled_torque := 0.0
## The park lock's rating (N·m) at this wheel this tick, set by the owner before `tick`
## (`WheelDrive.pawl_torque`; 0 = no lock): the case holds the wheel through the diffs, so a wheel
## the lock stopped (`hold_by_lock`) is held like a braked one, to that rating beyond the brake.
var lock_torque := 0.0
## The other wheel of this axle, paired by `pair_axles` for a bar, roll or compliance steer; null
## means none (a 0 rate or coefficient on a pair acts as none). All read the snapshots
## `_bar_compression` and `_latched_lat`, never the live `compression` or `force_lat`, and the
## body's tick (`WheelDrive.tick`, `TowedBody.tick_towed`) latches them for EVERY wheel before any
## wheel ticks.
## Wheels tick in array order, so a latch inside `tick` gives the first wheel of a pair a partner
## value one tick staler than the second's: a phantom damper on the left wheels only
## (docs/handling.md § Anti-roll latch has the figures).
## Held weakly: the pair refer to each other, and a RefCounted cycle is never freed (every spawn
## would leak its wheels). The owner's `wheels` array keeps both alive.
var anti_roll_partner: RayWheel:
	get:
		return _partner_ref.get_ref() as RayWheel if _partner_ref != null else null
	set(value):
		_partner_ref = weakref(value) if value != null else null
var _partner_ref: WeakRef = null
## Body mass share this corner carries (kg): `mass / wheel count`, sizing `tick`'s 60 Hz clamps
## (the damper, the two one-tick caps, the patch spring), never a tyre law
## (`reference_load`). Constructor-required: a wheel built with zero applies no damping or tire force
## and just slides. It tracks the body's LIVE mass (every runtime `mass` write
## is `BaseVehicle.set_live_mass`).
## COMPROMISE: a semi tractor's kingpin load is NOT folded in (it rides the rear axle without
## touching `mass`), so this corner mass is understated there. That is the safe way round, since a
## clamp sized under the true load can only be tighter; widening it to chase the load undoes the
## stability (src/vehicles/truck/CLAUDE.md).
var corner_mass: float
## The load laws' reference load (N), fixed at spawn: the spec's even corner share
## (`corner_mass * g` as built, as `BrakeSizing.wheel_grip` reads it), a towed body's its bogie's
## static share (`TowedBody`). A hopper's, an implement's or a kingpin's load moves the tyre along
## its law (Pacejka's fixed nominal load, `docs/handling.md` § Balance), never the reference. The
## side laws read a rated rear's own (`lateral_reference_load`).
var reference_load: float
## Tighten the one-tick caps and the patch spring below `corner_mass` where the body's own tensor
## says the contacts move less mass, across the wheel (roll, yaw) and along it (pitch, yaw):
## `size_cap_masses`, every tick; INF leaves `corner_mass` alone. The patch velocity is read about
## the COM, which rides 0.7-1.7 m over the contacts, so `corner_mass` alone overruns the tick and
## the patch rings (a crawl reads slip 0.15 at a standstill; a parked rig winds its side spring up
## and slides off the hand brake). The long one also sizes the slip floor (`slip_floor_for`), so
## the cap it sets never cuts the grip curve.
var lateral_cap_mass := INF
var long_cap_mass := INF
## This corner's spring and dampers, picked per axle from the spec by `apply_suspension`
## (`GroundDriveSpec.rear_spring_rate` and friends). Every builder calls it; a wheel left at 0
## carries nothing.
var spring_rate := 0.0
var damper_bump := 0.0
var damper_rebound := 0.0
## This axle's anti-roll bar rate (`GroundDriveSpec.rear_anti_roll_rate` at the rear).
var bar_rate := 0.0
## This axle's roll steer, deg per deg of its roll (`GroundDriveSpec.roll_steer_rear` at the rear,
## `roll_steer_front` at the front; + = toward understeer).
var roll_steer_coeff := 0.0
## This axle's compliance steer, deg per kN of side force at each patch
## (`GroundDriveSpec.compliance_steer_rear` at the rear, 0 at the front; + = toward understeer).
var compliance_steer_coeff := 0.0
## This axle's link geometry, signed so `link_slope * force_long` is the link force along the
## contact normal: `GroundDriveSpec.anti_squat_slope` at the rear, `-anti_dive_slope` at the front.
var link_slope := 0.0
## This axle's side-grip multiple on `mu_lat`: `GroundDriveSpec.rear_lat_grip` at the rear, 1 at
## the front.
var axle_lat_grip := 1.0
## This axle's tyre rating over the front's: `GroundDriveSpec.rear_tyre_rating` at the rear, 1 at the
## front (`lateral_reference_load`).
var lat_rating := 1.0
## The share of this corner's load one of its tyres carries, which the side grip and the
## cornering-stiffness law read: 0.5 on a twin rear (`GroundDriveSpec.rear_twin_tyres`), else 1.
var tyre_share := 1.0
## This wheel's physics radius (m) and spin inertia (kg*m^2), picked per axle by `apply_suspension`
## (`GroundDriveSpec.axle_radius`, `axle_inertia`).
var wheel_radius := 0.0
var wheel_inertia := 0.0
## This axle's tread half-width (m), `GroundDriveSpec.axle_half_width`: the contact cylinder's.
var half_width := 0.0
## An oscillating front axle's wheel (`on_beam`, set by its owner `WheelDrive`): the beam's angle
## (rad, + = its right end up off the body; 0 on every other wheel), set before `tick`
## (`swing_step`), and its pivot (body space). The mount, its cast, its steer axis and the drawn
## wheel turn with the beam about body +Z through the pivot (`mount_anchor`, `mount_basis`).
var on_beam := false
var swing := 0.0
var swing_pivot := Vector3.ZERO
## A beam wheel's last contact force on the body (N) and its patch, both body space; zero off the
## ground. The beam's moment reads them (`swing_moment`).
var patch_force := Vector3.ZERO
var patch_point := Vector3.ZERO

var _prev_compression := 0.0
## Contact-patch deflection (m; x along the wheel's forward, y along its side), the static-friction
## spring's state: grows with the patch's slide, decays as it rolls, 0 above STICK_SPEED.
var _stick := Vector2.ZERO
## The soil's rut deflection (m, along the wheel), its hold's state (`_soil_force`): the contact's
## travel integrated below STICK_SPEED, 0 above it and off a painted surface.
var _rut := 0.0
## The brake held this wheel at zero spin at its last settle, the differentials' torque included:
## only then does the patch spring act along the wheel. A free wheel's spin carries a few kg of
## equivalent mass, which a spring would ring at 60 Hz; and an unbraked wheel should roll down a
## grade.
var _spin_held := false
## This tick's patch, stored by `tick` for `apply_patch`: the tyre's axes (world), the contact's
## speed along and across them (m/s), the slip denominator, both budgets and cap masses, the side
## slip's peak, the patch spring's force (N; `_patch_sticks` while it acts) and a held wheel's
## force range, the hub the soil acts at (world), and the tick's grip curve and step.
var _patch_forward := Vector3.ZERO
var _patch_side := Vector3.ZERO
var _patch_v_long := 0.0
var _patch_v_lat := 0.0
var _patch_denom := LOW_SPEED_FLOOR
var _patch_budget := Vector2.ZERO
var _patch_long_mass := 0.0
var _patch_lat_mass := 0.0
var _patch_lat_peak := 1.0
var _patch_spring := Vector2.ZERO
var _patch_sticks := false
var _patch_held := false
var _patch_hold := Vector2.ZERO
var _patch_hub := Vector3.ZERO
var _patch_curve := PackedVector2Array()
var _patch_delta := 0.0
## Last tick's `compression`, latched by `latch_bar` for the whole body before any wheel ticks, so
## both wheels of an axle read the same snapshot. See `anti_roll_partner`.
var _bar_compression := 0.0
## Last tick's `force_lat`, latched beside `_bar_compression` for compliance steer: 0 off the ground.
var _latched_lat := 0.0
var _spin_angle := 0.0
var _visual: Node3D
## The contact cast, built by `apply_suspension` off this axle's radius and width, refilled per tick
## (hot allocation). Null until then.
var _query: PhysicsShapeQueryParameters3D = null
var _query_body := RID()  ## body `_query.exclude` was built for
var _convex_radius := 0.0  ## m Jolt rounds `_query`'s rim by (`jolt_convex_radius`)
## Orient the next cast around its axle (`query_basis`) using the last collider's up.
## Refresh on collider changes. A new or reset wheel starts with world up.
var _frame_up := Vector3.UP
## `_contact_query`'s result: the hub's drop below the anchor (m) and the contact normal.
var _contact_drop := 0.0
var _contact_normal := Vector3.UP
## `_contact_pass` read a contact the spring cannot carry: `_carried_sweep` reads the tread's.
var _swept_past := false


func _init(p_anchor: Vector3, p_steered: bool, p_driven: bool, p_visual: Node3D,
		p_corner_mass: float) -> void:
	anchor = p_anchor
	steered = p_steered
	driven = p_driven
	is_rear = is_rear_z(p_anchor.z)
	_visual = p_visual
	corner_mass = p_corner_mass
	reference_load = p_corner_mass * BrakeSizing.G


## Pick this axle's spring, dampers, links, side grip, radius and inertia off the spec, and build
## the contact cylinder: the rear accessors fall back to the front values at 0, so a spec with no
## rear fields is one rate for every corner.
func apply_suspension(gd: GroundDriveSpec) -> void:
	spring_rate = gd.rear_spring_rate() if is_rear else gd.spring_rate
	damper_bump = gd.rear_damper_bump() if is_rear else gd.damper_bump
	damper_rebound = gd.rear_damper_rebound() if is_rear else gd.damper_rebound
	bar_rate = gd.rear_anti_roll_rate() if is_rear else gd.anti_roll_rate
	roll_steer_coeff = gd.roll_steer_rear if is_rear else gd.roll_steer_front
	compliance_steer_coeff = gd.compliance_steer_rear if is_rear else 0.0
	link_slope = gd.anti_squat_slope if is_rear else -gd.anti_dive_slope
	axle_lat_grip = gd.rear_lat_grip if is_rear else 1.0
	lat_rating = gd.rear_tyre_rating if is_rear else 1.0
	tyre_share = 0.5 if is_rear and gd.rear_twin_tyres else 1.0
	wheel_radius = gd.axle_radius(is_rear)
	wheel_inertia = gd.axle_inertia(is_rear)
	half_width = gd.axle_half_width(is_rear)
	brake_figures = gd.axle_brake_figures(is_rear)
	rolling_crr = gd.rolling_resistance
	_query = null
	if half_width > 0.0 and wheel_radius > 0.0:
		var cylinder := CylinderShape3D.new()
		cylinder.radius = wheel_radius
		cylinder.height = 2.0 * half_width
		_query = PhysicsShapeQueryParameters3D.new()
		_query.shape = cylinder
		_query.collision_mask = Layers.SOLID  ## Containment left out — see collision_layers.gd
		_query_body = RID()
		_convex_radius = jolt_convex_radius(cylinder)


## Fit a tyre class on a body whose spec describes `stock` (`TyreClass.grip_response`): once per
## fit, never per tick. A `reset` keeps it.
func apply_tyre(fitted: TyreClass, stock: TyreClass) -> void:
	tyre_grip = TyreClass.grip_response(fitted, stock)


func reset() -> void:
	steer_angle = 0.0
	omega = 0.0
	compression = 0.0
	_prev_compression = 0.0
	_own_slip_floor = LOW_SPEED_FLOOR
	slip_floor = LOW_SPEED_FLOOR
	_bar_compression = 0.0
	_latched_lat = 0.0
	in_contact = false
	contact_collider = 0
	_frame_up = Vector3.UP
	contact_point = Vector3.ZERO
	contact_normal = Vector3.UP
	suspension_force = 0.0
	slip = 0.0
	slip_size = 0.0
	combined_slip = 0.0
	long_slip = 0.0
	slide_speed = 0.0
	abs_active = false
	tcs_active = false
	force_long = 0.0
	long_cap = 0.0
	force_roll = 0.0
	force_soil = 0.0
	force_lat = 0.0
	surface_grip = 1.0
	surface_drag = 0.0
	spin_compliance = 0.0
	brake_spin = 0.0
	abs_floor = 0.0
	brake_reacted = 0.0
	brake_settled_spin = 0.0
	brake_friction_share = 1.0
	roll_spin = 0.0
	roll_reacted = 0.0
	brake_temp = BrakeThermal.AMBIENT_C
	tcs_spin = 0.0
	tcs_ceiling = 0.0
	coupled_torque = 0.0
	lock_torque = 0.0
	_stick = Vector2.ZERO
	_rut = 0.0
	_spin_held = false
	swing = 0.0
	contact_force = Vector3.ZERO
	patch_force = Vector3.ZERO
	patch_point = Vector3.ZERO


## This wheel's mount (body space): its anchor turned with the beam (`swing`) about the pivot.
func mount_anchor() -> Vector3:
	if swing == 0.0:
		return anchor
	return swing_pivot + Basis(Vector3.BACK, swing) * (anchor - swing_pivot)


## The mount's frame: `body_basis` turned with the beam (`swing`) about body +Z.
func mount_basis(body_basis: Basis) -> Basis:
	return body_basis * Basis(Vector3.BACK, swing) if swing != 0.0 else body_basis


## The one front/rear predicate: +Z is rearward in body space, so a station at exactly z == 0 is
## FRONT. Every axle split goes through this so no station is front to one site and rear to
## another. No shipped spec has one (`test_vehicle_catalog` sweeps for it).
static func is_rear_z(z: float) -> bool:
	return z > 0.0


## Which of the level's painted terrains `point` is on, or null. XZ plus height within
## SURFACE_GRIP_REACH, so a bridge above a painted patch does not inherit it; the nearest surface
## wins. Duck-typed on contains_xz / height_at.
static func terrain_at(point: Vector3, terrains: Array[Node]) -> Node:
	var found: Node = null
	var nearest := SURFACE_GRIP_REACH
	for terrain in terrains:
		if not is_instance_valid(terrain) or not terrain.contains_xz(point):
			continue
		var drop: float = absf(point.y - terrain.height_at(point))
		if drop < nearest:
			nearest = drop
			found = terrain
	return found


## `abs_slip` > 0 caps the brake at that braking slip (anti-lock); the owner passes 0 for a wheel a
## mechanical hold (handbrake, spring brakes) is on, which no ABS modulates. `tcs_slip` > 0 caps the
## drive at that drive slip (traction control), on the ground and off it; `tcs_drive` (N·m) is the
## drive the wheel's coupling may pass it this tick besides `drive_torque`, which bounds the hold.
func tick(body: RigidBody3D, drive_spec: GroundDriveSpec, space: PhysicsDirectSpaceState3D,
		drive_torque: float, brake_torque: float, delta: float,
		grip_terrains: Array[Node], abs_slip := 0.0, tcs_slip := 0.0, tcs_drive := 0.0) -> void:
	var xform := body.global_transform
	# The mount's frame: the body's, turned with an oscillating axle's beam (`swing`).
	var mount := mount_basis(xform.basis)
	var up := mount.y
	var ray_from := xform * mount_anchor()
	var ray_len := drive_spec.rest_length + wheel_radius
	# The contact query: whether the tyre touches, how far below the anchor its hub sits touching
	# plus the radius (`hit_dist`), and the contact normal.
	var hit_dist := 0.0
	var normal := Vector3.UP
	in_contact = _contact_query(space, body, ray_from, up, Basis(up, steer_angle) * mount,
			drive_spec.rest_length)
	if in_contact:
		hit_dist = _contact_drop + wheel_radius
		normal = _contact_normal

	if not in_contact:
		compression = 0.0
		_prev_compression = 0.0
		suspension_force = 0.0
		slip = 0.0
		slip_size = 0.0
		combined_slip = 0.0
		long_slip = 0.0
		slide_speed = 0.0
		abs_active = false
		force_long = 0.0
		force_roll = 0.0
		force_soil = 0.0
		force_lat = 0.0
		contact_normal = Vector3.UP
		surface_grip = 1.0
		surface_drag = 0.0
		_stick = Vector2.ZERO
		_rut = 0.0
		contact_force = Vector3.ZERO
		patch_force = Vector3.ZERO
		patch_point = Vector3.ZERO
		# ABS and TC compare wheel speed with vehicle speed and cannot see contact: off the ground they
		# read the hub's own forward velocity. So a braked wheel that lifts (the rears in a hard stop)
		# keeps turning near road speed and lands gripping, where a brake alone stops it dead in the air
		# and it lands locked.
		var hub_vel := VehicleMath.point_velocity(body, ray_from)
		var hub_v_long := hub_vel.dot(Basis(up, steer_angle) * -mount.z)
		_integrate_spin(drive_torque, 0.0, brake_torque, delta, 0.0,  ## airborne
				hub_v_long, abs_slip, tcs_slip, tcs_drive, slip_floor)
		omega = free_spin_omega(omega, delta)
		if not coupled_spin:
			update_visual(drive_spec, delta)
		return

	contact_normal = normal
	# The spring travels along the cast (the body's down), so compression reads along it. The patch
	# is the hub's disk touching along the contact normal, on the wheel's mid-plane: Jolt's own rest
	# point wanders across the tread (9 cm on a steered wheel).
	var hub := ray_from - up * (hit_dist - wheel_radius)
	contact_point = hub + patch_offset(normal, up, Basis(up, steer_angle) * mount.x,
			wheel_radius)
	var terrain := terrain_at(contact_point, grip_terrains)
	# Bare ground (flatland, a deck off the terrain) is asphalt to the fitted tyre too.
	surface_grip = terrain.grip_at(contact_point, tyre_grip) if terrain != null \
			else Surface.grip_in(tyre_grip, Surface.ASPHALT)
	surface_drag = terrain.drag_at(contact_point) if terrain != null else 0.0

	compression = clampf(ray_len - hit_dist, 0.0, drive_spec.rest_length)
	var comp_vel := (compression - _prev_compression) / delta
	_prev_compression = compression
	var damper := damper_bump if comp_vel > 0.0 else damper_rebound
	# 60 Hz clamp: never exceed the force that reverses compression velocity in one tick.
	var damper_force := clampf(damper * comp_vel,
			-corner_mass * absf(comp_vel) / delta, corner_mass * absf(comp_vel) / delta)
	# The bar sits inside the same force cap as spring and damper. So do the links, off last tick's
	# tyre force (this tick's needs the load being computed): `suspension_force` is the whole load
	# the corner carries, which the tyre budget below and every load readout take.
	suspension_force = clampf(spring_rate * compression + damper_force
			+ bar_force(bar_rate) + link_slope * force_long,
			0.0, drive_spec.max_suspension_force)
	# Along the contact normal, never the chassis up axis, which would push a pitched body along.
	body.apply_force(normal * suspension_force, contact_point - body.global_position)

	var wheel_forward := (Basis(up, steer_angle) * -mount.z)
	var forward := (wheel_forward - normal * wheel_forward.dot(normal)).normalized()
	var side := forward.cross(normal)

	var vel := VehicleMath.point_velocity(body, contact_point)
	var v_long := vel.dot(forward)
	var v_lat := vel.dot(side)

	# Load-scaled BEFORE the tyre force below: its friction ellipse is drawn on this tick's budget.
	var budget_long := long_budget(drive_spec)
	var budget_lat := lat_budget(drive_spec)

	# Both slips on one denominator, so the slip vector points along the patch's slide; its floor
	# keeps the curve's rise inside the one-tick cap (`slip_floor_for`).
	var long_mass := minf(corner_mass, long_cap_mass)
	_own_slip_floor = slip_floor_for(budget_long, long_mass,
			drive_spec.grip_curve, delta)
	var floor_vel := maxf(slip_floor, _own_slip_floor)
	var slip_denom := maxf(absf(v_long), floor_vel)
	var slip_vel := omega * wheel_radius - v_long
	var lat_mass := minf(corner_mass, lateral_cap_mass)
	_patch_forward = forward
	_patch_side = side
	_patch_v_long = v_long
	_patch_v_lat = v_lat
	_patch_denom = slip_denom
	_patch_budget = Vector2(budget_long, budget_lat)
	_patch_long_mass = long_mass
	_patch_lat_mass = lat_mass
	# A twin pair at half load each: `mu(L / 2) * L` over `2 C(L / 2)` is this at `L / 2`.
	_patch_lat_peak = lateral_peak_slip(suspension_force * tyre_share, lateral_reference_load(),
			drive_spec.load_sensitivity, drive_spec.cornering_peak_load)
	_patch_hub = hub
	_patch_curve = drive_spec.grip_curve
	_patch_delta = delta
	# The start slip's force sizes the spin step (its reaction) and nothing else: the body takes the
	# force at the slip the step settles on (`apply_patch`).
	var f := _slip_force(slip_vel)

	# Static friction: the patch spring beside the slip force, which is its damper. Along the wheel
	# only while the spin is held (`_spin_held`, last tick's settle).
	var stick_w := clampf(1.0 - Vector2(v_long, v_lat).length() / STICK_SPEED, 0.0, 1.0)
	# What the brake holds besides the patch: the drive and what the differentials pass the wheel.
	var held_against := drive_torque + coupled_torque
	_patch_sticks = stick_w > 0.0 and budget_long > 0.0 and budget_lat > 0.0
	_patch_held = false
	if _patch_sticks:
		# A brake released (or out-driven) this tick holds nothing, whatever last tick latched.
		var hold_torque := brake_torque + lock_torque
		_patch_held = _spin_held and hold_torque > absf(held_against)
		_stick = stick_step(_stick, Vector2(slip_vel if _patch_held else 0.0, -v_lat),
				absf(omega * wheel_radius), delta)
		if not _patch_held:
			_stick.x = 0.0
		var k := Vector2(stick_stiffness(budget_long, long_mass, delta),
				stick_stiffness(budget_lat, lat_mass, delta))
		_stick = stick_saturate(_stick, k, budget_long, budget_lat)
		_patch_spring = stick_w * k * _stick
		if _patch_held:
			# Along the wheel only, so a brake-limited hold costs the patch no side grip.
			_patch_hold = held_force_range(budget_long, hold_torque, held_against, wheel_radius)
			var stiffness := maxf(k.x, 1e-6)
			_stick.x = clampf(_stick.x, _patch_hold.x / stiffness, _patch_hold.y / stiffness)
		f = _with_spring(f)
	else:
		_stick = Vector2.ZERO
	# The soil's rut winds on the contact's travel where its hold fades in (`_soil_force`).
	_rut = _rut - v_long * delta if stick_w > 0.0 and surface_drag > 0.0 else 0.0

	# The step's stiffness at zero slip, where the secant has none: the curve's first slope under the
	# one-tick cap.
	var zero_slip_k := minf(budget_long * zero_slip_rise(drive_spec.grip_curve) / slip_denom,
			long_mass / delta) * wheel_radius * wheel_radius * delta / wheel_inertia
	# The tyre's rolling resistance (`rolling_crr`, its hysteresis): a moment on the wheel (the
	# patch's pressure centre sits ahead of the axle), the settle law's first stage (`settle_spin`),
	# so it stops a wheel and never reverses it and the tyre carries it to the road under its one
	# cap. Never in `hold_torque`: every undriven wheel would stand held through the first
	# STICK_SPEED of a launch. The ground's share is no moment: a soil's pressure passes through the
	# axle, a force on the body (`_soil_force`).
	var roll_torque := rolling_crr * suspension_force * wheel_radius
	_integrate_spin(drive_torque, -f.x * wheel_radius, brake_torque, delta, slip_vel, v_long,
			abs_slip, tcs_slip, tcs_drive, floor_vel, zero_slip_k, roll_torque)
	if not coupled_spin:
		apply_patch(body)
		update_visual(drive_spec, delta)


## Push the body with this tick's tyre force at the slip the spin step settled on: after
## `settle_spin` (and `hold_by_lock`), so the body and the wheel's step exchange one force; and
## with the soil's (`_soil_force`) at the hub. `tick` stores the patch; a `coupled_spin` wheel's
## owner calls this once its differentials have settled, any other wheel at the end of its own
## `tick`. Nothing off the ground. Sets the tick's tyre readouts (`force_long`, `force_lat`,
## `force_soil`, `long_slip`, `slip`, `slip_size`, `combined_slip`, `slide_speed`, `contact_force`).
func apply_patch(body: RigidBody3D) -> void:
	if not in_contact:
		return
	var slip_vel := omega * wheel_radius - _patch_v_long
	slide_speed = absf(slip_vel)
	long_slip = slip_vel / _patch_denom
	slip = absf(long_slip)
	slip_size = Vector2(long_slip, -_patch_v_lat / _patch_denom).length()
	combined_slip = Vector2(long_slip, -_patch_v_lat / _patch_denom / _patch_lat_peak).length()
	var f := _slip_force(slip_vel)
	if _patch_sticks:
		f = _with_spring(f)
	var at := contact_point - body.global_position
	body.apply_force(_patch_forward * f.x + _patch_side * f.y, at)
	force_long = f.x
	force_lat = f.y
	force_soil = _soil_force(f.x)
	if force_soil != 0.0:
		body.apply_force(_patch_forward * force_soil, _patch_hub - body.global_position)
	contact_force = contact_normal * suspension_force + _patch_forward * (f.x + force_soil) \
			+ _patch_side * f.y
	if on_beam:
		patch_force = body.global_transform.basis.transposed() * contact_force
		patch_point = body.global_transform.affine_inverse() * contact_point


## The friction ellipse's budgets (N; x along the wheel, y across) this tick's tyre force was
## solved on (`long_budget`, `lat_budget`), as stored by `tick`; ZERO off the ground.
func patch_budget() -> Vector2:
	return _patch_budget if in_contact else Vector2.ZERO


## The tyre slides this tick: its combined slip is past the grip curve's peak (`peak_slip`), where
## more slip gives less grip. False off the ground.
func past_peak() -> bool:
	return in_contact and combined_slip > peak_slip(_patch_curve)


## The tyre's slip force (N; x along the wheel, y across) at slip velocity `slip_vel` (m/s) along
## the wheel on this tick's patch: the grip curve (`combined_slip_force`), each axis capped by the
## force that would cancel its slip velocity in one tick (the lateral cap kills parked-car jitter).
## Sets `long_cap`.
func _slip_force(slip_vel: float) -> Vector2:
	var tyre := combined_slip_force(slip_vel / _patch_denom, -_patch_v_lat / _patch_denom,
			_patch_budget.x, _patch_budget.y, _patch_curve, _patch_lat_peak)
	long_cap = _patch_long_mass * absf(slip_vel) / _patch_delta
	var lat_cap := _patch_lat_mass * absf(_patch_v_lat) / _patch_delta
	return Vector2(clampf(tyre.x, -long_cap, long_cap), clampf(tyre.y, -lat_cap, lat_cap))


## `f` with this tick's patch spring beside it, inside the friction ellipse, and a held wheel's
## along the wheel within what its brake holds (`held_force_range`).
func _with_spring(f: Vector2) -> Vector2:
	f = friction_ellipse(f + _patch_spring, _patch_budget.x, _patch_budget.y)
	if _patch_held:
		f.x = clampf(f.x, _patch_hold.x, _patch_hold.y)
	return f


## The soil's resistance this tick (N, along the wheel, + = forward): its stresses on the sunken arc
## pass through the axle, so `surface_drag * N` acts on the body at the hub against the contact's
## travel, outside the tyre's budget. Never past that drag, in two parts:
## - the stop, under the one-tick cap on the travel, which alone never reverses it; on a held wheel
##   (its slip is the travel) it takes what the tyre's `f_long` against it leaves of the cap;
## - below STICK_SPEED the hold, a rut spring (the patch spring's stiffness on the drag) faded in as
##   the tyre's is: it holds whatever creep the cap lets through, as static friction does. Pulled
##   back to the room the stop leaves, it winds only in that creep and stores no push-back.
func _soil_force(f_long: float) -> float:
	var drag := surface_drag * suspension_force
	if drag <= 0.0:
		return 0.0
	var v := _patch_v_long
	var cap := _patch_long_mass * absf(v) / _patch_delta
	if _patch_held:
		cap = maxf(cap - maxf(-signf(v) * f_long, 0.0), 0.0)
	var stop := -signf(v) * minf(drag, cap)
	var stick_w := clampf(1.0 - Vector2(v, _patch_v_lat).length() / STICK_SPEED, 0.0, 1.0)
	var k := stick_stiffness(drag, _patch_long_mass, _patch_delta)
	if stick_w <= 0.0 or k <= 0.0:
		return stop
	_rut = clampf(_rut, (-drag - stop) / k, (drag - stop) / k)
	return stop + stick_w * k * _rut


## Pair each wheel with the one across its axle (same z, opposite side) for the anti-roll bar and
## roll and compliance steer. Every body with any builds its pairs here: the chassis
## (`WheelDrive`) and the towed bogie (`TowedBody`), whose three axles each get their own.
static func pair_axles(wheels: Array[RayWheel]) -> void:
	for w in wheels:
		for other in wheels:
			if other != w and is_equal_approx(other.anchor.z, w.anchor.z) \
					and signf(other.anchor.x) != signf(w.anchor.x):
				w.anti_roll_partner = other
				break


## Snapshot this wheel's compression for the anti-roll bar and roll steer, and its side force for
## compliance steer. The body's tick calls it on every wheel BEFORE any of them ticks (see
## `anti_roll_partner`).
func latch_bar() -> void:
	_bar_compression = compression
	_latched_lat = force_lat


## This wheel's roll steer (rad, + = left) off the shared snapshot, which the owner adds to the
## Ackermann angle: both wheels of the axle read one latch, so they take the same increment
## whichever ticks first. 0 with no partner or no coefficient. Each link reads where it really hangs:
## an unloaded wheel, touching or airborne, at the bar's hang point (`bar_force`), which is full
## droop (its ray's zero) with no bar. Symmetric in the pair, so the two still take one angle.
func roll_steer() -> float:
	var partner := anti_roll_partner
	if partner == null or roll_steer_coeff == 0.0:
		return 0.0
	var mine := maxf(_bar_compression,
			VehicleMath.anti_roll_hang(partner._bar_compression, bar_rate, spring_rate))
	var theirs := maxf(partner._bar_compression,
			VehicleMath.anti_roll_hang(_bar_compression, bar_rate, partner.spring_rate))
	return roll_steer_angle(mine, theirs, anchor.x, partner.anchor.x, roll_steer_coeff, is_rear)


## Pure: an axle wheel's roll steer (rad, + = left) off its own and its partner's compression (m) at
## lateral offsets `x_self` / `x_partner` (m, + = right). The axle's suspension roll is
## `phi = atan((c_right - c_left) / track)`, + = rolled right (a left turn); the front steers
## `-coeff * phi`, out of the turn, and the rear `+coeff * phi`, into it, so + `coeff` understeers
## on both. Exactly 0 at `coeff == 0`, and on pure heave.
static func roll_steer_angle(comp_self: float, comp_partner: float, x_self: float, x_partner: float,
		coeff: float, rear: bool) -> float:
	var track := absf(x_self - x_partner)
	if coeff == 0.0 or track <= 0.0:
		return 0.0
	var rolled := comp_self - comp_partner if x_self > x_partner else comp_partner - comp_self
	var phi := atan(rolled / track)
	return coeff * phi if rear else -coeff * phi


## This wheel's compliance steer (rad, + = left) off the shared side-force latch, which the owner
## adds beside its roll steer: both wheels of the axle read one latch, so they take the same angle
## whichever ticks first. 0 with no partner or no coefficient. A lifted partner's latch is 0.
func compliance_steer() -> float:
	var partner := anti_roll_partner
	if partner == null or compliance_steer_coeff == 0.0:
		return 0.0
	return compliance_steer_angle(_latched_lat, partner._latched_lat, compliance_steer_coeff)


## Pure: an axle wheel's compliance steer (rad, + = left) off its own and its partner's side force
## (N, + = right, `force_lat`: `side = forward x normal`) at `coeff` deg per kN at each patch: the
## axle's total over two, `coeff` per kN. A left turn's tyre forces push the body left (< 0), so
## + `coeff` steers the rear left, into the turn: understeer. Exactly 0 at `coeff == 0`.
static func compliance_steer_angle(f_self: float, f_partner: float, coeff: float) -> float:
	if coeff == 0.0:
		return 0.0
	return -deg_to_rad(coeff) * (f_self + f_partner) / 2.0 / 1000.0


## This wheel's anti-roll bar force off the shared snapshot (N, + = pushes this corner up): equal
## and opposite to the partner's while both snapshots come from the same latch and both tyres carry
## load. 0 with no bar. An unloaded partner, touching or airborne, reads at its hang point
## (`VehicleMath.anti_roll_hang`): the bar lifts it there instead of pulling the body down, so this
## corner keeps the bar in series with the partner's spring, with no step as the partner lifts.
func bar_force(rate: float) -> float:
	var partner := anti_roll_partner
	if partner == null:
		return 0.0
	var hang := VehicleMath.anti_roll_hang(_bar_compression, rate, partner.spring_rate)
	return VehicleMath.anti_roll_force(_bar_compression, maxf(partner._bar_compression, hang), rate)


## Pure: the moment (N·m, + = turning the beam's right end up) about body +Z through `pivot` of the
## contact forces `forces` at the patches `points` (all body space, `patch_force` / `patch_point`):
## what an oscillating axle's beam must balance (`swing_step`). The forces reach the body through
## the beam, so it carries this moment only against its stop.
static func swing_moment(points: PackedVector3Array, forces: PackedVector3Array,
		pivot: Vector3) -> float:
	var moment := 0.0
	for i in points.size():
		moment += (points[i] - pivot).cross(forces[i]).z
	return moment


## Pure: the beam's next angle (rad) off its angle `theta`, last tick's moment on it `moment` (N·m,
## `swing_moment`) and its own turn into that tick `last_turn` (rad), within ±`stop`: implicit Euler
## of a massless beam between its two tyres' springs `rate` (N/m) and dampers `damper` (N·s/m, the
## pair's mean: one wheel bumps as the other rebounds) at ±`half_track` (m). The moment carries the
## dampers' reaction to that turn, `damper / delta` per metre, which the beam does not push against
## again: it is credited back, so the beam balances the dampers' share of the body's roll too and
## passes none of it on. With the body held still it closes `rate / (rate + damper / delta)` of the
## imbalance a tick, never past it.
static func swing_step(theta: float, moment: float, last_turn: float, rate: float, damper: float,
		half_track: float, delta: float, stop: float) -> float:
	var arm := 2.0 * half_track * half_track
	var stiffness := (rate + damper / delta) * arm
	if stiffness <= 0.0:
		return clampf(theta, -stop, stop)
	return clampf(theta + (moment + damper / delta * arm * last_turn) / stiffness, -stop, stop)


## Effective mass (kg) each contact's force along body-space unit `axis` meets while every contact
## pushes along it: `1 / sum_j |1/m + (arm_i x axis) . I^-1 (arm_j x axis)|`, at body-space `arms`
## from the centre of mass. The row sum bounds every mode at once (Gershgorin: an even push, where
## the sides' yaw cancels, or the sides against each other), so caps sized off it cancel the slip
## velocities in one tick at most and never overshoot them. One arm is a lone contact's own figure,
## the body's mass plus the moments its lever turns. `inv_inertia` is the solver's inverse tensor
## in body axes. A free-body figure, so a joint on the body can only raise the real one.
static func contact_masses(arms: PackedVector3Array, axis: Vector3, body_mass: float,
		inv_inertia: Basis) -> PackedFloat64Array:
	var masses := PackedFloat64Array()
	masses.resize(arms.size())
	var levers := PackedVector3Array()
	var turned := PackedVector3Array()
	for arm in arms:
		levers.append(arm.cross(axis))
		turned.append(inv_inertia * levers[levers.size() - 1])
	for i in arms.size():
		var row := 0.0
		for j in arms.size():
			row += absf(1.0 / body_mass + levers[i].dot(turned[j]))
		masses[i] = 1.0 / row
	return masses


## Offset (m) from the hub to the patch: where a disk of `radius` in the wheel's plane (its spin
## axis `axle`) touches a plane of `normal`, `-radius` along the normal's part in that plane. Exact
## on a plane: straight under the hub in pitch, along the body's `up` in roll. Along `up` when the
## normal has no part pointing up in that plane (a back face, a face along the axle).
static func patch_offset(normal: Vector3, up: Vector3, axle: Vector3, radius: float) -> Vector3:
	var in_plane := normal - axle * normal.dot(axle)
	if in_plane.dot(up) <= 1e-3:
		return -up * radius
	return -in_plane.normalized() * radius


## Distance (m) from a cylinder's centre to its support plane of `normal`: radius `radius`, axis
## `axle`, `half_len` either side, its rim rounded by `convex_radius` (0: the sharp cylinder). Jolt
## collides a cylinder shrunk by its convex radius with a sphere of it swept over
## (`CylinderShape::GetSupportFunction`, `ExcludeConvexRadius`), so a contact across the axle
## touches up to `0.414 convex_radius` nearer the centre than the sharp rim; the manifold's points
## lie on the sharp rim all the same (`first_carried` reads those, with 0). On a box whose far corner
## is past the engine's switch to sharp shapes it touches on the sharp rim (`docs/vehicles.md`;
## `settled_drop`'s `reach`).
static func cylinder_support(normal: Vector3, axle: Vector3, radius: float, half_len: float,
		convex_radius := 0.0) -> float:
	var along := absf(normal.dot(axle))
	return convex_radius + (radius - convex_radius) * sqrt(maxf(1.0 - along * along, 0.0)) \
			+ (half_len - convex_radius) * along


## The convex radius Jolt rounds `cylinder`'s rim by: Godot's `JoltCylinderShape3D::_build()`,
## `MIN(margin, MIN(half_height, radius) * collision_margin_fraction)`, copied.
static func jolt_convex_radius(cylinder: CylinderShape3D) -> float:
	var fraction: float = ProjectSettings.get_setting(
			"physics/jolt_physics_3d/collisions/collision_margin_fraction")
	return minf(cylinder.margin, minf(cylinder.height / 2.0, cylinder.radius) * fraction)


## The hub's drop (m) where the tyre just touches, between the sweep's last free stop `safe_drop`
## and its first touching one `unsafe_drop`: the touching stop backed out by `gap` (m, the
## centre's height over the contact's support plane less the cylinder's support; < 0 overlapping)
## along `up`, whose part along the normal is `normal_up` (a carried contact's: `carries` keeps it
## at cos(LYING_DEG) or more). Exact on a face, to first order over the step at an edge. `reach`
## (m of drop): how far past its touching stop the tyre can still be clear, the sweep having
## touched on the sharp cylinder where `gap` is the rounded one's (`_contact_pass`).
static func settled_drop(safe_drop: float, unsafe_drop: float, gap: float, normal_up: float,
		reach := 0.0) -> float:
	return clampf(unsafe_drop + gap / normal_up, safe_drop, unsafe_drop + reach)


## Whether the spring can carry a contact of `normal`: one within LYING_DEG of the wheel's travel
## (`up`). Past it the contact is in the wheel's side, ahead of the tyre or over it (a wall, the
## ground under a wheel on its side or its back), where the travel takes the wheel neither into it
## nor out: read as the spring's, the whole load pushes the body off it.
static func carries(normal: Vector3, up: Vector3) -> bool:
	return normal.dot(up) >= cos(deg_to_rad(LYING_DEG))


## Index in `pairs` of the contact the spring can carry (`carries`) that a wheel going down `up`
## touches first, -1 with none in reach. `pairs` are `collide_shape`'s at a query margin `margin`:
## a contact's two points lie `depth + margin` apart along its normal (the engine moves the first
## out by the margin along the penetration axis), so each contact gives its own normal and depth
## where the rest test gives the deepest one's. Not on a trimesh's inactive edge, which the engine
## gives its triangle's normal for an axis: a pair that reads as touching with its second point
## (the contact's, on the ground) clear of the tyre is one of those and is passed over. The tyre is
## the cylinder at `hub`, axis `axle`, `radius`, `half_len` either side.
static func first_carried(pairs: Array[Vector3], margin: float, up: Vector3, hub: Vector3,
		axle: Vector3, radius: float, half_len: float) -> int:
	var first := -1
	var least := INF
	for i in range(0, pairs.size(), 2):
		var across := pairs[i + 1] - pairs[i]
		var length := across.length()
		if length <= 0.0 or not carries(across / length, up):
			continue
		var to_touch := (margin - length) * length / across.dot(up)
		if to_touch <= SWEEP_TOL:
			var from_hub := pairs[i + 1] - hub
			var along := from_hub.dot(axle)
			if absf(along) > half_len + PAIR_SEAT \
					or (from_hub - axle * along).length() > radius + PAIR_SEAT:
				continue
		if to_touch < least:
			least = to_touch
			first = i
	return first


## The contact: a cylinder of the wheel's radius and `2 half_width` across, its axis on the steered
## axle (`query_basis`), swept from full bump (the hub at the anchor) down the travel; the
## normal is the rest contact's where the sweep stops, the face's on a face and radial at an edge.
## A start inside something reads full bump (`start_overlaps`). Sets `_contact_drop`, `_contact_normal`
## and `contact_collider`; false when nothing the spring can carry is under the tyre (`carries`).
## The engine's sweep leaves out, whole, a body it starts inside, and its rest test names the
## deepest contact of all: where the sweep hit past a body it left out, or the rest test names a
## contact the spring cannot carry or none (`_contact_pass`), the wheel sweeps again by contact
## (`_carried_sweep`). `settled_drop` closes the sweep's bisection step
## (`docs/vehicles.md` § Physics derivations and figures).
func _contact_query(space: PhysicsDirectSpaceState3D, body: RigidBody3D, ray_from: Vector3,
		up: Vector3, wheel_basis: Basis, rest_length: float) -> bool:
	assert(_query != null, "the contact needs GroundDriveSpec.tyre_half_width and apply_suspension")
	# Self-exclusion: this body is on VEHICLE, which SOLID includes.
	if _query_body != body.get_rid():
		_query_body = body.get_rid()
		_query.exclude = [_query_body]
	var previous_collider := contact_collider
	contact_collider = 0
	_swept_past = false
	var found := _contact_pass(space, ray_from, up, wheel_basis, rest_length)
	if _swept_past:
		found = _carried_sweep(space, ray_from, up, rest_length)
	if contact_collider != previous_collider:
		var collider := instance_from_id(contact_collider) as Node3D
		_frame_up = collider.global_basis.y.normalized() if collider != null else Vector3.UP
	return found


## The sweep by contact, from full bump down the travel, `_query` posed by `_contact_pass`: each
## probe reads every contact within PAIR_MARGIN of the tyre (`first_carried`) and moves to where
## the first one the spring carries just touches, never further than the margin it sees ahead. A
## wall in the wheel's side is read past whatever body it is of, the ground's own included.
## `contact_collider` stays 0: the pairs name no body.
func _carried_sweep(space: PhysicsDirectSpaceState3D, ray_from: Vector3, up: Vector3,
		rest_length: float) -> bool:
	contact_sweeps += 1
	contact_collider = 0
	_query.margin = PAIR_MARGIN
	var axle := _query.transform.basis.y
	var drop := 0.0
	var found := false
	for _probe in SWEEP_PROBES:
		var hub := ray_from - up * drop
		_query.transform.origin = hub
		var pairs := space.collide_shape(_query, PAIR_MAX)
		var at := first_carried(pairs, PAIR_MARGIN, up, hub, axle, wheel_radius, half_width)
		var to_touch := PAIR_MARGIN
		if at >= 0:
			var across := pairs[at + 1] - pairs[at]
			var length := across.length()
			_contact_normal = across / length
			to_touch = minf((PAIR_MARGIN - length) / _contact_normal.dot(up), PAIR_MARGIN)
		var next := clampf(drop + to_touch, 0.0, rest_length)
		var settled := absf(next - drop) < SWEEP_TOL
		# A carried contact within the travel. Settled on it, the tyre touches here, or is already
		# in it at full bump.
		found = at >= 0 and drop + to_touch <= rest_length + SWEEP_TOL
		if settled and found and drop + to_touch < -SWEEP_TOL:
			start_overlaps += 1
		drop = next
		if settled:
			break
	_query.margin = 0.0
	_contact_drop = drop
	return found


## The contact cylinder's basis: its axis (y) on minus the axle (`wheel_basis`'s x), turned about it
## so x is `frame_up`'s part across the axle. The cylinder is a solid of revolution, so the turn
## moves no contact; it keeps the query's frame level with the ground's: in a frame tilted `t` off a
## box's axes, a corner `L` along its face sits `L sin t` up, and the contact's height comes back on
## that coordinate's float32 grid (2^-19 m on a 6 km strip under a semi's rake). The wheel's own
## basis when the axle is along `frame_up` (the wheel on its side).
static func query_basis(wheel_basis: Basis, frame_up: Vector3) -> Basis:
	var axle := wheel_basis.x
	var across := frame_up - axle * axle.dot(frame_up)
	if across.length_squared() < 1e-6:
		return wheel_basis * Basis(Vector3.BACK, PI / 2.0)
	across = across.normalized()
	return Basis(across, -axle, across.cross(-axle))


## The engine's sweep and the rest test where it stops. A contact the spring cannot carry is not
## the tread's: it is no contact, and sets `_swept_past`; so does a sweep that hit past a body the
## tyre starts inside, and a stop the rest test reads clear there and a step on (the sweep's hull
## touching what the cylinder does not: a wall parallel to the tyre's side).
func _contact_pass(space: PhysicsDirectSpaceState3D, ray_from: Vector3, up: Vector3,
		wheel_basis: Basis, rest_length: float) -> bool:
	var motion := -up * rest_length
	_query.transform = Transform3D(query_basis(wheel_basis, _frame_up), ray_from)
	_query.motion = motion
	var fractions := space.cast_motion(_query)
	_query.motion = Vector3.ZERO
	# Jolt's sweep leaves out, whole, every body the shape overlaps at its start: this rest test at
	# the start is the engine's own skip test (the sweep's hull at no motion is the shape).
	var start := space.get_rest_info(_query)
	if fractions.size() < 2 or fractions[1] >= 1.0:
		# "No hit" is either a free wheel or one already past full bump.
		if start.is_empty():
			return false
		if not carries(start.get("normal", up), up):
			_swept_past = true
			return false
		start_overlaps += 1
		_contact_drop = 0.0
		_contact_normal = start.get("normal", up)
		contact_collider = start.get("collider_id", 0)
		return true
	if not start.is_empty():
		# The stop is past a body the sweep left out (a deck welded to the wall in the wheel's side,
		# a kerb the tyre is already in): the rest test there cannot see that body's depth.
		_swept_past = true
		return false
	var safe_drop := rest_length * fractions[0]
	var unsafe_drop := rest_length * fractions[1]
	_query.transform.origin = ray_from + motion * fractions[1]
	var rest := space.get_rest_info(_query)
	if rest.is_empty() and fractions[1] > fractions[0]:
		safe_drop = unsafe_drop
		unsafe_drop += rest_length * (fractions[1] - fractions[0])
		_query.transform.origin = ray_from - up * unsafe_drop
		rest = space.get_rest_info(_query)
	if rest.is_empty() or not carries(rest["normal"], up):
		_swept_past = true
		return false
	if fractions[1] <= 0.0:
		start_overlaps += 1
	contact_collider = rest.get("collider_id", 0)
	_contact_normal = rest["normal"]
	var support := cylinder_support(_contact_normal, wheel_basis.x, wheel_radius, half_width,
			_convex_radius)
	var gap := (_query.transform.origin - (rest["point"] as Vector3)).dot(_contact_normal) \
			- support
	# On a face the rest test's point and normal are the same from either of the engine's
	# shapes, so `gap` is the rounded tyre's; a sweep that touched on the sharp one stops up to
	# the two supports' difference short of it. Clamped at the stop, the reading steps by that
	# difference each time a leaned wheel sinks through one.
	var normal_up := _contact_normal.dot(up)
	var reach := (cylinder_support(_contact_normal, wheel_basis.x, wheel_radius, half_width)
			- support) / normal_up
	_contact_drop = settled_drop(safe_drop, unsafe_drop, gap, normal_up, reach)
	return true


## Each wheel's cap masses off what the wheels' contacts really move together (`contact_masses`),
## along the wheel and across it. Sized every tick, since the load models move the COM; the lever
## runs to full droop, the longest it gets, and on to last tick's patch (`patch_offset`). Also shares
## the body's slip floor (`slip_floor`).
static func size_cap_masses(wheels: Array[RayWheel], body: RigidBody3D,
		gd: GroundDriveSpec) -> void:
	var state := PhysicsServer3D.body_get_direct_state(body.get_rid())
	if state == null or wheels.is_empty():
		return
	var b := body.global_transform.basis
	var inv_inertia := b.transposed() * state.inverse_inertia_tensor * b
	var droop := Vector3(0.0, gd.rest_length, 0.0)
	var arms := PackedVector3Array()
	for w in wheels:
		var beam := w.mount_basis(Basis.IDENTITY)
		var normal := b.transposed() * w.contact_normal if w.in_contact else beam.y
		var patch := patch_offset(normal, beam.y, Basis(beam.y, w.steer_angle) * beam.x,
				w.wheel_radius)
		arms.append(w.mount_anchor() - beam * droop + patch - body.center_of_mass)
	var along := contact_masses(arms, Vector3.BACK, body.mass, inv_inertia)
	var across := contact_masses(arms, Vector3.RIGHT, body.mass, inv_inertia)
	var floor_vel := LOW_SPEED_FLOOR
	for w in wheels:
		floor_vel = maxf(floor_vel, w._own_slip_floor if w.in_contact else LOW_SPEED_FLOOR)
	for i in wheels.size():
		wheels[i].long_cap_mass = along[i]
		wheels[i].lateral_cap_mass = across[i]
		wheels[i].slip_floor = floor_vel


## This contact's longitudinal grip budget (N) under `gd`: `mu_long` on the surface's grip,
## load-scaled (`load_scaled_mu`), times its spring load.
func long_budget(gd: GroundDriveSpec) -> float:
	return load_scaled_mu(gd.mu_long * surface_grip, suspension_force, reference_load,
			gd.load_sensitivity) * suspension_force


## Its lateral budget (N): `mu_lat` on the axle's and the surface's grip, scaled at one tyre's share of
## the load (a twin pair at half each) against the axle's rated reference, times the whole spring load.
func lat_budget(gd: GroundDriveSpec) -> float:
	return load_scaled_mu(gd.mu_lat * axle_lat_grip * surface_grip, suspension_force * tyre_share,
			lateral_reference_load(), gd.load_sensitivity) * suspension_force


## The reference load (N) the side laws read: `reference_load` times this axle's tyre rating
## (`lat_rating`), the Magic Formula's `Fz0` of the tyre this axle wears.
func lateral_reference_load() -> float:
	return reference_load * lat_rating


## Tyre mu at a load off the corner's static reference: `mu * (1 - sensitivity * log2(load / ref))`,
## so grip grows SLOWER than load above the reference. Identity at the reference and at
## sensitivity 0, so every brake figure checked at the even static load (`BrakeSizing`,
## `test_vehicle_catalog`) holds. Capacity `mu(L) * L` still RISES
## with load; what a heavier wheel loses is its share per newton, which lets transfer move the
## balance. The [0.5, 1.25] clamp and the ref*0.25 load floor bind on nothing shipped (0.12 at the
## floor reaches 1.24); they bound a suspension spike or a runtime mass rewrite.
static func load_scaled_mu(mu: float, normal_load: float, ref_load: float,
		sensitivity: float) -> float:
	if sensitivity <= 0.0 or ref_load <= 0.0 or mu <= 0.0:
		return mu
	var ratio := maxf(normal_load, ref_load * 0.25) / ref_load
	return clampf(mu * (1.0 - sensitivity * log(ratio) / log(2.0)), mu * 0.5, mu * 1.25)


## A tyre's cornering stiffness at `normal_load` over its stiffness at `ref_load`, on the Magic
## Formula's load law `sin(2 atan(L / (peak_load * ref)))` (`PKY2`): it rises with load, flattens and
## peaks at `peak_load` times the reference, so a heavier wheel gives less stiffness per newton. 1 at
## the reference, and 1 at any load when `peak_load` <= 0 (off: the stiffness then follows `mu(L) * L`).
static func cornering_load_shape(normal_load: float, ref_load: float, peak_load: float) -> float:
	if peak_load <= 0.0 or ref_load <= 0.0:
		return 1.0
	var at_ref := sin(2.0 * atan(1.0 / peak_load))
	return sin(2.0 * atan(maxf(normal_load, 0.0) / (peak_load * ref_load))) / at_ref


## The side slip (a multiple of the grip curve's own peak slip) at which a tyre at `normal_load`
## reaches its peak side force: `mu(L) * L / C(L)`, its peak force over its cornering stiffness
## (`cornering_load_shape`), normalised to 1 at `ref_load`. 1 at any load when `peak_load` <= 0, the
## stiffness then following `mu(L) * L`. Surface grip and `axle_lat_grip` scale force and stiffness
## alike, so they drop out. The load is floored at `load_scaled_mu`'s, which keeps it finite at 0.
static func lateral_peak_slip(normal_load: float, ref_load: float, sensitivity: float,
		peak_load: float) -> float:
	if peak_load <= 0.0 or ref_load <= 0.0:
		return 1.0
	var n_load := maxf(normal_load, ref_load * 0.25)
	return load_scaled_mu(1.0, n_load, ref_load, sensitivity) * n_load \
			/ (ref_load * cornering_load_shape(n_load, ref_load, peak_load))


## Tyre force (N; x along the wheel's forward, y along its side) for the slip vector
## (`slip_long`, `slip_lat`), both slips over one speed denominator so the vector points along the
## contact patch's slide. The side slip is read against its own peak, `lat_peak` times the curve's
## (`lateral_peak_slip`; the longitudinal peak is the curve's). The grip curve reads the LENGTH of
## that normalised vector and the force points along it, scaled per axis by the budgets (`mu * N`),
## so it never leaves their ellipse and its peak is the budget whatever `lat_peak`. A locked wheel's
## slip is almost all longitudinal: its force opposes the slide, tilted by the budget ratio and
## `1 / lat_peak`, and it stops steering. On the curve's linear rise each axis is exactly what it
## would be alone.
static func combined_slip_force(slip_long: float, slip_lat: float, budget_long: float,
		budget_lat: float, grip_curve: PackedVector2Array, lat_peak := 1.0) -> Vector2:
	var sigma := Vector2(slip_long, slip_lat / lat_peak)
	var s := sigma.length()
	if s <= 0.0:
		return Vector2.ZERO
	var grip := minf(VehicleSpec.sample_curve(grip_curve, s), 1.0) / s
	return Vector2(budget_long * sigma.x * grip, budget_lat * sigma.y * grip)


## The patch deflection (m) after one tick: the old one decayed over the distance rolled
## (`roll_speed`, m/s, over STICK_RELAX; exact, so it never flips sign) plus the slide
## (`slide_vel`, m/s, the contact's velocity against the road along the tyre's force axes).
static func stick_step(stick: Vector2, slide_vel: Vector2, roll_speed: float,
		delta: float) -> Vector2:
	return stick * exp(-absf(roll_speed) * delta / STICK_RELAX) + slide_vel * delta


## The patch spring's stiffness (N/m) for one axis: the budget reached at STICK_DEFLECTION, under
## the 60 Hz clamp on the `mass` that axis moves (STICK_TICK_STIFFNESS).
static func stick_stiffness(budget: float, mass: float, delta: float) -> float:
	return minf(budget / STICK_DEFLECTION, STICK_TICK_STIFFNESS * mass / (delta * delta))


## `stick` pulled back onto the edge of the friction ellipse wherever its spring force
## (`k * stick` per axis) would leave it. That edge is the slide: the spring then carries the
## whole budget, whatever the tick clamp did to `k`.
static func stick_saturate(stick: Vector2, k: Vector2, budget_long: float,
		budget_lat: float) -> Vector2:
	if budget_long <= 0.0 or budget_lat <= 0.0:
		return Vector2.ZERO
	var reach := Vector2(k.x * stick.x / budget_long, k.y * stick.y / budget_lat).length()
	return stick / reach if reach > 1.0 else stick


## The longitudinal force range (N, x the most backward, y the most forward) a held wheel's patch
## carries: the tyre's budget either way, or where the brake slips first. The brake holds the wheel
## against its net torque, `held_against - f r` (`held_against` the drive plus what the
## differentials pass it, + = forward), so a drive working with the patch's force (a converter's
## creep up a grade) widens that side and one working against it narrows it. Past it the brake slips
## at its own Coulomb limit and the body slides there; letting the wheel turn at that edge instead
## flickers it held / free, rewinding the patch from zero on a moving body every catch. HELD_SHARE
## of the brake, so the settle's own check (`brake >= |reaction|`) keeps it held. Empty (both 0)
## once the drive alone out-holds the brake.
static func held_force_range(budget_long: float, brake_torque: float, held_against: float,
		radius: float) -> Vector2:
	if radius <= 0.0:
		return Vector2(-budget_long, budget_long)
	if absf(held_against) >= brake_torque:
		return Vector2.ZERO
	var hold := HELD_SHARE * brake_torque
	return Vector2(clampf((held_against - hold) / radius, -budget_long, 0.0),
			clampf((held_against + hold) / radius, 0.0, budget_long))


## `f` scaled back into the friction ellipse of the two budgets (N), direction kept.
static func friction_ellipse(f: Vector2, budget_long: float, budget_lat: float) -> Vector2:
	if budget_long <= 0.0 or budget_lat <= 0.0:
		return Vector2.ZERO
	var reach := Vector2(f.x / budget_long, f.y / budget_lat).length()
	return f / reach if reach > 1.0 else f


## Spin a wheel off the ground keeps after one tick of `FREE_SPIN_DECAY` (rad/s): exponential
## toward zero, never reversing it. The one loss on a wheel out of contact; its drive, brake and
## coupling still go through the spin step.
static func free_spin_omega(omega_in: float, delta: float) -> float:
	return move_toward(omega_in, 0.0, absf(omega_in) * FREE_SPIN_DECAY * delta)


## Slip-ratio denominator floor (m/s) for a tyre of longitudinal budget `budget` (N) whose one-tick
## cap moves `mass`: LOW_SPEED_FLOOR, or higher where the grip curve's steepest rise, `budget * rise
## / floor` N per m/s of slip, would pass the cap's `mass / delta`. On that floor the curve sits
## inside the cap everywhere, so the cap binds only on an overshoot and a crawl still reaches the
## full budget, at its peak's slip ratio. A numerical floor like
## LOW_SPEED_FLOOR, not a tyre property: a heavy corner on a light cap mass (a drive axle under a
## fifth wheel) needs more slip velocity at a crawl for the same force.
## The longitudinal rise only: the side rise, `1 / lateral_peak_slip` steeper on a light wheel, is
## held by its own one-tick cap, deadbeat on `contact_masses`; a floor reading it would move every
## straight-line crawl figure through the shared denominator.
static func slip_floor_for(budget: float, mass: float, grip_curve: PackedVector2Array,
		delta: float) -> float:
	if mass <= 0.0:
		return LOW_SPEED_FLOOR
	var rise := 0.0  ## steepest secant from the origin, per unit slip: a vertex's, the curve linear
	for p in grip_curve:
		if p.x > 0.0:
			rise = maxf(rise, minf(p.y, 1.0) / p.x)
	return maxf(LOW_SPEED_FLOOR, budget * rise * delta / mass)


## The grip curve's slope per unit slip from the origin to its first vertex: the tyre's stiffness
## at zero slip, where the step's secant has none (`_integrate_spin`). 0 for a curve with no vertex
## past the origin.
static func zero_slip_rise(grip_curve: PackedVector2Array) -> float:
	for p in grip_curve:
		if p.x > 0.0:
			return minf(p.y, 1.0) / p.x
	return 0.0


## The combined slip at which `grip_curve`'s grip, capped at 1 as the tyre reads it
## (`combined_slip_force`), first reaches its highest: the curve's peak. 0 for an empty curve.
static func peak_slip(grip_curve: PackedVector2Array) -> float:
	var at := 0.0
	var best := -INF
	for p in grip_curve:
		if minf(p.y, 1.0) > best:
			best = minf(p.y, 1.0)
			at = p.x
	return at


## Wheel spin from drive plus road-reaction torque, semi-implicit (an explicit step rings at the
## tick rate): the net torque is divided by (1 + `reaction_stiffness`), never the reaction clamped.
## The stiffness is the reaction's secant over the slip; at zero slip `zero_slip_stiffness` (`tick`
## passes the curve's first slope; 0 off the ground) stands in only where the secant gives less (a
## held wheel's patch spring does not fall with the slip, so it stays rigid). The body takes the
## force at the slip this step settles on (`apply_patch`), so the two exchange one force. The brake
## (`brake_spin`, ABS floor `abs_floor`), the TC hold (`tcs_spin`, `tcs_ceiling`: TC removes
## drive, never brakes) and the rolling moment (`roll_spin`) are latched by the step and applied by
## `settle_spin`, after the differentials on a `coupled_spin` wheel. Derivation and figures:
## docs/vehicles.md, "Spin step".
func _integrate_spin(drive_torque: float, reaction_torque: float, brake_torque: float,
		delta: float, slip_vel: float, v_long := 0.0, abs_slip := 0.0, tcs_slip := 0.0,
		tcs_drive := 0.0, floor_vel := LOW_SPEED_FLOOR, zero_slip_stiffness := 0.0,
		roll_torque := 0.0) -> void:
	var null_slip_torque := wheel_inertia * absf(slip_vel) / (delta * wheel_radius)
	var reaction_stiffness := absf(reaction_torque) / maxf(null_slip_torque, 1e-6)
	if null_slip_torque <= 1e-6:
		reaction_stiffness = maxf(reaction_stiffness, zero_slip_stiffness)
	spin_compliance = delta / (wheel_inertia * (1.0 + reaction_stiffness))
	omega += (drive_torque + reaction_torque) / (1.0 + reaction_stiffness) / wheel_inertia * delta
	tcs_spin = 0.0
	tcs_ceiling = 0.0
	var held_drive := drive_torque + tcs_drive
	if tcs_slip > 0.0 and held_drive != 0.0 and wheel_radius > 0.0:
		tcs_spin = held_drive * spin_compliance
		tcs_ceiling = tcs_ceiling_spin(v_long, signf(held_drive), wheel_radius, tcs_slip, floor_vel)
	brake_spin = brake_torque * spin_compliance
	roll_spin = roll_torque * spin_compliance
	abs_floor = abs_floor_spin(v_long, wheel_radius, abs_slip, floor_vel)
	abs_active = false
	if not coupled_spin:
		settle_spin(0.0)


## Settle this tick's spin: `torque` (N·m) from the differentials through the step
## (`* spin_compliance`), then the latched stages, the rolling moment's, the traction control's and
## then the brake's (`settled_spin`). The owner of a `coupled_spin` wheel calls it once per tick
## after solving its differentials with those stages inside (`Differential.braked_coupling_torque`);
## any other wheel settles at the end of its own step. `lock_part` is the park lock's share of
## `torque`: a hold like the brake's, so the patch is held against the rest (`coupled_torque`) and
## never against it.
func settle_spin(torque: float, lock_part := 0.0) -> void:
	coupled_torque = torque - lock_part
	omega += torque * spin_compliance
	# The rolling moment first, with every wheel torque in: a TC hold reads the spin it leaves, so
	# the drive, not the tyre's slip, pays it (a real TC trims the engine to its slip target).
	var rolling := omega
	omega = move_toward(omega, 0.0, roll_spin)
	roll_reacted = absf(rolling - omega) / spin_compliance if spin_compliance > 0.0 else 0.0
	force_roll = -signf(rolling) * roll_reacted / wheel_radius if wheel_radius > 0.0 else 0.0
	var tcs := tcs_take(omega, tcs_spin, tcs_ceiling)
	tcs_active = tcs > 0.0
	omega -= signf(tcs_spin) * tcs
	abs_active = minf(brake_spin, absf(omega)) > brake_room(omega, abs_floor)
	var unbraked := omega
	omega = braked_spin(omega, brake_spin, abs_floor)
	brake_reacted = absf(unbraked - omega) / spin_compliance if spin_compliance > 0.0 else 0.0
	brake_settled_spin = absf(omega)
	# Held when the brake had the torque to stop the spin outright: through the secant step that is
	# `brake_torque >= |drive + reaction + coupling|`, a Coulomb check, so a weak brake lets the
	# wheel turn.
	_spin_held = brake_spin > 0.0 and omega == 0.0


## One tick of this wheel's friction brake (`BrakeThermal.step`), after its settle: the
## `brake_friction_share` of `brake_reacted` over `brake_settled_spin`, cooled at road speed `speed`
## (m/s).
func heat_brake(speed: float, delta: float) -> void:
	brake_temp = BrakeThermal.step(brake_temp,
			brake_reacted * brake_friction_share * brake_settled_spin, speed, delta, brake_figures)


## This brake's fade factor at its temperature (`BrakeThermal.fade_factor`), on the foot and
## parking torque alike.
func brake_fade() -> float:
	return BrakeThermal.fade_factor(brake_temp, brake_figures)


## The park lock holds this wheel still (`WheelDrive._couple_differentials`): stopped and held as a
## brake holds it, after `settle_spin`.
func hold_by_lock() -> void:
	omega = 0.0
	_spin_held = true


## The brake law: `spin` (rad/s, before the brake) after a brake that can take off `can_take`,
## never past zero, and under ABS never below `stop_at` (`abs_floor_spin`). Monotone and piecewise
## linear in `spin`, which is what lets `Differential` solve a coupling with its brakes inside.
static func braked_spin(spin: float, can_take: float, stop_at: float) -> float:
	return move_toward(spin, 0.0, minf(can_take, brake_room(spin, stop_at)))


## Spin (rad/s) a brake may take off `spin` before reaching the ABS floor `stop_at`: all of it with
## no floor (0), or when the wheel already turns against the floor's (the contact's) direction.
static func brake_room(spin: float, stop_at: float) -> float:
	if stop_at == 0.0 or signf(spin) != signf(stop_at):
		return absf(spin)
	return maxf(absf(spin) - absf(stop_at), 0.0)


## Signed spin (rad/s) an anti-lock brake stops at: the spin whose braking slip is `abs_slip` at
## the contact's `v_long`, on RayWheel's own slip denominator (floored at `floor_vel`, the wheel's
## `slip_floor`). 0 (stop the wheel) with no ABS, and near a standstill, where the floor lets it
## stop: a stopped vehicle must still be held.
static func abs_floor_spin(v_long: float, radius: float, abs_slip: float,
		floor_vel := LOW_SPEED_FLOOR) -> float:
	if radius <= 0.0 or abs_slip <= 0.0:
		return 0.0
	var denom := maxf(absf(v_long), floor_vel)
	return signf(v_long) * maxf(absf(v_long) - abs_slip * denom, 0.0) / radius


## Signed spin (rad/s) a traction-controlled drive stops at: the spin whose drive slip is
## `tcs_slip` at the contact's `v_long`, on the drive's side `dir` (the drive torque's sign), so
## reverse mirrors forward. The mirror of `abs_floor_spin` on the same denominator (`floor_vel`).
## `radius` must be positive: the caller latches no hold at 0.
static func tcs_ceiling_spin(v_long: float, dir: float, radius: float, tcs_slip: float,
		floor_vel := LOW_SPEED_FLOOR) -> float:
	return dir * ((v_long * dir + tcs_slip * maxf(absf(v_long), floor_vel)) / radius)


## Spin (rad/s, >= 0, against the drive) the traction-control hold takes off `spin`: as far as it
## passes `ceiling` on the drive's side, and never more than `share`, the drive's own part of the
## step (`tcs_spin`, signed with the drive): TC removes drive, never brakes. A wheel turning slower
## than the road, or against the drive, loses nothing. 0 with no share.
static func tcs_take(spin: float, share: float, ceiling: float) -> float:
	if share == 0.0:
		return 0.0
	var dir := signf(share)
	var room := maxf(ceiling * dir - (spin * dir - absf(share)), 0.0)
	return maxf(absf(share) - room, 0.0)


## A wheel's settle law: `spin` (rad/s, before its stages) after the rolling moment (`roll_take`
## toward zero, never past it), the traction-control hold (`tcs_take`) and then the brake
## (`braked_spin`). Each is monotone and piecewise linear in `spin`, so their composition is too,
## which is what lets `Differential` solve a coupling with all three inside.
static func settled_spin(spin: float, can_take: float, stop_at: float, tcs_share: float,
		tcs_at: float, roll_take := 0.0) -> float:
	var rolled := move_toward(spin, 0.0, roll_take)
	return braked_spin(rolled - signf(tcs_share) * tcs_take(rolled, tcs_share, tcs_at), can_take,
			stop_at)


## Draw this tick's settled spin and suspension travel. A `coupled_spin` wheel's owner calls it
## after `settle_spin`, or a held wheel would draw the spin its brake then takes back.
func update_visual(drive_spec: GroundDriveSpec, delta: float) -> void:
	if _visual == null:
		return
	_spin_angle = wrapf(_spin_angle + omega * delta, -TAU, TAU)
	var beam := mount_basis(Basis.IDENTITY)
	var center := mount_anchor() + beam * Vector3.DOWN * (drive_spec.rest_length - compression)
	_visual.transform = Transform3D(
			beam * Basis(Vector3.UP, steer_angle) * Basis(Vector3.RIGHT, -_spin_angle)
			* Basis(Vector3.BACK, PI / 2.0),
			center)
