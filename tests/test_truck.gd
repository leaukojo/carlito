extends GdUnitTestSuite
## Truck J1939 chassis math: the air brake reservoirs and the spring-brake gate, the auxiliary
## driveline retarder, and the drive-axle load read. Pure math and scene wiring.
##
## The two behavioural claims it exists to pin, because both are quiet failures: the retarder
## cannot lock a wheel (its torque is capped below what the road can answer at that contact patch,
## a property of the model rather than a clamp someone might tune away), and low air applies the spring
## brakes and inhibits drive, so the engine cannot overpower the parking brake.

const TruckT := preload("res://src/vehicles/truck/truck_telemetry.gd")
const Body := preload("res://src/vehicles/truck/refuse_body.gd")
const CatalogScript := preload("res://src/vehicles/vehicle_catalog.gd")
const DrivetrainScript := preload("res://src/vehicles/base/drivetrain.gd")
const ContractScript := preload("res://src/bridge/contract.gd")
const SemiScript := preload("res://src/vehicles/truck/semi.gd")
const FifthWheelScript := preload("res://src/vehicles/truck/fifth_wheel.gd")
const TrailerCatalogScript := preload("res://src/vehicles/truck/trailer_catalog.gd")
const TrailerSwing := preload("res://tests/trailer_swing.gd")
const Specs := preload("res://tests/catalog_specs.gd")
## The North American conventional — the variant whose whole content is a trailer bus it lacks.
const CONVENTIONAL := "semi-conventional"
## Below the ~0.35 m the cab-over (the tighter of the two shipped units) clears today, so a
## real regression trips it before the rig is actually unable to turn.
const SWING_MARGIN := 0.30


## Every spec the shipped TRUCK scenes actually load, walked catalog -> scene -> spec rather than
## named by path: an orphan spec left behind by a refactor kept test_tractor green with the
## driveline flags dead in-game.
func _truck_specs() -> Array[VehicleSpec]:
	var out: Array[VehicleSpec] = []
	for variant in CatalogScript.variants_in_family("truck"):
		out.append(Specs.spec_of(variant))
	return out


## Rear (driven) wheel count off a spec, without a physics body: BaseVehicle calls a corner
## rear when its anchor z > 0, and the truck baseline is rear-drive.
func _rear_count(spec: VehicleSpec) -> int:
	var n := 0
	for p in spec.ground_drive.wheel_positions:
		if RayWheel.is_rear_z(p.z):
			n += 1
	return n


func _contract() -> ContractScript.ContractData:
	var file := FileAccess.open(ContractScript.CONTRACT_PATH, FileAccess.READ)
	assert_object(file).is_not_null()
	return ContractScript.ContractData.parse(file.get_as_text())


# --- air brake reservoirs (the modeled honest value) --------------------------

func test_air_charges_only_while_the_engine_runs() -> void:
	# The compressor is engine-driven, so a stopped engine makes no air however long you wait.
	assert_float(TruckT.air_step(7.0, 0.0, 0.0, false, 1.0, 0.45, 0.7, 1.10)).is_equal(7.0)
	assert_float(TruckT.air_step(7.0, 0.0, 0.0, true, 1.0, 0.45, 0.7, 1.10)) \
			.is_equal_approx(7.45, 1e-6)
	assert_float(TruckT.air_step(7.0, 0.0, 0.0, true, 1.0 / 60.0, 0.45, 0.7, 1.10)) \
			.is_equal_approx(7.0 + 0.45 / 60.0, 1e-9)


func test_a_brake_press_draws_on_the_rise_and_a_held_pedal_draws_nothing() -> void:
	# A full press costs its whole press_bar, whatever the tick length.
	assert_float(TruckT.air_step(7.0, 1.0, 0.0, false, 1.0 / 60.0, 0.45, 0.7, 1.10)) \
			.is_equal_approx(6.3, 1e-6)
	# A half press costs half; deepening it to full costs the other half.
	assert_float(TruckT.air_step(7.0, 0.5, 0.0, false, 1.0, 0.45, 0.7, 1.10)) \
			.is_equal_approx(6.65, 1e-6)
	assert_float(TruckT.air_step(7.0, 1.0, 0.5, false, 1.0, 0.45, 0.7, 1.10)) \
			.is_equal_approx(6.65, 1e-6)
	# Held or released: nothing drawn, so a running engine recharges under a held pedal.
	assert_float(TruckT.air_step(7.0, 1.0, 1.0, false, 1.0, 0.45, 0.7, 1.10)).is_equal(7.0)
	assert_float(TruckT.air_step(7.0, 0.0, 1.0, false, 1.0, 0.45, 0.7, 1.10)).is_equal(7.0)
	assert_float(TruckT.air_step(7.0, 1.0, 1.0, true, 1.0, 0.45, 0.7, 1.10)).is_greater(7.0)


func test_a_stability_intervention_with_no_pedal_fills_the_chambers_and_draws_air() -> void:
	# Four wheels, FL FR RL RR, 4000 / 6000 N·m each. The yaw controller brakes the outer front
	# with 2000 N·m: half its hardware, an eighth of the four chambers' level.
	var corners := PackedInt32Array([0, 1, 2, 3])
	var hw := Vector2(4000.0, 6000.0)
	var yaw := Vector4(2000.0, 0.0, 0.0, 0.0)
	assert_float(WheelDrive.mean_service_level(0.0, Vector4.ZERO, corners, hw)).is_equal(0.0)
	var level := WheelDrive.mean_service_level(0.0, yaw, corners, hw)
	assert_float(level).is_equal_approx(0.125, 1e-6)
	assert_float(TruckT.air_step(7.0, level, 0.0, false, 1.0 / 60.0, 0.45, 0.7, 1.10)) \
		.is_less(7.0)
	# Roll stability's every-wheel application draws like the driver's same application.
	var roll := Vector4(2000.0, 2000.0, 3000.0, 3000.0)
	assert_float(WheelDrive.mean_service_level(0.0, roll, corners, hw)) \
		.is_equal_approx(WheelDrive.mean_service_level(0.5, Vector4.ZERO, corners, hw), 1e-6)
	# Capped at the hardware: the pedal and ESC together never ask more than full.
	assert_float(WheelDrive.mean_service_level(1.0, roll, corners, hw)).is_equal(1.0)


## The published applied level is the trailer's chambers, a rate limit behind what EBS11 sent: on
## a pedal step the demand is there the first tick, the application climbs to it.
func test_the_trailer_brake_applied_lags_the_demand_on_a_step() -> void:
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	var unit := (load(CatalogScript.scene_of("semi")) as PackedScene).instantiate() as SemiTractor
	root.add_child(unit)
	var host := unit.get_node("FifthWheel") as TowHost
	var t := unit.telemetry as TruckTelemetry
	var input := VehicleInput.new()
	# The spawn countdown first: its end re-lays the unit's remembered trailer, chambers vented.
	for _i in TowHost.SPAWN_COUPLE_TICKS:
		unit.call("_tick_extras", input, DT)
	if not host.is_coupled():
		assert_bool(host.couple(
				load("res://src/vehicles/truck/trailers/flatbed.tscn") as PackedScene)).is_true()
	unit.call("_tick_extras", input, DT)
	assert_int(t.trailer_brake_applied).is_equal(0)
	input.brake = 1.0
	unit.call("_tick_extras", input, DT)
	assert_int(t.trailer_brake_demand).is_equal(100)
	assert_int(t.trailer_brake_applied).is_less(t.trailer_brake_demand)
	var ticks := 1
	while t.trailer_brake_applied < 100 and ticks < 600:
		unit.call("_tick_extras", input, DT)
		assert_int(t.trailer_brake_applied).is_less_equal(t.trailer_brake_demand)
		ticks += 1
	assert_float(ticks * DT).is_equal_approx(TowedBody.BRAKE_APPLY_S, 2.0 * DT)
	host.uncouple()


func test_pumping_about_once_a_second_beats_the_compressor_on_both_circuits() -> void:
	# The press is what drains: one full press a second (half a second down, half up) at the locked
	# 60 Hz must still net-drain each circuit, or no driving can ever reach the gate.
	for press: float in [TruckT.AIR_PRESS_PRIMARY, TruckT.AIR_PRESS_SECONDARY]:
		var bar := 7.0
		var prev := 0.0
		for i in 600:
			var pedal := 1.0 if (i % 60) < 30 else 0.0
			bar = TruckT.air_step(bar, pedal, prev, true, 1.0 / 60.0,
					TruckT.AIR_CHARGE_RATE, press, TruckT.AIR_DRAW_PRIMARY)
			prev = pedal
		assert_float(bar).override_failure_message(
				"pumping at 1 Hz for 10 s left %.2f bar (press %.2f)" % [bar, press]).is_less(7.0)


func test_air_is_bounded_at_both_ends() -> void:
	# Working pressure is a ceiling: the governor cuts the compressor out, it does not keep going.
	assert_float(TruckT.air_step(TruckT.AIR_MAX_BAR, 0.0, 0.0, true, 10.0, 0.45, 0.7, 1.10)) \
			.is_equal(TruckT.AIR_MAX_BAR)
	assert_float(TruckT.air_step(0.2, 1.0, 0.0, false, 1.0, 0.45, 0.7, 1.10)).is_equal(0.0)
	# A garbage request is clamped like every other input.
	assert_float(TruckT.air_step(7.0, 5.0, 0.0, false, 1.0, 0.45, 0.7, 1.10)) \
			.is_equal_approx(6.3, 1e-6)
	assert_float(TruckT.air_step(7.0, -3.0, 0.0, false, 1.0, 0.45, 0.7, 1.10)).is_equal(7.0)
	assert_float(TruckT.air_step(7.0, 1.0, -3.0, false, 1.0, 0.45, 0.7, 1.10)) \
			.is_equal_approx(6.3, 1e-6)


func test_the_two_circuits_diverge_rather_than_being_a_clone() -> void:
	# The dual circuit is the point (SPN 1087/1088). Circuit 2 runs off a smaller reservoir, so after
	# the same application the two read differently; if they ever match, the pair has become one
	# signal published twice.
	var primary := TruckT.air_step(7.0, 1.0, 0.0, false, 1.0,
			TruckT.AIR_CHARGE_RATE, TruckT.AIR_PRESS_PRIMARY, TruckT.AIR_DRAW_PRIMARY)
	var secondary := TruckT.air_step(7.0, 1.0, 0.0, false, 1.0,
			TruckT.AIR_CHARGE_RATE, TruckT.AIR_PRESS_SECONDARY, TruckT.AIR_DRAW_SECONDARY)
	assert_float(primary).is_not_equal(secondary)
	assert_float(primary).is_less(secondary)


# --- the spring-brake gate ----------------------------------------------------

func test_spring_brakes_apply_below_the_cut_in() -> void:
	var gate := TruckT.AIR_SPRING_BRAKE_BAR
	assert_bool(TruckT.spring_brakes_applied(gate + 0.1, gate + 0.1)).is_false()
	assert_bool(TruckT.spring_brakes_applied(gate, gate)).is_false()
	assert_bool(TruckT.spring_brakes_applied(gate - 0.1, gate - 0.1)).is_true()
	assert_bool(TruckT.spring_brakes_applied(0.0, 0.0)).is_true()
	assert_bool(TruckT.spring_brakes_applied(TruckT.AIR_MAX_BAR, TruckT.AIR_MAX_BAR)).is_false()


func test_secondary_pressure_alone_engages_and_releases_both_air_interlocks() -> void:
	var truck: TruckVehicle = auto_free((load(CatalogScript.scene_of("firetruck")) as PackedScene).instantiate())
	add_child(truck)
	var t := truck.telemetry as TruckTelemetry
	var input := VehicleInput.new()
	# A full application leaves circuit two half a compressor tick below cut-in.
	var charge := TruckT.AIR_CHARGE_RATE * DT
	var low := TruckT.AIR_SPRING_BRAKE_BAR - charge * 0.5
	t.air_secondary = low + TruckT.AIR_PRESS_SECONDARY
	input.brake = 1.0
	truck._tick_extras(input, DT)
	assert_float(t.air_primary).is_equal_approx(TruckT.AIR_SPAWN_BAR - TruckT.AIR_PRESS_PRIMARY, 1e-6)
	assert_float(t.air_secondary).is_equal_approx(low, 1e-6)
	assert_float(truck.drive.spring_brake).is_equal(1.0)
	assert_bool(truck.drivetrain.drive_inhibit).is_true()

	# Hold the pedal through restart. No second chamber fill, so one tick clears both.
	input.key = InputRouter.KEY_IGNITION
	truck._tick_extras(input, DT)
	assert_float(t.air_secondary).is_equal_approx(low + charge, 1e-6)
	assert_float(truck.drive.spring_brake).is_equal(0.0)
	assert_bool(truck.drivetrain.drive_inhibit).is_false()


# --- the ECM's PTO mode ----------------------------------------------------------------

func test_garbage_truck_governs_the_lift_and_unloads_the_pump_when_inhibited() -> void:
	var scene := load(CatalogScript.scene_of("garbage-truck")) as PackedScene
	var truck: TruckVehicle = auto_free(scene.instantiate())
	truck.display_only = true
	add_child(truck)
	var input := truck._display_input
	var t := truck.telemetry as TruckTelemetry
	input.key = InputRouter.KEY_IGNITION
	input.gear_auto = false
	input.handbrake = 1.0
	input.pto = true
	for _i in 180:
		truck._physics_process(DT)
	var standby_load := t.engine_load
	var rated := Body.PUMP_RATED_ENGINE_RPM
	assert_float(truck.drivetrain.rpm).is_equal_approx(rated, 1.0)
	assert_float(truck.drivetrain.accessory_torque).is_equal(0.0)

	input.body_cmd = Body.Cmd.LIFT
	for _i in roundi(0.5 * Body.ARM_TRAVEL_SEC / DT):
		truck._physics_process(DT)
	assert_int(t.body_pos).is_equal(50)
	assert_float(truck.drivetrain.rpm).is_equal_approx(rated, 1.0)
	assert_int(t.engine_load).is_greater(standby_load)
	var crank_kw := truck.drivetrain.accessory_torque * rated * TAU / 60000.0
	assert_float(crank_kw * VehicleTelemetry.PTO_EFFICIENCY).is_equal_approx(Body.PUMP_KW, 1e-5)

	# The park interlock freezes the arm with the body bus still powered.
	input.handbrake = 0.0
	truck._physics_process(DT)
	assert_bool(t.body_bus).is_true()
	assert_bool(t.body_inhibit).is_true()
	assert_float(truck.drivetrain.accessory_torque).is_equal(0.0)
	assert_float(truck.drivetrain.pto_set_rpm).is_equal(0.0)
	input.handbrake = 1.0
	input.pto = false
	for _i in 30:
		truck._physics_process(DT)
	assert_bool(t.body_bus).is_false()
	assert_bool(t.body_inhibit).is_true()
	assert_int(t.body_pos).is_equal(50)
	input.pto = true
	for _i in 30:
		truck._physics_process(DT)
	assert_bool(t.body_inhibit).is_false()
	assert_int(t.body_pos).is_greater(50)


func test_the_pto_mode_needs_the_pto_the_park_brake_and_a_stop() -> void:
	var held := RefuseBody.PARK_BRAKE_MIN + 0.1
	var crawl := TruckT.PTO_MODE_MAX_SPEED_MS
	assert_bool(TruckT.pto_mode_engaged(true, held, 0.0)).is_true()
	assert_bool(TruckT.pto_mode_engaged(true, held, crawl)).is_true()
	assert_bool(TruckT.pto_mode_engaged(true, held, -crawl)).is_true()
	assert_bool(TruckT.pto_mode_engaged(false, held, 0.0)).is_false()
	assert_bool(TruckT.pto_mode_engaged(true, RefuseBody.PARK_BRAKE_MIN, 0.0)).is_false()
	assert_bool(TruckT.pto_mode_engaged(true, held, crawl + 0.01)).is_false()


func test_only_the_garbage_truck_declares_a_pto_mode() -> void:
	# Its body's pump is rated at the set speed; the firetruck has no PTO.
	var garbage: VehicleSpec = load("res://src/vehicles/kenney/garbage-truck_spec.tres")
	var fire: VehicleSpec = load("res://src/vehicles/kenney/firetruck_spec.tres")
	assert_float(garbage.pto_mode_rpm).is_equal(RefuseBody.PUMP_RATED_ENGINE_RPM)
	assert_float(fire.pto_mode_rpm).is_equal(0.0)


func test_spring_brakes_are_the_handbrake_torque_and_no_stronger_than_the_service_brake() -> void:
	# The spring brakes are a torque through the wheels' own spin step, the same hardware as the
	# handbrake (WheelDrive.parking_torque), and a parking brake on the service brake's own drum: a
	# spring chamber never out-torques the service chamber it shares.
	for spec in _truck_specs():
		var gd := spec.ground_drive
		assert_float(WheelDrive.parking_torque(0.0, 1.0, gd)).is_equal(gd.handbrake_torque)
		assert_float(WheelDrive.parking_torque(0.3, 1.0, gd)).is_equal(gd.handbrake_torque)
		assert_float(WheelDrive.parking_torque(0.5, 0.0, gd)).is_equal(gd.handbrake_torque * 0.5)
		assert_float(WheelDrive.parking_torque(0.0, 0.0, gd)).is_equal(0.0)
		assert_float(gd.handbrake_torque) \
			.override_failure_message("%s: spring brakes %.0f Nm over the %.0f Nm service brake"
				% [spec.resource_path, gd.handbrake_torque, gd.axle_brake_torque(true)]) \
			.is_less_equal(gd.axle_brake_torque(true))


func test_the_drive_inhibit_engages_neutral_until_it_lifts() -> void:
	# The park-brake auto-neutral (Drivetrain.drive_inhibit): a truck whose air drains cannot drive
	# away against spring brakes that are not sized to out-hold its engine.
	for spec in _truck_specs():
		for auto in [true, false]:
			var dt := DrivetrainScript.new(spec)
			dt.drive_inhibit = true
			for byte: int in [1, 3, DrivetrainScript.GEAR_R]:
				var torque: float = dt.process(1.0 / 60.0, 1.0, 0.0, 0.0, byte, auto)
				assert_int(dt.gear_byte).is_equal(DrivetrainScript.GEAR_N)
				assert_float(torque).is_equal(0.0)
			dt.drive_inhibit = false
			dt.process(1.0 / 60.0, 0.0, 0.0, 0.0, 1, auto)
			assert_bool(DrivetrainScript.is_drive(dt.gear_byte)).is_true()


func test_spring_brake_notice_fires_once_per_application() -> void:
	# Edge only: false -> true fires, held true is silent, and releasing re-arms it.
	assert_bool(TruckT.spring_brake_notice_edge(true, false)).is_true()
	assert_bool(TruckT.spring_brake_notice_edge(true, true)).is_false()
	assert_bool(TruckT.spring_brake_notice_edge(false, true)).is_false()
	assert_bool(TruckT.spring_brake_notice_edge(false, false)).is_false()
	# Release then re-apply fires again.
	assert_bool(TruckT.spring_brake_notice_edge(true, false)).is_true()


func test_one_healthy_circuit_never_masks_a_failing_one() -> void:
	# The gate reads the MINIMUM, which is what makes the redundancy mean something: the spring
	# chambers are held off by the supply, so a failure on either circuit sets them.
	var gate := TruckT.AIR_SPRING_BRAKE_BAR
	assert_bool(TruckT.spring_brakes_applied(TruckT.AIR_MAX_BAR, gate - 0.5)).is_true()
	assert_bool(TruckT.spring_brakes_applied(gate - 0.5, TruckT.AIR_MAX_BAR)).is_true()


func test_the_warning_sits_above_the_gate_so_there_is_a_band_to_stop_in() -> void:
	# The contract's 'warn' is the low-pressure warning, not the cut-in. Collapse them onto one number
	# and the driver goes from a red bar to immobile in the same instant.
	var air := _contract().get_signal_def("air_primary", "out")
	assert_bool(air.has_warn()).is_true()
	assert_float(TruckT.AIR_SPRING_BRAKE_BAR) \
		.override_failure_message("the spring-brake cut-in must sit BELOW the low-pressure warn") \
		.is_less(air.warn)
	# The spawn pressure is drivable but not full: the truck pulls away immediately and the bars
	# visibly charge afterwards.
	assert_float(TruckT.AIR_SPAWN_BAR).is_greater(TruckT.AIR_SPRING_BRAKE_BAR)
	assert_float(TruckT.AIR_SPAWN_BAR).is_less(TruckT.AIR_MAX_BAR)


# --- the retarder (driveline math, so it lives on Drivetrain) ------------------

func test_retarder_fades_out_at_low_speed_and_saturates_once_rolling() -> void:
	# A driveline brake has nothing to work against at walking pace.
	assert_float(DrivetrainScript.retarder_speed_fade(0.0)).is_equal(0.0)
	assert_float(DrivetrainScript.retarder_speed_fade(DrivetrainScript.RETARDER_CUTOUT_MS)).is_equal(0.0)
	assert_float(DrivetrainScript.retarder_speed_fade(DrivetrainScript.RETARDER_FULL_MS)).is_equal(1.0)
	assert_float(DrivetrainScript.retarder_speed_fade(DrivetrainScript.RETARDER_FULL_MS * 4.0)).is_equal(1.0)
	var mid := (DrivetrainScript.RETARDER_CUTOUT_MS + DrivetrainScript.RETARDER_FULL_MS) * 0.5
	assert_float(DrivetrainScript.retarder_speed_fade(mid)).is_equal_approx(0.5, 1e-6)
	# Unsigned: rolling backwards, a retarder still retards.
	assert_float(DrivetrainScript.retarder_speed_fade(-DrivetrainScript.RETARDER_FULL_MS)).is_equal(1.0)


func test_retarder_demand_scales_with_the_request_and_stops_at_its_rating() -> void:
	var rated := 1000.0
	assert_float(DrivetrainScript.retarder_demand(1.0, 20.0, 1000.0)).is_equal_approx(rated, 1e-6)
	assert_float(DrivetrainScript.retarder_demand(0.5, 20.0, 1000.0)) \
			.is_equal_approx(rated * 0.5, 1e-6)
	assert_float(DrivetrainScript.retarder_demand(0.0, 20.0, 1000.0)).is_equal(0.0)
	assert_float(DrivetrainScript.retarder_demand(1.0, 0.0, 1000.0)).is_equal(0.0)
	assert_float(DrivetrainScript.retarder_demand(1.0, 20.0, 0.0)).is_equal(0.0)
	# A garbage request off the bus is clamped like every other input.
	assert_float(DrivetrainScript.retarder_demand(4.0, 20.0, 1000.0)).is_equal_approx(rated, 1e-6)
	assert_float(DrivetrainScript.retarder_demand(-1.0, 20.0, 1000.0)).is_equal(0.0)


func test_the_rating_is_the_gearbox_output_figure_through_the_final_drive() -> void:
	# Its own hardware figure, at the gearbox output: each driven rear wheel sees its share through
	# the final drive, whatever the service brake is. Hand figures, so the arithmetic is checked
	# rather than restated: the semi's 1450 Nm through 2.925 over two wheels, a Kenney truck's 1100
	# through 4.01.
	var semi: VehicleSpec = load("res://src/vehicles/truck/semi_spec.tres")
	assert_float(DrivetrainScript.retarder_rating(semi)).is_equal_approx(2120.625, 1e-3)
	var garbage: VehicleSpec = load("res://src/vehicles/kenney/garbage-truck_spec.tres")
	assert_float(DrivetrainScript.retarder_rating(garbage)).is_equal_approx(2205.5, 1e-3)
	for spec in _truck_specs():
		assert_float(spec.ground_drive.retarder_rating_nm).is_greater(0.0)


func test_the_slip_cap_shuts_off_once_the_axle_is_at_the_target() -> void:
	var dt := 1.0 / 60.0
	var r := 0.36
	var v := 20.0
	var free := dt / 3.0  # a free wheel's compliance: delta / inertia
	assert_float(DrivetrainScript.retarder_slip_cap(v / r, v, r, free)).is_greater(0.0)
	# A wheel the road holds up loses less spin per N·m, so the same slip headroom takes more torque.
	assert_float(DrivetrainScript.retarder_slip_cap(v / r, v, r, free / 10.0)).is_equal_approx(
			10.0 * DrivetrainScript.retarder_slip_cap(v / r, v, r, free), 1e-3)
	# Already at the target slip: no headroom left, so the retarder adds nothing more.
	var at_target := (v - DrivetrainScript.RETARDER_SLIP_TARGET * v) / r
	assert_float(DrivetrainScript.retarder_slip_cap(at_target, v, r, free)) \
			.is_equal_approx(0.0, 1e-6)
	# Past it (a wheel already skidding on something else): still nothing, never negative.
	assert_float(DrivetrainScript.retarder_slip_cap(at_target * 0.5, v, r, free)).is_equal(0.0)
	# Degenerate geometry is guarded rather than dividing by zero.
	assert_float(DrivetrainScript.retarder_slip_cap(v / r, v, 0.0, free)).is_equal(0.0)
	assert_float(DrivetrainScript.retarder_slip_cap(v / r, v, r, 0.0)).is_equal(0.0)


func test_the_slip_cap_reads_a_SIGNED_road_speed_and_works_in_reverse() -> void:
	# BaseVehicle passes linear_velocity.dot(-basis.z), which is negative in reverse, and the cap's
	# signf() depends on that: a magnitude would leave the headroom saturated while reversing and
	# quietly disable the backstop.
	var dt := 1.0 / 60.0
	var r := 0.36
	var v := 20.0
	var fwd := DrivetrainScript.retarder_slip_cap(v / r, v, r, dt / 3.0)
	var rev := DrivetrainScript.retarder_slip_cap(-v / r, -v, r, dt / 3.0)
	assert_float(rev).is_equal_approx(fwd, 1e-6)
	var at_target := -(v - DrivetrainScript.RETARDER_SLIP_TARGET * v) / r
	assert_float(DrivetrainScript.retarder_slip_cap(at_target, -v, r, dt / 3.0)) \
			.is_equal_approx(0.0, 1e-6)


func test_the_retarder_is_inert_at_a_standstill_however_the_wheels_are_spinning() -> void:
	# At rest the cap degenerates to a nonzero ceiling (signf(0) == 0). Not a hole: the demand is
	# faded to exactly 0 below RETARDER_CUTOUT_MS off the same road speed and retarder_torque takes
	# the minimum. Asserted because a ceiling looks like permission.
	var dt := 1.0 / 60.0
	for spec in _truck_specs():
		var gd := spec.ground_drive
		var free := dt / gd.wheel_inertia
		assert_float(DrivetrainScript.retarder_slip_cap(50.0, 0.0, gd.wheel_radius, free)) \
				.is_greater(0.0)
		# Stationary chassis, driven wheels spinning hard (a standing burnout): still nothing.
		var rating := DrivetrainScript.retarder_rating(spec)
		assert_float(DrivetrainScript.retarder_torque(1.0, 0.0, 50.0, gd.wheel_radius, free,
				rating)).is_equal(0.0)
		# And just under the cutout, where the fade is still zero.
		assert_float(DrivetrainScript.retarder_torque(
				1.0, DrivetrainScript.RETARDER_CUTOUT_MS - 0.01, 50.0, gd.wheel_radius, free,
				rating)).is_equal(0.0)


func test_the_retarder_can_never_skid_the_driven_axle() -> void:
	# The guarantee: however long the retarder is held on, it cannot drive the driven axle past
	# RETARDER_SLIP_TARGET. It must be a SLIP limit and not a force limit — the first version capped
	# at mu * N * r, which bounds the saturated road torque, and a locked wheel is already making that
	# much, so it permitted a full skid (measured: slip 1.0 and 8 m/s^2). Integrated open-loop with no
	# road reaction pushing back, which is the worst case the wheel can ever see: a free wheel's
	# compliance, `delta / inertia`, for both the cap and the step.
	var dt := 1.0 / 60.0
	for spec in _truck_specs():
		var gd := spec.ground_drive
		var free := dt / gd.wheel_inertia
		var rating := DrivetrainScript.retarder_rating(spec)
		for v: float in [30.0, 22.0, 15.0, 8.0, 4.0, 2.0, -22.0, -8.0]:
			var omega: float = v / gd.wheel_radius
			for _tick in 200:
				var tau := DrivetrainScript.retarder_torque(1.0, v, omega, gd.wheel_radius, free, rating)
				omega = move_toward(omega, 0.0, tau * free)
			# Unsigned: braking slip is how far the wheel has fallen behind the ground, whichever way the
			# truck is pointing.
			var denom: float = maxf(absf(v), RayWheel.LOW_SPEED_FLOOR)
			var slip: float = (absf(v) - absf(omega) * gd.wheel_radius) / denom
			assert_float(slip) \
				.override_failure_message(
					"retarder skidded the axle to slip %f at %f m/s on %s" % [
						slip, v, spec.resource_path]) \
				.is_less_equal(DrivetrainScript.RETARDER_SLIP_TARGET + 1e-6)


func test_the_retarder_is_worth_feeling_on_every_shipped_truck() -> void:
	# The rating is only defensible if the number the docs quote is the number the constants make.
	# Fully faded in, the driven axle's torque over the wheel radius is a force and over the mass a
	# deceleration — flat road, no drag, the same arithmetic drivetrain.gd states, at the body's own
	# mass (a semi bobtail). The FLOOR is worth feeling, 0.5 for the firetruck, whose own mass is a
	# laden 12 t appliance's; the CEILING is a design limit — past ~1.6 an auxiliary brake stands in
	# for the foot brake instead of supplementing it.
	for spec in _truck_specs():
		var total: float = DrivetrainScript.retarder_rating(spec) * _rear_count(spec)
		var decel: float = total / spec.ground_drive.wheel_radius / spec.mass
		assert_float(decel) \
			.override_failure_message(
				"%s retards at only %.2f m/s^2 — the docs claim 0.5-1.6" % [
					spec.resource_path, decel]) \
			.is_between(0.5, 1.6)


func test_the_slip_cap_stays_a_backstop_and_not_the_operating_point() -> void:
	# At the previous rating the axle settled near 0.004 slip, so the cap was unreachable and the
	# "cannot lock a wheel" guarantee was only exercised open-loop. Pinned the other way round: at the
	# slip target the road can make strictly more force than the retarder ever demands, so the
	# equilibrium provably sits below it. Monotone, so it needs no inverse of the grip curve.
	for spec in _truck_specs():
		var rear: int = _rear_count(spec)
		var gd := spec.ground_drive
		var demand_n: float = DrivetrainScript.retarder_rating(spec) / gd.wheel_radius
		# Static rear-axle load off the spec's own geometry: the com sits between the axles, so
		# each axle carries the share proportional to the OTHER axle's distance from it.
		var front_z := 0.0
		var rear_z := 0.0
		for p in gd.wheel_positions:
			if RayWheel.is_rear_z(p.z):
				rear_z = maxf(rear_z, p.z)
			else:
				front_z = minf(front_z, p.z)
		var to_front: float = absf(spec.center_of_mass.z - front_z)
		var wheelbase: float = rear_z - front_z
		var rear_load_n: float = spec.mass * 9.8 * (to_front / wheelbase) / rear
		# Once per class the truck's fit takes, on dry asphalt: a less grippy class lowers mu.
		for cls in TyreCatalog.fitting(gd.tyre_fit):
			var mu: float = gd.mu_long * TyreClass.grip_response(cls, gd.tyre)[Surface.ASPHALT]
			var grip_at_target: float = VehicleSpec.sample_curve(
					gd.grip_curve, DrivetrainScript.RETARDER_SLIP_TARGET) * mu * rear_load_n
			assert_float(grip_at_target) \
				.override_failure_message(
					"%s on %s: the retarder demands %.0f N/wheel but the road only makes %.0f N at the slip cap, so the cap IS the operating point" % [
						spec.resource_path, cls.id, demand_n, grip_at_target]) \
				.is_greater(demand_n * 2.0)


func test_retarder_percentage_is_what_was_applied_over_the_rating() -> void:
	assert_float(DrivetrainScript.retarder_pct(300.0, 300.0)).is_equal(100.0)
	assert_float(DrivetrainScript.retarder_pct(150.0, 300.0)).is_equal(50.0)
	assert_float(DrivetrainScript.retarder_pct(0.0, 300.0)).is_equal(0.0)
	# Unsigned magnitude: SPN 520's negative convention is documented in the contract, not
	# encoded here, because a negative range would fill the generated bar backwards.
	assert_float(DrivetrainScript.retarder_pct(-150.0, 300.0)).is_equal(50.0)
	# Clamped to the contract range, and safe on a spec with no retarder.
	assert_float(DrivetrainScript.retarder_pct(9000.0, 300.0)).is_equal(100.0)
	assert_float(DrivetrainScript.retarder_pct(150.0, 0.0)).is_equal(0.0)


# --- drive-axle load ----------------------------------------------------------

func test_axle_load_is_the_suspension_force_in_kilograms() -> void:
	# A weight, not a mass lookup: whatever the rear springs were actually holding this tick.
	assert_float(TruckT.axle_load_kg(TruckT.GRAVITY * 5000.0)).is_equal_approx(5000.0, 1e-6)
	assert_float(TruckT.axle_load_kg(TruckT.GRAVITY * 11500.0)).is_equal_approx(11500.0, 1e-6)
	# Airborne: no force, no load. And it never reports a negative weight.
	assert_float(TruckT.axle_load_kg(0.0)).is_equal(0.0)
	assert_float(TruckT.axle_load_kg(-1000.0)).is_equal(0.0)
	# Monotone in force, which is what makes braking weight transfer visible on the bar.
	assert_float(TruckT.axle_load_kg(20000.0)).is_greater(TruckT.axle_load_kg(10000.0))


# --- the shipped truck specs --------------------------------------------------

func test_every_truck_specs_retarder_stays_an_auxiliary_brake() -> void:
	# The retarder is a braking torque on the driven axle with its own rating, checked on the specs
	# that carry it (the hand-built units included): it supplements the foot brake, so at full it
	# stays under the service brake's capacity on its own axle.
	var specs := _truck_specs()
	assert_int(specs.size()).override_failure_message("no truck specs found").is_greater(0)
	for spec in specs:
		var gd := spec.ground_drive
		var total_retarder := DrivetrainScript.retarder_rating(spec) * _rear_count(spec)
		var rear_brake := gd.axle_brake_torque(true) * _rear_count(spec)
		assert_float(total_retarder) \
			.override_failure_message("%s: the retarder has become a second service brake"
				% spec.resource_path) \
			.is_less(rear_brake)


func test_only_the_truck_declares_a_retarder() -> void:
	# A spec flag is only real on the spec the shipped SCENE loads — and it must be inert
	# everywhere else, or the 'retarder' input bit could change a car's driveline.
	var truck_paths := PackedStringArray()
	for spec in _truck_specs():
		assert_bool(spec.ground_drive.retarder_equipped) \
			.override_failure_message("%s must declare a retarder" % spec.resource_path).is_true()
		truck_paths.append(spec.resource_path)
	assert_int(truck_paths.size()).is_greater(0)

	var checked := 0
	for path in _spec_paths("res://src/vehicles"):
		if path in truck_paths:
			continue
		var spec: VehicleSpec = load(path)
		if spec.ground_drive == null:
			continue  # no running gear at all — the stronger form of "declares no retarder"
		checked += 1
		assert_bool(spec.ground_drive.retarder_equipped) \
			.override_failure_message("%s must not declare a retarder" % path).is_false()
	assert_int(checked).is_greater(0)


## Every *_spec.tres under `root`, recursively (the test_tractor sweep).
func _spec_paths(root: String) -> PackedStringArray:
	var out := PackedStringArray()
	var dir := DirAccess.open(root)
	if dir == null:
		return out
	for f in dir.get_files():
		if f.ends_with("_spec.tres"):
			out.append(root.path_join(f))
	for sub in dir.get_directories():
		out.append_array(_spec_paths(root.path_join(sub)))
	return out


# --- struct defaults ----------------------------------------------------------

func test_fresh_truck_telemetry_rests_part_charged_and_released() -> void:
	var t := TruckT.new()
	assert_float(t.air_primary).is_equal(TruckT.AIR_SPAWN_BAR)
	assert_float(t.air_secondary).is_equal(TruckT.AIR_SPAWN_BAR)
	assert_int(t.retarder_state).is_equal(0)
	assert_float(t.axle_load).is_equal(0.0)
	assert_bool(t.pto_state).is_false()
	assert_int(t.engine_load).is_equal(0)
	assert_float(t.engine_hours).is_equal(0.0)
	# A truck spawns able to drive away — the gate must not be on at spawn.
	assert_bool(TruckT.spring_brakes_applied(t.air_primary, t.air_secondary)).is_false()
	# The body signals rest at honest zeros, which is also exactly what a truck with no refuse
	# body publishes forever (the firetruck).
	assert_int(t.body_state).is_equal(Body.State.STOWED)
	assert_int(t.body_pos).is_equal(0)
	assert_bool(t.body_inhibit).is_false()
	assert_bool(t.body_bus).is_false()
	assert_int(t.hopper_load).is_equal(0)


# --- CiA 422 body: the gateway ------------------------------------------------
#
# bus_up decides whether the second network is powered at all; is_inhibited is computed from
# chassis state and published on the body network. Nothing else in this project crosses a bus
# boundary.

func test_the_body_network_is_powered_only_by_the_running_engine_and_the_pto() -> void:
	assert_bool(Body.bus_up(true, true)) \
		.override_failure_message("engine running and PTO in must power the body network").is_true()
	assert_bool(Body.bus_up(false, true)) \
		.override_failure_message("key off must take the body network down").is_false()
	assert_bool(Body.bus_up(true, false)) \
		.override_failure_message("the body supply is PTO-driven, so no PTO is no bus").is_false()
	assert_bool(Body.bus_up(false, false)).is_false()


func test_the_interlock_needs_stopped_parked_and_a_live_bus_together() -> void:
	var parked := Body.PARK_BRAKE_MIN + 0.4
	assert_bool(Body.is_inhibited(0.0, parked, true)) \
		.override_failure_message("stopped, parked and powered is the one case that may operate") \
		.is_false()
	assert_bool(Body.is_inhibited(0.0, parked, false)) \
		.override_failure_message("a down body network must inhibit — there is nothing to command") \
		.is_true()
	assert_bool(Body.is_inhibited(0.0, 0.0, true)) \
		.override_failure_message("the parking brake must be SET to swing the arm").is_true()
	assert_bool(Body.is_inhibited(Body.WALK_PACE_MS + 1.0, 1.0, true)) \
		.override_failure_message("holding the brake must not buy you an arm cycle at speed") \
		.is_true()


func test_the_interlock_allows_walking_pace_but_not_road_speed() -> void:
	var parked := 1.0
	# A refuse round is driven at walking pace between bins, so the threshold has to allow that.
	assert_bool(Body.is_inhibited(Body.WALK_PACE_MS * 0.5, parked, true)).is_false()
	assert_bool(Body.is_inhibited(Body.WALK_PACE_MS * 2.0, parked, true)).is_true()
	# Reversing up to a bin is the same case: the threshold is a speed, not a velocity.
	assert_bool(Body.is_inhibited(-Body.WALK_PACE_MS * 0.5, parked, true)).is_false()
	assert_bool(Body.is_inhibited(-Body.WALK_PACE_MS * 2.0, parked, true)) \
		.override_failure_message("reversing fast must inhibit exactly like driving fast").is_true()


# --- CiA 422 body: the state machine -----------------------------------------

const DT := 1.0 / 60.0  ## the locked physics tick, so these run the ticks the game runs


## Run `cmd` for `seconds` of ticks, uninhibited unless told otherwise.
func _run(unit: RefuseBody, cmd: int, seconds: float, inhibit := false) -> void:
	for _i in roundi(seconds / DT):
		unit.step(cmd, inhibit, DT)


func test_a_fresh_body_is_stowed_and_empty() -> void:
	var unit := Body.new()
	assert_float(unit.pos).is_equal(0.0)
	assert_int(unit.state).is_equal(Body.State.STOWED)
	assert_float(unit.hopper).is_equal(0.0)


func test_idle_holds_a_stowed_body_stowed() -> void:
	var unit := Body.new()
	_run(unit, Body.Cmd.IDLE, 2.0)
	assert_float(unit.pos).is_equal(0.0)
	assert_int(unit.state).is_equal(Body.State.STOWED)


func test_lift_raises_the_arm_and_saturates_at_the_top() -> void:
	var unit := Body.new()
	_run(unit, Body.Cmd.LIFT, Body.ARM_TRAVEL_SEC * 0.5)
	assert_int(unit.state).is_equal(Body.State.LIFTING)
	assert_float(unit.pos).is_between(0.4, 0.6)
	# Held at the top the mode is still Lift — there is no "Raised" state, and the arm must not
	# creep past full travel however long the command is held.
	_run(unit, Body.Cmd.LIFT, Body.ARM_TRAVEL_SEC * 2.0)
	assert_float(unit.pos).is_equal(1.0)
	assert_int(unit.state).is_equal(Body.State.LIFTING)


func test_the_arm_rises_at_the_pumps_flow_and_lowers_at_its_rate() -> void:
	# A fixed displacement: at idle (700 rpm) the flow is 700 / 1300 of rated, capped at 1 past it.
	assert_float(Body.pump_flow(Body.PUMP_RATED_ENGINE_RPM * 0.5)).is_equal_approx(0.5, 1e-6)
	assert_float(Body.pump_flow(Body.PUMP_RATED_ENGINE_RPM * 2.0)).is_equal(1.0)
	assert_float(Body.pump_flow(-100.0)).is_equal(0.0)
	var unit := Body.new()
	for _i in roundi(1.0 / DT):
		unit.step(Body.Cmd.LIFT, false, DT, 0.5)
	assert_float(unit.pos).is_equal_approx(0.5 / Body.ARM_TRAVEL_SEC, 1e-3)
	# Lowering is the arm's weight through the valve: the rated rate at any pump speed.
	var top := unit.pos
	for _i in roundi(0.25 / DT):
		unit.step(Body.Cmd.LOWER, false, DT, 0.0)
	assert_float(unit.pos).is_equal_approx(top - 0.25 / Body.ARM_TRAVEL_SEC, 1e-3)


func test_the_pump_draws_only_while_the_arm_rises() -> void:
	var unit := Body.new()
	_run(unit, Body.Cmd.LIFT, Body.ARM_TRAVEL_SEC * 0.5)
	assert_float(unit.pump_kw()).is_equal(Body.PUMP_KW)
	# At the top, holding: the load-sensing pump stands by.
	_run(unit, Body.Cmd.LIFT, Body.ARM_TRAVEL_SEC)
	assert_float(unit.pump_kw()).is_equal(0.0)
	# Lowering rides the arm's own weight down.
	_run(unit, Body.Cmd.LOWER, Body.ARM_TRAVEL_SEC * 0.5)
	assert_float(unit.pump_kw()).is_equal(0.0)
	# Inhibited, the arm freezes and the pump idles.
	_run(unit, Body.Cmd.LIFT, DT, true)
	assert_float(unit.pump_kw()).is_equal(0.0)


func test_dump_lifts_first_then_tips_and_fills_the_hopper_once() -> void:
	var unit := Body.new()
	# Dump implies the lift it needs: the arm travels up before anything tips.
	_run(unit, Body.Cmd.DUMP, Body.ARM_TRAVEL_SEC * 0.5)
	assert_int(unit.state) \
		.override_failure_message("a Dump from stowed must lift before it tips") \
		.is_equal(Body.State.LIFTING)
	assert_float(unit.hopper).is_equal(0.0)

	# At the top it tips, and the dwell is what completes the cycle.
	_run(unit, Body.Cmd.DUMP, Body.ARM_TRAVEL_SEC)
	assert_int(unit.state).is_equal(Body.State.DUMPING)
	assert_float(unit.hopper) \
		.override_failure_message("one completed dwell at the top is one completed cycle") \
		.is_equal(Body.HOPPER_PER_CYCLE)

	# Holding the command must NOT keep counting: one Dump selection is one cycle.
	_run(unit, Body.Cmd.DUMP, Body.DUMP_DWELL_SEC * 5.0)
	assert_float(unit.hopper) \
		.override_failure_message("holding Dump ticked the hopper up more than once") \
		.is_equal(Body.HOPPER_PER_CYCLE)


func test_held_dump_cannot_reload_the_truck_after_a_park_brake_interruption() -> void:
	var scene := load(CatalogScript.scene_of("garbage-truck")) as PackedScene
	var truck: TruckVehicle = auto_free(scene.instantiate())
	truck.display_only = true
	add_child(truck)
	var input := truck._display_input
	var t := truck.telemetry as TruckTelemetry
	input.key = InputRouter.KEY_IGNITION
	input.gear_auto = false
	input.handbrake = 1.0
	input.pto = true
	input.body_cmd = Body.Cmd.DUMP
	for _i in 480:
		truck._physics_process(DT)
	assert_int(t.body_pos).is_equal(100)
	assert_int(t.hopper_load).is_equal(13)
	assert_float(truck.mass).is_equal(truck.spec.mass + 625.0)

	input.handbrake = 0.0
	truck._physics_process(DT)
	assert_bool(t.body_inhibit).is_true()
	assert_int(t.body_pos).is_equal(100)
	input.handbrake = 1.0
	for _i in 90:
		truck._physics_process(DT)
	assert_bool(t.body_inhibit).is_false()
	assert_int(t.body_pos).is_equal(100)
	assert_int(t.hopper_load).is_equal(13)
	assert_float(truck.mass).is_equal(truck.spec.mass + 625.0)


func test_inhibition_cancels_partial_dwell_and_leaving_dump_rearms_even_when_inhibited() -> void:
	var unit := Body.new()
	_run(unit, Body.Cmd.LIFT, Body.ARM_TRAVEL_SEC)
	_run(unit, Body.Cmd.DUMP, Body.DUMP_DWELL_SEC * 0.5)
	unit.step(Body.Cmd.DUMP, true, DT)
	_run(unit, Body.Cmd.DUMP, Body.DUMP_DWELL_SEC - DT)
	assert_float(unit.hopper).is_equal(0.0)
	unit.step(Body.Cmd.DUMP, false, DT)
	assert_float(unit.hopper).is_equal(Body.HOPPER_PER_CYCLE)
	unit.step(Body.Cmd.LOWER, true, DT)
	assert_float(unit.pos).is_equal_approx(1.0, 1e-6)
	_run(unit, Body.Cmd.DUMP, Body.DUMP_DWELL_SEC)
	assert_float(unit.hopper).is_equal(2.0 * Body.HOPPER_PER_CYCLE)


func test_a_second_cycle_needs_the_command_to_leave_dump() -> void:
	var unit := Body.new()
	_run(unit, Body.Cmd.DUMP, Body.ARM_TRAVEL_SEC + Body.DUMP_DWELL_SEC + 0.5)
	assert_float(unit.hopper).is_equal(Body.HOPPER_PER_CYCLE)
	# Lower, then Dump again: a real second cycle, and the load adds up.
	_run(unit, Body.Cmd.LOWER, Body.ARM_TRAVEL_SEC + 0.5)
	assert_float(unit.pos).is_equal(0.0)
	_run(unit, Body.Cmd.DUMP, Body.ARM_TRAVEL_SEC + Body.DUMP_DWELL_SEC + 0.5)
	assert_float(unit.hopper).is_equal(Body.HOPPER_PER_CYCLE * 2.0)


func test_lower_and_idle_both_stow_the_arm() -> void:
	for cmd: int in [Body.Cmd.LOWER, Body.Cmd.IDLE]:
		var unit := Body.new()
		_run(unit, Body.Cmd.LIFT, Body.ARM_TRAVEL_SEC * 2.0)
		assert_float(unit.pos).is_equal(1.0)
		_run(unit, cmd, Body.ARM_TRAVEL_SEC * 0.5)
		assert_int(unit.state) \
			.override_failure_message("cmd %d must lower a raised arm" % cmd) \
			.is_equal(Body.State.LOWERING)
		_run(unit, cmd, Body.ARM_TRAVEL_SEC)
		assert_float(unit.pos).is_equal(0.0)
		assert_int(unit.state).is_equal(Body.State.STOWED)


func test_an_unknown_command_byte_stows_rather_than_sticking() -> void:
	var unit := Body.new()
	_run(unit, Body.Cmd.LIFT, Body.ARM_TRAVEL_SEC * 2.0)
	# The bus can send anything; the fallback must be the safe pose, not a stuck arm.
	_run(unit, 200, Body.ARM_TRAVEL_SEC * 2.0)
	assert_float(unit.pos).is_equal(0.0)
	assert_int(unit.state).is_equal(Body.State.STOWED)


func test_the_interlock_freezes_the_arm_where_it_stands_and_resumes_from_there() -> void:
	var unit := Body.new()
	_run(unit, Body.Cmd.LIFT, Body.ARM_TRAVEL_SEC * 0.5)
	var frozen := unit.pos
	# Frozen, not driven home: losing the PTO mid-lift leaves the arm up, which is what happens.
	_run(unit, Body.Cmd.LIFT, Body.ARM_TRAVEL_SEC * 2.0, true)
	assert_float(unit.pos) \
		.override_failure_message("the interlock moved the arm instead of refusing the command") \
		.is_equal(frozen)
	assert_int(unit.state).is_equal(Body.State.INHIBITED)
	# Clearing it resumes from the frozen position rather than restarting the travel.
	_run(unit, Body.Cmd.LIFT, DT * 2.0)
	assert_float(unit.pos).is_greater(frozen)
	assert_int(unit.state).is_equal(Body.State.LIFTING)


func test_the_interlock_cannot_be_beaten_by_holding_dump_at_the_top() -> void:
	var unit := Body.new()
	_run(unit, Body.Cmd.LIFT, Body.ARM_TRAVEL_SEC * 2.0)
	_run(unit, Body.Cmd.DUMP, Body.DUMP_DWELL_SEC * 10.0, true)
	assert_float(unit.hopper) \
		.override_failure_message("an inhibited body completed a dump cycle anyway") \
		.is_equal(0.0)
	assert_int(unit.state).is_equal(Body.State.INHIBITED)


func test_the_hopper_saturates_rather_than_wrapping() -> void:
	var unit := Body.new()
	# More cycles than it takes to fill it, so a wrap or an overflow shows up.
	for _i in 20:
		_run(unit, Body.Cmd.DUMP, Body.ARM_TRAVEL_SEC + Body.DUMP_DWELL_SEC + 0.5)
		_run(unit, Body.Cmd.LOWER, Body.ARM_TRAVEL_SEC + 0.5)
		assert_float(unit.hopper).is_between(0.0, 100.0)
	assert_float(unit.hopper).is_equal(100.0)


func test_reset_re_lays_the_body_empty() -> void:
	var unit := Body.new()
	_run(unit, Body.Cmd.DUMP, Body.ARM_TRAVEL_SEC + Body.DUMP_DWELL_SEC + 0.5)
	assert_float(unit.hopper).is_greater(0.0)
	unit.reset()
	assert_float(unit.pos).is_equal(0.0)
	assert_int(unit.state).is_equal(Body.State.STOWED)
	assert_float(unit.hopper) \
		.override_failure_message("respawn is the only way to empty the hopper — it must empty it") \
		.is_equal(0.0)


# --- CiA 422 body: the arm pose, written then read back ----------------------
#
# body_pos is computed back out of the mesh rotation the vehicle just wrote, so these two are
# halves of one round trip: if they disagree, the number and the picture disagree.

func test_the_arm_angle_and_the_published_position_round_trip() -> void:
	for pos01: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var pct := Body.arm_pos_pct(Body.arm_angle_rad(pos01))
		assert_float(pct) \
			.override_failure_message("pos %f did not survive the pose round trip" % pos01) \
			.is_equal_approx(pos01 * 100.0, 0.001)


func test_the_arm_swings_up_and_back_over_the_cab_from_below_the_authored_pose() -> void:
	# NEGATIVE rotation about the arm's own local X is up and back; a sign flip on either end would
	# swing the forks down through the road, or stow them in the air.
	assert_float(Body.ARM_DUMP_DEG) \
		.override_failure_message("the arm must rotate up over the cab, not down into the road") \
		.is_less(0.0)
	assert_float(Body.ARM_STOW_DEG) \
		.override_failure_message("stowed sits BELOW the authored pose, so it must be positive") \
		.is_greater(0.0)
	assert_float(Body.arm_angle_rad(1.0)).is_less(Body.arm_angle_rad(0.0))


func test_the_travel_stays_short_enough_not_to_clip_the_body() -> void:
	# Driving the first pass at -155 deg carried the arm through the cab instead of over it. There is
	# no cheap geometric predicate for "clips" without a physics query, so the shipped envelope is
	# pinned instead: an edit that doubles the travel back into the body has to be re-measured by
	# driving rather than reasoned about.
	assert_float(absf(Body.ARM_DUMP_DEG)) \
		.override_failure_message("this much travel clipped the arm through the body once already") \
		.is_less_equal(90.0)


func test_the_published_position_is_clamped_at_both_ends() -> void:
	# Both ends come from arm_angle_rad, not from a bare 0: stowed is no longer the authored
	# rotation, so hardcoding 0 here would silently re-couple the signal to the export.
	assert_float(Body.arm_pos_pct(Body.arm_angle_rad(0.0))).is_equal(0.0)
	assert_float(Body.arm_pos_pct(Body.arm_angle_rad(1.0))).is_equal(100.0)
	# The authored pose is PART WAY up now, and must publish as such rather than as stowed.
	assert_float(Body.arm_pos_pct(0.0)).is_between(1.0, 99.0)
	# A pose outside the travel (a hand-edited scene, a future limit) must not publish >100 or <0.
	assert_float(Body.arm_pos_pct(deg_to_rad(Body.ARM_DUMP_DEG * 2.0))).is_equal(100.0)
	assert_float(Body.arm_pos_pct(deg_to_rad(Body.ARM_STOW_DEG * 2.0))).is_equal(0.0)


# --- CiA 422 body: the hopper is mass, and mass is the only coupling ---------

func test_the_hopper_maps_to_a_real_payload_in_kilograms() -> void:
	assert_float(Body.hopper_mass_kg(0.0)).is_equal(0.0)
	assert_float(Body.hopper_mass_kg(100.0)).is_equal(Body.HOPPER_PAYLOAD_KG)
	assert_float(Body.hopper_mass_kg(50.0)).is_equal_approx(Body.HOPPER_PAYLOAD_KG * 0.5, 0.001)
	# Clamped, so a bad percentage cannot make the chassis lighter than empty or absurdly heavy.
	assert_float(Body.hopper_mass_kg(-20.0)).is_equal(0.0)
	assert_float(Body.hopper_mass_kg(400.0)).is_equal(Body.HOPPER_PAYLOAD_KG)


func test_a_full_hopper_is_a_payload_the_shipped_suspension_can_carry() -> void:
	# axle_load and engine_load report the mass coupling, which only works if the springs can hold the
	# loaded truck up: a payload past the suspension force cap would sit the chassis on its bump stops
	# and flatten the very signal it feeds.
	for spec in _truck_specs():
		var loaded := spec.mass + Body.HOPPER_PAYLOAD_KG
		var rear := _rear_count(spec)
		assert_int(rear).is_greater(0)
		# Worst case: the whole loaded weight on the rear axle (it never is, but the cap must hold).
		var per_wheel := loaded * 9.8 / float(rear)
		assert_float(per_wheel) \
			.override_failure_message(
				"a full hopper exceeds %s's suspension force cap — raising HOPPER_PAYLOAD_KG is a" \
				% spec.resource_path + " re-tune, not a free number") \
			.is_less(spec.ground_drive.max_suspension_force)
		# And it must stay inside the axle_load signal's own range, or the AXLE bar pins.
		assert_float(loaded).is_less(20000.0)


func test_the_shipped_garbage_truck_yields_a_refuse_body_rig() -> void:
	# Geometry is the declaration (TruckVehicle._find_rig): a regen that drops `Model/arm` or
	# `Model/body/trash` leaves a truck that publishes zeros on every body signal, and nothing fails.
	var truck := _truck_scene("garbage-truck") as TruckVehicle
	assert_object(truck).override_failure_message("the garbage truck must run TruckVehicle") \
		.is_not_null()
	truck._find_rig()
	assert_object(truck._body) \
		.override_failure_message("no Model/arm: the garbage truck has no refuse body").is_not_null()
	assert_object(truck._trash) \
		.override_failure_message("no Model/body/trash: hopper_load has no pile to show").is_not_null()
	truck.free()


# --- the North American variant: the trailer bus as a SUBTRACTION ---------------------
#
# The whole variant is one spec flag, so what has to be pinned is that the flag is a flag: real on
# both shipped specs with opposite values, off by default everywhere else, and a trailer COUPLED
# to the unit without it publishing honest zeros rather than a gap.


## The shipped scene of one truck variant, instantiated (freed by the caller).
func _truck_scene(variant: String) -> Node:
	var path := CatalogScript.scene_of(variant)
	assert_str(path).override_failure_message("no scene for '%s'" % variant).is_not_empty()
	return (load(path) as PackedScene).instantiate()


func test_the_north_american_unit_is_a_truck_family_BODY_variant() -> void:
	# A different tractor UNIT, not a different trailer, so it belongs to the V cycle and the E cycle
	# is untouched: one more truck-family entry through the same SemiTractor script.
	assert_str(CatalogScript.family_of(CONVENTIONAL)).is_equal("truck")
	assert_array(CatalogScript.variants_in_family("truck")).contains([CONVENTIONAL])
	# ...and it is not the family default, which stays the garbage truck.
	assert_str(CatalogScript.first_in_family("truck")).is_not_equal(CONVENTIONAL)
	var unit := _truck_scene(CONVENTIONAL)
	assert_object(unit as SemiScript) \
		.override_failure_message("the conventional must run the SemiTractor script").is_not_null()
	assert_bool(unit.has_method("cycle_implement")) \
		.override_failure_message("E would not cycle the conventional's trailer").is_true()
	unit.free()


func test_the_trailer_bus_flag_is_opposite_on_the_two_shipped_units() -> void:
	# The flag is only real on the spec the shipped scene loads, so both are read catalog -> scene ->
	# spec. Europe has the ISO 7638 data pair on pins 6 and 7; North America has no data pair at all
	# and puts trailer ABS on the power line instead.
	var by_variant := {}
	for variant in CatalogScript.variants_in_family("truck"):
		var unit := _truck_scene(variant)
		var spec: VehicleSpec = unit.get("spec")
		by_variant[variant] = spec.trailer_bus_equipped
		unit.free()
	assert_bool(by_variant.get("semi", false)) \
		.override_failure_message("the European cab-over must carry the ISO 11992 data pair") \
		.is_true()
	assert_bool(by_variant.get(CONVENTIONAL, true)) \
		.override_failure_message(
			"the conventional must NOT carry a trailer bus - that absence is the whole variant") \
		.is_false()
	# Every other truck in the family tows nothing, so none of them claims a connector either.
	for variant: String in by_variant:
		if variant == "semi":
			continue
		assert_bool(by_variant[variant]) \
			.override_failure_message("%s claims a trailer bus" % variant).is_false()
	# ...and off by default, so no vehicle anywhere can claim one by omission.
	assert_bool(VehicleSpec.new().trailer_bus_equipped).is_false()


func test_a_coupled_trailer_on_the_north_american_unit_publishes_honest_zeros() -> void:
	# Seed stale readings on every truck without the data pair. On the conventional
	# a real coupled and braking trailer also supplies fresh values the gate must reject.
	for variant in CatalogScript.variants_in_family("truck"):
		var unit := _truck_scene(variant) as TruckVehicle
		if unit.spec.trailer_bus_equipped:
			unit.free()
			continue
		var root: Node3D = auto_free(Node3D.new())
		add_child(root)
		unit.display_only = true
		root.add_child(unit)
		var t := unit.telemetry as TruckTelemetry
		var input := VehicleInput.new()
		var host := unit.get_node_or_null("FifthWheel") as TowHost
		if variant == CONVENTIONAL:
			for _i in TowHost.SPAWN_COUPLE_TICKS:
				unit._tick_extras(input, DT)
			(unit as SemiTractor).set_attachment("res://src/vehicles/truck/trailers/flatbed.tscn")
			assert_bool(host.is_coupled()).is_true()
			# The new trailer fills from the tractor before any pedal draw.
			var pressure := t.air_primary
			unit._tick_extras(input, DT)
			assert_float(t.air_primary).is_less(pressure)
			assert_float(host.trailer.brake_applied()).is_equal(0.0)
			input.brake = 1.0
		t.trailer_connected = true
		t.trailer_axle_load = 19766.0
		t.trailer_brake_demand = 55
		t.trailer_brake_applied = 40
		t.trailer_abs = true
		t.trailer_vdc = true
		unit._tick_extras(input, DT)
		if variant == CONVENTIONAL:
			assert_float(host.trailer.brake_applied()).is_greater(0.0)
		assert_bool(t.trailer_connected) \
			.override_failure_message(
				"%s: a coupled trailer must not claim on a unit with no data pair" % variant) \
			.is_false()
		assert_float(t.trailer_axle_load).is_equal(0.0)
		assert_int(t.trailer_brake_demand).is_equal(0)
		assert_int(t.trailer_brake_applied).is_equal(0)
		assert_bool(t.trailer_abs).is_false()
		assert_bool(t.trailer_vdc).is_false()
		# Zeros, not absences: the bridge walks to_bridge_dict, so the cluster keeps its shape.
		var d := t.to_bridge_dict()
		for key in ["trailer_connected", "trailer_axle_load", "trailer_brake_demand",
				"trailer_brake_applied", "trailer_abs", "trailer_vdc"]:
			assert_bool(d.has(key)) \
				.override_failure_message("%s: to_bridge_dict drops '%s'" % [variant, key]) \
				.is_true()
		if variant == CONVENTIONAL:
			host.uncouple()


func test_the_trailer_still_brakes_on_the_unit_with_no_bus() -> void:
	# The pneumatic lines are not the data pair: only the publishing goes dark, so the EBS11 demand
	# the trailer's own wheels brake with is computed the same way on both units.
	assert_float(TruckT.ebs11_demand(0.6, 0.0)).is_equal_approx(0.6, 1e-6)
	# ...and a coupled trailer draws air off either unit's reservoirs, for the same reason.
	assert_float(TruckT.trailer_air_draw(true, 0.0)).is_greater(0.0)


func test_the_j2497_lamp_is_one_mirrored_bit_and_nothing_else() -> void:
	# SAE J2497 / PLC4TRUCKS carries trailer ABS on the power line as LAMP ON / LAMP OFF, so the whole
	# North American trailer protocol is one contract "in" bool with its own flavor: no range (that
	# would generate a bar), no counterpart "out" signal (nothing in the game may source it), and no
	# local timer anywhere, exactly like the DM1 lamps.
	var data := _contract()
	var sig := data.get_signal_def("trailer_abs_lamp", "in")
	assert_object(sig).override_failure_message("trailer_abs_lamp is missing").is_not_null()
	assert_str(sig.type).is_equal("bool")
	assert_str(sig.flavor) \
		.override_failure_message("the North American boundary is its OWN flavor, not iso11992") \
		.is_equal("j2497")
	assert_array(sig.vehicles).is_equal(["truck"])
	assert_int(sig.range.size()) \
		.override_failure_message("a tell-tale must not generate a bar").is_equal(0)
	assert_bool(data.has_signal_def("trailer_abs_lamp", "out")) \
		.override_failure_message("nothing in the game may source this bit").is_false()
	# It is the WHOLE flavor: one signal, which is the contrast with iso11992's five.
	var j2497 := 0
	for s in data.signals:
		if s.flavor == "j2497":
			j2497 += 1
	assert_int(j2497) \
		.override_failure_message("j2497 must stay ONE signal - that is the subtraction") \
		.is_equal(1)
	# ...and the desc carries the lesson, where someone adding a second one would read it.
	assert_str(sig.desc).contains("bus silence")


## Worst forward-swing radius across every coupled trailer in the catalog, the same walk
## test_trailer.gd checks each trailer against the cab-over with — computed once here so a
## unit's gap is checked against the trailers' actual worst swing, not against the other unit.
func _worst_trailer_swing() -> float:
	var worst: Array = [0.0, ""]
	for path in TrailerCatalogScript.TRAILERS:
		if not TrailerCatalogScript.is_coupled(path):
			continue
		var trailer := (load(path) as PackedScene).instantiate() as Node3D
		TrailerSwing.worst_forward_swing(trailer, Transform3D.IDENTITY, worst)
		trailer.free()
	return worst[0]


func test_each_tractor_unit_clears_the_trailers_worst_swing() -> void:
	# Every trailer's forward corners swing about the kingpin on a radius that has to fit between
	# the kingpin and the rearmost cab structure. The requirement is physical per unit — its own
	# gap against the trailers' worst actual swing — not one unit pinned against the other's.
	var worst := _worst_trailer_swing()

	var semi := _truck_scene("semi")
	var cab: MeshInstance3D = semi.get_node("Body/Cab")
	var cabover_gap: float = FifthWheelScript.KINGPIN_LOCAL.z \
			- (cab.position.z + (cab.mesh as BoxMesh).size.z * 0.5)
	semi.free()
	assert_float(cabover_gap) \
		.override_failure_message(
			("the cab-over leaves %.3f m from kingpin to cab, which does not clear the trailers' "
			+ "%.3f m worst swing plus the %.2f m margin") % [cabover_gap, worst, SWING_MARGIN]) \
		.is_greater_equal(worst + SWING_MARGIN)

	var unit := _truck_scene(CONVENTIONAL)
	# Under the `FifthWheel` node, which sits at identity, so this position is still the datum in
	# chassis space — the same shape semi.tscn carries and test_trailer pins.
	var kingpin: Node3D = unit.get_node_or_null("FifthWheel/Kingpin")
	assert_object(kingpin) \
		.override_failure_message("conventional.tscn has no Kingpin marker").is_not_null()
	assert_vector((unit.get_node("FifthWheel") as Node3D).position) \
		.override_failure_message("the FifthWheel node is offset, so the marker is not the datum") \
		.is_equal(Vector3.ZERO)
	# The coupling plane may not move: every trailer is authored with its ground at y = -1.05 against
	# a plate top at y = 1.05, so a variant that raised or dropped it would float or bury them all.
	assert_float(kingpin.position.y) \
		.override_failure_message("the coupling plane is shared by every trailer - it cannot move") \
		.is_equal_approx(FifthWheelScript.KINGPIN_LOCAL.y, 1e-6)
	var sleeper: MeshInstance3D = unit.get_node("Body/Sleeper")
	var gap: float = kingpin.position.z \
			- (sleeper.position.z + (sleeper.mesh as BoxMesh).size.z * 0.5)
	unit.free()
	assert_float(gap) \
		.override_failure_message(
			("the conventional leaves %.3f m from kingpin to sleeper, which does not clear the "
			+ "trailers' %.3f m worst swing plus the %.2f m margin") % [gap, worst, SWING_MARGIN]) \
		.is_greater_equal(worst + SWING_MARGIN)

	var conv_spec: VehicleSpec = load("res://src/vehicles/truck/conventional_spec.tres")
	var semi_spec: VehicleSpec = load("res://src/vehicles/truck/semi_spec.tres")
	assert_float(_wheelbase(conv_spec)) \
		.override_failure_message("a bonneted conventional must be the longer-wheelbase unit") \
		.is_greater(_wheelbase(semi_spec))


## Front-to-rear axle distance off a spec's own anchors.
func _wheelbase(spec: VehicleSpec) -> float:
	var front := 0.0
	var rear := 0.0
	for p in spec.ground_drive.wheel_positions:
		front = minf(front, p.z)
		rear = maxf(rear, p.z)
	return rear - front
