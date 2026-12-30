extends Node3D
## Dev utility: measures a coupled tractor unit's launch on a flat full-grip strip — steer-axle
## load, rear travel, pitch, joint pitch, chassis contacts, and the air gate — through
## spawn -> full throttle -> brake -> E-recouple -> brake-while-charging -> full throttle,
## then a step-steer on a skid pad that asks whether the rig rolls over (P7). With `ramp`, P7
## holds the entry speed and winds the lock on slowly instead: the steady-state tip point.
## Optional `front_z=<float>` / `com_z=<float>` args (variant name is args[0]) apply an
## in-memory geometry override for what-if runs, without touching the shipped spec;
## `trailer=<box|tipper|tanker|flatbed|bobtail>` picks what is on the back; `nosurge` pins a
## tanker's surge at 0 (`MeasureRig.SurgePin`). `steady` replaces P2 onward with a straight hold
## at `tip_kmh` on the strip and reports the axle-load signals' spread at rest and in the hold
## (what the dashboard's AXLE and TRLR bars draw). `doc=trailer_roll` runs
## the laden box rig's P7 step with the tractor's ESC and the trailer's roll-over control
## each on and off (`MeasureRig.TRAILER_ROLL_CONFIGS`), re-spawning the rig per run, and writes the
## `trailer_roll_p7` region of docs/vehicle_measurements.md.
##
## Driven through the BRIDGE rather than the keyboard: InputRouter.arbitrate_local latches
## GEAR_R the moment `brake_reverse` is held under REVERSE_ENGAGE_SPEED, which turns a
## standstill brake application into a full-throttle reverse — and P5 (braking while the trailer
## charges) is exactly a standstill brake application. The bridge path takes the gear byte
## explicitly, so `brake` stays a brake.
##
## A dev report that exits 0, except with `strict`: then a P2 or P6 launch that drops a steer wheel
## under STEER_FLOOR_N exits 1 (the CI gate on wheelbase and COM edits), and so does a `steady` run
## whose rest reading breaks REST_FLIPS_S or REST_STEP_KG (the CI gate on a standing rig's rocking).
##
##   godot --headless --path . res://tools/measure_semi_launch.tscn -- semi

const Catalog := preload("res://src/vehicles/vehicle_catalog.gd")
const MeasureRig := preload("res://tools/measure_rig.gd")
const DocRegion := preload("res://tools/doc_region.gd")

## m the run may travel from the origin, which it starts at (`MeasureRig.add_ground`): P2 to P6 cover
## a few hundred.
const GROUND_REACH := 1000.0

const REPORT_DIR := "res://reports/semi_launch/"

const SETTLE_S := 2.0
const THROTTLE_S := 8.0
const STOP_HOLD_S := 2.0
const RECOUPLE_S := 1.0
const CHARGE_BRAKE_S := 3.0
const CHARGE_RELEASE_S := 1.0
const STOP_SPEED := 0.05
const STOP_TIMEOUT_S := 40.0

# P7, the rollover probe. Full lock in one tick at road speed, coasting, on ground wide enough for
# the rig to describe its own circle (~22 m radius at this speed, plus the trailer's swing).
# It is a STEP at the driver's hand only: `spec.steer_speed` still slews the rack, as it does for
# a real wheel. Throttle is released at the step so the manoeuvre is a lateral one and not a
# launch, which is why the entry speed is reported beside the peak.
const TIP_SPEED_MS := 11.11  ## 40 km/h; `tip_kmh=<float>` overrides it for one run
const TIP_SPINUP_TIMEOUT_S := 30.0
const TIP_HOLD_S := 8.0
## Tilt counted as overturned, the same figure BaseVehicle announces to the driver.
const TIP_ROLL_DEG := BaseVehicle.OVERTURNED_DEG
# P7 `ramp`: the lock wound from straight to full over RAMP_S while a PI loop on the pedals holds the
# entry speed, so the lateral g climbs slowly enough to be a steady-state turn at every instant.
const RAMP_S := 20.0
const RAMP_KP := 0.5      ## pedal per m/s of speed error
const RAMP_KI := 0.2      ## pedal per m of integrated speed error
const RAMP_I_MAX := 5.0   ## anti-windup clamp on the integral, m
## Lateral g the lean is read at: a brisk but ordinary corner.
const LEAN_G := 0.2
# `steady`: the hold window, after the speed first comes within STEADY_BAND of `tip_kmh`.
const STEADY_S := 20.0
const STEADY_BAND := 0.3   ## m/s
## P1's settle under `steady`, long enough for the spawn's bounce to die out, and its last REST_S
## sampled as the rest reading.
const STEADY_SETTLE_S := 10.0
const REST_S := 3.0
## `steady`'s rest gate: over the rest reading the rig's speed changes sign at most REST_FLIPS_S
## times a second, and `axle_load` and `trailer_axle_load` each step at most REST_STEP_KG a tick on
## average. The fault it catches reads 60 /s and 8 kg or more: a second force at the contact (the
## rolling drag) that no stick test sees (docs/vehicles.md § One-tick caps). Neither limit is 0: a
## free wheel and the body still swap the contact's speed tick to tick, which reads up to 1 /s and
## 0.03 kg. REST_FLIPS_S and REST_STEP_KG are each about 3 times that reading.
const REST_FLIPS_S := 3.0
const REST_STEP_KG := 0.1
## First-order lags the steady report tries on each trace (a sender filter's candidates), s.
const STEADY_TAUS: Array[float] = [0.1, 0.25, 0.5, 1.0]

## Least force (N) a single steer wheel may carry through a launch (P2, and P6 after the
## recouple): the shipped wheelbases' margin (docs/truck.md § Truck sizing). It catches a
## wheelbase or COM edit that unloads a steer wheel (the 2.10 m wheelbase takes it to 0); the
## cab-over's ASR launch at full grip sits at ~7.8 kN, ~10 % over it.
const STEER_FLOOR_N := 7000.0

enum Ph { P1, P2, P3, P4, P5, P6, P7, DONE }

const PH_NAMES := ["P1_settle", "P2_throttle", "P3_brake_stop", "P4_recouple",
		"P5_charge_brake", "P6_throttle", "P7_step_steer", "DONE"]

var _variant := "semi"
var _car: SemiTractor = null
var _phase: int = Ph.P1
var _t := 0.0            ## seconds since the run started
var _pt := 0.0           ## seconds since the current phase started
var _ticks := 0
var _prev_speed := 0.0
var _sub := 0            ## sub-step counter inside a phase (P3 hold, P4 recouple)
var _rows: PackedStringArray = []
var _stats: Array[Dictionary] = []
var _static := {}
var _csv_suffix := ""   ## set by the override args; keeps override runs' CSVs distinct
var _trailer_want := ""     ## trailer= id; "" is a valid value (bobtail), hence the flag below
var _trailer_requested := false  ## an arg named a trailer (stays true for the whole run)
var _trailer_pending := false    ## ...and it has not been coupled yet
var _strict := false             ## `strict`: exit 1 when P2 or P6 breaks STEER_FLOOR_N, or `steady`'s rest gate
var _tip_speed := TIP_SPEED_MS   ## P7 entry speed, m/s
var _ramp := false               ## `ramp`: P7 winds the lock on at a held speed instead of a step
var _ramp_i := 0.0               ## the speed hold's integrated error, m
var _steady := false             ## `steady`: a straight speed hold on the strip after P1, then quit
## `steady`'s samples: {"rest_axle", "rest_trailer", "hold_axle", "hold_trailer"} -> kg per tick.
var _steady_kg := {"rest_axle": [], "rest_trailer": [], "hold_axle": [], "hold_trailer": []}
var _rest_speed := PackedFloat64Array()  ## `steady`'s rest reading: the speed per tick, m/s
var _ended_by := ""              ## what stopped P7: the hold running out or a body passing TIP_ROLL_DEG
var _args := PackedStringArray()
## doc=trailer_roll: the runs still to drive ({esc_off, trsp_off, ramp}) and the finished ones.
var _doc_runs: Array[Dictionary] = []
var _doc_done: Array[Dictionary] = []
var _watch := MeasureRig.TrailerWatch.new()  ## P7's trailer, from the steer on
var _pin: Node = null  ## `nosurge`'s MeasureRig.SurgePin, else null


func _ready() -> void:
	_args = OS.get_cmdline_user_args()
	var args := _args
	if args.size() > 0:
		_variant = String(args[0])
	_strict = args.has("strict")
	_ramp = args.has("ramp")
	_steady = args.has("steady")
	MeasureRig.common_flags(args)
	_pin = MeasureRig.add_surge_pin(self)
	if _pin != null:
		_csv_suffix += "_nosurge"
	if MeasureRig.flag(args, "tip_kmh=") != "":
		_tip_speed = MeasureRig.float_flag(args, "tip_kmh=", NAN) / 3.6
	if not Catalog.VARIANTS.has(_variant):
		printerr("unknown variant '%s'" % _variant)
		get_tree().quit(1)
		return
	if args.has("doc=trailer_roll"):
		if args.size() != 2 or _variant != "semi":
			printerr("doc=trailer_roll sets the trailer, the flags and the steer itself: run"
					+ " `-- semi doc=trailer_roll` alone")
			get_tree().quit(1)
			return
		# The step alone: a slow wind-on reads as measure_vehicles' doc=trailer_roll corner pass.
		for cfg: Array in MeasureRig.TRAILER_ROLL_CONFIGS:
			_doc_runs.append({"esc_off": cfg[0], "trsp_off": cfg[1], "ramp": false})
		args = PackedStringArray(["semi", "trailer=box"])
	_parse_trailer_arg(args)
	if MeasureRig.add_ground(self, "Ground", GROUND_REACH) == null:
		get_tree().quit(1)
		return
	if not _doc_runs.is_empty():
		_next_doc_run()
		return
	_spawn()


## The next doc=trailer_roll run: its configuration set, the run's state back to a fresh P1, the rig
## spawned again.
func _next_doc_run() -> void:
	var run: Dictionary = _doc_runs.pop_front()
	MeasureRig.esc_off = run["esc_off"]
	MeasureRig.trailer_roll_off = run["trsp_off"]
	_ramp = run["ramp"]
	MeasureRig.free_body(self, _car)
	_car = null
	_phase = Ph.P1
	_t = 0.0
	_pt = 0.0
	_ticks = 0
	_prev_speed = 0.0
	_sub = 0
	_rows = PackedStringArray()
	_stats.clear()
	_static = {}
	_trailer_pending = _trailer_requested
	_ramp_i = 0.0
	_ended_by = ""
	print("\n=== doc=trailer_roll: P7 %s, tractor ESC %s, trailer roll-over control %s ===" % [
			"ramp" if _ramp else "step", "off" if run["esc_off"] else "on",
			"off" if run["trsp_off"] else "on"])
	_doc_done.append(run)
	_spawn()


## The rig on the strip at a standstill, P1's settle about to start.
func _spawn() -> void:
	_car = MeasureRig.spawn(self, _variant,
			func(body: Node) -> void: _apply_geometry_override(body, _args)) as SemiTractor
	if _car == null:
		printerr("'%s' is not a SemiTractor" % _variant)
		get_tree().quit(1)
		return
	if _pin != null:
		_pin.set("body", _car)
	# Strip top is y=0; wheels just touching, no spawn drop onto the springs.
	MeasureRig.place(_car, Transform3D(Basis.IDENTITY, Vector3(0.0, _car.rest_ride_height(), 0.0)))
	_car.contact_monitor = true
	_car.max_contacts_reported = 8
	for i in PH_NAMES.size():
		_stats.append(_new_stats())
	_rows.append("t,phase,speed,gear,rpm,applied_throttle,air_primary,air_secondary,gate,"
			+ "omegaRL,omegaRR,compRL_frac,compRR_frac,suspRL,suspRR,"
			+ "compFL_frac,compFR_frac,suspFL,suspFR,front_contact,"
			+ "pitch_deg,trailer_pitch_deg,joint_pitch_deg,chassis_contacts,trailer_air,"
			+ "bogie_comp_frac,rear_axle_kg,trailer_axle_kg,"
			+ "roll_deg,trailer_roll_deg,joint_roll_deg,lat_g,wheels_up,"
			+ "acc_lat_g,surge_m,coupled_kg,brake_load_kg,roll_app,roll_lift_g")
	var gd: GroundDriveSpec = _car.spec.ground_drive
	print("=== semi rear-drag probe: %s ===" % _variant)
	print("  mass %.0f kg, com %s, wheelbase %.2f m" % [_car.spec.mass, _car.spec.center_of_mass,
			MeasureRig.wheelbase_of(_car.spec)])
	print("  wheel_positions %s" % [gd.wheel_positions])
	if _csv_suffix != "":
		print("  run overrides applied:%s" % _csv_suffix)
	print("  rest_length %.3f m, spring_rate %.0f N/m -> spring_rate*rest_length = %.0f N,"
			% [gd.rest_length, gd.spring_rate, gd.spring_rate * gd.rest_length]
			+ " max_suspension_force %.0f N" % gd.max_suspension_force)
	print("  kingpin local (FifthWheel.KINGPIN_LOCAL) %s" % FifthWheel.KINGPIN_LOCAL)
	if _trailer_requested:
		print("  trailer= %s" % ("bobtail" if _trailer_want == TrailerCatalog.BOBTAIL
			else _trailer_want.get_file().get_basename()))
	print("  driving over the BRIDGE (gear byte 1, key 3) — see the script header")
	print("  phase P1_settle at t=0.000")
	MeasureRig.drive(0.0, 0.0)


## Optional in-memory geometry override, driven by extra command-line args of the form
## front_z=<float> / com_z=<float> (variant name is args[0]), on `car`'s own spec
## (`MeasureRig.own_ground_drive`, nothing written back to the shipped one). `spawn`'s prep: BEFORE
## add_child, so BaseVehicle._ready / WheelDrive._init build the wheels from the overridden spec.
func _apply_geometry_override(car: Node, args: PackedStringArray) -> void:
	var front_z := MeasureRig.float_flag(args, "front_z=", NAN)
	var com_z := MeasureRig.float_flag(args, "com_z=", NAN)
	if is_nan(front_z) and is_nan(com_z):
		return
	var gd := MeasureRig.own_ground_drive(car)
	if not is_nan(front_z):
		var positions := gd.wheel_positions
		for i in positions.size():
			if not RayWheel.is_rear_z(positions[i].z):
				positions[i] = Vector3(positions[i].x, positions[i].y, front_z)
		gd.wheel_positions = positions
		_csv_suffix += "_fz%.2f" % front_z
	if not is_nan(com_z):
		var spec: VehicleSpec = car.get("spec")
		spec.center_of_mass = Vector3(spec.center_of_mass.x, spec.center_of_mass.y, com_z)
		_csv_suffix += "_comz%.2f" % com_z


## Optional `trailer=<box|tipper|tanker|flatbed|bobtail>`: what the run couples. Without it the rig
## spawns on TrailerCatalog.first() (the box), so P7 would only ever see the heaviest one. The name
## is resolved against the catalog rather than a second list, and it is APPLIED in P1 once the
## host's spawn countdown has run — SemiTractor.attachment_spawn_ready re-couples the remembered
## id, so anything written before that is overwritten.
func _parse_trailer_arg(args: PackedStringArray) -> void:
	var want := MeasureRig.flag(args, "trailer=").to_lower()
	if want == "":
		return
	if want == "bobtail":
		_trailer_want = TrailerCatalog.BOBTAIL
		_trailer_requested = true
		_trailer_pending = true
		_csv_suffix += "_bobtail"
		return
	for id in TrailerCatalog.TRAILERS:
		if TrailerCatalog.is_coupled(id) and id.get_file().get_basename() == want:
			_trailer_want = id
			_trailer_requested = true
			_trailer_pending = true
			_csv_suffix += "_" + want
			return
	printerr("unknown trailer '%s'" % want)
	get_tree().quit(1)


func _new_stats() -> Dictionary:
	return {
		"ticks": 0, "t0": -1.0, "t1": -1.0,
		"max_rear_comp": 0.0, "bottom_ticks": 0,
		"max_rear_susp": 0.0, "min_front_susp": INF, "front_air_ticks": 0,
		"max_pitch": -INF, "min_pitch": INF, "max_joint": -INF, "min_joint": INF,
		"contact_ticks": 0, "contact_t0": -1.0, "contact_t1": -1.0, "contact_peak": 0,
		"gate_ticks": 0, "gate_above3_ticks": 0, "pinned_rolling_ticks": 0,
		"min_air1": INF, "min_air2": INF,
		"peak_accel": -INF, "max_speed": 0.0,
		"t_2ms": -1.0, "t_5ms": -1.0,
		"max_rear_axle_kg": 0.0, "min_rear_axle_kg": INF,
		"max_roll": -INF, "min_roll": INF, "max_trailer_roll": -INF, "min_trailer_roll": INF,
		"max_joint_roll": 0.0, "peak_lat_g": 0.0, "max_wheels_up": 0, "wheels_up_ticks": 0,
		"rolled_tractor": false, "rolled_trailer": false, "entry_speed": -1.0,
		"lift_g": -1.0, "trailer_lift_g": -1.0, "rig_lift_g": -1.0, "max_trailer_wheels_up": 0,
		"lean_roll": NAN, "lean_trailer_roll": NAN,
		"min_surge": INF, "max_coupled_kg": 0.0, "max_roll_app": 0.0, "lift_at": {},
	}


func _physics_process(delta: float) -> void:
	if _car == null or _phase == Ph.DONE:
		return
	_t += delta
	_pt += delta
	_ticks += 1
	var s := _sample(delta)
	_rows.append(_row(s))
	_accumulate(_stats[_phase], s)
	if _phase == Ph.P7 and _sub == 1:
		_watch.tick(MeasureRig.towed(_car), _car.drive, delta)
	if _phase == Ph.P5:
		_static = s.duplicate(true)
	_advance(s)


func _rear_wheel(left: bool) -> RayWheel:
	for w in _car.wheels:
		if w.is_rear and ((w.anchor.x < 0.0) == left):
			return w
	return null


func _front_wheel(left: bool) -> RayWheel:
	for w in _car.wheels:
		if not w.is_rear and ((w.anchor.x < 0.0) == left):
			return w
	return null


func _sample(delta: float) -> Dictionary:
	var t := _car.telemetry as TruckTelemetry
	var gd: GroundDriveSpec = _car.spec.ground_drive
	var rl := _rear_wheel(true)
	var rr := _rear_wheel(false)
	var fl := _front_wheel(true)
	var fr := _front_wheel(false)
	var speed: float = t.speed
	var accel := (speed - _prev_speed) / delta
	_prev_speed = speed

	var trailer: TowedBody = _car._fifth_wheel.trailer if _car._fifth_wheel != null else null
	var trailer_pitch := 0.0
	var trailer_roll := 0.0
	# Roll ACROSS the joint, off the relative basis rather than the difference of the two world
	# rolls: once the rig is articulated the trailer's roll axis is not the tractor's, so the
	# difference measures the articulation as well as the twist. This is the angle the joint's
	# own +-FifthWheel.ROLL_LIMIT_DEG stop constrains.
	var joint_roll := 0.0
	var bogie_frac := 0.0
	var trailer_up := 0
	var trailer_lat_g := 0.0
	if trailer != null and is_instance_valid(trailer):
		trailer_pitch = VehicleMath.pitch_deg(trailer.global_transform.basis)
		trailer_roll = VehicleMath.roll_deg(trailer.global_transform.basis)
		joint_roll = VehicleMath.roll_deg(
				_car.global_transform.basis.inverse() * trailer.global_transform.basis)
		# Each coupling is a fresh trailer instance: `notrsp` unfits each one (a no-op once done).
		MeasureRig.unfit_trailer_roll(trailer)
		# The trailer's own sideways acceleration, its EBS's sensor (`TowedBody.accel_lat`), which
		# its roll-over control reads: once articulated it is not turning the tractor's circle, and
		# in a step it is whipped sideways before its yaw rate builds.
		trailer_lat_g = absf(trailer.accel_lat) / StabilityControl.G
		var tgd: GroundDriveSpec = trailer.spec.ground_drive
		var n := 0
		for w in trailer.wheels:
			bogie_frac += w.compression / tgd.rest_length
			n += 1
			if not w.in_contact:
				trailer_up += 1
		if n > 0:
			bogie_frac /= float(n)

	var kingpin_y: float = (_car.global_transform * FifthWheel.KINGPIN_LOCAL).y
	# Lateral acceleration read out of the sim's own motion (v * yaw rate), not from the steer
	# angle or a bicycle model — standing rule 3.
	var lat_g := absf(speed) * absf(_car.angular_velocity.y) / BrakeSizing.G
	return {
		"t": _t,
		"phase": PH_NAMES[_phase],
		"speed": speed,
		"accel": accel,
		"gear": t.gear_byte,
		"rpm": t.rpm,
		"applied_throttle": _car.drivetrain.applied_throttle,
		"air1": t.air_primary,
		"air2": t.air_secondary,
		"gate": TruckTelemetry.spring_brakes_applied(t.air_primary, t.air_secondary),
		"omegaRL": rl.omega, "omegaRR": rr.omega,
		"compRL": rl.compression / gd.rest_length, "compRR": rr.compression / gd.rest_length,
		"suspRL": rl.suspension_force, "suspRR": rr.suspension_force,
		"compFL": fl.compression / gd.rest_length, "compFR": fr.compression / gd.rest_length,
		"suspFL": fl.suspension_force, "suspFR": fr.suspension_force,
		"front_contact": fl.in_contact and fr.in_contact,
		"front_wheels_up": (0 if fl.in_contact else 1) + (0 if fr.in_contact else 1),
		"pitch": t.pitch,
		"trailer_pitch": trailer_pitch,
		"joint_pitch": t.pitch - trailer_pitch,
		"roll": t.roll,
		"trailer_roll": trailer_roll,
		"joint_roll": joint_roll,
		"lat_g": lat_g,
		"acc_lat_g": absf(t.acc_lat) / BrakeSizing.G,
		"trailer_lat_g": trailer_lat_g,
		"wheels_up": ((0 if fl.in_contact else 1) + (0 if fr.in_contact else 1)
				+ (0 if rl.in_contact else 1) + (0 if rr.in_contact else 1)),
		"trailer_wheels_up": trailer_up,
		"contacts": _car.get_contact_count(),
		"trailer_air": _car._trailer_air,
		"bogie_comp": bogie_frac,
		"rear_axle_kg": t.axle_load,
		"trailer_axle_kg": t.trailer_axle_load,
		"bogie_kg": (VehicleTelemetry.axle_load_kg(trailer.bogie_suspension_force())
				if trailer != null and is_instance_valid(trailer) else 0.0),
		"kingpin_y": kingpin_y,
		"coupled": trailer != null and is_instance_valid(trailer),
		# A load model's shift (+ rearward), what the unit load-senses off it, and the roll table's
		# threshold at the load `WheelDrive` reads it at (`roll_load_kg`, else `brake_load_kg`).
		"surge": (trailer.load_shift_z() if trailer != null and is_instance_valid(trailer) else 0.0),
		"coupled_kg": _car._fifth_wheel.coupled_load_kg() if _car._fifth_wheel != null else 0.0,
		"brake_load_kg": _car.drive.brake_load_kg,
		"roll_app": _car.drive.roll_application(),
		"roll_lift_g": StabilityControl.roll_lift_g(gd.esc_roll_lift_g, _car.drive.roll_load_kg
				if _car.drive.roll_load_kg > 0.0 else _car.drive.brake_load_kg),
	}


func _row(s: Dictionary) -> String:
	return ("%.4f,%s,%.4f,%d,%.1f,%.4f,%.4f,%.4f,%d,%.4f,%.4f,%.5f,%.5f,%.1f,%.1f,"
			+ "%.5f,%.5f,%.1f,%.1f,%d,%.4f,%.4f,%.4f,%d,%.4f,%.5f,%.1f,%.1f,"
			+ "%.4f,%.4f,%.4f,%.4f,%d,%.4f,%.4f,%.1f,%.1f,%.4f,%.4f") % [
		s["t"], s["phase"], s["speed"], s["gear"], s["rpm"], s["applied_throttle"],
		s["air1"], s["air2"], 1 if s["gate"] else 0,
		s["omegaRL"], s["omegaRR"], s["compRL"], s["compRR"], s["suspRL"], s["suspRR"],
		s["compFL"], s["compFR"], s["suspFL"], s["suspFR"], 1 if s["front_contact"] else 0,
		s["pitch"], s["trailer_pitch"], s["joint_pitch"], s["contacts"], s["trailer_air"],
		s["bogie_comp"], s["rear_axle_kg"], s["trailer_axle_kg"],
		s["roll"], s["trailer_roll"], s["joint_roll"], s["lat_g"], s["wheels_up"],
		s["acc_lat_g"], s["surge"], s["coupled_kg"], s["brake_load_kg"], s["roll_app"],
		s["roll_lift_g"],
	]


func _accumulate(st: Dictionary, s: Dictionary) -> void:
	st["ticks"] = int(st["ticks"]) + 1
	if float(st["t0"]) < 0.0:
		st["t0"] = s["t"]
	st["t1"] = s["t"]
	var rear_comp: float = maxf(s["compRL"], s["compRR"])
	st["max_rear_comp"] = maxf(st["max_rear_comp"], rear_comp)
	if rear_comp >= 0.99:
		st["bottom_ticks"] = int(st["bottom_ticks"]) + 1
	st["max_rear_susp"] = maxf(st["max_rear_susp"], maxf(s["suspRL"], s["suspRR"]))
	st["min_front_susp"] = minf(st["min_front_susp"], minf(s["suspFL"], s["suspFR"]))
	if int(s["front_wheels_up"]) > 0:
		st["front_air_ticks"] = int(st["front_air_ticks"]) + 1
	st["max_pitch"] = maxf(st["max_pitch"], s["pitch"])
	st["min_pitch"] = minf(st["min_pitch"], s["pitch"])
	if bool(s["coupled"]):
		st["max_joint"] = maxf(st["max_joint"], s["joint_pitch"])
		st["min_joint"] = minf(st["min_joint"], s["joint_pitch"])
	var contacts := int(s["contacts"])
	if contacts > 0:
		st["contact_ticks"] = int(st["contact_ticks"]) + 1
		st["contact_peak"] = maxi(int(st["contact_peak"]), contacts)
		if float(st["contact_t0"]) < 0.0:
			st["contact_t0"] = s["t"]
		st["contact_t1"] = s["t"]
	if bool(s["gate"]):
		st["gate_ticks"] = int(st["gate_ticks"]) + 1
		if minf(s["air1"], s["air2"]) >= TruckTelemetry.AIR_SPRING_BRAKE_BAR:
			st["gate_above3_ticks"] = int(st["gate_above3_ticks"]) + 1
	if absf(s["omegaRL"]) < 1e-9 and absf(s["omegaRR"]) < 1e-9 and absf(s["speed"]) > 0.5:
		st["pinned_rolling_ticks"] = int(st["pinned_rolling_ticks"]) + 1
	st["min_air1"] = minf(st["min_air1"], s["air1"])
	st["min_air2"] = minf(st["min_air2"], s["air2"])
	st["peak_accel"] = maxf(st["peak_accel"], s["accel"])
	st["max_speed"] = maxf(st["max_speed"], s["speed"])
	if float(st["t_2ms"]) < 0.0 and float(s["speed"]) >= 2.0:
		st["t_2ms"] = float(s["t"]) - float(st["t0"])
	if float(st["t_5ms"]) < 0.0 and float(s["speed"]) >= 5.0:
		st["t_5ms"] = float(s["t"]) - float(st["t0"])
	st["max_rear_axle_kg"] = maxf(st["max_rear_axle_kg"], s["rear_axle_kg"])
	st["min_rear_axle_kg"] = minf(st["min_rear_axle_kg"], s["rear_axle_kg"])
	st["max_roll"] = maxf(st["max_roll"], s["roll"])
	st["min_roll"] = minf(st["min_roll"], s["roll"])
	st["peak_lat_g"] = maxf(st["peak_lat_g"], s["lat_g"])
	if is_nan(float(st["lean_roll"])) and float(s["acc_lat_g"]) >= LEAN_G:
		st["lean_roll"] = s["roll"]
		st["lean_trailer_roll"] = s["trailer_roll"] if bool(s["coupled"]) else NAN
	var up := int(s["wheels_up"])
	st["max_wheels_up"] = maxi(int(st["max_wheels_up"]), up)
	if up > 0:
		st["wheels_up_ticks"] = int(st["wheels_up_ticks"]) + 1
		# The lateral g at the FIRST lift is the rollover threshold; the peak is read later, mid-roll.
		if float(st["lift_g"]) < 0.0:
			st["lift_g"] = s["acc_lat_g"]
	var trailer_up := int(s["trailer_wheels_up"])
	st["max_trailer_wheels_up"] = maxi(int(st["max_trailer_wheels_up"]), trailer_up)
	if trailer_up > 0 and float(st["trailer_lift_g"]) < 0.0:
		st["trailer_lift_g"] = s["trailer_lat_g"]
	# The tractor's own g at the first lift on either body: what its roll stability reads
	# (`GroundDriveSpec.esc_roll_lift_g`).
	if (up > 0 or trailer_up > 0) and float(st["rig_lift_g"]) < 0.0:
		st["rig_lift_g"] = s["acc_lat_g"]
		st["lift_at"] = {"surge": s["surge"], "coupled_kg": s["coupled_kg"],
				"roll_app": s["roll_app"], "roll_lift_g": s["roll_lift_g"]}
	st["min_surge"] = minf(st["min_surge"], s["surge"])
	st["max_coupled_kg"] = maxf(st["max_coupled_kg"], s["coupled_kg"])
	st["max_roll_app"] = maxf(st["max_roll_app"], s["roll_app"])
	if absf(float(s["roll"])) >= TIP_ROLL_DEG:
		st["rolled_tractor"] = true
	if bool(s["coupled"]):
		st["max_trailer_roll"] = maxf(st["max_trailer_roll"], s["trailer_roll"])
		st["min_trailer_roll"] = minf(st["min_trailer_roll"], s["trailer_roll"])
		st["max_joint_roll"] = maxf(st["max_joint_roll"], absf(float(s["joint_roll"])))
		if absf(float(s["trailer_roll"])) >= TIP_ROLL_DEG:
			st["rolled_trailer"] = true


func _to_phase(next: int) -> void:
	_phase = next
	_pt = 0.0
	_sub = 0
	print("  phase %s at t=%.3f" % [PH_NAMES[next], _t])


## A requested id can survive until the spawn countdown, and a fresh coupling can
## still be refused during the fit check. Inspect the body after each settle window.
func _rig_error(hitch: TowHost) -> String:
	if hitch == null:
		return "missing fifth wheel"
	var want := _trailer_want if _trailer_requested else TrailerCatalog.first()
	if not hitch.is_coupled():
		return "" if want == TrailerCatalog.BOBTAIL else "expected %s, found bobtail" % want
	var actual := hitch.trailer.scene_file_path
	if want != TrailerCatalog.BOBTAIL and actual == want:
		return ""
	return "expected %s, found %s" % ["bobtail" if want == TrailerCatalog.BOBTAIL else want,
			actual if actual != "" else "unidentified trailer"]


func _rig_ready() -> bool:
	var error := _rig_error(_car._fifth_wheel)
	if error == "":
		return true
	printerr("%s %s: %s, aborting measurement" % [_variant, PH_NAMES[_phase], error])
	_phase = Ph.DONE
	get_tree().quit(1)
	return false


func _advance(s: Dictionary) -> void:
	match _phase:
		Ph.P1:
			var settle_s := STEADY_SETTLE_S if _steady else SETTLE_S
			if _steady and not _trailer_pending and _ticks >= TowHost.SPAWN_COUPLE_TICKS \
					and _pt >= settle_s - REST_S:
				_steady_kg["rest_axle"].append(s["rear_axle_kg"])
				_steady_kg["rest_trailer"].append(s["trailer_axle_kg"])
				_rest_speed.append(s["speed"])
			# The countdown has run, so the swap sticks; restart the settle so the run always
			# reports a static pose the trailer it is measuring actually made.
			if _trailer_pending and _ticks >= TowHost.SPAWN_COUPLE_TICKS:
				_trailer_pending = false
				_car.set_attachment(_trailer_want)
				_pt = 0.0
				return
			if _ticks >= TowHost.SPAWN_COUPLE_TICKS and _pt >= settle_s:
				if not _rig_ready():
					return
				_to_phase(Ph.P2)
				if _steady:
					_ramp_i = 0.0
					print("    holding %.1f km/h straight" % (_tip_speed * 3.6))
				else:
					MeasureRig.drive(100.0, 0.0)
		Ph.P2 when _steady:
			_hold_speed(float(s["speed"]), 0.0)
			if _sub == 0 and absf(float(s["speed"]) - _tip_speed) < STEADY_BAND:
				_sub = 1
				_pt = 0.0
				print("    at speed t=%.3f, sampling %.0f s" % [_t, STEADY_S])
			elif _sub == 1:
				_steady_kg["hold_axle"].append(s["rear_axle_kg"])
				_steady_kg["hold_trailer"].append(s["trailer_axle_kg"])
				if _pt >= STEADY_S:
					MeasureRig.drive(0.0, 0.0)
					_phase = Ph.DONE
					_write_csv()
					_print_steady()
					get_tree().quit(1 if not _rest_ok() and _strict else 0)
			elif _pt >= TIP_SPINUP_TIMEOUT_S * 3.0:
				printerr("steady: never reached %.1f km/h" % (_tip_speed * 3.6))
				get_tree().quit(1)
		Ph.P2:
			if _pt >= THROTTLE_S:
				_to_phase(Ph.P3)
				MeasureRig.drive(0.0, 100.0)
		Ph.P3:
			if _sub == 0:
				if absf(s["speed"]) < STOP_SPEED or _pt >= STOP_TIMEOUT_S:
					_sub = 1
					_pt = 0.0
					print("    stopped at t=%.3f (speed %.4f), holding the brake %.0f s"
							% [_t, s["speed"], STOP_HOLD_S])
			elif _pt >= STOP_HOLD_S:
				_to_phase(Ph.P4)
				MeasureRig.drive(0.0, 0.0)
				_car.set_attachment(TrailerCatalog.BOBTAIL)
				print("    requested bobtail at t=%.3f" % _t)
		Ph.P4:
			if _sub == 0:
				_sub = 1
				# The run's own trailer, or P5-P7 measure the box whatever `trailer=` asked for.
				var again := _trailer_want if _trailer_requested else TrailerCatalog.first()
				_car.set_attachment(again)
				if TrailerCatalog.is_coupled(again):
					print("    requested recoupling at t=%.3f, trailer_air=%.3f"
							% [_t, _car._trailer_air])
				else:
					print("    bobtail run: nothing to re-couple at t=%.3f" % _t)
				_pt = 0.0
			elif _pt >= RECOUPLE_S:
				if not _rig_ready():
					return
				_to_phase(Ph.P5)
				MeasureRig.drive(0.0, 100.0)
		Ph.P5:
			if _sub == 0 and _pt >= CHARGE_BRAKE_S:
				_sub = 1
				_pt = 0.0
				MeasureRig.drive(0.0, 0.0)
				print("    brake released at t=%.3f (air %.3f / %.3f, trailer_air %.3f)"
						% [_t, s["air1"], s["air2"], _car._trailer_air])
			elif _sub == 1 and _pt >= CHARGE_RELEASE_S:
				_to_phase(Ph.P6)
				MeasureRig.drive(100.0, 0.0)
		Ph.P6:
			if _pt >= THROTTLE_S:
				# Re-laid at the origin, where the launch began. The respawn is the only correct way
				# to move a jointed rig: it re-lays the trailer at its coupled pose and resets both
				# sets of wheels.
				_car.spawn_transform = Transform3D(Basis.IDENTITY,
						Vector3(0.0, _car.rest_ride_height(), 0.0))
				_car.respawn()
				_prev_speed = 0.0  # or the teleport reads as an acceleration spike in P7
				_to_phase(Ph.P7)
				MeasureRig.drive(100.0, 0.0)
				print("    moved back to the origin, accelerating to %.1f km/h"
						% (_tip_speed * 3.6))
		Ph.P7:
			if _sub == 0:
				if absf(s["speed"]) >= _tip_speed or _pt >= TIP_SPINUP_TIMEOUT_S:
					_sub = 1
					_pt = 0.0
					# P7's figures are the turn's: the respawn tick reads every wheel off the ground,
					# which would stand as the first lift at 0 g.
					_stats[Ph.P7] = _new_stats()
					_stats[Ph.P7]["entry_speed"] = s["speed"]
					_watch.begin()
					if _ramp:
						_ramp_i = 0.0
						print("    winding to full lock over %.0f s at t=%.3f, holding %.2f m/s"
								% [RAMP_S, _t, _tip_speed])
					else:
						# Throttle released with the step, so what follows is a lateral manoeuvre
						# and not a launch.
						MeasureRig.drive(0.0, 0.0, 100.0)
						print("    step to full lock at t=%.3f (entry %.2f m/s, %.1f km/h)"
								% [_t, s["speed"], float(s["speed"]) * 3.6])
			else:
				var hold_s := RAMP_S if _ramp else TIP_HOLD_S
				if _pt >= hold_s or absf(float(s["roll"])) >= TIP_ROLL_DEG \
						or (bool(s["coupled"]) and absf(float(s["trailer_roll"])) >= TIP_ROLL_DEG):
					if absf(float(s["roll"])) >= TIP_ROLL_DEG:
						_ended_by = "tractor passed %.0f deg" % TIP_ROLL_DEG
					elif _pt < hold_s:
						_ended_by = "trailer passed %.0f deg (tractor at %.0f)" \
								% [TIP_ROLL_DEG, absf(float(s["roll"]))]
					else:
						_ended_by = "%.0f s %s ran out" % [hold_s, "ramp" if _ramp else "hold"]
					MeasureRig.drive(0.0, 0.0)
					_finish()
				elif _ramp:
					_ramp_step(float(s["speed"]))


## One tick of the P7 ramp: the lock a straight line in time, the pedals a PI loop on the entry
## speed. One pedal at a time, so the router's brake-over-throttle latch never enters.
func _ramp_step(speed: float) -> void:
	_hold_speed(speed, clampf(_pt / RAMP_S, 0.0, 1.0) * 100.0)


## The PI speed hold on `_tip_speed` (P7's ramp, `steady`), the wheel at `steer_pct`.
func _hold_speed(speed: float, steer_pct: float) -> void:
	var err := _tip_speed - speed
	_ramp_i = clampf(_ramp_i + err * get_physics_process_delta_time(), -RAMP_I_MAX, RAMP_I_MAX)
	var u := RAMP_KP * err + RAMP_KI * _ramp_i
	MeasureRig.drive(clampf(u, 0.0, 1.0) * 100.0, clampf(-u, 0.0, 1.0) * 100.0, steer_pct)


## `steady`'s report: per signal at rest and in the hold, the mean, the peak-to-peak spread, the
## standard deviation, the mean and largest change per tick, how often the whole-kg number the bar
## prints changes, how often the trace crosses its mean (twice the oscillation rate), and the
## peak-to-peak left after a first-order lag of each STEADY_TAUS.
func _print_steady() -> void:
	var dt := get_physics_process_delta_time()
	print("\n===== STEADY: %s, %s, %.1f km/h, %.0f Hz physics =====" % [_variant,
			_csv_suffix.trim_prefix("_") if _csv_suffix != "" else "default trailer",
			_tip_speed * 3.6, 1.0 / dt])
	for key: String in ["rest_axle", "rest_trailer", "hold_axle", "hold_trailer"]:
		var xs: Array = _steady_kg[key]
		if xs.is_empty():
			print("  %-12s no samples" % key)
			continue
		var n := float(xs.size())
		var mean := 0.0
		for x: float in xs:
			mean += x
		mean /= n
		var lo := INF
		var hi := -INF
		var sq := 0.0
		var dsum := 0.0
		var dmax := 0.0
		var number_changes := 0
		var crossings := 0
		for i in xs.size():
			var x: float = xs[i]
			lo = minf(lo, x)
			hi = maxf(hi, x)
			sq += (x - mean) * (x - mean)
			if i > 0:
				var prev: float = xs[i - 1]
				dsum += absf(x - prev)
				dmax = maxf(dmax, absf(x - prev))
				if roundi(x) != roundi(prev):
					number_changes += 1
				if signf(x - mean) != signf(prev - mean):
					crossings += 1
		var lagged := PackedStringArray()
		for tau: float in STEADY_TAUS:
			var a := dt / (tau + dt)
			var y: float = xs[0]
			var ylo := INF
			var yhi := -INF
			for i in xs.size():
				y += a * (float(xs[i]) - y)
				# The lag's own settling from xs[0] is not ripple: read it after 3 tau.
				if i * dt >= 3.0 * tau:
					ylo = minf(ylo, y)
					yhi = maxf(yhi, y)
			lagged.append(("%.2fs %.0f" % [tau, yhi - ylo]) if yhi >= ylo else ("%.2fs -" % tau))
		print(("  %-12s mean %.0f kg, p-p %.0f kg, sd %.1f kg, |d|/tick mean %.1f max %.0f kg,"
				+ " number changes %.0f %% of ticks, mean crossings %.1f /s; p-p after a lag: %s")
				% [key, mean, hi - lo, sqrt(sq / n), dsum / maxf(n - 1.0, 1.0), dmax,
				100.0 * number_changes / maxf(n - 1.0, 1.0), crossings / (n * dt),
				", ".join(lagged)])


## `steady`'s rest gate (REST_FLIPS_S, REST_STEP_KG), printed as the `rest reading:` line. A run
## that sampled no rest reading fails it.
func _rest_ok() -> bool:
	var flips := 0
	for i in range(1, _rest_speed.size()):
		if _rest_speed[i] * _rest_speed[i - 1] < 0.0:
			flips += 1
	var flips_s := flips / maxf(_rest_speed.size() * get_physics_process_delta_time(), 1e-9)
	var step := 0.0
	for key: String in ["rest_axle", "rest_trailer"]:
		var xs: Array = _steady_kg[key]
		var sum := 0.0
		for i in range(1, xs.size()):
			sum += absf(float(xs[i]) - float(xs[i - 1]))
		step = maxf(step, sum / maxf(xs.size() - 1.0, 1.0))
	var ok := not _rest_speed.is_empty() and flips_s <= REST_FLIPS_S and step <= REST_STEP_KG
	print(("rest reading: speed sign changes %.1f /s against %.0f, axle-load step %.2f kg a tick"
			+ " against %.2f, over %d ticks: %s") % [flips_s, REST_FLIPS_S, step, REST_STEP_KG,
			_rest_speed.size(), "PASS" if ok else "FAIL"])
	return ok


func _finish() -> void:
	_phase = Ph.DONE
	_write_csv()
	_print_summary()
	var ok := true
	for i: int in [Ph.P2, Ph.P6]:
		var floor_n: float = _stats[i]["min_front_susp"]
		var phase_ok := floor_n >= STEER_FLOOR_N
		ok = ok and phase_ok
		print("%ssteer-wheel floor: %s launch min %.0f N against %.0f N: %s%s"
				% ["\n" if i == Ph.P2 else "", PH_NAMES[i].substr(0, 2), floor_n, STEER_FLOOR_N,
				"PASS" if phase_ok else "FAIL",
				"" if phase_ok else " (a steer wheel goes light: wheelbase or COM, docs/truck.md)"])
	if not _doc_done.is_empty():
		_record_doc_run()
		if not _doc_runs.is_empty():
			_next_doc_run()
			return
		DocRegion.write("trailer_roll_p7", _trailer_roll_table())
	get_tree().quit(1 if _strict and not ok else 0)


## The P7 run just finished, kept on its doc=trailer_roll configuration and printed.
func _record_doc_run() -> void:
	var r: Dictionary = _doc_done[_doc_done.size() - 1]
	var st: Dictionary = _stats[Ph.P7]
	r["entry_kmh"] = float(st["entry_speed"]) * 3.6
	r["peak_g"] = st["peak_lat_g"]
	r["tractor_rolled"] = st["rolled_tractor"]
	r.merge(MeasureRig.trailer_summary(_watch, get_physics_process_delta_time()), true)
	print("doc=trailer_roll: %s" % _p7_cell(r))


## A P7 cell (`MeasureRig.trailer_cell`): the trailer's first lift on its own sensor and when it
## passes TIP_ROLL_DEG after the steer begins, else `holds` with the peak `v r` g; the time VDC reads
## active; chatter on the trailer's own application / the tractor's roll stability.
static func _p7_cell(r: Dictionary) -> String:
	return MeasureRig.trailer_cell(r, bool(r["tractor_rolled"]),
			"holds, peak %.2f g" % float(r["peak_g"]))


## The `trailer_roll_p7` region: a row per `MeasureRig.TRAILER_ROLL_CONFIGS` entry, the step as its
## cell.
func _trailer_roll_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_semi_launch -- semi doc=trailer_roll`): the laden box"
			+ " rig's P7 at %.0f km/h, a full-lock step (pedal lifted); cells as the corner's above,"
			+ " `holds` with the peak `v r` g, the time from the steer.") % [DocRegion.measured(),
			TIP_SPEED_MS * 3.6])
	lines.append_array(["", "| Tractor ESC | Trailer's own | Full-lock step |", "| --- | --- | --- |"])
	for cfg: Array in MeasureRig.TRAILER_ROLL_CONFIGS:
		var cells: Array[String] = []
		for r in _doc_done:
			if r["esc_off"] == cfg[0] and r["trsp_off"] == cfg[1]:
				cells.append(_p7_cell(r))
		lines.append("| %s | %s | %s |" % ["off" if cfg[0] else "on", "off" if cfg[1] else "on",
				" | ".join(cells)])
	return lines


func _write_csv() -> void:
	var path := "%s%s%s.csv" % [REPORT_DIR, _variant, _csv_suffix]
	if not MeasureRig.write_report(path, "\n".join(_rows)):
		return
	print("\nCSV: %s (%d rows)" % [ProjectSettings.globalize_path(path), _rows.size() - 1])


func _f(v: float) -> String:
	return "n/a" if not is_finite(v) else "%.3f" % v


func _print_summary() -> void:
	var gd: GroundDriveSpec = _car.spec.ground_drive
	# The rear bottoming line is against the REAR axle's own rate — it may differ from the front's.
	var spring_max := gd.rear_spring_rate() * gd.rest_length
	print("\n===== SUMMARY: %s =====" % _variant)
	print("spec: mass %.0f kg, com %s, wheelbase %.2f m, rest_length %.3f m,"
			% [_car.spec.mass, _car.spec.center_of_mass, MeasureRig.wheelbase_of(_car.spec),
			gd.rest_length]
			+ " spring_rate %.0f N/m (front), %.0f N/m (rear)" % [gd.spring_rate, gd.rear_spring_rate()])
	print("       rear dampers: bump %.0f, rebound %.0f N*s/m"
			% [gd.rear_damper_bump(), gd.rear_damper_rebound()])
	print("       spring_rate_rear*rest_length = %.0f N/wheel, max_suspension_force = %.0f N"
			% [spring_max, gd.max_suspension_force])
	print("       joint pitch limit = %.1f deg (FifthWheel.PITCH_LIMIT_DEG),"
			% FifthWheel.PITCH_LIMIT_DEG
			+ " roll limit = %.1f deg (FifthWheel.ROLL_LIMIT_DEG)" % FifthWheel.ROLL_LIMIT_DEG)

	print("\n-- P5 static pose (standstill, %s, brakes applied) --"
			% ("coupled" if _static.get("coupled", false) else "bobtail"))
	if _static.is_empty():
		print("   not captured")
	else:
		print("   tractor pitch      : %.3f deg   (+ = nose up)" % _static["pitch"])
		print("   trailer pitch      : %.3f deg" % _static["trailer_pitch"])
		print("   joint pitch        : %.3f deg  of the %.1f deg stop"
				% [_static["joint_pitch"], FifthWheel.PITCH_LIMIT_DEG])
		print("   rear comp frac     : RL %.4f  RR %.4f" % [_static["compRL"], _static["compRR"]])
		print("   front comp frac    : FL %.4f  FR %.4f" % [_static["compFL"], _static["compFR"]])
		print("   rear susp force    : RL %.0f N  RR %.0f N" % [_static["suspRL"], _static["suspRR"]])
		print("   front susp force   : FL %.0f N  FR %.0f N" % [_static["suspFL"], _static["suspFR"]])
		print("   rear axle load     : %.0f kg   trailer bogie %.0f kg"
				% [_static["rear_axle_kg"], _static["bogie_kg"]])
		print("   kingpin over road  : %.4f m (chassis * FifthWheel.KINGPIN_LOCAL)"
				% _static["kingpin_y"])
		print("   fifth-wheel marker : %s (TowHost.marker_local)" % _car._fifth_wheel.marker_local())
	for i in Ph.DONE:
		_print_phase(i, spring_max, gd.max_suspension_force)


func _print_phase(i: int, spring_max: float, susp_cap: float) -> void:
	var st: Dictionary = _stats[i]
	if int(st["ticks"]) == 0:
		return
	print("\n-- %s  (t %.3f .. %.3f, %d ticks) --" % [PH_NAMES[i], st["t0"], st["t1"], st["ticks"]])
	if i == Ph.P7:
		# `speed` is the velocity's component along the NOSE, so in a hard turn it moves as the
		# body yaws and not only as the rig accelerates. The longitudinal lines below are launch
		# instruments and say nothing here; roll, lateral and wheels-up are what this phase is.
		print("   (cornering: the speed/accel lines below are longitudinal, not meaningful here)")
	print("   rear comp frac max : %.4f   ticks >= 0.99: %d"
			% [st["max_rear_comp"], st["bottom_ticks"]])
	print("   rear susp force max: %.0f N  (%.1f%% of spring_rate*rest_length %.0f N,"
			% [st["max_rear_susp"], 100.0 * float(st["max_rear_susp"]) / spring_max, spring_max]
			+ " %.1f%% of max_suspension_force %.0f N)"
			% [100.0 * float(st["max_rear_susp"]) / susp_cap, susp_cap])
	print("   front susp force min: %.0f N   ticks with a front wheel out of contact: %d"
			% [st["min_front_susp"], st["front_air_ticks"]])
	print("   tractor pitch      : %s .. %s deg" % [_f(st["min_pitch"]), _f(st["max_pitch"])])
	print("   joint pitch        : %s .. %s deg  (limit +-%.1f)"
			% [_f(st["min_joint"]), _f(st["max_joint"]), FifthWheel.PITCH_LIMIT_DEG])
	print("   chassis contacts   : %d ticks, peak %d, window t=%s..%s"
			% [st["contact_ticks"], st["contact_peak"],
			_f(st["contact_t0"]), _f(st["contact_t1"])])
	print("   gate (spring brakes): %d ticks true; with air min >= 3 bar: %d (must be 0);"
			% [st["gate_ticks"], st["gate_above3_ticks"]]
			+ " both rear omega == 0 while speed > 0.5: %d" % st["pinned_rolling_ticks"])
	print("   air min            : primary %.3f bar, secondary %.3f bar"
			% [st["min_air1"], st["min_air2"]])
	print("   peak fwd accel     : %s m/s^2   max speed %.3f m/s (%.1f km/h)"
			% [_f(st["peak_accel"]), st["max_speed"], float(st["max_speed"]) * 3.6])
	print("   0-2 m/s / 0-5 m/s  : %s s / %s s"
			% [_f(st["t_2ms"]) if float(st["t_2ms"]) >= 0.0 else "not reached",
			_f(st["t_5ms"]) if float(st["t_5ms"]) >= 0.0 else "not reached"])
	print("   rear axle load     : %.0f .. %.0f kg" % [st["min_rear_axle_kg"], st["max_rear_axle_kg"]])
	print("   tractor roll       : %s .. %s deg   trailer roll %s .. %s deg"
			% [_f(st["min_roll"]), _f(st["max_roll"]),
			_f(st["min_trailer_roll"]), _f(st["max_trailer_roll"])])
	print("   joint roll max     : %.3f deg  (limit +-%.1f)"
			% [st["max_joint_roll"], FifthWheel.ROLL_LIMIT_DEG])
	print("   peak lateral       : %.3f g   wheels off the ground: peak %d, %d ticks"
			% [st["peak_lat_g"], st["max_wheels_up"], st["wheels_up_ticks"]])
	if float(st["entry_speed"]) >= 0.0:
		print("   %s entry speed   : %.2f m/s (%.1f km/h)"
				% ["ramp" if _ramp else "step", st["entry_speed"], float(st["entry_speed"]) * 3.6])
	if i == Ph.P7:
		# The threshold is the lateral g at the first lift, each body's own measured sideways
		# acceleration; the v * yaw-rate peak above is read later, often mid-roll.
		print("   first wheel lift   : tractor %s, trailer %s (trailer wheels up: peak %d)"
				% [_g_label(st["lift_g"]), _g_label(st["trailer_lift_g"]),
				st["max_trailer_wheels_up"]])
		print("   rig's first lift   : %s on the tractor's sensor" % _g_label(st["rig_lift_g"]))
		var at: Dictionary = st["lift_at"]
		if not at.is_empty():
			print("   ...at that lift    : surge %.3f m, kingpin load %.0f kg, roll app %.3f,"
					% [at["surge"], at["coupled_kg"], at["roll_app"]]
					+ " live threshold %.3f g" % at["roll_lift_g"])
		print("   surge / roll stab. : most forward %.3f m, kingpin load peak %.0f kg,"
				% [st["min_surge"], st["max_coupled_kg"]]
				+ " roll app peak %.3f%s" % [st["max_roll_app"], " (surge pinned)" if _pin != null else ""])
		print("   lean at %.1f g     : tractor %s deg, trailer %s deg" % [LEAN_G,
				_f(absf(float(st["lean_roll"]))), _f(absf(float(st["lean_trailer_roll"])))])
		print("   run ended          : %s" % _ended_by)
	print("   OVERTURNED (>= %.0f deg): tractor %s, trailer %s"
			% [TIP_ROLL_DEG, "YES" if st["rolled_tractor"] else "no",
			"YES" if st["rolled_trailer"] else "no"])


func _g_label(g: float) -> String:
	return "never" if g < 0.0 else "at %.3f g" % g
