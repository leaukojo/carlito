extends GdUnitTestSuite
## Instrument cluster density: whole sections drop in COMPACT mode, not individual signals.
## Cluster builds headless; bind(null) provides no level dependency.

## Families whose clusters are compared across densities. Every generated section is
## represented: isobus bars + request/state lamp pairs (tractor), DM1 + trailer lamps (truck),
## the reverser and its 'gear'-without-'rpm' case (train), the speedo-only vehicle (boat), and
## the INSTANCED bars (drone — the only family with contract 'count' > 1 signals).
const FAMILIES: PackedStringArray = ["car", "tractor", "truck", "train", "boat", "plane", "drone"]

var _saved_vehicle := ""


func before_test() -> void:
	_saved_vehicle = GameState.current_vehicle


func after_test() -> void:
	GameState.current_vehicle = _saved_vehicle


## A dashboard bound to `family` with no level, at `layout`: FULL/COMPACT pinned, OFF hidden,
## AUTO left to fit.
func _dash(family: String, layout: int) -> Dashboard:
	var dash: Dashboard = auto_free(Dashboard.new())
	add_child(dash)
	dash.set_hidden(layout == Dashboard.Density.OFF)
	if Dashboard.key_of(layout) != "":
		dash.set_pins({family: Dashboard.key_of(layout)})
	GameState.current_vehicle = family
	dash.bind(null)
	return dash


## COMPACT drops whole sections (bars, readout), never individual signals.
func test_compact_keeps_every_generated_telltale() -> void:
	for family in FAMILIES:
		var full := _dash(family, Dashboard.Density.FULL)
		var compact := _dash(family, Dashboard.Density.COMPACT)
		assert_array(compact._lamps.keys()).is_equal(full._lamps.keys())
		assert_array(compact._out_lamps.keys()).is_equal(full._out_lamps.keys())
		assert_array(compact._chips.keys()).is_equal(full._chips.keys())
		assert_array(compact._out_chips.keys()).is_equal(full._out_chips.keys())
		# The gauges are hand-built but still only exist where the vehicle declares the signal.
		assert_bool(compact._speedo != null).is_equal(full._speedo != null)
		assert_bool(compact._tach != null).is_equal(full._tach != null)
		# ...and so is the train's reverser, which stands in for the tacho it has no signal for.
		assert_bool(compact._reverser != null).is_equal(full._reverser != null)


## The row is as wide as the contract makes it — a truck's, with its trailer bus, is the widest — so it
## has to WRAP or the ends leave the screen on a phone, which is the size COMPACT exists for.
## Pinned because an HBoxContainer looks identical on a desktop and fails only where it matters.
func test_the_telltale_row_wraps() -> void:
	var dash := _dash("truck", Dashboard.Density.COMPACT)
	var rows := dash.find_children("*", "FlowContainer", true, false)
	assert_int(rows.size()).is_equal(1)
	assert_int((rows[0] as FlowContainer).alignment).is_equal(FlowContainer.ALIGNMENT_CENTER)
	# ...and it is the row that carries the lamps, not some other container that happens to flow.
	assert_array(rows[0].get_children()).contains([dash._lamps.values()[0]])


## The generation rules are unchanged at FULL: a family with isobus bars still
## has them at FULL, and the lamp row is never empty for a machine the contract describes.
func test_full_still_generates_the_bars_and_lamps() -> void:
	var tractor := _dash("tractor", Dashboard.Density.FULL)
	assert_array(tractor._bars.keys()).contains(["hitch_pos_actual", "pto_rpm", "engine_load"])
	assert_dict(tractor._lamps).is_not_empty()
	assert_dict(tractor._out_lamps).is_not_empty()


## The ESC tell-tale exists where the contract carries the switch (car, truck) and flashes at its
## rate while stability control acts: lit the first half of each period.
func test_the_esc_lamp_rides_the_switch_and_flashes_at_its_rate() -> void:
	assert_bool(_dash("car", Dashboard.Density.COMPACT)._lamps.has("esc_off")).is_true()
	assert_bool(_dash("truck", Dashboard.Density.COMPACT)._lamps.has("esc_off")).is_true()
	assert_bool(_dash("tractor", Dashboard.Density.COMPACT)._lamps.has("esc_off")).is_false()
	var period := 1.0 / Dashboard.ESC_FLASH_HZ
	assert_bool(Dashboard.esc_flash_on(0.1 * period)).is_true()
	assert_bool(Dashboard.esc_flash_on(0.6 * period)).is_false()
	assert_bool(Dashboard.esc_flash_on(3.1 * period)).is_true()


## An instanced signal (contract 'count' N) generates N bars under one group caption, and a
## scalar one still generates exactly one — the uniform Array[DashBar] keying is what lets the
## update loop stay branch-free, so "count 1 quietly became a list of one that nobody reads" is
## the failure worth pinning. Nothing here names the drone's bars by hand: the counts come from
## the contract, so adding an instanced signal to another vehicle is covered for free.
func test_an_instanced_signal_generates_one_bar_per_instance() -> void:
	var checked := 0
	for family in FAMILIES:
		var dash := _dash(family, Dashboard.Density.FULL)
		for sig_name: String in dash._bars:
			var sig := Contract.data.get_signal_def(sig_name, "out")
			assert_object(sig).override_failure_message("bar '%s' has no contract signal" % sig_name).is_not_null()
			var group: Array = dash._bars[sig_name]
			assert_int(group.size()) \
				.override_failure_message("%s bar '%s' should have %d instances" % [family, sig_name, sig.count]) \
				.is_equal(sig.count)
			if sig.count > 1:
				checked += 1
	# ...and at least one family really is exercising the instanced path (the drone's ESCs).
	assert_int(checked).is_greater(0)


## No group is split across a column break — four ESC bars under one caption, half in each
## column, would read as two different signals. Counted off the contract, so this covers whatever
## instanced signal lands next.
func test_bar_columns_never_split_a_group() -> void:
	for family in FAMILIES:
		var dash := _dash(family, Dashboard.Density.FULL)
		# Every bar lives in some column; the columns are the DashBars' parents.
		var columns := {}
		for sig_name: String in dash._bars:
			var group: Array = dash._bars[sig_name]
			var parents := {}
			for bar: DashBar in group:
				parents[bar.get_parent()] = true
				columns[bar.get_parent()] = true
			assert_int(parents.size()) \
				.override_failure_message("%s: '%s' was split across columns" % [family, sig_name]) \
				.is_equal(1)
		var sizes := Dashboard.bar_rows(Dashboard.bar_signals(family))
		assert_int(columns.size()) \
			.override_failure_message("%s: %d columns built" % [family, columns.size()]) \
			.is_equal(_packed_columns(sizes, Dashboard.column_cap(sizes,
					Dashboard.bar_columns(sizes, dash._two_bar_cols))) if not sizes.is_empty() else 0)


## The column rule: a short list stays in one column (as tall as a gauge); a long one splits in
## two where they fit beside the instruments, evenly as the groups allow; without the width a
## scalar family keeps one column and only the drone (past BAR_ROWS_MAX) still splits.
func test_bars_take_two_even_columns_where_they_fit() -> void:
	for family in FAMILIES:
		var sizes := Dashboard.bar_rows(Dashboard.bar_signals(family))
		var total := 0
		for n in sizes:
			total += n
		if total <= Dashboard.BAR_ROWS_ONE_COLUMN:
			assert_int(Dashboard.bar_columns(sizes, true)).is_equal(1)
			continue
		assert_int(Dashboard.bar_columns(sizes, true)).is_equal(2)
		var cap := Dashboard.column_cap(sizes, 2)
		assert_int(_packed_columns(sizes, cap)).is_equal(2)
		# Even: the taller column is no more than the largest group past half.
		var largest := 0
		for n in sizes:
			largest = maxi(largest, n)
		assert_int(cap).override_failure_message("%s: %d rows packed %d to a column"
				% [family, total, cap]).is_less_equal(ceili(total / 2.0) + largest - 1)
	# The truck's fourteen scalar rows: seven and seven.
	assert_int(Dashboard.column_cap(Dashboard.bar_rows(Dashboard.bar_signals("truck")), 2)).is_equal(7)


## How many columns `_build_bars`' greedy packing makes of `sizes` at `cap` rows.
func _packed_columns(sizes: Array[int], cap: int) -> int:
	var used := 1
	var rows := 0
	for n in sizes:
		if rows > 0 and rows + n > cap:
			used += 1
			rows = 0
		rows += n
	return used


## The instance bars are labelled with the ESC index on the wire — zero-based, matching the
## contract's esc_index and the bit position in esc_fault. A bar called "4" for the ESC the bus
## calls 3 is the kind of off-by-one a CAN bench exists to not have.
func test_instance_bars_are_labelled_with_their_zero_based_index() -> void:
	var dash := _dash("drone", Dashboard.Density.FULL)
	for sig_name: String in dash._bars:
		var sig := Contract.data.get_signal_def(sig_name, "out")
		if not sig.is_instanced():
			continue
		var group: Array = dash._bars[sig_name]
		for i in group.size():
			assert_str((group[i] as DashBar).label) \
				.override_failure_message("'%s' bar %d" % [sig_name, i]).is_equal(str(i))


## The road-speed governor rides the readout line, never a bar, and it is gated on the CONTRACT
## rather than on the telemetry field. That distinction is the whole test: `speed_limit` lives on
## the BASE VehicleTelemetry (the car family has no subclass to put it on), so every vehicle in the
## game carries the field and the engine_hours-style `t.get(...)` duck-type would have printed LIM
## on the boat and the drone. Driving one family cannot catch that; this can.
func test_the_speed_limit_rides_the_readout_and_only_where_the_contract_declares_it() -> void:
	for family in FAMILIES:
		var declares: bool = Contract.data.signals_for_vehicle(family, "out") \
				.any(func(sig: RefCounted) -> bool: return sig.name == "speed_limit")
		var full := _dash(family, Dashboard.Density.FULL)
		assert_bool(full._has_speed_limit).override_failure_message(
				"'%s': cluster LIM flag disagrees with the contract" % family).is_equal(declares)
		# Range-less and unflavored, so it must never have generated a bar either.
		assert_bool(full._bars.has("speed_limit")).override_failure_message(
				"'%s': speed_limit generated a bar — it is a readout, not a full scale" % family) \
			.is_false()
	# The sweep has to be sweeping something in BOTH directions, or a contract edit that dropped
	# the signal (or spread it to every family) would pass it unchanged.
	assert_bool(_dash("truck", Dashboard.Density.FULL)._has_speed_limit).is_true()
	assert_bool(_dash("boat", Dashboard.Density.FULL)._has_speed_limit).is_false()


## The hour meter rides the same readout line under the same rule, and it is the case above's
## twin for a reason: `engine_hours` used to be declared on TruckTelemetry and TractorTelemetry,
## so the duck-typed `t.get(...)` gate it had was safe. It now lives on the base beside the
## odometer — every vehicle carries it and counts it — so the gate had to become the contract
## one. Driving a truck cannot catch the regression; a drone printing HRS 0.0 is what it looks like.
func test_the_hour_meter_rides_the_readout_and_only_where_the_contract_declares_it() -> void:
	for family in FAMILIES:
		var declares: bool = Contract.data.signals_for_vehicle(family, "out") \
			.any(func(sig: RefCounted) -> bool: return sig.name == "engine_hours")
		var full := _dash(family, Dashboard.Density.FULL)
		assert_bool(full._has_engine_hours).override_failure_message(
				"'%s': cluster HRS flag disagrees with the contract" % family).is_equal(declares)
		# Range-less like speed_limit, so it must never have generated a bar either.
		assert_bool(full._bars.has("engine_hours")).override_failure_message(
				"'%s': engine_hours generated a bar — it is a readout, not a full scale" % family) \
			.is_false()
	# Swept in both directions, or a contract edit either way would pass unnoticed.
	assert_bool(_dash("tractor", Dashboard.Density.FULL)._has_engine_hours).is_true()
	# engine_hours is shared with the boat.
	assert_bool(_dash("boat", Dashboard.Density.FULL)._has_engine_hours).is_true()
	assert_bool(_dash("drone", Dashboard.Density.FULL)._has_engine_hours).is_false()


## COMPACT is "two gauges and the lamp row": the bars and the GPS/odometer readout are what it
## buys back, and no bar may survive into it (a stale bar would keep updating off-screen-sized).
func test_compact_drops_the_bars_and_the_readout() -> void:
	var compact := _dash("tractor", Dashboard.Density.COMPACT)
	assert_dict(compact._bars).is_empty()
	assert_object(compact._readout).is_null()
	assert_dict(compact._lamps).is_not_empty()  # ...and keeps the row, per the case above


## OFF hides the cluster outright, and the shell's own HUD visibility may not bring it back —
## the two reasons to be hidden are independent (boot.gd _set_hud_visible).
func test_off_hides_the_cluster_even_when_the_shell_shows_the_hud() -> void:
	var dash := _dash("car", Dashboard.Density.OFF)
	dash.set_shown(true)
	assert_bool(dash.visible).is_false()

	# ...and F2 showing it again restores it without another bind.
	dash.set_hidden(false)
	assert_bool(dash.visible).is_true()
	assert_dict(dash._lamps).is_not_empty()

	# No level bound: the HUD stays down whatever F2 says.
	dash.set_shown(false)
	assert_bool(dash.visible).is_false()


## The panel `dash` built last (its earlier ones are queued for deletion).
func _panel(dash: Dashboard) -> PanelContainer:
	for c in dash.get_children():
		if c is PanelContainer and not c.is_queued_for_deletion():
			return c
	return null


## AUTO's rule: no wider than the window, no taller than AUTO_MAX_H of it.
func test_full_fits_is_width_and_a_share_of_the_height() -> void:
	var view := Vector2(1280.0, 720.0)
	# A pixel either side of the boundary: Vector2 is float32 (CLAUDE.md gotcha).
	assert_bool(Dashboard.full_fits(Vector2(1000.0, 720.0 * Dashboard.AUTO_MAX_H - 1.0), view)).is_true()
	assert_bool(Dashboard.full_fits(Vector2(1000.0, 720.0 * Dashboard.AUTO_MAX_H + 1.0), view)).is_false()
	assert_bool(Dashboard.full_fits(Vector2(1281.0, 100.0), view)).is_false()
	# A phone held upright: a FULL cluster is wider than it.
	assert_bool(Dashboard.full_fits(Vector2(830.0, 214.0), Vector2(390.0, 844.0))).is_false()


## FlowContainer packing: a new line when the next child would pass the width, each line as tall
## as its tallest child.
func test_flow_height_wraps_as_a_flow_container_does() -> void:
	var sizes: Array[Vector2] = [Vector2(40, 20), Vector2(40, 24), Vector2(40, 20)]
	assert_float(Dashboard.flow_height(sizes, 140.0, 10.0, 6.0)).is_equal(24.0)  # 140 wide: one line
	assert_float(Dashboard.flow_height(sizes, 139.0, 10.0, 6.0)).is_equal(24.0 + 6.0 + 20.0)
	assert_float(Dashboard.flow_height(sizes, 10.0, 10.0, 6.0)).is_equal(20.0 + 24.0 + 20.0 + 12.0)
	assert_float(Dashboard.flow_height([] as Array[Vector2], 100.0, 10.0, 6.0)).is_equal(0.0)


## AUTO decides before layout, where a FlowContainer reads 0 tall, so the measure must equal the
## laid-out panel: a short one put FULL on windows it does not fit. Also in a window narrower than
## the cluster (Linux headless is 64 px), where the panel stretches past it and wraps at its own width.
func test_the_full_measure_is_the_laid_out_size() -> void:
	var root_size := get_tree().root.size
	for window: Vector2i in [root_size, Vector2i(64, 64)]:
		get_tree().root.size = window
		await _assert_full_measures()
	get_tree().root.size = root_size


func _assert_full_measures() -> void:
	for family in FAMILIES:
		var dash: Dashboard = auto_free(Dashboard.new())
		add_child(dash)
		dash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dash.set_shown(true)  # a hidden Control is never laid out
		dash.set_pins({family: "full"})
		GameState.current_vehicle = family
		dash.bind(null)
		var panel := _panel(dash)
		var measured := dash._measure_full(panel)
		await get_tree().process_frame
		await get_tree().process_frame
		assert_vector(measured).override_failure_message("'%s' in %s: measured %s, laid out %s"
				% [family, get_tree().root.size, measured, panel.get_combined_minimum_size()]) \
			.is_equal_approx(panel.get_combined_minimum_size(), Vector2(0.5, 0.5))


## AUTO (the default) builds FULL exactly where the measured FULL panel fits the window, and the
## drone's (26 bar rows) fits no desktop share: it is COMPACT here.
func test_auto_builds_full_where_it_fits_else_compact() -> void:
	for family in FAMILIES:
		var full := _dash(family, Dashboard.Density.FULL)
		var full_size := full._measure_full(_panel(full))
		var auto := _dash(family, Dashboard.Density.AUTO)
		var want := Dashboard.Density.FULL \
				if Dashboard.full_fits(full_size, auto.get_viewport_rect().size) \
				else Dashboard.Density.COMPACT
		assert_int(auto.shown_layout()).override_failure_message(
				"'%s': AUTO built %d, FULL is %s" % [family, auto.shown_layout(), full_size]) \
			.is_equal(want)
	assert_int(_dash("drone", Dashboard.Density.AUTO).shown_layout()).is_equal(Dashboard.Density.COMPACT)


## A family's pin beats AUTO, for that family only; F2's hide beats a pin.
func test_a_pin_overrides_auto_for_its_family_only() -> void:
	var drone := _dash("drone", Dashboard.Density.AUTO)
	drone.set_pins({"drone": "full"})
	assert_int(drone.shown_layout()).is_equal(Dashboard.Density.FULL)
	drone.set_hidden(true)
	assert_int(drone.shown_layout()).is_equal(Dashboard.Density.OFF)
	var car := _dash("car", Dashboard.Density.AUTO)
	var auto_layout := car.shown_layout()
	car.set_pins({"drone": "compact" if auto_layout == Dashboard.Density.FULL else "full"})
	assert_int(car.shown_layout()).is_equal(auto_layout)


## The MORE/LESS button: present unless OFF, never takes focus (Space and the pad would press it). A
## press flips FULL/COMPACT for this family and says so for the shell to save: a pin away from
## AUTO's pick, "" (cleared) back onto it.
func test_the_size_button_pins_away_from_auto_and_clears_back_onto_it() -> void:
	var root_size := get_tree().root.size
	# The car's FULL fits the big window and not the small one, so both directions run.
	for case: Array in [[Vector2i(2560, 1440), Dashboard.Density.FULL],
			[Vector2i(640, 360), Dashboard.Density.COMPACT]]:
		get_tree().root.size = case[0]
		var dash := _dash("car", Dashboard.Density.AUTO)
		var auto_layout: int = case[1]
		var other := Dashboard.Density.COMPACT if auto_layout == Dashboard.Density.FULL \
				else Dashboard.Density.FULL
		assert_int(dash.shown_layout()).override_failure_message("AUTO in %s" % [case[0]]) \
			.is_equal(auto_layout)
		var pinned := []
		dash.size_pinned.connect(func(f: String, key: String) -> void: pinned.append([f, key]))
		assert_object(dash._size_btn).is_not_null()
		assert_int(dash._size_btn.focus_mode).is_equal(Control.FOCUS_NONE)
		assert_str(dash._size_btn.text).is_equal("LESS" if auto_layout == Dashboard.Density.FULL else "MORE")
		dash._size_btn.pressed.emit()
		assert_int(dash.shown_layout()).is_equal(other)
		assert_str(dash._size_btn.text).is_equal("LESS" if other == Dashboard.Density.FULL else "MORE")
		dash._size_btn.pressed.emit()
		assert_int(dash.shown_layout()).is_equal(auto_layout)
		assert_array(pinned).override_failure_message("in %s: %s" % [case[0], pinned]) \
			.is_equal([["car", Dashboard.key_of(other)], ["car", ""]])
		assert_dict(dash._pins).is_empty()
	get_tree().root.size = root_size
	assert_object(_dash("car", Dashboard.Density.OFF)._size_btn).is_null()


## The button in the bottom-left padding stands clear of the touch joystick's disc above that
## corner, on desktop (pads at DESKTOP_PAD_SCALE) and on a touchscreen (full-size pads, the button
## TOUCH_MIN tall). Its far corner is the point nearest the disc's centre.
func test_the_size_button_clears_the_touch_joystick() -> void:
	var ui: UiScale = auto_free(UiScale.new())  # the game's theme, so SmallButton is the real one
	add_child(ui)
	var dash: Dashboard = auto_free(Dashboard.new())
	ui.add_child(dash)
	GameState.current_vehicle = "car"
	dash.bind(null)
	var s := UiTheme.scale_of(dash)
	assert_str(String(dash._size_btn.theme_type_variation)).is_equal("SmallButton")
	assert_bool(ui.theme.is_type_variation(&"SmallButton", &"Button")).is_true()
	var btn_size := dash._size_btn.get_combined_minimum_size()
	for touch: bool in [false, true]:
		var k := s * (1.0 if touch else TouchControls.DESKTOP_PAD_SCALE)
		var h := maxf(btn_size.y, UiTheme.px(dash, UiTheme.TOUCH_MIN)) if touch else btn_size.y
		var corner := Vector2(UiTheme.px(dash, Dashboard.PANEL_PAD_X) + btn_size.x,
				UiTheme.px(dash, Dashboard.PANEL_PAD_Y) + h)  # from the window's bottom-left
		var radius := TouchControls.JOY_RADIUS * k
		var centre := Vector2.ONE * (TouchControls.EDGE * k + radius)
		assert_float(corner.distance_to(centre)) \
			.override_failure_message("touch %s: corner %s, disc %s r %.0f" % [touch, corner, centre, radius]) \
			.is_greater(radius)


## The whole node bus renders nowhere, and that is a decision rather than an omission, so it is
## asserted -- a "draws nothing" claim breaks silently otherwise. All four carry no range and no
## enum; node_health briefly had a range, which put nine rows on the 27-row cluster, took it to
## three columns and made it wider than a 1280 window. node_strip is what per-node health is for.
func test_the_node_bus_publishes_but_draws_nothing() -> void:
	var dash := _dash("drone", Dashboard.Density.FULL)
	for store in [dash._bars, dash._lamps, dash._out_lamps, dash._chips, dash._out_chips]:
		for sig_name in ["node_fail", "node_health", "node_online", "esc_fault"]:
			assert_bool((store as Dictionary).has(sig_name)) \
				.override_failure_message("'%s' grew a widget" % sig_name).is_false()


## The bar budget: NO CLUSTER MAY NEED A THIRD COLUMN, with or without the width for two (a third
## pushes the gauges off a 1280-wide or UI-scaled window), and without it a column stays within
## BAR_ROWS_MAX. Packing is greedy first-fit over groups that may not be split, so column count
## ≠ ceil(rows / cap): the drone's three unsplittable 5-row ESC groups take three columns at every
## cap under 14.
func test_no_cluster_needs_a_third_bar_column() -> void:
	for family in FAMILIES:
		var sizes := Dashboard.bar_rows(Dashboard.bar_signals(family))
		if sizes.is_empty():
			continue
		for fit in [true, false]:
			var cols := Dashboard.bar_columns(sizes, fit)
			var cap := Dashboard.column_cap(sizes, cols)
			assert_int(_packed_columns(sizes, cap)) \
				.override_failure_message("%s (two fit: %s) needs %d bar columns"
						% [family, fit, _packed_columns(sizes, cap)]) \
				.is_less_equal(2)
			assert_int(cap) \
				.override_failure_message("%s (two fit: %s): %d rows to a column" % [family, fit, cap]) \
				.is_less_equal(Dashboard.BAR_ROWS_MAX)


## Without the width for two, a SCALAR family keeps one column: the drone is the only vehicle with
## instanced signals and the only one that splits regardless.
func test_without_the_width_only_the_instanced_family_splits_its_bars() -> void:
	for family in FAMILIES:
		var sizes := Dashboard.bar_rows(Dashboard.bar_signals(family))
		assert_int(Dashboard.bar_columns(sizes, false)) \
			.override_failure_message("%s splits without the width" % family) \
			.is_equal(2 if family == "drone" else 1)


## Every bar's caption fits its gutter: one gutter per cluster, the widest caption's.
func test_every_bar_caption_fits_its_gutter() -> void:
	for family in FAMILIES:
		var dash := _dash(family, Dashboard.Density.FULL)
		for sig_name: String in dash._bars:
			for bar: DashBar in (dash._bars[sig_name] as Array):
				var w := bar.get_theme_default_font().get_string_size(bar.label,
						HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(DashBar.FONT_SIZE)).x
				assert_float(w).override_failure_message("%s: '%s' is %.0f px in a %.0f px gutter"
						% [family, bar.label, w, bar.label_w]).is_less_equal(bar.label_w)


# --- an instrument draws the value it is given ----------------------------------

## No instrument keeps per-frame state between the telemetry and its draw (a lag, a held number):
## a reading that flickers shows the sim flickering, which is how such a fault is found.
func test_no_instrument_smooths_its_value() -> void:
	for script: Script in [DashBar, Gauge, DepthReadout, Instrument, AttitudeIndicator, WindRose]:
		for method in script.get_script_method_list():
			assert_bool(String(method["name"]) in ["_process", "_physics_process"]) \
				.override_failure_message(("%s has a per-frame step: an instrument draws `value` "
						+ "as given. A real sender's filter is a labelled model on the signal, with "
						+ "a sourced figure.") % script.resource_path.get_file()) \
				.is_false()


# --- the artificial horizon (hand-built, contract-gated) -----------------------

## Built exactly where the vehicle declares BOTH 'pitch' and 'roll', and nowhere else. Swept off
## the contract rather than named per family, so a signal spreading to another vehicle is covered.
func test_the_horizon_is_built_only_where_both_attitude_signals_are_declared() -> void:
	var built := 0
	for family in FAMILIES:
		var out_names: Array = Contract.data.signals_for_vehicle(family, "out") \
				.map(func(sig: RefCounted) -> String: return sig.name)
		var declares := Dashboard.declares_horizon(out_names)
		for density in [Dashboard.Density.FULL, Dashboard.Density.COMPACT]:
			var dash := _dash(family, density)
			assert_bool(dash._horizon != null).override_failure_message(
					"'%s': horizon presence disagrees with the contract" % family).is_equal(declares)
		if declares:
			built += 1
	# ...and the sweep is sweeping something in both directions.
	assert_int(built).is_greater(0)
	assert_int(built).is_less(FAMILIES.size())


## The two warn thresholds come off the contract, like the gauges' redline — nothing about the
## scale is typed into the widget.
func test_the_horizon_reads_its_warn_thresholds_from_the_contract() -> void:
	var dash := _dash("boat", Dashboard.Density.FULL)
	assert_object(dash._horizon).is_not_null()
	assert_float(dash._horizon.pitch_warn).is_equal(Contract.data.get_signal_def("pitch", "out").warn)
	assert_float(dash._horizon.roll_warn).is_equal(Contract.data.get_signal_def("roll", "out").warn)


## THE SIGNS. An instrument that reads backwards is worse than none, and driving one family
## cannot tell you the other two agree — so both conventions are pinned as arithmetic.
func test_the_horizon_signs_follow_the_contract_conventions() -> void:
	# Wings level: the horizon is horizontal and its own "down" is the screen's.
	assert_vector(AttitudeIndicator.horizon_dir(0.0)).is_equal_approx(Vector2(1.0, 0.0), Vector2.ONE * 1e-5)
	assert_vector(AttitudeIndicator.horizon_down(0.0)).is_equal_approx(Vector2(0.0, 1.0), Vector2.ONE * 1e-5)
	# roll + = right side down, so the horizon's RIGHT end rises (y is DOWN on a canvas).
	assert_float(AttitudeIndicator.horizon_dir(30.0).y).is_less(0.0)
	assert_float(AttitudeIndicator.horizon_dir(-30.0).y).is_greater(0.0)
	# pitch + = nose up, so the horizon slides DOWN the disc.
	var c := Vector2(50.0, 50.0)
	assert_float(AttitudeIndicator.horizon_center(c, 50.0, 10.0, 0.0).y).is_greater(c.y)
	assert_float(AttitudeIndicator.horizon_center(c, 50.0, -10.0, 0.0).y).is_less(c.y)
	# Level flight puts it through the middle, and the displacement is linear in pitch.
	assert_vector(AttitudeIndicator.horizon_center(c, 50.0, 0.0, 0.0)).is_equal_approx(c, Vector2.ONE * 1e-5)
	var one := AttitudeIndicator.horizon_center(c, 50.0, 5.0, 0.0).y - c.y
	var two := AttitudeIndicator.horizon_center(c, 50.0, 10.0, 0.0).y - c.y
	assert_float(two).is_equal_approx(one * 2.0, 1e-4)


## The ground is carved out of the disc by clipping, so the clip has to degrade sanely at the
## two poses where it produces nothing: straight up and straight down.
func test_the_ground_polygon_covers_all_or_none_of_the_disc_at_the_extremes() -> void:
	var c := Vector2(50.0, 50.0)
	var disc := PackedVector2Array()
	for i in 32:
		var t := TAU * float(i) / 32.0
		disc.append(c + Vector2(cos(t), sin(t)) * 50.0)
	# Nose hard down: the horizon is off the top, so the disc is all ground.
	var down := AttitudeIndicator.horizon_center(c, 50.0, -90.0, 0.0)
	assert_int(AttitudeIndicator.clip_half_plane(disc, down, Vector2(0.0, 1.0)).size()).is_greater(2)
	# Nose hard up: the horizon is off the bottom, so there is no ground at all.
	var up := AttitudeIndicator.horizon_center(c, 50.0, 90.0, 0.0)
	assert_int(AttitudeIndicator.clip_half_plane(disc, up, Vector2(0.0, 1.0)).size()).is_equal(0)
	# A NAN warn (a signal with no threshold) never reads as past it.
	assert_bool(AttitudeIndicator.past_warn(999.0, NAN)).is_false()
	assert_bool(AttitudeIndicator.past_warn(-46.0, 45.0)).is_true()


# --- WIDGET_SIGNALS: what leaves the bar column ------------------------------

## THE EXCLUSION LIST IS A WAY TO MAKE A SIGNAL VANISH. A name in WIDGET_SIGNALS is dropped from
## the generated bars on EVERY family, so if one of them declares the signal without also
## building the widget that draws it, the reading disappears from the cluster with nothing to
## see. Swept off the contract, so widening a signal to a new family is covered the day it
## happens rather than the day someone notices it went missing.
func test_every_widget_signal_keeps_a_display() -> void:
	var checked := 0
	for family in FAMILIES:
		var out_names: Array = Contract.data.signals_for_vehicle(family, "out") \
				.map(func(sig: RefCounted) -> String: return sig.name)
		var dash := _dash(family, Dashboard.Density.FULL)
		for sig_name in Dashboard.WIDGET_SIGNALS:
			if not out_names.has(sig_name):
				continue
			checked += 1
			# It really did leave the bars...
			assert_bool(dash._bars.has(sig_name)).override_failure_message(
					"'%s': '%s' is in WIDGET_SIGNALS but still generated a bar"
					% [family, sig_name]).is_false()
			# ...and something hand-built draws it instead.
			var drawn: bool = (sig_name in Dashboard.HORIZON_SIGNALS and dash._horizon != null) \
					or (sig_name in Dashboard.WIND_ROSE_SIGNALS and dash._rose != null) \
					or (sig_name == Dashboard.DEPTH_SIGNAL and dash._sounder != null)
			assert_bool(drawn).override_failure_message(
					"'%s' declares '%s', which WIDGET_SIGNALS drops from the bars, and no "
					% [family, sig_name] + "hand-built widget draws it").is_true()
	# ...and the sweep is sweeping something: the boat declares all of them.
	assert_int(checked).is_greater_equal(Dashboard.WIDGET_SIGNALS.size())


## ...and the number the exclusion list exists for: the boat's bars fit ONE column where two do
## not fit the window. It is the family with the most ranged flavored "out" signals and the only
## one close to the cap, so it is pinned here rather than left to the generic column cases.
func test_the_boat_bars_fit_one_column() -> void:
	var sizes := Dashboard.bar_rows(Dashboard.bar_signals("boat"))
	assert_int(Dashboard.bar_columns(sizes, false)).is_equal(1)
	assert_int(Dashboard.column_cap(sizes, 1)).is_less_equal(Dashboard.BAR_ROWS_MAX)


# --- the wind/track rose (hand-built, contract-gated) -------------------------

## Built exactly where the vehicle declares the whole wind/track set (the marine face) or heading
## and true wind (the compass face), and nowhere else — the artificial horizon's rule, swept the
## same way so a signal spreading to another family is covered.
func test_the_rose_is_built_only_where_the_wind_set_is_declared() -> void:
	var marine := []
	var compass := []
	for family in FAMILIES:
		var out_names: Array = Contract.data.signals_for_vehicle(family, "out") \
				.map(func(sig: RefCounted) -> String: return sig.name)
		var full := Dashboard.declares_wind_rose(out_names)
		var land := Dashboard.declares_compass_rose(out_names)
		var dash := _dash(family, Dashboard.Density.FULL)
		assert_bool(dash._rose != null).override_failure_message(
				"'%s': rose presence disagrees with the contract" % family).is_equal(full or land)
		if dash._rose == null:
			continue
		assert_bool(dash._rose.marine).override_failure_message(
				"'%s': rose face disagrees with the contract" % family).is_equal(full)
		(marine if full else compass).append(family)
	assert_array(marine).is_equal(["boat"])
	assert_array(compass).contains_exactly_in_any_order(["car", "tractor", "truck"])


## ...and BOTH of these instruments are FULL-only. The horizon survives COMPACT because it sits
## in the tacho slot of a vehicle with no tacho; these two are added BESIDE the gauges, so
## keeping them would make the boat's phone-sized cluster ~200 logical px wider than every other
## family's. They drop with the bars because that is the section their signals belong to —
## WIDGET_SIGNALS is the only reason those readings are not bars.
func test_compact_keeps_the_horizon_but_not_the_rose_or_the_sounder() -> void:
	var compact := _dash("boat", Dashboard.Density.COMPACT)
	assert_object(compact._horizon).is_not_null()
	assert_object(compact._rose).is_null()
	assert_object(compact._sounder).is_null()
	# ...and at FULL the boat really does have all three, so this is not vacuous.
	var full := _dash("boat", Dashboard.Density.FULL)
	assert_object(full._horizon).is_not_null()
	assert_object(full._rose).is_not_null()
	assert_object(full._sounder).is_not_null()


## THE SIGNS, pinned as arithmetic for the reason the horizon's are: a rose that puts the wind
## on the wrong bow is worse than no rose, and driving one family cannot tell you the
## conventions still agree with the contract's.
func test_the_rose_signs_follow_the_contract_conventions() -> void:
	# Heading-up on a y-down canvas: dead ahead is straight up, starboard is screen-right.
	assert_vector(WindRose.needle_dir(0.0)).is_equal_approx(Vector2(0.0, -1.0), Vector2.ONE * 1e-5)
	assert_vector(WindRose.needle_dir(90.0)).is_equal_approx(Vector2(1.0, 0.0), Vector2.ONE * 1e-5)
	assert_vector(WindRose.needle_dir(-90.0)).is_equal_approx(Vector2(-1.0, 0.0), Vector2.ONE * 1e-5)
	# An absolute bearing becomes a relative one, the short way round the compass.
	assert_float(WindRose.relative_bearing(10.0, 350.0)).is_equal_approx(20.0, 1e-4)
	assert_float(WindRose.relative_bearing(350.0, 10.0)).is_equal_approx(-20.0, 1e-4)
	assert_float(WindRose.relative_bearing(45.0, 45.0)).is_equal_approx(0.0, 1e-4)
	# The crab angle IS that gap: making ground to starboard of the bow reads positive.
	assert_float(WindRose.crab(100.0, 90.0)).is_equal_approx(10.0, 1e-4)
	assert_float(WindRose.crab(80.0, 90.0)).is_equal_approx(-10.0, 1e-4)
	# ...and NEITHER ANGLE IS DRAWN AT ZERO SPEED. Both read 0 when they are undefined, and 0 is
	# a perfectly good bearing on both scales: 'cog' is due north with no way on, 'awa' is dead
	# ahead in a calm. Drawing a needle for either is the trap 'depth' answers with its -1.
	assert_bool(WindRose.has_track(0.0)).is_false()
	assert_bool(WindRose.has_track(5.0)).is_true()
	assert_bool(WindRose.has_wind(0.0)).is_false()
	assert_bool(WindRose.has_wind(5.0)).is_true()
	# Both blank to the sounder's own string, so one convention covers every undefined reading.
	assert_str(WindRose.BLANK).is_equal(DepthReadout.BLANK)


## THE FIELDS REACH THE WIDGETS THEY NAME. Everything else in this suite stops at `bind(null)`,
## which leaves `_telem` null and `_process` a no-op — so the per-frame feed, the one place the
## contract names and the widget's own arguments have to line up, runs nowhere in the harness.
##
## The rose is the case that needs it: `_rose_fields` is resolved in WIND_ROSE_SIGNALS order and
## spread POSITIONALLY into `set_reading(awa, aws, twd, tws, cog, sog, heading)`. Reorder either
## list without the other and every needle reads a different signal's number — silently, with
## nothing out of range to notice. Distinct values per field are what catch a transposition.
func test_the_rose_and_the_sounder_are_fed_the_fields_they_name() -> void:
	var dash := _dash("boat", Dashboard.Density.FULL)
	var telem := BoatTelemetry.new()
	telem.awa = 11.0
	telem.aws = 22.0
	telem.twd = 33.0
	telem.tws = 44.0
	telem.cog = 55.0
	telem.sog = 66.0
	telem.heading = 77.0
	telem.depth = 3.5
	dash._telem = telem
	dash._resolve_fields()
	dash.set_shown(true)
	dash._process(0.0)

	assert_float(dash._rose.awa).is_equal(11.0)
	assert_float(dash._rose.aws).is_equal(22.0)
	assert_float(dash._rose.twd).is_equal(33.0)
	assert_float(dash._rose.tws).is_equal(44.0)
	assert_float(dash._rose.cog).is_equal(55.0)
	assert_float(dash._rose.sog).is_equal(66.0)
	# 'heading' is the shared base field, not one of the six resolved ones.
	assert_float(dash._rose.heading).is_equal(77.0)
	assert_float(dash._sounder.value).is_equal(3.5)
	# ...and the resolution really did go through the contract names, in their declared order.
	assert_array(dash._rose_fields).is_equal(Array(Dashboard.WIND_ROSE_SIGNALS).map(
			func(n: String) -> StringName: return StringName(n)))


## The compass arrow names the side a body drifts away from: the arrow's screen side (heading-up,
## through the telemetry and the rose's own geometry) is opposite the side force the crosswind
## really applies (`VehicleMath.air_force`, what `doc=wind`'s drift measures), at two headings.
func test_the_compass_arrow_comes_from_the_side_opposite_the_drift() -> void:
	var north := Basis.IDENTITY
	var east := Basis(Vector3.UP, -PI / 2.0)   # forward -Z turned to +X
	for case: Array in [[north, Vector3(-9.0, 0.0, 0.0)], [north, Vector3(9.0, 0.0, 0.0)],
			[east, Vector3(0.0, 0.0, 9.0)], [east, Vector3(0.0, 0.0, -9.0)]]:
		var basis: Basis = case[0]
		var wind: Vector3 = case[1]
		var heading := VehicleTelemetry.heading_from_forward(-basis.z)
		var tw := VehicleTelemetry.true_wind(wind)
		var arrow_from := WindRose.needle_dir(WindRose.relative_bearing(tw.y, heading))
		var push := VehicleMath.air_force(Vector3.ZERO, wind, basis, 0.6, 2.0, 1500.0, 1.0 / 60.0)
		var drift_right := push.dot(basis.x)
		assert_float(absf(arrow_from.x)).is_equal_approx(1.0, 1e-4)   # a beam wind, either side
		assert_bool(signf(arrow_from.x) == -signf(drift_right)).override_failure_message(
				"heading %.0f, wind %s: arrow from x %.2f, drift right %.1f N"
				% [heading, wind, arrow_from.x, drift_right]).is_true()


## The compass face is fed twd/tws and heading, never a stale marine field, and true wind stays
## off the bar column on land.
func test_the_compass_rose_is_fed_true_wind_and_heading() -> void:
	var dash := _dash("car", Dashboard.Density.FULL)
	assert_bool(dash._bars.has("twd")).is_false()
	assert_bool(dash._bars.has("tws")).is_false()
	var telem := VehicleTelemetry.new()
	telem.twd = 33.0
	telem.tws = 44.0
	telem.heading = 77.0
	dash._telem = telem
	dash._resolve_fields()
	dash.set_shown(true)
	dash._process(0.0)

	assert_float(dash._rose.twd).is_equal(33.0)
	assert_float(dash._rose.tws).is_equal(44.0)
	assert_float(dash._rose.heading).is_equal(77.0)
	assert_float(dash._rose.aws).is_equal(0.0)
	assert_float(dash._rose.sog).is_equal(0.0)
	assert_array(dash._rose_fields).is_equal([&"twd", &"tws"])


## A lamp's colour is overridden only on change, so the cache must not swallow a real one: lit
## follows the field on, and unlit follows it off again.
func test_a_telemetry_lamp_follows_its_field_both_ways() -> void:
	var dash := _dash("tractor", Dashboard.Density.FULL)
	var telem := TractorTelemetry.new()
	dash._telem = telem
	dash._resolve_fields()
	dash.set_shown(true)
	var lamp: Label = dash._out_lamps["pto_state"]
	dash._process(0.0)
	assert_that(lamp.get_theme_color("font_color")).is_equal(Dashboard.LAMP_OFF)
	telem.pto_state = true
	dash._process(0.0)
	assert_that(lamp.get_theme_color("font_color")).is_not_equal(Dashboard.LAMP_OFF)
	telem.pto_state = false
	dash._process(0.0)
	assert_that(lamp.get_theme_color("font_color")).is_equal(Dashboard.LAMP_OFF)


## With the refuse body offline, BODY BUS alone explains why the arm cannot
## move. The bridge still needs the actual chassis interlock (docs/truck.md).
func test_inhibit_lamp_follows_the_body_bus_without_masking_telemetry() -> void:
	for layout in [Dashboard.Density.FULL, Dashboard.Density.COMPACT]:
		var dash := _dash("truck", layout)
		var telem := TruckTelemetry.new()
		dash._telem = telem
		dash._resolve_fields()
		dash.set_shown(true)
		var lamp: Label = dash._out_lamps["body_inhibit"]
		telem.body_inhibit = true
		for online in [false, true, false]:
			telem.body_bus = online
			dash._process(0.0)
			assert_bool(lamp.get_theme_color("font_color") != Dashboard.LAMP_OFF).is_equal(online)
			assert_bool(telem.to_bridge_dict()["body_inhibit"]).is_true()
		telem.body_bus = true
		telem.body_inhibit = false
		dash._process(0.0)
		assert_that(lamp.get_theme_color("font_color")).is_equal(Dashboard.LAMP_OFF)


## The readout line's range-less extras reach it the same way, and each lands under its own
## caption — a table whose captions and formats drifted off their signals would still print.
func test_the_readout_extras_print_their_own_signals() -> void:
	var dash := _dash("boat", Dashboard.Density.FULL)
	var telem := BoatTelemetry.new()
	telem.sog = 6.1
	telem.stw = 5.2
	telem.current_drift = 1.3
	telem.fuel_rate = 7.4
	telem.oil_press = 315.0
	dash._telem = telem
	dash._resolve_fields()
	dash.set_shown(true)
	dash._process(0.0)

	assert_str(dash._readout.text).contains("SOG 6.1")
	assert_str(dash._readout.text).contains("STW 5.2")
	assert_str(dash._readout.text).contains("DRIFT 1.3")
	assert_str(dash._readout.text).contains("BURN 7.4 L/h")
	assert_str(dash._readout.text).contains("OIL 315 kPa")


# --- the echo sounder (hand-built, contract-gated) ----------------------------

## Built where 'depth' is declared, and its scale, threshold and SENTINEL all come off the
## contract — the sentinel especially, because the contract deliberately puts -1 inside the
## range and a second copy of that number here is how the two drift apart.
func test_the_sounder_is_built_from_the_contract() -> void:
	for family in FAMILIES:
		var out_names: Array = Contract.data.signals_for_vehicle(family, "out") \
				.map(func(sig: RefCounted) -> String: return sig.name)
		var dash := _dash(family, Dashboard.Density.FULL)
		assert_bool(dash._sounder != null).override_failure_message(
				"'%s': sounder presence disagrees with the contract" % family) \
			.is_equal(out_names.has(Dashboard.DEPTH_SIGNAL))
	var sig := Contract.data.get_signal_def(Dashboard.DEPTH_SIGNAL, "out")
	var boat := _dash("boat", Dashboard.Density.FULL)
	assert_float(boat._sounder.invalid).is_equal(float(sig.range[0]))
	assert_float(boat._sounder.max_value).is_equal(float(sig.range[1]))
	assert_float(boat._sounder.warn).is_equal(sig.warn)
	assert_bool(boat._sounder.warn_is_low).is_equal(sig.warn_is_low())


## THE SENTINEL IS NOT A SHOAL. -1 sits below a LOW-side warn, so every comparison that treats
## it as a number reads open water as a permanent alarm — which is what the generated bar did,
## and the reason this widget exists at all.
func test_the_sounder_blanks_the_sentinel_instead_of_alarming_on_it() -> void:
	var sig := Contract.data.get_signal_def(Dashboard.DEPTH_SIGNAL, "out")
	var sentinel := float(sig.range[0])
	assert_bool(DepthReadout.is_invalid(sentinel, sentinel)).is_true()
	assert_bool(DepthReadout.is_invalid(sentinel - 5.0, sentinel)).is_true()
	assert_bool(DepthReadout.is_invalid(0.0, sentinel)).is_false()
	# No bottom is never an alarm...
	assert_bool(DepthReadout.in_warn(sentinel, sig.warn, true, sentinel)).is_false()
	# ...but a metre of water is, 0 (the bed at the hull) is, and deep water is not.
	assert_bool(DepthReadout.in_warn(sig.warn, sig.warn, true, sentinel)).is_true()
	assert_bool(DepthReadout.in_warn(0.0, sig.warn, true, sentinel)).is_true()
	assert_bool(DepthReadout.in_warn(5.6, sig.warn, true, sentinel)).is_false()
	# A signal with no threshold never reads as past one.
	assert_bool(DepthReadout.in_warn(0.0, NAN, true, sentinel)).is_false()


# --- the readout line's range-less extras -------------------------------------

## The range-less engine-room and marine readings ride the readout line under the HRS rule — gated on the
## CONTRACT, never on the telemetry field — and none of them may become a bar. Swept in both
## directions like the LIM/HRS cases above.
func test_the_range_less_extras_ride_the_readout() -> void:
	for family in FAMILIES:
		var out_names: Array = Contract.data.signals_for_vehicle(family, "out") \
				.map(func(sig: RefCounted) -> String: return sig.name)
		var dash := _dash(family, Dashboard.Density.FULL)
		var wanted := 0
		for extra_name: String in Dashboard.READOUT_EXTRAS:
			if not out_names.has(extra_name):
				continue
			wanted += 1
			assert_bool(dash._bars.has(extra_name)).override_failure_message(
					"'%s': '%s' generated a bar — it is a readout, not a full scale"
					% [family, extra_name]).is_false()
		assert_int(dash._readout_extras.size()).override_failure_message(
				"'%s': readout extras disagree with the contract" % family).is_equal(wanted)
	# The boat carries every one but the gearbox's ratio, which only the J1939 families declare.
	assert_int(_dash("boat", Dashboard.Density.FULL)._readout_extras.size()) \
		.is_equal(Dashboard.READOUT_EXTRAS.size() - 1)
	# The burn is the one the land families share: a car carries BURN and nothing marine; the truck
	# and the tractor add the gearbox's RATIO.
	for family in ["car", "truck", "tractor"]:
		var names: Array = []
		for extra: Array in _dash(family, Dashboard.Density.FULL)._readout_extras:
			names.append(String(extra[0]))
		var expected := ["fuel_rate"] if family == "car" else ["fuel_rate", "gear_ratio"]
		assert_array(names).override_failure_message("'%s' readout extras" % family) \
			.is_equal(expected)


# --- the node health strip (the bus made visible) -----------------------------

## One square per contract INSTANCE of node_health, on the family that declares it and on no
## other — and it survives COMPACT, because that signal renders nowhere else on the cluster.
func test_the_node_strip_is_built_only_where_node_health_is_declared() -> void:
	var built := 0
	for family in FAMILIES:
		var sig := Contract.data.get_signal_def(Dashboard.NODE_HEALTH_SIGNAL, "out")
		var declares: bool = sig != null and family in sig.vehicles
		for density in [Dashboard.Density.FULL, Dashboard.Density.COMPACT]:
			var dash := _dash(family, density)
			var want: int = sig.count if declares else 0
			assert_int(dash._node_squares.size()).override_failure_message(
					"'%s' at density %d: %d node squares, wanted %d"
					% [family, density, dash._node_squares.size(), want]).is_equal(want)
		if declares:
			built += 1
	assert_int(built).is_equal(1)  # the drone, and nothing else


## Each square is captioned with the node's own name from the ROSTER — the strip's whole point
## is saying WHICH node went, so an unnamed or misordered square is the failure worth pinning.
func test_the_node_squares_are_labelled_from_the_roster_in_order() -> void:
	var dash := _dash("drone", Dashboard.Density.FULL)
	assert_int(dash._node_squares.size()).is_equal(DroneBus.count())
	for i in dash._node_squares.size():
		var cell := dash._node_squares[i].get_parent()
		var label := cell.get_child(1) as Label
		assert_str(label.text).override_failure_message("node square %d" % i) \
				.is_equal(DroneBus.name_of(i))
	# ...and there is a colour for every health value the bus can publish, CRITICAL included.
	assert_int(Dashboard.NODE_HEALTH_COLOR.size()).is_greater(DroneBus.HEALTH_CRITICAL)


## The drone's four enum readouts reach the cluster through the GENERIC path and nothing else:
## a flavored enum "out" signal becomes a chip, full stop. Nothing in `_build_telltale_row` names
## them, and `OUT_CHIP_TEXT` is a cosmetic caption table that a missing entry falls back out of —
## so this is swept off the contract rather than listed, and a fifth dronecan enum is covered the
## day it is declared. What it protects is the RULE: the moment one of these needs a special case,
## the special case has to be generic or this fails.
func test_every_flavored_enum_out_signal_becomes_a_chip_with_no_special_casing() -> void:
	var seen := 0
	for family in FAMILIES:
		var dash := _dash(family, Dashboard.Density.FULL)
		for sig in Contract.data.signals_for_vehicle(family, "out"):
			var wants: bool = sig.has_enum() and sig.flavor != ""
			assert_bool(dash._out_chips.has(sig.name)).override_failure_message(
					"'%s' out signal '%s': chip presence disagrees with (enum + flavor)"
					% [family, sig.name]).is_equal(wants)
			if wants:
				seen += 1
		# ...and no chip exists that no signal asked for.
		for chip_name: String in dash._out_chips:
			var def := Contract.data.get_signal_def(chip_name, "out")
			assert_bool(def != null and def.has_enum() and def.flavor != "") \
					.override_failure_message("chip '%s' has no flavored enum behind it" % chip_name) \
					.is_true()
	assert_int(seen).is_greater(0)
	# The drone's four really are among them, so the sweep is not vacuously passing.
	var drone := _dash("drone", Dashboard.Density.FULL)
	for sig_name in ["mode_actual", "arming_state", "fix_type", "failsafe"]:
		assert_bool(drone._out_chips.has(sig_name)).override_failure_message(
				"'%s' did not land as a generated chip" % sig_name).is_true()


## Every bool "in" signal gets a generated lamp, so each needs a source in the cluster: a copied
## VehicleInput field or one of the computed cases. One with neither errors every frame.
func test_every_bool_in_signal_has_a_lamp_source() -> void:
	var checked := 0
	for sig in Contract.data.signals:
		if sig.dir != "in" or sig.type != "bool":
			continue
		checked += 1
		assert_bool(Dashboard.LAMP_INPUT_FIELDS.has(sig.name)
				or Dashboard.LAMP_COMPUTED.has(sig.name)) \
			.override_failure_message("bool 'in' signal '%s' is in neither " % sig.name
					+ "Dashboard.LAMP_INPUT_FIELDS nor LAMP_COMPUTED") \
			.is_true()
	assert_int(checked).is_greater(20)  # a silently-empty sweep would pass forever


## ...and each copied path names a real bool on VehicleInput: a typo reads null.
func test_every_lamp_input_field_is_a_vehicle_input_bool() -> void:
	var vi := VehicleInput.new()
	for sig_name: String in Dashboard.LAMP_INPUT_FIELDS:
		var path: NodePath = Dashboard.LAMP_INPUT_FIELDS[sig_name]
		assert_int(typeof(vi.get_indexed(path))) \
			.override_failure_message("lamp '%s' reads '%s', not a VehicleInput bool"
					% [sig_name, path]) \
			.is_equal(TYPE_BOOL)
