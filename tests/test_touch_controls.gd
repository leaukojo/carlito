extends GdUnitTestSuite
## TouchControls: the driving layer (joystick + bottom-right cluster) must stay down for the
## whole of a challenge attempt. boot.gd's `set_driving_locked`/`set_challenge_mode` are the only
## calls meant to move it; this pins the invariant across the paths that could plausibly undo it
## without going through them — a rebuild (`_build_widgets`, what a resize or theme change
## triggers), a mid-attempt vehicle change (`set_capabilities`, what boot.gd's `_on_vehicle_changed`
## calls), and F4 itself.

func _touch() -> TouchControls:
	var t: TouchControls = auto_free(TouchControls.new())
	add_child(t)
	return t


func _toggle_touch_event() -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = &"toggle_touch"
	ev.pressed = true
	return ev


func test_driving_layer_stays_hidden_through_a_challenge_attempt() -> void:
	var t := _touch()
	t.set_driving_locked(true)
	assert_bool(t._driving.visible).is_false()

	# A rebuild (window resize, theme change) must not forget the lock.
	t._build_widgets()
	assert_bool(t._driving.visible).is_false()

	# A mid-attempt vehicle change (boot.gd _on_vehicle_changed -> _bind_hud -> set_capabilities)
	# must not bring it back either.
	t.set_capabilities({"tows": true, "pto": true})
	assert_bool(t._driving.visible).is_false()

	# Unlocking (the attempt ends) restores it — F4 was never pressed, so still shown.
	t.set_driving_locked(false)
	assert_bool(t._driving.visible).is_true()


## F4 toggles the flag the lock multiplies against, but the visible result stays down.
func test_toggle_touch_key_has_no_effect_while_locked() -> void:
	var t := _touch()
	assert_bool(t._driving.visible).is_true()  # unlocked default
	t.set_driving_locked(true)
	assert_bool(t._driving.visible).is_false()
	t._unhandled_input(_toggle_touch_event())  # F4 press #1
	assert_bool(t._driving.visible).is_false()
	t._unhandled_input(_toggle_touch_event())  # F4 press #2
	assert_bool(t._driving.visible).is_false()


## RETRY/INFO carry no ActionRegistry row (the registry has no challenge concept), so they are
## gated by `set_challenge_mode` directly and must survive a rebuild the same way the lock does.
func test_challenge_pads_show_only_while_an_attempt_runs() -> void:
	var t := _touch()
	assert_int(t._challenge_pads.size()).is_equal(2)
	for p in t._challenge_pads:
		assert_bool((p as Control).visible).is_false()

	t.set_challenge_mode(true)
	for p in t._challenge_pads:
		assert_bool((p as Control).visible).is_true()

	t._build_widgets()  # a rebuild must not forget challenge mode either
	assert_int(t._challenge_pads.size()).is_equal(2)
	for p in t._challenge_pads:
		assert_bool((p as Control).visible).is_true()

	t.set_challenge_mode(false)
	for p in t._challenge_pads:
		assert_bool((p as Control).visible).is_false()


## HAND taps InputRouter's latch (one edge per press) and holds no level of its own, so the
## router's reset and the other devices' presses all reach the same brake.
func test_hand_taps_the_routers_parking_brake() -> void:
	var t := _touch()
	var hand: Control = null
	for s in t._stateful:
		if s["text"] == "HAND":
			hand = s["pad"]
	assert_object(hand).is_not_null()
	hand.held.emit(true)
	var first := t.poll()
	assert_bool(bool(first.get(&"parking_brake_toggle", false))).is_true()
	assert_bool(first.has(&"handbrake")).is_false()
	hand.held.emit(false)
	assert_bool(bool(t.poll().get(&"parking_brake_toggle", false))).is_false()


## No local poll occurs between entering and leaving a bridge-only challenge.
## HAND is a queued tap, unlike GAS which releases on loss of visibility.
func test_driving_lock_discards_pending_hand_and_shift_taps_but_keeps_lights() -> void:
	var t := _touch()
	var hand: TouchControls.Pad
	var gas: TouchControls.Pad
	for label in t.find_children("*", "Label", true, false):
		if label.text == "HAND":
			hand = label.get_parent() as TouchControls.Pad
		if label.text == "GAS":
			gas = label.get_parent() as TouchControls.Pad
	var press := InputEventScreenTouch.new()
	press.pressed = true
	gas._gui_input(press)
	hand.held.emit(true)
	hand.held.emit(false)
	t._edges[TouchControls.KEY_SHIFT_UP] = true
	t._edges[TouchControls.KEY_SHIFT_DOWN] = true
	t._edges[TouchControls.KEY_LIGHTS_CYCLE] = true
	assert_float(t._held[TouchControls.KEY_ACCEL]).is_equal(1.0)
	assert_bool(t._edges[&"parking_brake_toggle"]).is_true()
	t.set_driving_locked(true)
	t.set_driving_locked(false)
	var returned := t.poll()
	assert_bool(returned[&"parking_brake_toggle"]).is_false()
	assert_bool(returned[TouchControls.KEY_SHIFT_UP]).is_false()
	assert_bool(returned[TouchControls.KEY_SHIFT_DOWN]).is_false()
	assert_bool(returned[TouchControls.KEY_LIGHTS_CYCLE]).is_true()
	assert_float(returned[TouchControls.KEY_ACCEL]).is_equal(0.0)
	hand.held.emit(true)
	hand.held.emit(false)
	assert_bool(t.poll()[&"parking_brake_toggle"]).is_true()
	assert_bool(t.poll()[&"parking_brake_toggle"]).is_false()


func test_challenge_pads_emit_retry_and_info() -> void:
	var t := _touch()
	var fired := []
	t.retry_pressed.connect(func() -> void: fired.append("retry"))
	t.info_pressed.connect(func() -> void: fired.append("info"))
	for p in t._challenge_pads:
		p.held.emit(true)
		p.held.emit(false)
	assert_array(fired).contains_exactly_in_any_order(["retry", "info"])


## GEAR + / GEAR - show only with the local manual gearbox (the shell's `manual_gearbox`
## capability), and each tap is one shift edge.
func test_the_gear_pads_follow_the_manual_gearbox() -> void:
	var saved := GameState.current_vehicle
	GameState.current_vehicle = "car"
	var t := _touch()
	var gears: Control = null
	for g in t._gated:
		if g["id"] == &"shift":
			gears = g["node"]
	assert_object(gears).is_not_null()
	t.set_capabilities({})
	t._process(0.0)
	assert_bool(gears.visible).is_false()
	t.set_capabilities({"manual_gearbox": true})
	t._process(0.0)
	assert_bool(gears.visible).is_true()
	var up: TouchControls.Pad = gears.get_child(0)
	up.held.emit(true)
	up.held.emit(false)
	var out := t.poll()
	assert_bool(bool(out.get(TouchControls.KEY_SHIFT_UP, false))).is_true()
	assert_bool(bool(out.get(TouchControls.KEY_SHIFT_DOWN, false))).is_false()
	assert_bool(bool(t.poll().get(TouchControls.KEY_SHIFT_UP, false))).is_false()  # one edge
	GameState.current_vehicle = saved


## sloppyCAN taking the wheel hides the driving pads; a stale moment handing it back (a vehicle
## change or level load stalls the frame past Bridge.FRESHNESS_MS) must not flash them up, and
## F4 still brings them back.
func test_the_bridge_taking_over_hides_the_pads_and_a_stale_moment_does_not_show_them() -> void:
	var saved: bool = InputRouter._bridge_drives
	var t := _touch()
	assert_bool(t._driving.visible).is_true()
	InputRouter._bridge_drives = true
	t._gate_context()
	assert_bool(t._driving.visible).is_false()
	InputRouter._bridge_drives = false  # stale for a frame
	t._gate_context()
	assert_bool(t._driving.visible).is_false()
	InputRouter._bridge_drives = true
	t._gate_context()
	assert_bool(t._driving.visible).is_false()
	t._unhandled_input(_toggle_touch_event())
	assert_bool(t._driving.visible).is_true()
	InputRouter._bridge_drives = saved
