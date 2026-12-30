extends GdUnitTestSuite
## A measurement command must exercise the requested pass before claiming a result.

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
