extends GdUnitTestSuite
## A measurement command must exercise the requested pass before claiming a result.

const Measure := preload("res://tools/measure_vehicles.gd")
const Plough := preload("res://tools/measure_vehicles_plough.gd")
const AirLoss := preload("res://tools/measure_air_loss.gd")
const Arm := preload("res://tools/measure_vehicles_arm.gd")
const SemiLaunch := preload("res://tools/measure_semi_launch.gd")


func test_plough_defaults_and_explicit_choices() -> void:
	var plough := "res://src/vehicles/tractor/implements/plough.tscn"
	var harrow := "res://src/vehicles/tractor/implements/harrow.tscn"
	assert_array(Plough.select_implements(["plough"])).contains_exactly([plough, harrow])
	assert_array(Plough.select_implements(["plough", "course"])).contains_exactly([plough])
	assert_array(Plough.select_implements(["plough", "governor", "trailer=HARROW"])) \
			.contains_exactly([harrow])
	assert_array(Plough.select_implements(["plough", "course", "trailer=", "trailer=harrow"])) \
			.contains_exactly([harrow])


func test_explicit_plough_filter_needs_a_mounted_draft_machine() -> void:
	for implement in ["mower", "harow", "farm_tipper", "none", ""]:
		assert_array(Plough.select_implements(["plough", "governor", "trailer=" + implement])).is_empty()
	assert_array(Plough.select_implements(["plough", "course", "trailer=harrow", "trailer="])).is_empty()


func test_tracking_summary_distinguishes_unmeasured_and_skipped_runs() -> void:
	var skipped := {"tracking": {"skipped": true}}
	var measured := {"tracking": {"skipped": false, "pass": true}}
	assert_str(Measure.tracking_summary([{"governor": []}, {}], 0, 0)).is_empty()
	assert_str(Measure.tracking_summary([skipped], 0, 0)).is_equal("no tracking measurements (1 skipped)")
	assert_str(Measure.tracking_summary([measured, skipped], 0, 0)) \
			.is_equal("all vehicles tracked straight in completed runs (1 measured, 1 skipped)")


func test_tracking_preserves_the_ci_verdict_phrases() -> void:
	var passed := {"tracking": {"skipped": false, "pass": true}}
	var failed := {"tracking": {"skipped": false, "pass": false}}
	assert_str(Measure.tracking_summary([passed], 0, 0)).is_equal("all vehicles tracked straight")
	assert_str(Measure.tracking_summary([failed], 1, 0)).is_equal("1 vehicle(s) with a tracking FAIL")
	assert_str(Measure.tracking_summary([failed], 0, 1)) \
			.is_equal("all vehicles tracked straight except 1 known FAIL(s)")


func test_surface_labels_follow_the_active_probe() -> void:
	var host := Measure.new()
	assert_str(host._tyre_surface_label(-1)).is_equal("bare ground")
	assert_str(host._tyre_surface_label(Surface.SAND)).is_equal(Surface.display_name(Surface.SAND))
	for course in [false, true]:
		var flags := PackedStringArray(["plough"])
		if course:
			flags.append("course")
		var probe := Plough.new(host, flags, 0.0, [], 0, false, 1, 0.0, null,
				Callable(), Callable(), Callable(), Callable(), Callable())
		host._probe = probe
		var ground := "level 1's field with light soil bands" if course else "level 1's field"
		assert_str(host._tyre_surface_label(-1)).is_equal(ground)
		assert_str(probe.strip_label()).starts_with(ground)
		if course:
			assert_str(probe.strip_label()).contains("%.0f s timeout" % Plough.COURSE_TIMEOUT_S)
	host.free()


func test_same_second_sweeps_keep_each_report_and_the_import_guard() -> void:
	var root := create_temp_dir("sweeps")
	var dir := root.path_join("specs_sweep")
	for suffix in ["", "-2", "-3"]:
		var path := Measure._sweep_path(dir, "stamp")
		assert_str(path).is_equal(dir.path_join("stamp%s.md" % suffix))
		assert_bool(Measure.MeasureRig.write_report(path, "load — " + suffix)).is_true()
	assert_bool(FileAccess.file_exists(root.path_join(".gdignore"))).is_true()
	for suffix in ["", "-2", "-3"]:
		var path := dir.path_join("stamp%s.md" % suffix)
		assert_str(FileAccess.get_file_as_string(path)).is_equal("load — " + suffix)


func test_report_writer_rejects_a_directory_as_the_output_file() -> void:
	var dir := create_temp_dir("blocked/specs_sweep/report.md")
	assert_bool(Measure.MeasureRig.write_report(dir, "unwritable")).is_false()
	assert_bool(DirAccess.dir_exists_absolute(dir)).is_true()


func test_course_cannot_silently_replace_the_governor_gate() -> void:
	assert_array(Plough.select_implements(["plough", "course", "governor"])).is_empty()
	assert_array(Plough.select_implements(["plough", "governor", "course", "trailer=harrow", "strict"])) \
			.is_empty()
	assert_array(Plough.select_implements(["plough", "course", "pto"])).has_size(1)
	assert_array(Plough.select_implements(["plough", "governor"])).has_size(2)


func test_hitch_accepts_carried_and_bare_choices_only() -> void:
	for choice in ["", "none", "bobtail", "spreader", "plough", "harrow", "mower"]:
		assert_bool(Measure.HitchPass.valid_filter(choice)).is_true()
	for choice in ["farm_tipper", "mowre", "box"]:
		assert_bool(Measure.HitchPass.valid_filter(choice)).is_false()


func test_air_loss_requires_an_entire_list_of_trucks() -> void:
	assert_array(AirLoss._truck_variants("all")).contains_exactly(AirLoss.ALL_VARIANTS)
	assert_array(AirLoss._truck_variants("semi,firetruck")).contains_exactly(["semi", "firetruck"])
	assert_array(AirLoss._truck_variants("sedan")).is_empty()
	assert_array(AirLoss._truck_variants("semi,sedan")).is_empty()


func test_air_loss_needs_a_trailer_only_on_a_tractor_unit() -> void:
	var probe := AirLoss.new()
	probe._car = TruckVehicle.new()
	probe._check_rig()
	assert_str(probe._fail).is_empty()
	probe._car.free()
	probe._car = SemiTractor.new()
	var hitch := TowHost.new()
	probe._car.add_child(hitch)
	hitch.trailer = TowedBody.new()
	probe._check_rig()
	assert_str(probe._fail).is_empty()
	hitch.trailer.free()
	hitch.trailer = null
	probe._check_rig()
	assert_str(probe._fail).is_equal("semi has no coupled trailer")
	probe._car.free()
	probe.free()


func test_semi_launch_checks_the_fitted_body_including_intentional_bobtail() -> void:
	var probe := SemiLaunch.new()
	var hitch := TowHost.new()
	assert_str(probe._rig_error(hitch)).contains("found bobtail")
	hitch.trailer = (load(TrailerCatalog.first()) as PackedScene).instantiate() as TowedBody
	assert_str(probe._rig_error(hitch)).is_empty()
	probe._parse_trailer_arg(["semi", "trailer=tipper"])
	assert_str(probe._rig_error(hitch)).contains("tipper.tscn")
	probe._parse_trailer_arg(["semi", "trailer=bobtail"])
	assert_str(probe._rig_error(hitch)).contains("expected bobtail")
	hitch.trailer.free()
	hitch.trailer = null
	assert_str(probe._rig_error(hitch)).is_empty()
	assert_str(probe._rig_error(null)).contains("missing fifth wheel")
	hitch.free()
	probe.free()


func test_refuse_arm_endpoint_wins_on_the_deadline_tick() -> void:
	var limit := Arm.ARM_TIMEOUT_S
	assert_int(Arm._stage_result(0, 0, 0.0)).is_equal(Arm.StageResult.RUNNING)
	assert_int(Arm._stage_result(0, 0, Arm.ARM_SETTLE_S)).is_equal(Arm.StageResult.COMPLETE)
	assert_int(Arm._stage_result(1, 99, limit - 0.01)).is_equal(Arm.StageResult.RUNNING)
	assert_int(Arm._stage_result(1, 99, limit)).is_equal(Arm.StageResult.TIMEOUT)
	assert_int(Arm._stage_result(1, 100, limit)).is_equal(Arm.StageResult.COMPLETE)
	assert_int(Arm._stage_result(2, 1, limit)).is_equal(Arm.StageResult.TIMEOUT)
	assert_int(Arm._stage_result(2, 0, limit)).is_equal(Arm.StageResult.COMPLETE)


func test_peak_keeps_first_matching_gear_and_rpm_until_next_pass() -> void:
	var host := Measure.new()
	host._sample_peak(10.0, 1, 4000.0)
	host._sample_peak(20.0, 2, 6000.0)
	host._sample_peak(20.0, 3, 4500.0)
	host._sample_peak(19.0, 3, 4200.0)
	assert_float(host._peak).is_equal(20.0)
	assert_int(host._peak_gear).is_equal(2)
	assert_float(host._peak_rpm).is_equal(6000.0)
	host._car = BaseVehicle.new()
	host._car.spec = VehicleSpec.new()
	host._reset_pass(Measure.Phase.ACCEL)
	host._sample_peak(0.0, 1, 800.0)
	assert_float(host._peak).is_equal(0.0)
	assert_int(host._peak_gear).is_equal(1)
	assert_float(host._peak_rpm).is_equal(800.0)
	host._car.free()
	host.free()


func test_report_distinguishes_unsourced_figures_from_missed_measurements() -> void:
	var host := Measure.new()
	var entry := {"variant": "example", "family": "car", "accel_setup": "manual, held in D1",
			"marks": {50.0: 3.25, "quarter": Vector2(16.25, 125.5)}, "top_label": "top (time cap)",
			"top_kmh": 130.0, "top_gear": 1, "top_rpm": 6500.0, "dist": 450.0, "run_length": 5800.0,
			"ran_out": false, "balance": {"tyre": 0.0, "applied": 0.0, "declared": 0.0, "rake": 0.0, "net": 0.0}}
	assert_array(host._report_lines(entry)).contains([
			"| acceleration setup | manual, held in D1 | — |",
			"| 0-50 km/h | 3.25 s | no figure |",
			"| quarter mile | 16.25 s @ 125.5 km/h | no figure |",
			"| top (time cap) | 130.0 km/h, gear 1 @ 6500 rpm | no figure |"])
	var ref := {"marks_s": {"100": 8.5}, "quarter_mile_s": 16.5, "top_speed_kmh": 200.0}
	host._reference["example"] = ref
	assert_array(host._report_lines(entry)).contains([
			"| 0-50 km/h | 3.25 s | not reached |",
			"| 0-100 km/h | not reached | 8.5 s |",
			"| quarter mile | 16.25 s @ 125.5 km/h | 16.5 s |",
			"| top (time cap) | 130.0 km/h, gear 1 @ 6500 rpm | 200 km/h |"])
	host._sweep.append(entry)
	assert_str(host._top_table()[-1]).ends_with(" / 16.5 s |")
	ref["quarter_mile_kmh"] = 124.0
	assert_str(host._top_table()[-1]).ends_with(" / 16.5 s at 124 km/h |")
	assert_array(host._report_lines(entry)).contains(["| quarter mile | 16.25 s @ 125.5 km/h | 16.5 s @ 124 km/h |"])
	ref.erase("quarter_mile_s")
	assert_array(host._report_lines(entry)).contains(["| quarter mile | 16.25 s @ 125.5 km/h | 124 km/h |"])
	host.free()


func test_coast_counts_the_starting_solve_and_only_the_force_beyond_rolling() -> void:
	var host := Measure.new()
	var car := BaseVehicle.new()
	host._car = car
	car.spec = VehicleCatalog.spec_in(VehicleCatalog.scene_of("sedan"))
	car.drive = WheelDrive.new(car, car.spec)
	car.drivetrain = Drivetrain.new(car.spec)
	car.drivetrain.gear_byte = 1
	car.drivetrain.coupling_state = Drivetrain.CouplingState.SLIPPING
	var wheel := car.wheels[0]
	wheel.force_long = -120.0
	wheel.force_roll = -20.0
	host._begin_coast(12.0)
	assert_int(host._coast_ticks).is_equal(1)
	assert_float(host._coast_tyres).is_equal(100.0)
	assert_float(host._coast_crank_kg).is_zero()
	# A driving wheel can give back force. Keep its sign through the average.
	wheel.force_long = 10.0
	car.drivetrain.coupling_state = Drivetrain.CouplingState.LOCKED
	host._t = 0.5
	host._tick_coast()
	assert_int(host._coast_ticks).is_equal(2)
	assert_int(host._coast_locked).is_equal(1)
	assert_float(host._coast_crank_kg).is_greater(0.0)
	assert_float(host._coast_tyres).is_equal(70.0)
	host._begin_coast(8.0)
	assert_int(host._coast_ticks).is_equal(1)
	assert_int(host._coast_locked).is_equal(1)
	assert_float(host._coast_tyres).is_equal(-30.0)
	car.free()
	host.free()


func test_coast_report_keeps_road_forces_when_the_fixed_ratio_model_cannot_apply() -> void:
	var host := Measure.new()
	var coast := {"v0_kmh": 30.0, "v1_kmh": 20.0, "t": 5.0, "decel": 0.56, "decel_g": 0.057,
			"force_n": 560.0, "mass": 1000.0, "declared_n": 200.0, "tyres_n": 360.0}
	var entry := {"variant": "tractor-cvt", "family": "tractor", "coast": coast, "coast_contacts": "none"}
	assert_array(host._report_lines(entry)).contains([
			"| coast model | fixed-ratio overrun estimate unavailable for CVT | — |",
			"| coast road forces | declared 200 N + tyre retardation excluding rolling 360 N = 560 N | — |"])
	host.free()


func test_launch_reads_shaft_speed_when_the_smaller_front_wheels_engage() -> void:
	var host := Measure.new()
	var car := BaseVehicle.new()
	host._car = car
	car.spec = VehicleCatalog.spec_in(VehicleCatalog.scene_of("tractor-kenney"))
	car.drive = WheelDrive.new(car, car.spec)
	var gd := car.spec.ground_drive
	var input := VehicleInput.new()
	for w in car.wheels:
		w.omega = 8.0 / w.wheel_radius
	# The foot brake engages the front axle. At equal tread speeds its faster
	# wheels cannot raise the speed of the common shaft.
	for brake in [0.0, 1.0, 0.0]:
		input.brake = brake
		car.drive.drive_omega(gd, input)
		assert_bool(car.wheels[0].driven).is_equal(brake > 0.0)
		var shaft := 8.0 / gd.drive_radius()
		assert_float(host._wheel_rpm(1)).is_equal_approx(
				Drivetrain.wheel_engine_rpm(car.spec, shaft, 1), 1e-6)
	car.free()
	host.free()


func test_launch_dwell_and_slip_count_only_ticks_in_the_reported_state() -> void:
	var host := Measure.new()
	var car := BaseVehicle.new()
	host._car = car
	car.spec = VehicleCatalog.spec_in(VehicleCatalog.scene_of("race"))
	car.telemetry = VehicleTelemetry.new()
	car.drivetrain = Drivetrain.new(car.spec)
	var dt := car.drivetrain
	var hz := Engine.physics_ticks_per_second
	host._gate = {"gear": 1, "first_tick": 1, "dwell_min": INF, "shifts": []}
	host._trace_ticks = hz
	dt.gear_byte = 2
	dt.coupling_state = Drivetrain.CouplingState.SLIPPING
	dt.coupling_torque = 40.0
	host._sample_handover()
	var first: Dictionary = host._gate["shifts"][0]
	assert_float(host._gate["dwell_min"]).is_equal(float(hz - 1) / hz)
	assert_bool(first.has("slip_s")).is_false()
	host._trace_ticks += 1
	dt.coupling_state = Drivetrain.CouplingState.LOCKED
	dt.coupling_torque = -50.0
	host._sample_handover()
	assert_float(first["slip_s"]).is_equal(1.0 / hz)
	assert_float(first["tc_peak"]).is_equal(50.0)
	host._trace_ticks = hz * 2
	dt.gear_byte = 3
	host._sample_handover()
	assert_float(host._gate["shifts"][1]["slip_s"]).is_zero()
	assert_int(host._gate["dwell_gear"]).is_equal(1)
	car.free()
	host.free()


func test_opposite_shifts_exactly_one_second_apart_clear_the_hunting_gate() -> void:
	var shifts := [{"from": 1, "to": 2, "t": 0.0}, {"from": 2, "to": 1, "t": 0.0}]
	var t := 0.0
	for tick in range(1, 176):
		t += 1.0 / 60.0
		if tick == 115:
			shifts[0]["t"] = t
	shifts[1]["t"] = t
	assert_bool(Measure._hunting_gate(shifts)[0]).is_true()
	shifts[1]["t"] = t - 1.0 / 60.0
	assert_bool(Measure._hunting_gate(shifts)[0]).is_false()


func test_pulse_mean_excludes_a_new_period_at_or_after_the_endpoint() -> void:
	for end in [Measure.PULSE_S, Measure.PULSE_S + 1.0 / 60.0]:
		var host := Measure.new()
		for i in 30:
			assert_float(host._pulse_pedal(i + 1.0 / 60.0, 0.25)).is_equal(1.0)
			assert_float(host._pulse_pedal(i + 0.5, 0.9)).is_zero()
		assert_float(host._pulse_pedal(end, 0.8)).is_equal(1.0)
		assert_int(host._cr_periods).is_equal(30)
		assert_float(host._cr_duty_sum).is_equal(7.5)
		host.free()


func test_pulse_mean_includes_a_partial_period_once_and_respects_fixed_duty() -> void:
	var host := Measure.new()
	host._pulse_period = 7.0
	host._pulse_duty = 0.5
	for i in 5:
		assert_float(host._pulse_pedal(7.0 * i + 0.1, 0.0)).is_equal(1.0)
	assert_float(host._pulse_pedal(Measure.PULSE_S, 0.0)).is_equal(1.0)
	assert_int(host._cr_periods).is_equal(5)
	assert_float(host._cr_duty_sum).is_equal(2.5)
	host.free()


func test_wind_failures_keep_one_base_row_and_identify_each_approach() -> void:
	var host := Measure.new()
	host._current = {"variant": "sedan", "cruise": []}
	host._cr_target = 25.0
	host._record_unheld_cruise(5.0)
	host._cr_air = Measure.Air.HEAD
	assert_str(host._cruise_label()).starts_with("into ")
	host._record_unheld_cruise(4.0)
	host._cr_air = Measure.Air.TAIL
	assert_str(host._cruise_label()).starts_with("with ")
	host._record_unheld_cruise(6.0)
	assert_array(host._current["cruise"]).contains_exactly([{"kmh": 90.0, "held": false,
			"now_kmh": 18.0}])
	host._sweep.append(host._current)
	assert_str(host._wind_table().back()).starts_with("| `sedan` | 90 | not held | not held | not held |")
	host.free()


func test_failed_resettle_keeps_the_first_hold() -> void:
	var host := Measure.new()
	host._current = {"cruise": [{"held": true}]}
	host._cr_settled = true
	host._record_unheld_cruise(10.0)
	assert_array(host._current["cruise"]).contains_exactly([{"held": true}])
	host.free()


func test_crosswind_marks_allow_clock_roundoff_without_taking_an_early_tick() -> void:
	var elapsed := 37.5
	for tick in range(1, 121):
		elapsed += 1.0 / 60.0
		if tick in [59, 60, 119, 120]:
			var mark := 1.0 if tick <= 60 else 2.0
			assert_bool(Measure._xwind_due(elapsed - 37.5, mark)).is_equal(tick == int(mark * 60))
	for mark: float in Measure.XWIND_MARKS + [Measure.XWIND_S]:
		assert_bool(Measure._xwind_due(mark - 2e-9, mark)).is_false()
		assert_bool(Measure._xwind_due(mark - 1e-9, mark)).is_true()
		assert_bool(Measure._xwind_due(mark, mark)).is_true()


## A comparison needs two independent builds. Rear grip is copied onto the wheels at setup,
## while the engine reads inertia via the drivetrain's spec. Check both sides of a respawn.
func test_hatch_measurement_overrides_reach_only_the_requested_build() -> void:
	var host := Measure.new()
	var stock := Measure.MeasureRig.spawn(self, "hatchback-sports") as BaseVehicle
	var inertia := stock.spec.engine_inertia
	var grip := stock.spec.ground_drive.rear_lat_grip
	host._engine_inertia = inertia * 1.1
	host._rear_lat_grip = grip * 0.9
	var trial := Measure.MeasureRig.spawn(self, "hatchback-sports", host._spec_overrides) as BaseVehicle
	for respawning in [false, true]:
		if respawning:
			trial.respawn()
		assert_float(stock.drivetrain.spec.engine_inertia).is_equal(inertia)
		assert_float(stock.spec.ground_drive.rear_lat_grip).is_equal(grip)
		assert_float(trial.drivetrain.spec.engine_inertia).is_equal(host._engine_inertia)
		var rear := 0
		for wheel in trial.drive.wheels:
			if wheel.is_rear:
				assert_float(wheel.axle_lat_grip).is_equal(host._rear_lat_grip)
				rear += 1
		assert_int(rear).is_equal(2)
	Measure.MeasureRig.free_body(self, trial)
	Measure.MeasureRig.free_body(self, stock)
	host.free()


## Prepare both hatches before solving either. A shared ratio, or reading it at the predicted
## crank speed instead of the start speed, changes the axle torque or the TC allowance.
func test_private_hatch_converter_reaches_tc_and_the_solve_across_respawn() -> void:
	var stock := Measure.MeasureRig.spawn(self, "hatchback-sports") as BaseVehicle
	var trial := Measure.MeasureRig.spawn(self, "hatchback-sports", func(body: BaseVehicle) -> void:
		Measure.MeasureRig.own_ground_drive(body)
		body.spec.converter_stall_ratio = 2.0) as BaseVehicle
	assert_float(stock.spec.converter_stall_ratio).is_equal(1.0)
	assert_float(BrakeSizing.stall_hold_margin(stock.spec)).is_greater_equal(1.0)
	assert_float(BrakeSizing.stall_hold_margin(trial.spec)).is_less(1.0)
	var g := Drivetrain.ratio_for_byte(stock.spec, 1)
	for sr: float in [0.0, 0.45]:
		if sr > 0.0:
			stock.respawn()
			trial.respawn()
		var a := stock.drivetrain
		var b := trial.drivetrain
		var spin := stock.spec.idle_rpm / Drivetrain.RADS_TO_RPM * sr / g
		for dt: Drivetrain in [a, b]:
			dt.process(1.0 / 60.0, 1.0, spin, spin * dt.road_radius, 1, false)
			assert_bool(dt.converting).is_true()
		# A held shaft gives both cranks the same load. Only the turbine multiplies it.
		var factor := 2.0 if sr == 0.0 else 1.5
		assert_float(a.tcs_drive_torque()).is_greater(0.0)
		assert_float(b.tcs_drive_torque()).is_equal_approx(factor * a.tcs_drive_torque(), 1e-6)
		var held := func(_torque: float) -> float: return spin
		var axle := a.couple(Callable(), held)
		assert_float(axle).is_greater(0.0)
		assert_float(b.couple(Callable(), held)).is_equal_approx(factor * axle, 1e-6)
		assert_float(b.rpm).is_equal(a.rpm)
	Measure.MeasureRig.free_body(self, trial)
	Measure.MeasureRig.free_body(self, stock)
