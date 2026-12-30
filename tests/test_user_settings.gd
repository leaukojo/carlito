extends GdUnitTestSuite
## UserSettings: the SETTINGS page's choices, validated by type on read-back, pointed at a scratch
## file so the suite never touches the player's `user://settings.cfg`.

const SCRATCH := "user://user_settings_test.cfg"


func before_test() -> void:
	if FileAccess.file_exists(SCRATCH):
		DirAccess.remove_absolute(SCRATCH)


func test_an_unset_store_reads_the_defaults() -> void:
	var s := UserSettings.new(SCRATCH)
	for key in UserSettings.DEFAULTS:
		assert_that(s.value(key)).is_equal(UserSettings.DEFAULTS[key])


func test_every_setting_round_trips_through_the_file() -> void:
	var s := UserSettings.new(SCRATCH)
	s.set_value("dash_off", true)
	s.set_value("ui_scale", 1.35)
	s.set_value("key_softening", 0.65)
	s.set_value("tcs_off", true)
	s.set_value("esc_off", true)
	s.set_value("auto_hold", true)
	var again := UserSettings.new(SCRATCH)
	assert_bool(again.value("dash_off")).is_true()
	assert_float(again.value("ui_scale")).is_equal_approx(1.35, 1e-6)
	assert_float(again.value("key_softening")).is_equal_approx(0.65, 1e-6)
	assert_bool(again.value("tcs_off")).is_true()
	assert_bool(again.value("esc_off")).is_true()
	assert_bool(again.value("auto_hold")).is_true()


## A wrong type or an unknown key is skipped on read and dropped on the next write.
func test_a_hand_edited_file_keeps_only_what_fits() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(UserSettings.SECTION, "ui_scale", 1)
	cfg.set_value(UserSettings.SECTION, "tcs_off", "yes")
	cfg.set_value(UserSettings.SECTION, "ghost", 3)
	cfg.set_value(UserSettings.SECTION, "extended_debug", true)  # a retired key: an older file
	cfg.set_value(UserSettings.SECTION, "density", Dashboard.Density.COMPACT)  # retired
	cfg.set_value(UserSettings.SECTION, "dashboard", Dashboard.Density.OFF)  # retired: not a hide
	cfg.save(SCRATCH)
	var s := UserSettings.new(SCRATCH)
	assert_float(s.value("ui_scale")).is_equal(1.0)
	assert_bool(s.value("tcs_off")).is_false()
	s.set_value("ghost", 4)
	s.set_value("auto_hold", "on")
	assert_bool(s.value("auto_hold")).is_false()
	assert_bool(s.value("dash_off")).is_false()
	s.set_value("dash_off", true)
	var written := ConfigFile.new()
	written.load(SCRATCH)
	assert_bool(written.has_section_key(UserSettings.SECTION, "ghost")).is_false()
	assert_bool(written.has_section_key(UserSettings.SECTION, "extended_debug")).is_false()
	assert_bool(written.has_section_key(UserSettings.SECTION, "density")).is_false()
	assert_bool(written.has_section_key(UserSettings.SECTION, "dashboard")).is_false()
	assert_bool(written.get_value(UserSettings.SECTION, "tcs_off")).is_false()


## Godot can round-trip nan and inf as floats. A bad multiplier must not reach steering
## or theme calculations, or displace an earlier valid choice on write.
func test_nonfinite_multipliers_are_ignored_on_load_and_write() -> void:
	for invalid in [NAN, INF, -INF]:
		var cfg := ConfigFile.new()
		cfg.set_value(UserSettings.SECTION, "ui_scale", invalid)
		cfg.set_value(UserSettings.SECTION, "key_softening", invalid)
		cfg.set_value(UserSettings.SECTION, "auto_hold", true)
		assert_int(cfg.save(SCRATCH)).is_equal(OK)
		var s := UserSettings.new(SCRATCH)
		assert_bool(s.value("auto_hold")).is_true()
		for key in ["ui_scale", "key_softening"]:
			assert_float(s.value(key)).is_equal(UserSettings.DEFAULTS[key])
			s.set_value(key, 0.85)
			s.set_value(key, invalid)
			assert_float(s.value(key)).is_equal(0.85)
		var again := UserSettings.new(SCRATCH)
		assert_float(again.value("ui_scale")).is_equal(0.85)
		assert_float(again.value("key_softening")).is_equal(0.85)


func test_a_memory_only_store_keeps_nothing() -> void:
	var s := UserSettings.new("")
	s.set_value("tcs_off", true)
	assert_bool(s.value("tcs_off")).is_true()
	assert_bool(UserSettings.new("").value("tcs_off")).is_false()


## Headless runs (the smoke run, CI) never write the player's file.
func test_headless_runs_use_no_file() -> void:
	assert_str(UserSettings.store_path(true)).is_empty()
	assert_str(UserSettings.store_path(false)).is_equal(UserSettings.PATH)


## The garage's tyre per variant survives a reload; a variant never picked reads "" (the stock).
func test_the_tyre_per_variant_round_trips_through_the_file() -> void:
	var s := UserSettings.new(SCRATCH)
	s.set_tyre("sedan", "winter")
	s.set_tyre("pickup", "mud")
	s.set_tyre("sedan", "summer")
	var again := UserSettings.new(SCRATCH)
	assert_str(again.tyre_of("sedan")).is_equal("summer")
	assert_str(again.tyre_of("pickup")).is_equal("mud")
	assert_str(again.tyre_of("taxi")).is_empty()


## A hand-edited tyre entry that is not String -> String is dropped; a store that is not a
## dictionary reads as none picked. Whether a kept id is known or fits is judged on fitting.
func test_a_hand_edited_tyre_store_keeps_only_strings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(UserSettings.SECTION, "tyres", {"sedan": "winter", "pickup": 3, 4: "mud",
			"taxi": "no_such_class"})
	cfg.save(SCRATCH)
	var s := UserSettings.new(SCRATCH)
	assert_str(s.tyre_of("sedan")).is_equal("winter")
	assert_str(s.tyre_of("pickup")).is_empty()
	assert_str(s.tyre_of("taxi")).is_equal("no_such_class")
	assert_int((s.value("tyres") as Dictionary).size()).is_equal(2)

	cfg.set_value(UserSettings.SECTION, "tyres", "winter")
	cfg.save(SCRATCH)
	assert_str(UserSettings.new(SCRATCH).tyre_of("sedan")).is_empty()


## The dashboard button's pin per family survives a reload and "" clears it; a hand-edited
## non-String entry is dropped.
func test_the_dashboard_pins_round_trip_and_keep_only_strings() -> void:
	var s := UserSettings.new(SCRATCH)
	s.set_pin("car", "full")
	s.set_pin("drone", "compact")
	s.set_pin("car", "compact")
	s.set_pin("boat", "full")
	s.set_pin("boat", "")
	assert_dict(UserSettings.new(SCRATCH).value("dash_pins")) \
		.is_equal({"car": "compact", "drone": "compact"})

	var cfg := ConfigFile.new()
	cfg.set_value(UserSettings.SECTION, "dash_pins", {"boat": "full", "train": 1})
	cfg.save(SCRATCH)
	assert_dict(UserSettings.new(SCRATCH).value("dash_pins")).is_equal({"boat": "full"})
