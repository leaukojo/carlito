extends GdUnitTestSuite
## Telemetry derivations, free fall through the physics tick and bridge field mapping.

const T := preload("res://src/vehicles/base/vehicle_telemetry.gd")
const TractorT := preload("res://src/vehicles/tractor/tractor_telemetry.gd")
const TruckT := preload("res://src/vehicles/truck/truck_telemetry.gd")
const BoatT := preload("res://src/vehicles/boat/boat_telemetry.gd")
const DroneT := preload("res://src/vehicles/drone/drone_telemetry.gd")
const PlaneT := preload("res://src/vehicles/plane/plane_telemetry.gd")
const TrainT := preload("res://src/vehicles/train/train_telemetry.gd")
const ContractScript := preload("res://src/bridge/contract.gd")
const W := preload("res://src/levels/base/wind_field.gd")
const VehicleSpecScript := preload("res://src/vehicles/base/vehicle_spec.gd")


# --- GPS mapping (world XZ -> lat/lon around Paris 48.8566, 2.3522) ---

func test_gps_lat_maps_north_to_higher_latitude() -> void:
	assert_float(T.gps_lat(0.0)).is_equal_approx(T.GPS_ORIGIN_LAT, 1e-9)
	# -Z is north: one degree of latitude north is METERS_PER_DEG_LAT metres of -Z.
	assert_float(T.gps_lat(-T.METERS_PER_DEG_LAT)).is_equal_approx(49.8566, 1e-6)
	assert_float(T.gps_lat(T.METERS_PER_DEG_LAT)).is_equal_approx(47.8566, 1e-6)


func test_gps_lon_shrinks_with_origin_latitude() -> void:
	assert_float(T.gps_lon(0.0)).is_equal_approx(T.GPS_ORIGIN_LON, 1e-9)
	# 1 deg of longitude at 48.8566 deg on WGS84: 73381.6 m, from the formula and the a, b given in
	# en.wikipedia.org/wiki/Longitude § Length of a degree of longitude (it reproduces that page's
	# table: 78.847 km at 45 deg, 55.800 km at 60 deg). The model is a sphere, 0.19 % short of it,
	# so the band is 0.005 deg: wide for that, far inside a sin-for-cos (14 %) or a missing cos.
	var m_per_deg_lon := 73381.6
	assert_float(T.gps_lon(m_per_deg_lon)).is_equal_approx(3.3522, 0.005)
	assert_float(T.gps_lon(-m_per_deg_lon)).is_equal_approx(1.3522, 0.005)


# --- heading (0 = north/-Z, 90 = east/+X) ---

func test_heading_cardinals() -> void:
	assert_float(T.heading_from_forward(Vector3(0, 0, -1))).is_equal_approx(0.0, 1e-4)
	assert_float(T.heading_from_forward(Vector3(1, 0, 0))).is_equal_approx(90.0, 1e-4)
	assert_float(T.heading_from_forward(Vector3(0, 0, 1))).is_equal_approx(180.0, 1e-4)
	assert_float(T.heading_from_forward(Vector3(-1, 0, 0))).is_equal_approx(270.0, 1e-4)


func test_heading_between_the_cardinals_and_across_the_north_wrap() -> void:
	assert_float(T.heading_from_forward(Vector3(1, 0, -1))).is_equal_approx(45.0, 1e-4)
	assert_float(T.heading_from_forward(Vector3(-1, 0, 1))).is_equal_approx(225.0, 1e-4)
	# A hair west of north is just under 360, never a negative angle.
	var west_of_north := T.heading_from_forward(Vector3(-0.001, 0, -1))
	assert_float(west_of_north).is_equal_approx(360.0 - rad_to_deg(atan(0.001)), 1e-4)
	assert_float(west_of_north).is_less(360.0)


# --- true wind (contract 'twd' / 'tws', every family that publishes them) ---

func test_true_wind_names_the_bearing_the_wind_comes_from() -> void:
	# A wind blowing TOWARD north comes FROM the south.
	var north := T.true_wind(W.base_vector(0.0, 4.0))
	assert_float(north.x).is_equal_approx(4.0, 1e-5)
	assert_float(north.y).is_equal_approx(180.0, 1e-3)
	# Level 6's field: 200 deg TOWARD at 5 m/s, so it comes FROM 020.
	var tw := T.true_wind(W.base_vector(200.0, 5.0))
	assert_float(tw.x).is_equal_approx(5.0, 1e-5)
	assert_float(tw.y).is_equal_approx(20.0, 1e-4)
	# The inversion holds all the way round, including across the 0/360 wrap.
	for deg: float in [0.0, 90.0, 179.0, 181.0, 270.0, 359.0]:
		var t2 := T.true_wind(W.base_vector(deg, 3.0))
		assert_float(t2.y) \
			.override_failure_message("toward %f did not inverse-map" % deg) \
			.is_equal_approx(fposmod(deg + 180.0, 360.0), 1e-3)


func test_true_wind_ignores_the_vertical_and_reads_zero_in_a_calm() -> void:
	assert_float(T.true_wind(Vector3(3.0, 9.0, -4.0)).x).is_equal_approx(5.0, 1e-5)
	for still: Vector3 in [Vector3.ZERO, Vector3(0.0, 6.0, 0.0)]:
		var tw := T.true_wind(still)
		assert_float(tw.x).is_equal(0.0)
		assert_float(tw.y).is_equal(0.0)


# --- odometer ---

func test_odo_accumulates_absolute_distance_in_km() -> void:
	assert_float(T.odo_step(0.0, 10.0, 0.1)).is_equal_approx(0.001, 1e-9)
	# Reversing still adds distance.
	assert_float(T.odo_step(5.0, -20.0, 0.5)).is_equal_approx(5.01, 1e-9)
	assert_float(T.odo_step(1.0, 0.0, 0.5)).is_equal(1.0)


# --- body-frame acceleration ---

func test_body_accel_projects_onto_forward_right_and_up() -> void:
	var fwd := Vector3(0, 0, -1)
	var right := Vector3(1, 0, 0)
	var up := Vector3(0, 1, 0)
	# Gained 10 m/s forward over 0.1 s -> +100 m/s^2 longitudinal, 0 lateral, 0 vertical.
	var a := T.body_accel(Vector3(0, 0, -10), Vector3.ZERO, 0.1, fwd, right, up)
	assert_float(a.x).is_equal_approx(100.0, 1e-4)
	assert_float(a.y).is_equal_approx(0.0, 1e-4)
	assert_float(a.z).is_equal_approx(0.0, 1e-4)
	# Gained 5 m/s to the right over 0.5 s -> +10 m/s^2 lateral.
	var b := T.body_accel(Vector3(5, 0, 0), Vector3.ZERO, 0.5, fwd, right, up)
	assert_float(b.x).is_equal_approx(0.0, 1e-4)
	assert_float(b.y).is_equal_approx(10.0, 1e-4)
	# Gained 2 m/s upward over 0.25 s -> +8 m/s^2 on the third axis (the drone's acc_vert).
	var c := T.body_accel(Vector3(0, 2, 0), Vector3.ZERO, 0.25, fwd, right, up)
	assert_float(c.z).is_equal_approx(8.0, 1e-4)
	assert_float(c.x).is_equal_approx(0.0, 1e-4)
	# Zero/negative delta is guarded.
	assert_vector(T.body_accel(Vector3(9, 9, 9), Vector3.ZERO, 0.0, fwd, right, up)) \
		.is_equal(Vector3.ZERO)


## A constant velocity gives zero on all axes.
func test_body_accel_is_zero_at_constant_velocity() -> void:
	var v := Vector3(3, -7, 2)
	assert_vector(T.body_accel(v, v, 1.0 / 60.0, Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3.UP)) \
		.is_equal_approx(Vector3.ZERO, Vector3.ONE * 1e-6)


## With no wheels or aero forces, gravity alone changes the velocity. Roll 30 degrees
## right so the fall projects onto both the right and up axes.
func test_free_fall_acceleration_in_body_axes() -> void:
	var body: BaseVehicle = auto_free(BaseVehicle.new())
	body.spec = VehicleSpecScript.new()
	body.display_only = true
	body.rotation.z = -PI / 6.0
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	body.add_child(shape)
	add_child(body)
	# Enter the physics loop, integrate and let the body publish the velocity change.
	for i in 3:
		await get_tree().physics_frame
	var g := float(ProjectSettings.get_setting("physics/3d/default_gravity"))
	var wire := body.telemetry.to_bridge_dict()
	assert_float(wire["accLong"]).is_equal_approx(0.0, 1e-4)
	assert_float(wire["accLat"]).is_equal_approx(0.5 * g, 1e-4)
	assert_float(wire["acc_vert"]).is_equal_approx(-cos(PI / 6.0) * g, 1e-4)


# --- impact gate ---

func test_impact_gate_thresholds() -> void:
	assert_float(T.impact_gate(30.0, 25.0)).is_equal(30.0)
	assert_float(T.impact_gate(25.0, 25.0)).is_equal(25.0)
	assert_float(T.impact_gate(10.0, 25.0)).is_equal(0.0)


# --- fuel model ---

## A flat 100 N·m engine from 1000 to 5000 rpm whose motoring is 10 N·m throughout: every figure
## below is arithmetic on it, never a tuned body's.
func _flat_engine(kind: VehicleTelemetry.Fuel) -> VehicleSpec:
	var spec: VehicleSpec = VehicleSpecScript.new()
	spec.torque_curve = PackedVector2Array([Vector2(1000, 100), Vector2(5000, 100)])
	spec.idle_rpm = 1000.0
	spec.redline_rpm = 5000.0
	spec.engine_friction_frac = 0.1
	spec.engine_brake_frac = 0.1
	spec.fuel_type = kind
	return spec


func test_fuel_rate_is_zero_at_zero_fuel_and_with_the_key_off() -> void:
	var spec := _flat_engine(T.Fuel.PETROL)
	assert_float(T.fuel_rate_lph(spec, 3000.0, 0.0, true)).is_equal(0.0)  # a cut burns nothing
	assert_float(T.fuel_rate_lph(spec, 3000.0, 1.0, false)).is_equal(0.0)


func test_fuel_rate_rises_with_fuel() -> void:
	var spec := _flat_engine(T.Fuel.DIESEL)
	var last := 0.0
	for i in range(1, 11):
		var burn := T.fuel_rate_lph(spec, 2000.0, i / 10.0, true)
		assert_float(burn).is_greater(last)
		last = burn


## At the fuel that nets the engine's torque to zero (idle with nothing to drive) the burn is the
## friction's power over the indicated efficiency: 10 N·m at 1000 rpm is 1047.2 W, over petrol's
## 0.41 x 41.05 MJ/kg at 0.757 kg/L, 0.2959 L/h.
func test_idle_burn_is_friction_power_over_the_indicated_efficiency() -> void:
	var spec := _flat_engine(T.Fuel.PETROL)
	var f := Drivetrain.drag_fuel(spec, 1000.0)
	assert_float(Drivetrain.crank_torque(spec, 1000.0, f)).is_equal_approx(0.0, 1e-4)
	var friction_w := 10.0 * 1000.0 / Drivetrain.RADS_TO_RPM
	var expect := friction_w / (T.FUEL_INDICATED_EFFICIENCY[T.Fuel.PETROL]
			* T.FUEL_HEATING_MJ_KG[T.Fuel.PETROL] * 1e6) / T.FUEL_DENSITY_KG_L[T.Fuel.PETROL] * 3600.0
	assert_float(T.fuel_rate_lph(spec, 1000.0, f, true)).is_equal_approx(expect, 1e-4)
	assert_float(T.fuel_rate_lph(spec, 1000.0, f, true)).is_equal_approx(0.2959, 1e-3)


## Full fuel at 3000 rpm adds 110 N·m over the motoring law: 34.56 kW, over diesel's 0.45 x
## 42.7 MJ/kg at 0.84 kg/L, 7.708 L/h. A check of the arithmetic, not of the sourced figures.
func test_full_fuel_burn_reads_the_computed_figure() -> void:
	assert_float(T.fuel_rate_lph(_flat_engine(T.Fuel.DIESEL), 3000.0, 1.0, true)) 		.is_equal_approx(7.708, 2e-3)


## The tank is a game scale: the rated burn empties it in FUEL_TANK_FULL_LOAD_S.
func test_the_tank_lasts_its_full_load_time_at_the_rated_burn() -> void:
	var spec := _flat_engine(T.Fuel.PETROL)
	var tank := T.tank_litres(spec)
	assert_float(tank).is_greater(0.0)
	var rated := T.rated_fuel_rate_lph(spec)
	assert_float(T.fuel_drain(100.0, rated, tank, T.FUEL_TANK_FULL_LOAD_S * 0.5)) 		.is_equal_approx(50.0, 1e-3)
	assert_float(T.fuel_drain(1.0, rated, tank, T.FUEL_TANK_FULL_LOAD_S)).is_equal(0.0)
	assert_float(T.fuel_drain(40.0, 0.0, tank, 10.0)).is_equal(40.0)


# --- coolant model ---

func test_coolant_target_warms_with_load() -> void:
	assert_float(T.coolant_target(false, 1.0)).is_equal(T.COOLANT_AMBIENT)
	assert_float(T.coolant_target(true, 0.0)).is_equal(T.COOLANT_OPERATING)
	assert_float(T.coolant_target(true, 1.0)).is_equal(T.COOLANT_HOT)


func test_coolant_step_chases_target_without_overshoot() -> void:
	assert_float(T.coolant_step(20.0, 90.0, 2.0, 1.0)).is_equal_approx(22.0, 1e-6)
	# move_toward never passes the target.
	assert_float(T.coolant_step(89.5, 90.0, 2.0, 1.0)).is_equal(90.0)
	assert_float(T.coolant_step(90.0, 90.0, 2.0, 1.0)).is_equal(90.0)


# --- battery model ---

func test_battery_charges_when_running_and_droops_on_the_lamps_lit() -> void:
	assert_float(T.battery_volts(false, 1.0)).is_equal(T.BATTERY_RESTING)
	assert_float(T.battery_volts(true, 0.0)).is_equal(T.BATTERY_CHARGING)
	assert_float(T.battery_volts(true, 1.0)) \
		.is_equal_approx(T.BATTERY_CHARGING - T.BATTERY_LAMP_DROOP, 1e-6)
	assert_float(T.battery_volts(true, 0.5)) \
		.is_equal_approx(T.BATTERY_CHARGING - 0.5 * T.BATTERY_LAMP_DROOP, 1e-6)


func test_the_trains_battery_charges_off_the_line_only_with_the_pantograph_up() -> void:
	assert_float(T.aux_supply_volts(true)).is_equal(T.BATTERY_CHARGING)
	assert_float(T.aux_supply_volts(false)).is_equal(T.BATTERY_RESTING)


# --- status bitfield ---

## The wire layout is FROZEN, so it is pinned as literals: every other status test compares
## against the `ST_*` constants and would pass a renumbering.
func test_status_bits_are_frozen() -> void:
	assert_int(T.ST_IGNITION).is_equal(1)
	assert_int(T.ST_GROUND).is_equal(2)
	assert_int(T.ST_MOVING).is_equal(4)
	assert_int(T.ST_REVERSE).is_equal(8)
	assert_int(T.ST_NEUTRAL).is_equal(16)
	assert_int(T.ST_HANDBRAKE).is_equal(32)
	assert_int(T.ST_HEADLIGHTS).is_equal(64)
	assert_int(T.ST_ESC).is_equal(128)


func test_pack_status_sets_expected_bits() -> void:
	# Running, grounded, moving, in D3: ignition + ground + moving, no gear/aux bits.
	assert_int(T.pack_status(true, true, true, 3, false, false)) \
			.is_equal(T.ST_IGNITION | T.ST_GROUND | T.ST_MOVING)
	# Reverse sets the reverse bit (0xFF is R).
	assert_int(T.pack_status(true, true, true, 0xFF, false, false)) \
			.is_equal(T.ST_IGNITION | T.ST_GROUND | T.ST_MOVING | T.ST_REVERSE)
	# Parked in N with handbrake and headlights on, engine off.
	assert_int(T.pack_status(false, false, false, 0, true, true)) \
			.is_equal(T.ST_NEUTRAL | T.ST_HANDBRAKE | T.ST_HEADLIGHTS)
	# Stability control: bit 7 packs from the yaw or the roll (never passed), 10 / 11 name which;
	# the brake-light request at 8, switched off at 9; the frozen 0-6 untouched.
	assert_int(T.ST_BRAKE_LIGHT).is_equal(1 << 8)
	assert_int(T.ST_ESC_OFF).is_equal(1 << 9)
	assert_int(T.ST_ESC_YAW).is_equal(1 << 10)
	assert_int(T.ST_ESC_ROLL).is_equal(1 << 11)
	var base := T.ST_IGNITION | T.ST_GROUND | T.ST_MOVING
	var yaw := true
	var roll := true
	var lamp := true
	var off := true
	assert_int(T.pack_status(true, true, true, 3, false, false, yaw)) \
			.is_equal(base | T.ST_ESC | T.ST_ESC_YAW)
	assert_int(T.pack_status(true, true, true, 3, false, false, false, roll, lamp)) \
			.is_equal(base | T.ST_ESC | T.ST_ESC_ROLL | T.ST_BRAKE_LIGHT)
	assert_int(T.pack_status(true, true, true, 3, false, false, false, false, false, off)) \
			.is_equal(base | T.ST_ESC_OFF)
	assert_int(T.pack_status(true, true, true, 3, false, false, yaw, roll, lamp)) \
			.is_equal(base | T.ST_ESC | T.ST_ESC_YAW | T.ST_ESC_ROLL | T.ST_BRAKE_LIGHT)


## The seam a wheel-less vehicle answers ST_GROUND through (the drone's landed predicate
## writes over the packed word with it). It must touch NOTHING but the named bit, in either
## direction, or a vehicle correcting its own bit would clear someone else's.
func test_with_status_bit_sets_and_clears_only_that_bit() -> void:
	var packed := T.pack_status(true, true, true, 3, false, true)
	assert_int(T.with_status_bit(packed, T.ST_GROUND, false)) \
			.is_equal(T.ST_IGNITION | T.ST_MOVING | T.ST_HEADLIGHTS)
	# Setting an already-set bit and clearing an already-clear one are both no-ops.
	assert_int(T.with_status_bit(packed, T.ST_GROUND, true)).is_equal(packed)
	assert_int(T.with_status_bit(packed, T.ST_REVERSE, false)).is_equal(packed)
	assert_int(T.with_status_bit(packed, T.ST_REVERSE, true)).is_equal(packed | T.ST_REVERSE)


# --- struct defaults ---

func test_fresh_telemetry_has_sane_defaults() -> void:
	var t := T.new()
	assert_float(t.fuel).is_equal(100.0)
	assert_float(t.coolant).is_equal(T.COOLANT_AMBIENT)
	assert_float(t.battery).is_equal(T.BATTERY_RESTING)
	assert_float(t.lat).is_equal(T.GPS_ORIGIN_LAT)
	assert_float(t.odo).is_equal(0.0)


# --- bridge marshaling conformance ----------------------
## to_bridge_dict must supply a value for every non-todo "out" signal a ground vehicle
## declares — otherwise the Bridge would silently drop it. Mirrors test_contract's
## undefined-signal guard, from the telemetry side.

func test_to_bridge_dict_covers_every_ground_out_signal() -> void:
	var file := FileAccess.open(ContractScript.CONTRACT_PATH, FileAccess.READ)
	assert_object(file).is_not_null()
	var contract := ContractScript.ContractData.parse(file.get_as_text())
	# The truck/tractor/boat/drone/plane/train publish via their telemetry subclasses
	# (extra out fields), so their coverage must be checked against those subclasses, not the
	# base struct — mapping the truck to the base struct here would silently stop covering
	# every J1939 chassis signal the moment one was added.
	var keys_by_vehicle := {
		"car": T.new().to_bridge_dict().keys(),
		"truck": TruckT.new().to_bridge_dict().keys(),
		"tractor": TractorT.new().to_bridge_dict().keys(),
		"boat": BoatT.new().to_bridge_dict().keys(),
		"drone": DroneT.new().to_bridge_dict().keys(),
		"plane": PlaneT.new().to_bridge_dict().keys(),
		"train": TrainT.new().to_bridge_dict().keys(),
	}
	for vehicle in keys_by_vehicle:
		var keys: Array = keys_by_vehicle[vehicle]
		for sig in contract.signals_for_vehicle(vehicle, "out"):
			if sig.todo:
				continue
			assert_bool(keys.has(sig.name)) \
				.override_failure_message("to_bridge_dict missing '%s' out signal: %s" % [vehicle, sig.name]) \
				.is_true()


## The mirror of the coverage test, and the guard on the property-list walk: every key
## to_bridge_dict produces must be a contract out-signal SOMEWHERE. A telemetry class whose
## member vars are all wire signals is what makes the walk safe, and nothing else pins it —
## add a private/cache field to one of these structs and it becomes a bridge key silently.
## Union across families, not per-family: the base struct hands `engine_hours`/`speed_limit`
## to machines that never declare them, which is pre-existing and harmless.

func test_to_bridge_dict_invents_no_signal() -> void:
	var file := FileAccess.open(ContractScript.CONTRACT_PATH, FileAccess.READ)
	assert_object(file).is_not_null()
	var contract := ContractScript.ContractData.parse(file.get_as_text())
	var known := {}
	for vehicle in ["car", "truck", "tractor", "boat", "drone", "plane", "train"]:
		for sig in contract.signals_for_vehicle(vehicle, "out"):
			known[sig.name] = true
	var dicts := {
		"car": T.new().to_bridge_dict(),
		"truck": TruckT.new().to_bridge_dict(),
		"tractor": TractorT.new().to_bridge_dict(),
		"boat": BoatT.new().to_bridge_dict(),
		"drone": DroneT.new().to_bridge_dict(),
		"plane": PlaneT.new().to_bridge_dict(),
		"train": TrainT.new().to_bridge_dict(),
	}
	for vehicle in dicts:
		for key in (dicts[vehicle] as Dictionary):
			assert_bool(known.has(key)) \
				.override_failure_message("to_bridge_dict invents '%s' key: %s" % [vehicle, key]) \
				.is_true()


## An INSTANCED signal (contract 'count' > 1) must be an Array of exactly that many
## numbers — the shape Bridge._publish enforces at runtime, checked here at build time so
## a telemetry field that is the wrong length fails CI instead of going quiet on the bus
## behind a warn-once push_warning. A struct that has never ticked still has to be the
## right SHAPE, which is why the drone's ESC arrays are sized at their declaration.
func test_to_bridge_dict_shapes_every_instanced_out_signal() -> void:
	var file := FileAccess.open(ContractScript.CONTRACT_PATH, FileAccess.READ)
	assert_object(file).is_not_null()
	var contract := ContractScript.ContractData.parse(file.get_as_text())
	var dict_by_vehicle := {
		"car": T.new().to_bridge_dict(),
		"truck": TruckT.new().to_bridge_dict(),
		"tractor": TractorT.new().to_bridge_dict(),
		"boat": BoatT.new().to_bridge_dict(),
		"drone": DroneT.new().to_bridge_dict(),
		"plane": PlaneT.new().to_bridge_dict(),
		"train": TrainT.new().to_bridge_dict(),
	}
	var instanced := 0
	for vehicle in dict_by_vehicle:
		var d: Dictionary = dict_by_vehicle[vehicle]
		for sig in contract.signals_for_vehicle(vehicle, "out"):
			if sig.todo or sig.count <= 1:
				continue
			instanced += 1
			var v: Variant = d.get(sig.name)
			assert_int(typeof(v)) \
				.override_failure_message("'%s' %s must be an Array (count %d)" % [vehicle, sig.name, sig.count]) \
				.is_equal(TYPE_ARRAY)
			assert_int((v as Array).size()) \
				.override_failure_message("'%s' %s wrong length" % [vehicle, sig.name]).is_equal(sig.count)
			for element: Variant in (v as Array):
				assert_bool(typeof(element) == TYPE_INT or typeof(element) == TYPE_FLOAT) \
					.override_failure_message("'%s' %s element is not a number" % [vehicle, sig.name]).is_true()
	# ...and the sweep is actually sweeping something (the drone's ESC/node signals, and since
	# v30 `slip` on every wheeled family — the first instanced signal that is not the drone's).
	assert_int(instanced).is_greater(0)


## THE PER-AXLE SPLIT (v30). The bridge only checks the SHAPE; what it cannot check is that the
## two elements are the right way round, and front/rear reversed is a bug that looks like working
## telemetry — an understeering car would read as oversteering on the bus and nowhere else.
func test_slip_publishes_front_then_rear_in_contract_index_order() -> void:
	var t := T.new()
	t.slip_front = 0.25
	t.slip_rear = 0.75
	var v: Variant = t.to_bridge_dict()["slip"]
	assert_int(typeof(v)).is_equal(TYPE_ARRAY)
	assert_array(v as Array) \
		.override_failure_message("slip element 0 is the FRONT axle, element 1 the rear") \
		.is_equal([0.25, 0.75])
	# A plain Array, not a Packed one: JSON.stringify is what puts it on the wire, and a
	# PackedFloat32Array would still pass the bridge's shape check and then not serialize.
	assert_int(typeof(v)).is_not_equal(TYPE_PACKED_FLOAT32_ARRAY)


# --- hour meter, shared tractor/truck (J1939 SPN 247) -------------------------

func test_engine_hours_accumulate_only_while_running() -> void:
	assert_float(T.hours_step(0.0, false, 3600.0)).is_equal(0.0)
	assert_float(T.hours_step(0.0, true, 3600.0)).is_equal_approx(1.0, 1e-9)
	# One 60 Hz tick under the key.
	assert_float(T.hours_step(0.0, true, 1.0 / 60.0)).is_equal_approx(1.0 / 216000.0, 1e-12)
	# Monotonic: it only ever climbs from where it was.
	assert_float(T.hours_step(12.5, true, 1800.0)).is_equal_approx(13.0, 1e-9)


# --- engine-load model, shared tractor/truck (modeled honest value) -----------
## Delivered torque over the PEAK of the curve. A round inline spec keeps every expectation
## hand-checkable: peak 200 Nm at 2000 rpm, half that (100) at 1000, redline 4000.

func _load_spec() -> VehicleSpecScript:
	var spec: VehicleSpecScript = VehicleSpecScript.new()
	spec.torque_curve = PackedVector2Array([
		Vector2(1000, 100), Vector2(2000, 200), Vector2(3000, 100)])
	spec.redline_rpm = 4000.0
	return spec


func test_engine_load_scales_with_throttle_at_a_fixed_rpm() -> void:
	var spec := _load_spec()
	assert_float(T.engine_load_pct(2000.0, 0.0, spec)).is_equal(0.0)
	# At peak-torque rpm the engine can make all 200 Nm, so full throttle IS full load.
	assert_float(T.engine_load_pct(2000.0, 1.0, spec)).is_equal(100.0)
	assert_float(T.engine_load_pct(2000.0, 0.5, spec)).is_equal_approx(50.0, 1e-4)
	# Reverse throttle loads the engine just the same.
	assert_float(T.engine_load_pct(2000.0, -0.5, spec)).is_equal_approx(50.0, 1e-4)


func test_engine_load_is_rpm_aware_not_a_second_pedal_readout() -> void:
	# Load follows engine's curve position (off peak can't make full torque, so not full load).
	var spec := _load_spec()
	var at_peak := T.engine_load_pct(2000.0, 1.0, spec)
	var lugging := T.engine_load_pct(1000.0, 1.0, spec)
	var revved := T.engine_load_pct(3000.0, 1.0, spec)
	assert_float(lugging).is_equal_approx(50.0, 1e-4)  # 100 of 200 Nm
	assert_float(revved).is_equal_approx(50.0, 1e-4)   # 100 of 200 Nm
	assert_float(at_peak).is_greater(lugging)
	assert_float(at_peak).is_greater(revved)
	# The rev limiter reaches this signal through the THROTTLE, not the rpm: it is a fuel cut,
	# and `Drivetrain.applied_throttle` — which is what every caller passes here — carries it.
	# The curve itself keeps saying what the engine makes at 4000 (100 Nm), which is honest;
	# with the fuel cut there is no load.
	assert_float(T.engine_load_pct(4000.0, 1.0, spec)).is_equal_approx(50.0, 1e-4)
	assert_float(T.engine_load_pct(4000.0, 0.0, spec)).is_equal(0.0)


func test_engine_load_is_bounded_and_survives_a_curveless_engine() -> void:
	var spec := _load_spec()
	assert_float(T.engine_load_pct(2000.0, 1.5, spec)).is_equal(100.0)
	# An engine with no torque curve reports nothing rather than dividing by zero.
	var curveless: VehicleSpecScript = VehicleSpecScript.new()
	curveless.torque_curve = PackedVector2Array()
	assert_float(T.engine_load_pct(2000.0, 1.0, curveless)).is_equal(0.0)


func test_a_pto_load_is_its_power_at_the_rated_engine_speed_through_the_driveline() -> void:
	# 31.8 kW at 2200 rpm (230.38 rad/s) over D497's 0.90: 153.37 N·m on the crank.
	assert_float(T.pto_crank_torque(31.8, 2200.0)).is_equal_approx(153.37, 0.01)
	# A constant torque: the same at any live speed, so it is a function of the rating alone.
	assert_float(T.pto_crank_torque(31.8, 1100.0)).is_equal_approx(2.0 * 153.37, 0.02)
	assert_float(T.pto_crank_torque(0.0, 2200.0)).is_equal(0.0)
	assert_float(T.pto_crank_torque(-5.0, 2200.0)).is_equal(0.0)
	assert_float(T.pto_crank_torque(10.0, 0.0)).is_equal(0.0)


# --- train telemetry struct ---

func test_train_telemetry_rests_at_charged_pipe_and_lowered_pantograph() -> void:
	var t := TrainT.new()
	assert_bool(t.pantograph_state).is_false()
	assert_bool(t.doors_state).is_false()
	assert_float(t.brake_pipe).is_equal(TrainT.BRAKE_PIPE_CHARGED)
	assert_float(t.catenary_volts).is_equal(0.0)
	assert_int(t.grade).is_equal(0)  # contract 'grade' is i8 (integer percent)
	assert_float(t.coupler_force).is_equal(0.0)
