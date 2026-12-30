extends GdUnitTestSuite
## `measure_grade`'s descent pass helpers: the hold's PI (`MeasureRig.PiHold`), the held gear, and
## the energy check's slip term and share.

const Measure := preload("res://tools/measure_grade.gd")
const MeasureRig := preload("res://tools/measure_rig.gd")
const DT := 1.0 / 60.0


## A foot-brake hold's PI with its integral at `integral`.
static func _hold(integral: float) -> MeasureRig.PiHold:
	var hold := MeasureRig.PiHold.new(0.15, 0.03)
	hold.integral = integral
	return hold


func test_the_hold_asks_nothing_under_its_speed() -> void:
	var hold := _hold(0.0)
	assert_float(hold.step(-2.0, DT)).is_equal(0.0)
	assert_float(hold.integral).is_equal(0.0)


func test_the_hold_answers_overspeed_in_proportion_and_integrates_it() -> void:
	var hold := _hold(0.2)
	var demand := hold.step(1.0, DT)
	assert_float(hold.integral).is_equal_approx(0.2 + 0.03 * DT, 1e-12)
	assert_float(demand).is_equal_approx(hold.integral + 0.15, 1e-12)


func test_the_hold_clamps_its_demand_and_its_integral() -> void:
	var hold := _hold(0.999)
	assert_float(hold.step(100.0, 1.0)).is_equal(1.0)
	assert_float(hold.integral).is_equal(1.0)
	# An integral wound to 1 bleeds off once under speed, the demand with it.
	hold = _hold(1.0)
	assert_float(hold.step(-1.0, 1.0)).is_equal_approx(0.82, 1e-12)
	assert_float(hold.integral).is_equal_approx(0.97, 1e-12)


func test_a_frozen_hold_keeps_its_integral() -> void:
	var hold := _hold(0.4)
	assert_float(hold.step(1.0, 1.0, true)).is_equal_approx(0.55, 1e-12)
	assert_float(hold.integral).is_equal(0.4)


func test_the_held_gear_is_the_lowest_under_the_upshift_point() -> void:
	var spec := VehicleSpec.new()
	spec.gear_ratios = PackedFloat32Array([4.0, 2.0, 1.0])
	spec.final_drive = 1.0
	spec.shift_up_rpm = 3000.0
	# rpm = omega * ratio * 60 / TAU: at 100 rad/s D1 reads 3820, D2 1910.
	assert_int(Measure.held_gear_for(spec, 100.0)).is_equal(2)
	assert_int(Measure.held_gear_for(spec, 200.0)).is_equal(3)
	assert_int(Measure.held_gear_for(spec, 1000.0)).is_equal(0)


func test_slip_loss_is_the_force_on_the_slip_velocity() -> void:
	# Braking: the patch is 1 m/s faster than the tread, the force opposes it.
	assert_float(Measure.slip_loss_w(-1000.0, 9.0, 1.0, 10.0)).is_equal_approx(1000.0, 1e-6)
	# Driving: the tread outruns the patch.
	assert_float(Measure.slip_loss_w(1000.0, 11.0, 1.0, 10.0)).is_equal_approx(1000.0, 1e-6)
	assert_float(Measure.slip_loss_w(-1000.0, 10.0, 1.0, 10.0)).is_equal_approx(0.0, 1e-6)
	# A side force against the patch's side velocity.
	assert_float(Measure.slip_loss_w(0.0, 10.0, 1.0, 10.0, -500.0, 0.2)).is_equal_approx(100.0, 1e-6)


func test_the_longest_descent_is_the_deepest_unbroken_fall_either_way() -> void:
	# Down 3 m over 2 steps, a rise, then down 5 m over 3; read backwards the 4 m rise is a descent.
	var h := PackedFloat32Array([10.0, 8.0, 7.0, 11.0, 9.0, 7.0, 6.0])
	assert_vector(Measure.longest_descent(h)).is_equal(Vector2(5.0, 3.0))
	assert_vector(Measure.longest_descent(PackedFloat32Array([0.0, 1.0, 2.0, 8.0]))).is_equal(
			Vector2(8.0, 3.0))
	assert_vector(Measure.longest_descent(PackedFloat32Array([4.0, 4.0]))).is_equal(Vector2.ZERO)


func test_the_heat_share_is_the_heat_over_what_the_rest_leaves() -> void:
	assert_float(Measure.heat_share(12.0, 9.0, 3.0)).is_equal_approx(1.0, 1e-6)
	assert_float(Measure.heat_share(12.0, 9.9, 3.0)).is_equal_approx(1.1, 1e-6)
	assert_bool(is_nan(Measure.heat_share(3.0, 1.0, 3.0))).is_true()
	# A retarder hold: the rest leaves the brakes under the tolerance of the drop, a residue.
	assert_bool(is_nan(Measure.heat_share(100.0, 0.0, 99.9))).is_true()


func test_the_gsrs_brake_power_is_table_11_over_ten_brakes() -> void:
	# 74,000 lb down 7 % at 31 mph: (5180 - 586.2) * 31 / 375 - 63.3 = 316.45 hp over the rig.
	assert_float(Measure.gsrs_brake_power_w(74000.0, 7.0, 31.0 * 1.609344)).is_equal_approx(
			316.45 * 745.7 / 10.0, 5.0)


func test_the_front_brake_share_is_the_front_force_at_the_road() -> void:
	var gd := GroundDriveSpec.new()
	gd.wheel_positions = PackedVector3Array([Vector3(-1, 0, -1.5), Vector3(1, 0, -1.5),
			Vector3(-1, 0, 1.2), Vector3(1, 0, 1.2)])
	gd.wheel_radius = 0.3
	gd.brake_torque = 1000.0
	assert_float(Measure.front_brake_share(gd)).is_equal_approx(0.5, 1e-6)
	gd.brake_bias_front = 0.7
	assert_float(Measure.front_brake_share(gd)).is_equal_approx(0.7, 1e-6)
	# A larger rear wheel turns the same torque into less force at the road.
	gd.wheel_radius_rear = 0.6
	assert_float(Measure.front_brake_share(gd)).is_equal_approx(0.7 / (0.7 + 0.3 / 2.0), 1e-6)


func test_a_check_verdict_scores_each_rise_against_its_tolerance() -> void:
	var mean := {"job": {"check": "mean", "t0": 50.0, "field": 150.0, "tol": 0.2},
			"hold": {"mean": {"mean": 170.0}}}
	var v := Measure.check_verdict(mean)
	assert_float(v["ratios"][0]).is_equal_approx(1.2, 1e-6)
	assert_int(v["ok"]).is_equal(1)
	var below := {"job": {"check": "below", "field": 149.7},
			"hold": {"units": {"powered": {"peak": 150.0}}}}
	assert_int(Measure.check_verdict(below)["ok"]).is_equal(0)
	var stops := {"job": {"check": "stops", "tol": 0.1}, "stops": [
			{"front_rise": 10.0, "front_expected": 10.0}, {"front_rise": 8.5, "front_expected": 10.0}]}
	v = Measure.check_verdict(stops)
	assert_int(v["n"]).is_equal(2)
	assert_int(v["ok"]).is_equal(1)
	assert_str(v["cell"]).is_equal("0.85-1.00")


func test_a_failed_runup_preserves_only_prior_console_stops() -> void:
	var host := Measure.new()
	host._dsc_mode = "stops"
	host._dsc_speed = 100.0 / 3.6
	host._t = Measure.DESCENT_RUNUP_S
	host._dsc_row = {"stops": []}
	host._report_runup_timeout(15.0)
	assert_array(host._dsc_rows).is_empty()
	host._dsc_row["stops"].append({"dist": 78.6})
	host._dsc_stop = 1
	host._dsc_doc = true
	host._report_runup_timeout(15.0)
	host._dsc_doc = false
	host._dsc_check = true
	host._report_runup_timeout(15.0)
	assert_array(host._dsc_rows).is_empty()
	host._dsc_check = false
	host._report_runup_timeout(15.0)
	assert_array(host._dsc_rows).contains_exactly([{"stops": [{"dist": 78.6}]}])
	host.free()


func test_short_holds_do_not_report_unobserved_gears_or_zero_distance() -> void:
	assert_str(Measure._distance_label(10.0)).is_equal("0.01")
	assert_str(Measure._distance_label(6000.0)).is_equal("6.0")
	assert_str(Measure._gear_range_label(Vector2i(Drivetrain.TOP_GEAR + 1, 0))).is_equal("n/a")
	assert_str(Measure._gear_range_label(Vector2i(6, 6))).is_equal("D6")
	assert_str(Measure._gear_range_label(Vector2i(3, 5))).is_equal("D3-D5")


func test_partial_stop_label_distinguishes_target_and_brake_control() -> void:
	assert_str(Measure._stop_label({})).is_equal("full-pedal stop")
	assert_str(Measure._stop_label({"to": 45.0})).is_equal("full-pedal stop to 45.0 km/h")
	assert_str(Measure._stop_label({"decel": 0.3, "to": 45.0})).is_equal("0.30 g stop to 45.0 km/h")


func test_brake_peak_and_end_can_both_be_below_ambient() -> void:
	var host := Measure.new()
	var left := RayWheel.new(Vector3(-1, 0, -1), true, true, null, 300.0)
	var right := RayWheel.new(Vector3(1, 0, -1), true, true, null, 300.0)
	host._dsc_shift = -5.0
	left.brake_temp = 12.0
	right.brake_temp = 17.0
	host._track("powered", [left, right])
	assert_float(host._dsc_units["powered"]["peak"]).is_equal(12.0)
	right.brake_temp = 10.0
	host._track("powered", [left, right])
	assert_float(host._dsc_units["powered"]["peak"]).is_equal(12.0)
	assert_float(host._dsc_units["powered"]["end"]).is_equal(7.0)
	host.free()


func test_parking_reports_the_final_gear_separately_from_the_request() -> void:
	var race := Measure.Catalog.spec_of("race")
	var sedan := Measure.Catalog.spec_of("sedan")
	assert_str(Measure._park_gear_note("pawl", race, Drivetrain.GEAR_N)) \
			.is_equal("  P requested, final gear N (no pawl)")
	assert_str(Measure._park_gear_note("pawl", sedan, Drivetrain.GEAR_P)) \
			.is_equal("  P requested, final gear P")
	assert_str(Measure._park_gear_note("pawl", sedan, Drivetrain.GEAR_N)) \
			.is_equal("  P requested, final gear N")
	assert_str(Measure._park_gear_note("hand", race, Drivetrain.GEAR_N)).is_empty()


func test_a_sliding_rig_cannot_borrow_the_previous_ramps_axle_load() -> void:
	var host := Measure.new()
	host._drive_share = 0.25
	assert_float(host._coupled_traction(1.0, 0.0, 0.0)).is_equal_approx(rad_to_deg(atan(0.25)), 1e-9)
	host._reset_ramp_settle()
	assert_str(Measure._angle_cell(host._coupled_traction(1.0, 0.0, 0.0))).is_equal("n/a")
	host.free()


func test_failed_ramps_are_distinct_from_a_successful_flat_launch() -> void:
	var host := Measure.new()
	assert_str(host._ramp_result(NAN, false)).is_equal("no climb measured")
	host._hold = 35.0
	assert_str(host._ramp_result(NAN, false)).is_equal("failed at 35.0 deg")
	assert_str(host._ramp_result(NAN, true)).contains("not held")
	host._hold = 0.0
	assert_str(host._ramp_result(0.0, false)).starts_with("climbed")
	assert_str(Measure._angle_cell(0.0)).is_equal("0.0 d")
	host.free()


func test_ramp_header_reflects_positive_pedal_precedence() -> void:
	var host := Measure.new()
	host._tc = true
	assert_str(host._ramp_throttle()).is_equal("slip-limited (tc)")
	host._pedal = 0.4
	assert_str(host._ramp_throttle()).is_equal("full at launch, then 40.0 % pedal")
	host.free()


func test_a_bridge_above_paint_has_bare_asphalt_grip_and_no_added_drag() -> void:
	var patch := MeasureRig.GripPatch.new()
	patch.surface = Surface.MUD
	var asphalt := Vector2(Surface.ref_grip(Surface.ASPHALT), 0.0)
	assert_vector(Measure._road_surface(Vector3.ZERO, [])).is_equal(asphalt)
	assert_vector(Measure._road_surface(Vector3.UP * 2.0, [patch])).is_equal(asphalt)
	assert_vector(Measure._road_surface(Vector3.ZERO, [patch])).is_equal(
			Vector2(Surface.ref_grip(Surface.MUD), Surface.drag(Surface.MUD)))
	patch.free()


func test_grade_commands_reject_incompatible_jobs_before_setup() -> void:
	for flag in ["hand", "cross"]:
		assert_str(Measure._command_error("sedan", ["park=5.7", flag, "rolled"])).contains("rolled")
	assert_str(Measure._command_error("doc=park", ["rolled"])).contains("rolled")
	assert_str(Measure._command_error("sedan", ["park=5.7", "rolled"])).is_empty()
	assert_str(Measure._command_error("sedan", ["park=5.7", "pawl", "rolled"])).is_empty()
	assert_str(Measure._command_error("sedan", ["climb", "grade=-8"])).contains("grade")
	assert_str(Measure._command_error("sedan", ["climb", "grade=0"])).is_empty()
	assert_str(Measure._command_error("tractor-kenney,semi,sedan", ["rollback", "tipper"])) \
			.contains("semi, sedan")
	assert_str(Measure._command_error("tractor-kenney,tractor-cvt", ["rollback", "tipper"])).is_empty()
	assert_str(Measure._command_error("all", ["tipper"])).contains("semi")


func test_explicit_zero_is_distinct_from_missing_and_malformed_pedal() -> void:
	var host := Measure.new()
	assert_float(host._ascent_pedal()).is_equal(1.0)
	host._pedal = 0.0
	assert_float(host._ascent_pedal()).is_zero()
	host.free()
	for mode in ["climb", "rollback"]:
		for bad in ["", "bad", "0x", "-0.1", "1.1", "1e999"]:
			assert_str(Measure._command_error("sedan", [mode, "pedal=" + bad])).contains("pedal")
		for valid in ["0", "0.25", "1"]:
			assert_str(Measure._command_error("sedan", [mode, "pedal=" + valid])).is_empty()


func test_stop_target_and_incomplete_series_keep_only_completed_trials() -> void:
	var host := Measure.new()
	assert_bool(host._stop_reached(Measure.STOP_SPEED)).is_false()
	assert_bool(host._stop_reached(-0.2)).is_true()
	host._dsc_job = {"to": 5.0}
	assert_bool(host._stop_reached(-5.0 / 3.6)).is_false()
	assert_bool(host._stop_reached(4.99 / 3.6)).is_true()
	host._dsc_stop = 1
	host._dsc_row = {"stops": [{"dist": 78.6}]}
	host._incomplete_series()
	assert_bool(host._incomplete_stops).is_true()
	assert_array(host._dsc_rows).contains_exactly([{"stops": [{"dist": 78.6}]}])
	host.free()


func test_cold_hold_has_room_and_time_independent_of_the_hot_distance() -> void:
	var host := Measure.new()
	host._dsc_mode = "cold"
	host._dsc_speed = 60.0 / 3.6
	host._dsc_dist = 160.0
	assert_float(Measure._cold_length(host._dsc_speed)).is_equal(1500.0)
	host._dsc_length = 1160.0
	assert_float(host._cold_layout(host._dsc_speed, 160.0)).is_equal(1500.0)
	host._dsc_length = 1170.0
	assert_float(host._cold_layout(host._dsc_speed, 170.0)).is_equal(1170.0)
	host._t = 29.0
	assert_bool(host._hold_failed(483.0)).is_false()
	assert_bool(host._hold_failed(-2.0)).is_true()
	host._t = Measure.DESCENT_COLD_S
	assert_bool(host._hold_failed(503.0)).is_false()
	assert_bool(host._hold_failed(1.0)).is_true()
	host._dsc_mode = "foot"
	assert_bool(host._hold_failed(1.0)).is_true()
	host.free()


func test_front_estimate_removes_only_trailer_friction_before_splitting() -> void:
	var check := {"left": 4148700.0, "brakes": 4137900.0, "trailer_brakes": 2254600.0}
	assert_float(Measure._front_rise_estimate(check, 0.5, 2050.0, 36000.0)).is_equal_approx(26.25, 0.01)
	assert_float(check["left"]).is_equal(4148700.0)
	assert_float(check["brakes"]).is_equal(4137900.0)
	check["trailer_brakes"] = 0.0
	assert_float(Measure._front_rise_estimate(check, 0.5, 2050.0, 36000.0)).is_equal_approx(57.56, 0.01)
