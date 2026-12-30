extends GdUnitTestSuite
## Level.has_spawn_for: the same walk `_spawn_vehicle` uses to find (or refuse) a VehicleSpawn,
## exposed so the vehicle selector can refuse DRIVE with a reason instead of `_spawn_vehicle`
## silently `push_error`-ing and leaving the old vehicle in place.

func _level_with_spawn(types: PackedStringArray) -> Level:
	var level := auto_free(Level.new()) as Level
	var spawn := VehicleSpawn.new()
	spawn.vehicle_types = types
	level.add_child(spawn)
	add_child(level)
	return level


func test_has_spawn_for_true_when_a_spawn_accepts_the_family() -> void:
	var level := _level_with_spawn(PackedStringArray(["car"]))
	assert_bool(level.has_spawn_for(&"car")).is_true()


func test_has_spawn_for_false_when_no_spawn_accepts_the_family() -> void:
	var level := _level_with_spawn(PackedStringArray(["car"]))
	assert_bool(level.has_spawn_for(&"boat")).is_false()


func test_has_spawn_for_any_type_spawn_accepts_every_family() -> void:
	var level := _level_with_spawn(PackedStringArray())
	assert_bool(level.has_spawn_for(&"tractor")).is_true()


## The train ignores VehicleSpawn markers entirely (root CLAUDE.md, rule: rail-guided) — a spawn
## that lists "train" must not make this true; only a closed rail loop does.
func test_has_spawn_for_train_reads_the_rail_loop_not_a_spawn_marker() -> void:
	var level := _level_with_spawn(PackedStringArray(["train"]))
	assert_bool(level.has_spawn_for(&"train")).is_false()


func test_leaving_the_tree_releases_outstanding_variant_requests() -> void:
	var level := _level_with_spawn(PackedStringArray(["car"]))
	# Inject one known request even if earlier tests cached the whole car family.
	const PATH := "res://src/levels/base/default_env.tres"
	assert_int(ResourceLoader.load_threaded_request(PATH)).is_equal(OK)
	level._warming.append(PATH)
	remove_child(level)
	while ResourceLoader.load_threaded_get_status(PATH) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	await get_tree().process_frame
	assert_int(ResourceLoader.load_threaded_get_status(PATH)).is_equal(ResourceLoader.THREAD_LOAD_INVALID_RESOURCE)


func test_family_switch_collects_old_requests_but_keeps_only_current_scenes() -> void:
	var level := auto_free(Level.new()) as Level
	var car := VehicleCatalog.scene_of("sedan")
	var tractor := VehicleCatalog.scene_of("tractor-kenney")
	# Explicit requests keep this independent of what earlier suites cached.
	for path in [car, tractor]:
		assert_int(ResourceLoader.load_threaded_request(path)).is_equal(OK)
		level._warming.append(path)
	level._warm_family("tractor", "tractor-cvt")
	while not level._warming.is_empty():
		level._process(0.0)
		await get_tree().process_frame
	for path in [car, tractor]:
		assert_int(ResourceLoader.load_threaded_get_status(path)).is_equal(
				ResourceLoader.THREAD_LOAD_INVALID_RESOURCE)
	assert_bool(level._warm.has(car)).is_false()
	assert_object(level._warm.get(tractor)).is_not_null()
