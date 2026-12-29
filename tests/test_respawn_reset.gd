extends GdUnitTestSuite
## A respawn is a RESET: `BaseVehicle.reset_session_state` hands back a machine indistinguishable
## from a freshly instanced one, down to the odometer and the hour meter.
##
## The sweep is generic on purpose. It perturbs EVERY script property of a family's telemetry,
## respawns, and demands the whole object back — so a field added to any telemetry subclass is
## covered here the day it is declared, with no list to keep up to date. The reference is the
## vehicle's OWN reset state rather than a second body, which is what makes "speed_limit is copied
## off the spec" and "the drone publishes its pack's volts, not a car's 12.6" need no exceptions.

const Layers := preload("res://src/physics/collision_layers.gd")

## One body per family. The rest of each family is the same class over a different spec.
const FAMILIES := ["car", "truck", "tractor", "boat", "drone", "plane", "train"]


func _spawn(variant: String, pitch := 0.0) -> BaseVehicle:
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	# A level or inclined floor for the suspension rays. Most reset checks use the raised pose
	# before contact. The payload check places the truck at ride height and lets it settle.
	var ground := StaticBody3D.new()
	ground.collision_layer = Layers.TERRAIN
	ground.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(400.0, 10.0, 400.0)
	shape.shape = box
	ground.add_child(shape)
	root.add_child(ground)
	ground.rotation.x = pitch
	ground.global_position = -5.0 * ground.global_basis.y
	var vehicle := (load(VehicleCatalog.scene_of(variant)) as PackedScene).instantiate() as BaseVehicle
	root.add_child(vehicle)
	# Bodies are not in the space state until the space has stepped once; the pose goes on after.
	await get_tree().physics_frame
	vehicle.global_position = Vector3(0.0, 2.0, 0.0)
	vehicle.spawn_transform = vehicle.global_transform
	return vehicle


## Every script property of `t`, arrays copied so a later element write does not edit the snapshot.
static func _snapshot(t: VehicleTelemetry) -> Dictionary:
	var out := {}
	for prop in t.get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var v: Variant = t.get(prop.name)
			out[prop.name] = (v as Array).duplicate() if v is Array else v
	return out


## Drive a value away from whatever it is, whatever it is. Returns the field names it could not
## move, so the caller can fail on a type this sweep does not know how to perturb.
static func _perturb(t: VehicleTelemetry) -> PackedStringArray:
	var untouched := PackedStringArray()
	for prop in t.get_property_list():
		if not (prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var field: String = prop.name
		var v: Variant = t.get(field)
		if v is bool:
			t.set(field, not bool(v))
		elif v is int:
			t.set(field, int(v) + 37)
		elif v is float:
			t.set(field, float(v) + 41.5)
		elif v is Array:
			# Element-wise, never a fresh array: that is the rule the published per-ESC store lives
			# by, and this has to leave the same object in place to test the reseed honestly.
			var arr: Array = v
			for i in arr.size():
				arr[i] = (arr[i] + 37) if arr[i] is int else (arr[i] + 41.5)
		else:
			untouched.append(field)
	return untouched


# --- the sweep ----------------------------------------------------------------


func test_every_family_respawns_to_its_as_built_telemetry() -> void:
	for family in FAMILIES:
		var variant := VehicleCatalog.first_in_family(family)
		var v: BaseVehicle = await _spawn(variant)
		v.respawn()
		var ref_state := _snapshot(v.telemetry)

		var untouched := _perturb(v.telemetry)
		assert_array(untouched) \
				.override_failure_message(("%s telemetry carries %s, a type this sweep cannot " \
						+ "perturb — teach `_perturb` about it rather than listing it as an " \
						+ "exception, or the field is untested.") % [variant, untouched]) \
				.is_empty()

		v.respawn()
		var now := _snapshot(v.telemetry)
		for field in ref_state:
			assert_that(now[field]) \
					.override_failure_message(("%s: telemetry.%s survived a respawn (%s, expected " \
							+ "%s). Reseed it in that family's `reset_session_state`.") \
							% [variant, field, now[field], ref_state[field]]) \
					.is_equal(ref_state[field])


## The dashboard and the bridge each resolve `telemetry` once per vehicle change and cache the
## reference, so a respawn that handed back a NEW object would leave both publishing a detached
## instance — stale forever, with nothing logged.
func test_respawn_reseeds_the_telemetry_object_rather_than_replacing_it() -> void:
	for family in FAMILIES:
		var v: BaseVehicle = await _spawn(VehicleCatalog.first_in_family(family))
		var same: VehicleTelemetry = v.telemetry
		v.respawn()
		assert_object(v.telemetry) \
				.override_failure_message("%s replaced its telemetry object on respawn" % family) \
				.is_same(same)


## The named half of the sweep: the four things a driver would notice, spelled out so a failure
## says what broke rather than which property index moved.
func test_the_aux_models_and_the_life_meters_start_over() -> void:
	var v: BaseVehicle = await _spawn(VehicleCatalog.first_in_family("truck"))
	var t := v.telemetry
	t.fuel = 12.0
	t.coolant = 104.0
	t.odo = 415.0
	t.engine_hours = 9.5
	v.respawn()
	assert_float(t.fuel).is_equal(100.0)
	assert_float(t.coolant).is_equal(VehicleTelemetry.COOLANT_AMBIENT)
	# The life meters go too: a respawn is a new machine, not the same one towed home.
	assert_float(t.odo).is_equal(0.0)
	assert_float(t.engine_hours).is_equal(0.0)


## Brake heat lives on the wheels, outside the telemetry the sweep walks: every brake of a wheeled
## family comes back at ambient.
func test_respawn_returns_every_brake_to_ambient() -> void:
	for family in ["car", "truck", "tractor"]:
		var v: BaseVehicle = await _spawn(VehicleCatalog.first_in_family(family))
		for w in v.drive.wheels:
			w.brake_temp = 600.0
		v.respawn()
		for w in v.drive.wheels:
			assert_float(w.brake_temp) \
					.override_failure_message("%s: a brake survived a respawn hot" % family) \
					.is_equal(BrakeThermal.AMBIENT_C)


## Exercise the real drive before the reset. The next physics tick would mask stale readings.
func test_respawn_listeners_see_centred_wheels_and_released_diffs_and_retarder() -> void:
	for variant in ["suv", "firetruck"]:
		var v: BaseVehicle = await _spawn(variant)
		var input := VehicleInput.new()
		input.axle_diff = VehicleInput.AxleDiff.LOCKED
		input.retarder = 1.0
		for w in v.wheels:
			w.omega = 20.0 / w.wheel_radius
		v.drive.drive_omega(v.spec.ground_drive, input)
		v.drive.tick(v, v.spec, input, 0.5, 0.0, 20.0, 1.0 / 60.0, [])
		assert_bool(v.rear_diff_locked).is_true()
		assert_float(absf(v.drive.mean_steer_angle())).is_greater(0.0)
		if variant == "suv":
			assert_bool(v.drive.front_diff_locked).is_true()
		else:
			assert_float(v.retarder_torque_applied).is_greater(0.0)

		var check_reset := func() -> void:
			assert_bool(v.rear_diff_locked).is_false()
			assert_bool(v.drive.front_diff_locked).is_false()
			assert_float(v.retarder_torque_applied).is_equal(0.0)
			assert_float(v.drive.mean_steer_angle()).is_equal(0.0)
			for w in v.wheels:
				assert_float(w.steer_angle).is_equal(0.0)
		v.respawned.connect(check_reset, CONNECT_ONE_SHOT)
		v.respawn()
		assert_bool(v.respawned.is_connected(check_reset)).is_false()


## A cast uses the previous collider's frame. After a teleport its first cast must use
## world up, just as a new wheel does, even when it left a pitched road.
func test_respawn_forgets_the_old_road_before_the_first_contact_query() -> void:
	var pitch := 0.2
	var v: BaseVehicle = await _spawn("suv", pitch)
	var w := v.wheels[0]
	var gd := v.spec.ground_drive
	var space := v.get_world_3d().direct_space_state
	var slope := Basis(Vector3.RIGHT, pitch)
	var hub := Vector3(2.0, w.wheel_radius + 0.5 * gd.rest_length, 0.0)
	v.global_transform = Transform3D(slope, slope * (hub - w.anchor))
	w.omega = 30.0
	w.tick(v, gd, space, 0.0, 0.0, 1.0 / 60.0, [])
	assert_bool(w.in_contact).is_true()
	assert_float(w.long_cap).is_greater(0.0)
	assert_int(w.contact_collider).is_not_equal(0)
	assert_float(absf(w.contact_normal.z)).is_greater(0.1)
	assert_float(w.contact_point.x).is_greater(1.0)
	v.respawn()
	assert_float(w.long_cap).is_equal(0.0)
	assert_int(w.contact_collider).is_equal(0)
	assert_vector(w.contact_normal).is_equal(Vector3.UP)
	assert_vector(w.contact_point).is_equal(Vector3.ZERO)
	w.tick(v, gd, space, 0.0, 0.0, 1.0 / 60.0, [])
	assert_vector(w._query.transform.basis.x).is_equal(Vector3.UP)


## A respawn while rolling backwards used to come back still in R, because nothing rebuilt the
## gearbox — the direction latch `InputRouter.arbitrate_local` reads lives in `Drivetrain`.
func test_respawn_hands_back_a_gearbox_in_neutral() -> void:
	var v: BaseVehicle = await _spawn(VehicleCatalog.first_in_family("car"))
	v.drivetrain.gear_byte = Drivetrain.GEAR_R
	v.respawn()
	assert_int(v.get_gear_byte()).is_equal(Drivetrain.GEAR_N)


func test_respawn_releases_the_gearbox_output_holds() -> void:
	var v: BaseVehicle = await _spawn("suv")
	v.drive.park_engaged = true
	v.respawn()
	assert_bool(v.drive.park_engaged).is_false()
	v.drive.standstill_lock = 500.0
	v.respawn()
	assert_float(v.drive.standstill_lock).is_equal(0.0)


## The airframe cycles are InputRouter's, and a respawn clears them through the same call a new
## body does (`reset_vehicle_cycles`) — the keys are bound globally, so one left latched follows
## you. The other toggles are DRIVER state and survive both, exactly as they do today.
func test_respawn_clears_the_airframe_cycles_but_not_the_driver_toggles() -> void:
	var v: BaseVehicle = await _spawn(VehicleCatalog.first_in_family("drone"))
	InputRouter.set("_node_fail", 1 << 0)
	InputRouter.set("_flight_mode", 2)
	InputRouter.set("_nav_mode", 1)
	InputRouter.set("_sheet", 3)
	InputRouter.set("_hardpoint", true)
	InputRouter.set("_lights", 3)
	InputRouter.set("_pto", true)
	v.respawn()
	assert_int(InputRouter.get("_node_fail")).is_equal(0)
	assert_int(InputRouter.get("_flight_mode")).is_equal(0)
	assert_int(InputRouter.get("_nav_mode")).is_equal(0)
	assert_int(InputRouter.get("_sheet")).is_equal(0)
	assert_bool(InputRouter.get("_hardpoint")).is_false()
	assert_int(InputRouter.get("_lights")).is_equal(3)
	assert_bool(InputRouter.get("_pto")).is_true()


func test_preview_respawn_leaves_the_driven_bodys_controls_alone() -> void:
	var driven: BaseVehicle = await _spawn("sedan")
	var preview := VehicleShot.spawn_display(VehicleCatalog.scene_of("suv")) as BaseVehicle
	driven.get_parent().add_child(preview)
	InputRouter.set("_parking_brake", true)
	InputRouter.set("_local_gear", Drivetrain.GEAR_R)
	preview.respawn()
	assert_bool(InputRouter.get("_parking_brake")).is_true()
	assert_int(InputRouter.get("_local_gear")).is_equal(Drivetrain.GEAR_R)
	driven.respawn()
	assert_bool(InputRouter.get("_parking_brake")).is_false()
	assert_int(InputRouter.get("_local_gear")).is_equal(Drivetrain.GEAR_N)


func test_garbage_truck_springs_carry_the_unrounded_hopper_payload_until_respawn() -> void:
	var truck := await _spawn("garbage-truck") as TruckVehicle
	truck.display_only = true
	truck.spawn_transform = Transform3D(Basis.IDENTITY, Vector3.UP * truck.rest_ride_height())
	truck.respawn()
	var t := truck.telemetry as TruckTelemetry
	var input := truck._display_input
	input.key = InputRouter.KEY_IGNITION
	input.gear_auto = false
	input.handbrake = 1.0
	input.pto = true
	var empty_rear := await _settled_rear_kg(truck, truck.spec.mass)

	# One complete lift and dwell. The gauge rounds 12.5% to 13%, the mass takes one eighth.
	input.body_cmd = RefuseBody.Cmd.DUMP
	for _tick in 270:
		await get_tree().physics_frame
	input.body_cmd = RefuseBody.Cmd.LOWER
	var loaded_kg := truck.spec.mass + RefuseBody.HOPPER_PAYLOAD_KG / 8.0
	var loaded_rear := await _settled_rear_kg(truck, loaded_kg)
	assert_int(t.hopper_load).is_equal(13)
	assert_float(loaded_rear).is_greater(empty_rear)

	input.body_cmd = RefuseBody.Cmd.IDLE
	truck.respawn()
	assert_int(t.hopper_load).is_equal(0)
	assert_float(t.axle_load).is_equal(0.0)
	assert_float(truck.mass).is_equal(truck.spec.mass)
	var reset_rear := await _settled_rear_kg(truck, truck.spec.mass)
	assert_int(t.hopper_load).is_equal(0)
	assert_float(reset_rear).is_equal_approx(empty_rear, 0.005 * empty_rear)


func _settled_rear_kg(truck: TruckVehicle, expected_kg: float) -> float:
	# Allow the arm to stow and the suspension to settle on the level floor.
	for _tick in 200:
		await get_tree().physics_frame
	var supported := 0.0
	var rear := 0.0
	for w in truck.wheels:
		supported += w.suspension_force / BrakeSizing.G
		if w.is_rear:
			rear += w.suspension_force / BrakeSizing.G
		assert_float(w.corner_mass).is_equal_approx(expected_kg / truck.wheels.size(), 0.01)
	assert_float(truck.mass).is_equal(expected_kg)
	assert_float(supported).is_equal_approx(expected_kg, 0.005 * expected_kg)
	assert_float((truck.telemetry as TruckTelemetry).axle_load).is_equal_approx(rear, 0.01)
	return rear
