extends GdUnitTestSuite
## A measurement command must exercise the requested pass before claiming a result.

const Measure := preload("res://tools/measure_vehicles.gd")
const Plough := preload("res://tools/measure_vehicles_plough.gd")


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
