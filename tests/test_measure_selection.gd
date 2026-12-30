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
