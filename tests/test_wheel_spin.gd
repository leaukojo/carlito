extends GdUnitTestSuite
## RayWheel and WheelDrive: the spin step and its stages (brake, ABS, TC, rolling moment), the
## tyre's force laws, the contact query, and the drive's pairing, differentials, crank, ESC and
## swing axle.

const WheelScript := preload("res://src/vehicles/base/wheel.gd")
const GroundDriveSpecScript := preload("res://src/vehicles/base/ground_drive_spec.gd")

const TICK := 1.0 / 60.0


func _spec() -> GroundDriveSpecScript:
	var spec: GroundDriveSpecScript = GroundDriveSpecScript.new()
	spec.wheel_radius = 0.36
	spec.wheel_inertia = 4.0
	return spec


## corner_mass is irrelevant to _integrate_spin (it sizes the CONTACT clamps, which live in
## tick()), so any positive value does; it is passed only because the constructor demands one.
## The radius and inertia are `_spec()`'s.
func _wheel() -> WheelScript:
	var w := WheelScript.new(Vector3(0.0, 0.0, 1.0), false, true, null, 300.0)
	w.apply_suspension(_spec())
	return w


# --- rolling resistance: a moment on the wheel, inside the spin step -------------

func test_a_free_wheel_crawling_uphill_pays_its_whole_rolling_resistance() -> void:
	# A free wheel rolling at its contact's speed up 25 %, at 0.03 m/s: the rolling moment is a stage
	# of the wheel's settle, so the wheel pays `crr N` whatever the grade and the speed. A drag force capped per
	# contact less gravity on the contact's own mass paid nothing under `g sin * dt` (39.6 mm/s here).
	# In mud too: the soil's drag is a force on the body (`force_soil`), never in the moment.
	for terrains: Array[Node] in [[] as Array[Node], _mud()]:
		var grade := atan(0.25)
		var root: Node3D = auto_free(Node3D.new())
		root.basis = Basis(Vector3.RIGHT, grade)  # body -Z, the wheel's forward, points uphill
		add_child(root)
		_box(root, Vector3(4.0, 1.0, 4.0), Vector3(0.0, -0.5, 0.0))
		var body := RigidBody3D.new()
		body.freeze = true
		body.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		body.collision_layer = 0
		root.add_child(body)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var gd: GroundDriveSpecScript = GroundDriveSpecScript.new()
		gd.wheel_radius = 0.36
		gd.wheel_inertia = 1.0
		gd.tyre_half_width = 0.1
		gd.rest_length = 0.3
		gd.spring_rate = 100000.0
		gd.rolling_resistance = 0.02
		var w := WheelScript.new(Vector3(0.0, 0.6, 0.0), false, true, null, 300.0)
		w.apply_suspension(gd)
		var v := 0.03
		body.linear_velocity = root.basis * Vector3(0.0, 0.0, -v)
		w.omega = v / gd.wheel_radius
		w.tick(body, gd, root.get_world_3d().direct_space_state, 0.0, 0.0, TICK, terrains)
		assert_bool(w.in_contact).is_true()
		assert_float(w.force_roll).is_equal_approx(-0.02 * w.suspension_force,
				0.05 * 0.02 * w.suspension_force)
		# The moment is not the brake's: no brake reacts or heats on it, and the wheel is not
		# brake-held.
		assert_float(w.brake_reacted).is_equal(0.0)
		assert_bool(w._spin_held).is_false()
		assert_float(w.roll_reacted).is_equal_approx(-w.force_roll * gd.wheel_radius, 1e-6)
		# The soil pushes against the climb, never past its drag.
		assert_float(w.force_soil).is_between(-w.surface_drag * w.suspension_force, 0.0)
		assert_bool(terrains.is_empty() or w.force_soil < 0.0).is_true()
		remove_child(root)
		root.free()


func test_a_coasting_body_loses_speed_at_its_rolling_resistance() -> void:
	# Four free wheels at 3 m/s on the flat, nothing else slowing the body: it loses `sum crr N` over
	# its mass and its wheels' inertia, every wheel's rolling reaching the body through its tyre. In
	# mud the soil's drag joins it: a force on the body, whose tyres then slow the wheels with it.
	for terrains: Array[Node] in [[] as Array[Node], _mud()]:
		var drag := 0.0 if terrains.is_empty() else Surface.drag(Surface.MUD)
		var bench: Array = await _settled_bench(0.012, terrains)
		var body: RigidBody3D = bench[0]
		var drive: WheelDrive = bench[1]
		var spec: VehicleSpec = bench[2]
		body.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
		body.linear_damp = 0.0
		body.linear_velocity = Vector3(0.0, 0.0, -3.0)  # forward is -Z
		for w in drive.wheels:
			w.omega = 3.0 / w.wheel_radius
		await _bench_ticks(body, drive, spec, 0.0, 10, terrains)
		var v0 := -body.linear_velocity.z
		var ticks := 60
		var load_sum := 0.0
		for _i in ticks:
			await _bench_ticks(body, drive, spec, 0.0, 1, terrains)
			for w in drive.wheels:
				load_sum += w.suspension_force
		var v1 := -body.linear_velocity.z
		var inertia := 0.0
		for w in drive.wheels:
			inertia += w.wheel_inertia / (w.wheel_radius * w.wheel_radius)
		var expected := (0.012 + drag) * load_sum / ticks / (spec.mass + inertia)
		assert_float((v0 - v1) / (ticks * TICK) / expected).override_failure_message(
				"drag %.2f: lost %.4f of (crr + drag) N / (M + sum I / r^2)"
				% [drag, (v0 - v1) / (ticks * TICK) / expected]).is_equal_approx(1.0, 0.01)
		_free_bench(body)


func test_the_soil_stops_a_free_body_without_rolling_it_back_and_holds_it_on_a_grade() -> void:
	# Free wheels on mud. On the flat from 1 m/s the soil stops the body and no wheel turns back
	# (the body itself rocks back on its springs as its dive unwinds, the patches standing). On 5 %,
	# under the soil's 0.10, it holds the body: the rut spring sees the grade through the creep the
	# stop's cap lets through, and takes up its deflection (`grade / drag` of STICK_DEFLECTION, on
	# a time constant `long_mass / (dt k)`, about 1.2 s here) with no creep after.
	var terrains := _mud()
	var bench: Array = await _settled_bench(0.012, terrains)
	var body: RigidBody3D = bench[0]
	var drive: WheelDrive = bench[1]
	var spec: VehicleSpec = bench[2]
	body.linear_velocity = Vector3(0.0, 0.0, -1.0)  # forward is -Z
	for w in drive.wheels:
		w.omega = 1.0 / w.wheel_radius
	var least := INF
	for _i in 240:
		await _bench_ticks(body, drive, spec, 0.0, 1, terrains)
		for w in drive.wheels:
			least = minf(least, w.omega)
	assert_float(least).override_failure_message("a wheel turned back at %.6f rad/s" % least) \
			.is_greater_equal(0.0)
	assert_float(body.linear_velocity.length()).is_less(1e-4)
	_free_bench(body)
	bench = await _settled_bench(0.012, terrains, atan(0.05))
	body = bench[0]
	drive = bench[1]
	spec = bench[2]
	var released := body.global_position
	await _bench_ticks(body, drive, spec, 0.0, 300, terrains)
	var start := body.global_position
	await _bench_ticks(body, drive, spec, 0.0, 60, terrains)
	var settled := start.distance_to(released)
	var crept := body.global_position.distance_to(start)
	assert_float(settled).override_failure_message("settled %.4f m" % settled) \
			.is_less(WheelScript.STICK_DEFLECTION)
	assert_float(crept).override_failure_message("crept %.5f m in the second after 6.5 s" % crept) \
			.is_less(1e-4)
	_free_bench(body)


func test_a_saturating_drive_on_flat_mud_gains_at_most_its_grip_less_the_soil() -> void:
	# Every wheel driven far past its grip, TC holding each at the curve's peak, on flat mud: the
	# patches give `mu grip N` at most, and the soil takes `drag N` through the axles outside the
	# tyre's budget, so the body gains at most `(mu grip - drag) g`. As a moment on the wheel the
	# drive paid the soil and the patches still gave `mu grip N`: the body gained `mu grip g`.
	var terrains := _mud()
	var bench: Array = await _settled_bench(0.0, terrains, 0.0, true)
	var body: RigidBody3D = bench[0]
	var drive: WheelDrive = bench[1]
	var spec: VehicleSpec = bench[2]
	body.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	body.linear_damp = 0.0
	body.linear_velocity = Vector3(0.0, 0.0, -4.0)  # forward is -Z, over every slip floor
	for w in drive.wheels:
		w.omega = 4.0 / w.wheel_radius
	var torque := 20000.0  ## N·m over the axles, several times what the four patches carry
	await _bench_ticks(body, drive, spec, torque, 10, terrains)
	var v0 := -body.linear_velocity.z
	var ticks := 30
	await _bench_ticks(body, drive, spec, torque, ticks, terrains)
	var v1 := -body.linear_velocity.z
	var grip := spec.ground_drive.mu_long * Surface.ref_grip(Surface.MUD)
	var bound := (grip - Surface.drag(Surface.MUD)) * BrakeSizing.G
	var gained := (v1 - v0) / (ticks * TICK)
	assert_float(gained / bound).override_failure_message(
			"gained %.3f m/s^2, %.3f of (mu grip - drag) g" % [gained, gained / bound]) \
			.is_between(0.97, 1.01)


## A free wheel and the `mass` (kg) its contact moves, on `fz` N at `crr`, rolling together at
## `v0` m/s and left alone: the contact's speed after each of `ticks`, stepped the way
## `RayWheel.tick` and `apply_patch` build it (the start slip's force, under its one-tick cap,
## sizes the spin step, the rolling moment `crr fz r` its settle's first stage; the body takes the
## settled slip's).
func _free_pair_speeds(mass: float, fz: float, crr: float, v0: float,
		ticks: int) -> PackedFloat64Array:
	var w := _wheel()
	var r := _spec().wheel_radius
	w.omega = v0 / r
	var v := v0
	var speeds := PackedFloat64Array()
	for i in ticks:
		var floor_vel := WheelScript.slip_floor_for(fz, mass, _curve(), TICK)
		var denom := maxf(absf(v), floor_vel)
		var slip_vel := w.omega * r - v
		var cap := mass * absf(slip_vel) / TICK
		var start := clampf(WheelScript.combined_slip_force(slip_vel / denom, 0.0,
				fz, fz, _curve()).x, -cap, cap)
		var k0 := minf(fz * WheelScript.zero_slip_rise(_curve()) / denom, mass / TICK) \
				* r * r * TICK / w.wheel_inertia
		w._integrate_spin(0.0, -start * r, 0.0, TICK, slip_vel, v, 0.0, 0.0, 0.0, floor_vel, k0,
				crr * fz * r)
		var settled := w.omega * r - v
		cap = mass * absf(settled) / TICK
		var f := clampf(WheelScript.combined_slip_force(settled / denom, 0.0,
				fz, fz, _curve()).x, -cap, cap)
		v += f / mass * TICK
		speeds.append(v)
	return speeds


func test_a_free_wheel_and_its_body_roll_to_rest_and_never_back() -> void:
	# A semi's drive corner (19 kN on a 1500 kg cap mass, the force under its cap) and a heavier one
	# on the raised floor (the force at the cap), on a commercial radial and in mud.
	for fz: float in [19000.0, 30000.0]:
		for crr: float in [0.007, 0.007 + 0.2]:
			var speeds := _free_pair_speeds(1500.0, fz, crr, 0.05, 900)
			var label := "%.0f N, crr %.3f" % [fz, crr]
			var worst_back := 0.0
			var last := 0.0
			for i in speeds.size():
				worst_back = minf(worst_back, speeds[i])
				if i >= speeds.size() - 30:
					last = maxf(last, absf(speeds[i]))
			assert_float(worst_back).override_failure_message("%s: rolled back at %.6f m/s"
					% [label, worst_back]).is_greater_equal(-1e-9)
			assert_float(last).override_failure_message("%s: still %.6f m/s after 15 s"
					% [label, last]).is_less(1e-4)


## A 1500 kg four-wheel bench (rear drive, no drivetrain) settled on flat ground, ticked by its
## `WheelDrive` once per physics frame: [body, drive, spec]. `terrains` paint the ground,
## `grade` (rad) tilts it with the body's forward (-Z) uphill, `traction` drives every wheel
## with TC on.
func _settled_bench(crr: float, terrains: Array[Node] = [], grade := 0.0,
		traction := false) -> Array:
	var spec := _bench_spec(1500.0)
	var gd := spec.ground_drive
	gd.wheel_radius = 0.36
	gd.tyre_half_width = 0.1
	gd.rest_length = 0.3
	gd.spring_rate = 40000.0
	gd.damper_bump = 3000.0
	gd.damper_rebound = 4000.0
	gd.rolling_resistance = crr
	gd.driven_front = traction
	gd.tcs_equipped = traction
	var root: Node3D = auto_free(Node3D.new())
	root.basis = Basis(Vector3.RIGHT, grade)
	add_child(root)
	_box(root, Vector3(40.0, 1.0, 200.0), Vector3(0.0, -0.5, 0.0))
	var body := RigidBody3D.new()
	body.mass = 1500.0
	body.collision_layer = 0
	body.collision_mask = 0
	var hull := CollisionShape3D.new()
	hull.shape = BoxShape3D.new()
	(hull.shape as BoxShape3D).size = Vector3(1.8, 0.6, 4.0)
	body.add_child(hull)
	root.add_child(body)
	body.position = Vector3(0.0, 0.58, 0.0)
	var drive := WheelDrive.new(body, spec)
	await _bench_ticks(body, drive, spec, 0.0, 90, terrains)
	return [body, drive, spec]


## Free a bench's ground and body (`_settled_bench`), so the next case's casts find only its own.
func _free_bench(body: RigidBody3D) -> void:
	var root := body.get_parent()
	remove_child(root)
	root.free()


func _bench_ticks(body: RigidBody3D, drive: WheelDrive, spec: VehicleSpec, axle_torque: float,
		ticks: int, terrains: Array[Node] = []) -> void:
	var input := VehicleInput.new()
	for _i in ticks:
		await get_tree().physics_frame
		drive.drive_omega(spec.ground_drive, input)
		drive.tick(body, spec, input, 0.0, axle_torque, body.linear_velocity.length(), TICK,
				terrains)


func test_a_free_wheel_s_slip_never_reverses_tick_to_tick() -> void:
	# A body coasting at a crawl: the body takes the tyre's force at the slip the spin step settles
	# on, so the slip decays toward the road's without crossing it. Pushed with the start slip's
	# force while the step reacts the settled one's, it reverses every tick (`(1 / (1 + k) - a) s`).
	# Read from the kick's third tick: the kick finds the wheels still, and the slip of the coast
	# that follows has the other sign (the wheels' spin outlasts the body's rolling drag).
	var bench: Array = await _settled_bench(0.012)
	var body: RigidBody3D = bench[0]
	var drive: WheelDrive = bench[1]
	body.linear_velocity = Vector3(0.0, 0.0, -0.05)  # forward is -Z
	await _bench_ticks(body, drive, bench[2], 0.0, 2)
	var last := PackedFloat64Array([0.0, 0.0, 0.0, 0.0])
	var reversals := 0
	for _tick in 30:
		await _bench_ticks(body, drive, bench[2], 0.0, 1)
		for i in drive.wheels.size():
			var w := drive.wheels[i]
			var s := w.long_slip
			if absf(s) > 1e-5 and absf(last[i]) > 1e-5 and signf(s) != signf(last[i]):
				reversals += 1
			last[i] = s
	assert_int(reversals).override_failure_message("a free wheel's slip reversed %d times"
			% reversals).is_equal(0)


func test_a_crawl_s_drive_reaches_the_body() -> void:
	# A constant drive under LOW_SPEED_FLOOR, two of four wheels driven: the body takes the drive
	# less the wheels' own share of the acceleration (`k / (k + a)`, about 0.97 here). Pushed with
	# the start slip's force it took about `1 / (1 + a)` of it, a quarter lost.
	var bench: Array = await _settled_bench(0.0)
	var body: RigidBody3D = bench[0]
	var drive: WheelDrive = bench[1]
	var spec: VehicleSpec = bench[2]
	var torque := 1080.0  ## N·m over the axle: 3 kN at the rims, 2 m/s^2
	var push := torque / spec.ground_drive.wheel_radius
	await _bench_ticks(body, drive, spec, torque, 5)
	var least := INF
	for _tick in 30:
		await _bench_ticks(body, drive, spec, torque, 1)
		var sum := 0.0
		for w in drive.wheels:
			if w.driven:
				sum += w.force_long
		least = minf(least, sum)
	assert_float(body.linear_velocity.length()).is_less(WheelScript.LOW_SPEED_FLOOR)
	assert_float(least / push).override_failure_message("the body took %.3f of the drive"
			% (least / push)).is_greater(0.95)


func test_a_pushed_body_gains_speed_on_its_mass_and_its_wheels_inertia() -> void:
	# A constant push on a body in N under LOW_SPEED_FLOOR: it gains `F / (M + sum I / r^2)`. Pushed
	# with the start slip's force, each contact carried its tyre's slope times the tick (`C dt` kg,
	# up to its cap mass) beside the body, and the body gained about a third less.
	var bench: Array = await _settled_bench(0.0)
	var body: RigidBody3D = bench[0]
	var drive: WheelDrive = bench[1]
	var spec: VehicleSpec = bench[2]
	var push := 1500.0
	body.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE  # the default 0.1 / s takes 5 % here
	body.linear_damp = 0.0
	body.add_constant_central_force(Vector3(0.0, 0.0, -push))  # forward is -Z
	await _bench_ticks(body, drive, spec, 0.0, 10)
	var v0 := -body.linear_velocity.z
	var ticks := 40
	await _bench_ticks(body, drive, spec, 0.0, ticks)
	var v1 := -body.linear_velocity.z
	var inertia := 0.0
	for w in drive.wheels:
		inertia += w.wheel_inertia / (w.wheel_radius * w.wheel_radius)
	var expected := push / (spec.mass + inertia)
	assert_float(v1).is_less(WheelScript.LOW_SPEED_FLOOR)
	assert_float((v1 - v0) / (ticks * TICK) / expected).override_failure_message(
			"gained %.4f of F / (M + sum I / r^2)" % ((v1 - v0) / (ticks * TICK) / expected)) \
			.is_equal_approx(1.0, 0.01)


func test_a_wheel_at_zero_slip_steps_on_the_curve_s_first_slope() -> void:
	# At exactly zero slip the secant has no stiffness: the step takes the one it is given, so a
	# drive gains the wheel `tau / (1 + k0)`, never the whole `tau`. None given (off the ground):
	# the whole `tau`.
	var spec := _spec()
	var tau := 400.0 * TICK / spec.wheel_inertia
	var k0 := 12.0
	var w := _wheel()
	w._integrate_spin(400.0, 0.0, 0.0, TICK, 0.0, 0.0, 0.0, 0.0, 0.0,
			WheelScript.LOW_SPEED_FLOOR, k0)
	assert_float(w.omega).is_equal_approx(tau / (1.0 + k0), 1e-9)
	var free := _wheel()
	free._integrate_spin(400.0, 0.0, 0.0, TICK, 0.0)
	assert_float(free.omega).is_equal_approx(tau, 1e-9)
	# The curve's first slope: the shipped curve's rise to its peak.
	assert_float(WheelScript.zero_slip_rise(_curve())).is_equal_approx(1.0 / 0.12, 1e-6)


func test_a_held_wheel_at_zero_slip_stays_rigid_under_its_patch_spring() -> void:
	# A wheel the brake or the pawl holds stands at zero slip with its patch spring carrying the
	# load: the spring's reaction does not fall with the slip, so its secant stays near-rigid and
	# the curve's first slope must not replace it (`suv` held on 30 % in P turned its wheels
	# 0.26 rad/s in one tick that way, and the lock let go).
	var spec := _spec()
	spec.wheel_inertia = 1.2
	var w := WheelScript.new(Vector3(0.0, 0.0, 1.0), false, true, null, 300.0)
	w.apply_suspension(spec)
	w._integrate_spin(0.0, -480.0, 0.0, TICK, 0.0, 0.0, 0.0, 0.0, 0.0,
			WheelScript.LOW_SPEED_FLOOR, 24.56)
	assert_float(absf(w.omega)).is_less(1e-6)


func test_an_airborne_wheel_makes_no_rolling_force() -> void:
	var w: WheelScript = await _spun_wheel(null, null, [] as Array[Node], 5.0)
	assert_bool(w.in_contact).is_false()
	assert_float(w.force_roll).is_equal(0.0)


# --- combined slip: one slip vector, the force along it ---------------------------

const B_LONG := 1050.0
const B_LAT := 950.0


func _curve() -> PackedVector2Array:
	return _spec().grip_curve


func test_a_locked_wheel_stops_steering_and_abs_keeps_it_steering() -> void:
	# The same 0.05 lateral slip (~3 deg) rolling, at ABS's grip-peak slip, and locked.
	var rolling := WheelScript.combined_slip_force(0.0, 0.05, B_LONG, B_LAT, _curve())
	var abs_held := WheelScript.combined_slip_force(-WheelScript.ABS_SLIP, 0.05, B_LONG, B_LAT,
			_curve())
	var locked := WheelScript.combined_slip_force(-1.0, 0.05, B_LONG, B_LAT, _curve())
	# Locked, the force opposes the slide: its lateral share is the slide's own, 0.05 of it.
	assert_float(locked.y / rolling.y).is_less(0.1)
	assert_float(locked.y / -locked.x).is_equal_approx(0.05 * B_LAT / B_LONG, 1e-5)
	# ABS holds the peak and keeps a real share of the cornering force.
	assert_float(abs_held.y / rolling.y).is_greater(0.6)
	assert_float(-abs_held.x).is_greater(-locked.x)


func test_on_the_linear_rise_each_axis_is_what_it_would_be_alone() -> void:
	var f := WheelScript.combined_slip_force(0.03, -0.04, B_LONG, B_LAT, _curve())
	assert_float(f.x).is_equal_approx(B_LONG * 0.03 / 0.12, 1e-3)
	assert_float(f.y).is_equal_approx(-B_LAT * 0.04 / 0.12, 1e-3)


func test_combined_force_never_leaves_the_ellipse_and_is_zero_without_slip() -> void:
	assert_that(WheelScript.combined_slip_force(0.0, 0.0, B_LONG, B_LAT, _curve())) \
			.is_equal(Vector2.ZERO)
	# A curve peaking above 1 still cannot breach the budget.
	var hot := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.12, 1.4), Vector2(1.0, 1.2)])
	for slip: Vector2 in [Vector2(0.12, 0.0), Vector2(0.1, 0.1), Vector2(-1.0, 0.3)]:
		var f := WheelScript.combined_slip_force(slip.x, slip.y, B_LONG, B_LAT, hot)
		assert_float(Vector2(f.x / B_LONG, f.y / B_LAT).length()).is_less_equal(1.0 + 1e-5)


# --- the cornering-stiffness load law: the side slip read against its own peak -----

const REF_N := 3000.0  ## the even corner load the laws are referred to
## The loads the clamps allow, as multiples of REF_N: `load_scaled_mu`'s floor up to the default
## `max_suspension_force` on a 300 kg corner (30 kN / 2943 N).
const LOADS: Array[float] = [0.25, 0.5, 1.0, 2.0, 10.2]
## `cornering_peak_load` around the sourced 1.92-3.33 (`docs/handling.md` § Balance).
const PEAKS: Array[float] = [1.5, 1.92, 2.56, 3.33]


func test_the_lateral_peak_slip_is_the_curves_at_the_reference_and_when_off() -> void:
	assert_float(WheelScript.lateral_peak_slip(REF_N, REF_N, 0.1, 2.56)).is_equal_approx(1.0, 1e-6)
	assert_float(WheelScript.lateral_peak_slip(2.0 * REF_N, REF_N, 0.1, 0.0)).is_equal(1.0)
	# Finite at no load: the budget is 0 there, but the multiple must not be NAN.
	assert_bool(is_finite(WheelScript.lateral_peak_slip(0.0, REF_N, 0.1, 2.56))).is_true()


## A wheel's side force at `ratio` times REF_N and side slip `slip_lat`, built the way `tick` builds
## it: budget `mu(L) * L`, the side slip over `lateral_peak_slip`.
func _side_force(ratio: float, slip_long: float, slip_lat: float, peak: float,
		sensitivity := 0.1) -> Vector2:
	var n_load := ratio * REF_N
	var budget_lat := WheelScript.load_scaled_mu(MU, n_load, REF_N, sensitivity) * n_load
	return WheelScript.combined_slip_force(slip_long, slip_lat, budget_lat, budget_lat, _curve(),
			WheelScript.lateral_peak_slip(n_load, REF_N, sensitivity, peak))


func test_with_the_law_on_an_axle_under_transfer_loses_stiffness() -> void:
	# Outer plus inner wheel at a small slip, against twice the static wheel.
	for peak: float in PEAKS:
		var static_pair := 2.0 * _side_force(1.0, 0.0, 0.01, peak).y
		for d: float in [0.2, 0.5, 0.9]:
			assert_float(_side_force(1.0 + d, 0.0, 0.01, peak).y
					+ _side_force(1.0 - d, 0.0, 0.01, peak).y).is_less(static_pair)


func test_the_law_moves_where_the_side_force_peaks_never_the_peak() -> void:
	for peak: float in PEAKS:
		for ratio: float in LOADS:
			var n_load := ratio * REF_N
			var budget := WheelScript.load_scaled_mu(MU, n_load, REF_N, 0.1) * n_load
			var p := WheelScript.lateral_peak_slip(n_load, REF_N, 0.1, peak)
			assert_float(_side_force(ratio, 0.0, 0.12 * p, peak).y).is_equal_approx(budget,
					budget * 1e-5)
			# And nowhere past the ellipse, side slip alone or combined.
			for slip: Vector2 in [Vector2(0.0, 0.05), Vector2(0.0, 2.0), Vector2(0.1, 0.1),
					Vector2(-1.0, 0.3), Vector2(0.05, -0.6)]:
				var f := _side_force(ratio, slip.x, slip.y, peak)
				assert_float(f.length() / budget).is_less_equal(1.0 + 1e-5)


func test_with_the_law_on_a_locked_wheel_still_stops_steering() -> void:
	# The force's tilt off the slide is `1 / lateral_peak_slip`: most toward the side on a light wheel
	# (p down to 0.82 at c 1.5, 0.91 at the van's 1.92), least on a heavy one. Locked at 0.05 side
	# slip the law off puts 4.0 % of the budget sideways; the worst here 4.9 %.
	var off := _side_force(1.0, -1.0, 0.05, 0.0)
	var off_share := off.y / -off.x
	for peak: float in PEAKS:
		for sensitivity: float in [0.08, 0.12]:
			for ratio: float in LOADS:
				var locked := _side_force(ratio, -1.0, 0.05, peak, sensitivity)
				var share := locked.y / -locked.x
				assert_float(share / off_share).override_failure_message(
						"c %.2f s %.2f at %.2f ref: %.3f" % [peak, sensitivity, ratio, share / off_share]) \
						.is_less(1.25)
				if peak >= 1.92:
					assert_float(share / off_share).is_less(1.15)
				if ratio >= 2.0:
					assert_float(share).is_less(off_share)


func test_a_crawling_contact_on_a_steep_side_rise_settles_without_a_cycle() -> void:
	# One contact crawling at 1 m/s (under the slip floor, past the patch spring), a steady side
	# demand of half its budget, near the least side peak slip of the lowest law here (c 1.5): the
	# side rise passes the one-tick cap, which holds it deadbeat, never ringing.
	var n_load := 0.35 * REF_N
	var budget := WheelScript.load_scaled_mu(MU, n_load, REF_N, 0.08) * n_load
	var p := WheelScript.lateral_peak_slip(n_load, REF_N, 0.08, 1.5)
	var mass := 60.0  ## a light cap mass, so the curve's rise is past the cap
	assert_float(budget / (0.12 * p * WheelScript.LOW_SPEED_FLOOR)).is_greater(mass / TICK)
	var demand := 0.5 * budget
	var v := 0.0
	var prev_dv := 0.0
	var flips := 0
	for _i in 300:
		var tyre := WheelScript.combined_slip_force(0.0, -v / WheelScript.LOW_SPEED_FLOOR, budget,
				budget, _curve(), p)
		var f := clampf(tyre.y, -mass * absf(v) / TICK, mass * absf(v) / TICK)
		var dv := (demand + f) / mass * TICK
		if absf(dv) > 1e-9 and absf(prev_dv) > 1e-9 and signf(dv) * signf(prev_dv) < 0.0:
			flips += 1  ## float noise around the settled force is not a cycle
		prev_dv = dv
		v += dv
	assert_int(flips).is_equal(0)
	assert_float(prev_dv).is_equal_approx(0.0, 1e-6)


# --- static friction: the patch spring a held wheel stands on ---------------------

const CORNER_KG := 350.0
const MU := 1.0


## One contact on a grade (`grade` = rise/run), its wheel held, stepped explicitly at 60 Hz the way
## `RayWheel.tick` builds the force: the slip force (one-tick capped) as the damper, the patch
## spring beside it, the sum in the ellipse. Semi-implicit Euler like the solver. Returns
## (position, velocity) along the slope after `ticks` (+ = up it).
func _held_on_grade(grade: float, ticks: int) -> Vector2:
	var a := atan(grade)
	var budget := MU * CORNER_KG * 9.81 * cos(a)
	var weight := -CORNER_KG * 9.81 * sin(a)
	var x := 0.0
	var v := 0.0
	var stick := Vector2.ZERO
	var k := WheelScript.stick_stiffness(budget, CORNER_KG, TICK)
	for _i in ticks:
		var slip_vel := -v  ## a held wheel: the whole contact velocity is slide
		var tyre := WheelScript.combined_slip_force(
				slip_vel / maxf(absf(v), WheelScript.LOW_SPEED_FLOOR), 0.0, budget, budget, _curve())
		var f_long := clampf(tyre.x, -CORNER_KG * absf(slip_vel) / TICK,
				CORNER_KG * absf(slip_vel) / TICK)
		var w := clampf(1.0 - absf(v) / WheelScript.STICK_SPEED, 0.0, 1.0)
		stick = WheelScript.stick_step(stick, Vector2(slip_vel, 0.0), 0.0, TICK)
		stick = WheelScript.stick_saturate(stick, Vector2(k, k), budget, budget)
		var f := WheelScript.friction_ellipse(Vector2(f_long, 0.0) + w * k * stick, budget, budget)
		v += (f.x + weight) / CORNER_KG * TICK
		x += v * TICK
	return Vector2(x, v)


func test_a_braked_wheel_holds_at_rest_on_a_grade() -> void:
	# A minute held on 10 % and 30 %, both inside mu = 1: the patch spring takes the grade and the
	# contact stays put. The slip force alone, a damper, creeps here (~2 and ~5 cm/s).
	for grade: float in [0.1, 0.3]:
		var settled := _held_on_grade(grade, 90)  ## 1.5 s, the spring wound up
		var end := _held_on_grade(grade, 3690)
		assert_float(absf(end.x - settled.x)).override_failure_message(
				"crept %.3f mm in 60 s on %.0f %%" % [(end.x - settled.x) * 1000.0, grade * 100.0]) \
				.is_less(1e-4)
		assert_float(absf(end.y)).is_less(1e-5)
		# What it gave to get there is the spring's wind-up: the grade over its stiffness.
		var a := atan(grade)
		assert_float(end.x).is_equal_approx(-WheelScript.STICK_DEFLECTION * tan(a) / MU, 2e-4)


func test_past_its_grip_a_held_wheel_slides_at_the_friction_limit() -> void:
	# 1.5 rise/run beats mu = 1: the spring saturates and the contact slides at Coulomb's
	# g (sin a - mu cos a), not at a viscous crawl.
	var a := atan(1.5)
	var coulomb := 9.81 * (sin(a) - MU * cos(a))
	# Over its first quarter second the tyre's mean force is the budget, short only of the wind-up
	# and the grip curve's tail (0.8-1.0): a viscous creep would barely move.
	var end := _held_on_grade(1.5, 15)
	var mean_force := 1.0 - (-end.y / (15.0 * TICK) - coulomb) / (9.81 * MU * cos(a))
	assert_float(mean_force).override_failure_message("mean tyre force %.2f of the budget"
			% mean_force).is_between(0.85, 1.0)


func test_the_patch_spring_relaxes_as_it_rolls_and_never_flips() -> void:
	var z := Vector2(0.01, -0.01)
	assert_that(WheelScript.stick_step(z, Vector2.ZERO, 0.0, TICK)).is_equal(z)
	# One relaxation length rolled is e^-1 of the deflection; a huge roll speed decays toward 0,
	# never past it.
	var one := WheelScript.stick_step(z, Vector2.ZERO, WheelScript.STICK_RELAX / TICK, TICK)
	assert_float(one.x).is_equal_approx(0.01 * exp(-1.0), 1e-6)
	var fast := WheelScript.stick_step(z, Vector2.ZERO, 1000.0, TICK)
	assert_float(fast.x).is_between(0.0, 1e-6)
	assert_float(fast.y).is_between(-1e-6, 0.0)
	# The slide adds its own distance.
	assert_float(WheelScript.stick_step(Vector2.ZERO, Vector2(0.6, 0.0), 0.0, TICK).x) \
			.is_equal_approx(0.6 * TICK, 1e-7)


func test_the_patch_spring_reaches_the_budget_at_its_deflection_under_the_tick_clamp() -> void:
	# A car corner: 3400 N at 2 cm, well inside 0.25 * m / dt^2.
	assert_float(WheelScript.stick_stiffness(3400.0, CORNER_KG, TICK)) \
			.is_equal_approx(3400.0 / WheelScript.STICK_DEFLECTION, 1e-3)
	# A light mass under a big budget: the tick clamp binds.
	assert_float(WheelScript.stick_stiffness(3400.0, 10.0, TICK)) \
			.is_equal_approx(WheelScript.STICK_TICK_STIFFNESS * 10.0 / (TICK * TICK), 1e-3)


func test_a_saturated_patch_spring_carries_exactly_the_budget() -> void:
	var k := Vector2(50000.0, 40000.0)  ## clamped below budget / STICK_DEFLECTION
	var z := WheelScript.stick_saturate(Vector2(1.0, 1.0), k, B_LONG, B_LAT)
	assert_float(Vector2(k.x * z.x / B_LONG, k.y * z.y / B_LAT).length()) \
			.is_equal_approx(1.0, 1e-5)
	# Inside the ellipse it is left alone; no budget, no spring.
	var small := Vector2(0.001, -0.001)
	assert_that(WheelScript.stick_saturate(small, k, B_LONG, B_LAT)).is_equal(small)
	assert_that(WheelScript.stick_saturate(small, k, 0.0, B_LAT)).is_equal(Vector2.ZERO)


func test_the_friction_ellipse_keeps_direction_and_never_leaves_the_budget() -> void:
	var f := WheelScript.friction_ellipse(Vector2(3000.0, -2000.0), B_LONG, B_LAT)
	assert_float(Vector2(f.x / B_LONG, f.y / B_LAT).length()).is_equal_approx(1.0, 1e-5)
	assert_float(f.y / f.x).is_equal_approx(-2000.0 / 3000.0, 1e-5)
	assert_that(WheelScript.friction_ellipse(Vector2(10.0, 10.0), B_LONG, B_LAT)) \
			.is_equal(Vector2(10.0, 10.0))


func test_a_brake_that_stops_the_spin_holds_the_wheel_and_a_weak_one_does_not() -> void:
	# The held latch is the step's own Coulomb check: brake >= the reaction it must carry.
	var w := _wheel()
	w._integrate_spin(0.0, -900.0, 1000.0, TICK, 0.001)
	assert_float(w.omega).is_equal(0.0)
	assert_bool(w._spin_held).is_true()
	var weak := _wheel()
	weak._integrate_spin(0.0, -900.0, 800.0, TICK, 0.001)
	assert_float(weak.omega).is_not_equal(0.0)
	assert_bool(weak._spin_held).is_false()
	# No brake is never a hold, however still the wheel.
	var free := _wheel()
	free._integrate_spin(0.0, 0.0, 0.0, TICK, 0.0)
	assert_bool(free._spin_held).is_false()


func test_a_held_patch_carries_no_more_than_its_brake_holds() -> void:
	# 305 Nm on 0.36 m against no drive: under the tyre's 4000 N, so the brake bounds both ways.
	var share := WheelScript.HELD_SHARE
	var none := WheelScript.held_force_range(4000.0, 305.0, 0.0, 0.36)
	assert_float(none.y).is_equal_approx(share * 305.0 / 0.36, 1e-3)
	assert_float(none.x).is_equal_approx(-share * 305.0 / 0.36, 1e-3)
	# A drive is held with its sign: 100 Nm forward (a converter's creep) lets the patch push the
	# body forward by that much more and backward by that much less; reversed, the other way.
	var fwd := WheelScript.held_force_range(4000.0, 305.0, 100.0, 0.36)
	assert_float(fwd.y).is_equal_approx((100.0 + share * 305.0) / 0.36, 1e-3)
	assert_float(fwd.x).is_equal_approx((100.0 - share * 305.0) / 0.36, 1e-3)
	var back := WheelScript.held_force_range(4000.0, 305.0, -100.0, 0.36)
	assert_float(back.y).is_equal_approx(-fwd.x, 1e-3)
	# More drive than brake holds nothing.
	assert_vector(WheelScript.held_force_range(4000.0, 305.0, 400.0, 0.36)).is_equal(Vector2.ZERO)
	# A strong brake leaves the tyre's budget.
	assert_vector(WheelScript.held_force_range(4000.0, 5000.0, 0.0, 0.36)) \
			.is_equal(Vector2(-4000.0, 4000.0))
	# At either edge the step's Coulomb check still holds the wheel.
	for edge: float in [fwd.x, fwd.y]:
		var w := _wheel()
		w._integrate_spin(100.0, -edge * 0.36, 305.0, TICK, 0.0)
		assert_bool(w._spin_held).is_true()


# --- tyre load sensitivity: mu against the corner's static reference -------------

## Reference per-wheel load, in newtons; any value does, the law is a ratio.
const REF_LOAD := 3000.0


func test_load_scaled_mu_is_the_identity_at_the_reference_and_at_zero_sensitivity() -> void:
	# Sensitivity 0 is the exactly-linear law: mu comes back untouched at ANY load, which is what
	# lets a family opt in without moving anybody else's numbers.
	for n: float in [0.0, REF_LOAD * 0.1, REF_LOAD, REF_LOAD * 8.0]:
		assert_float(WheelScript.load_scaled_mu(1.05, n, REF_LOAD, 0.0)).is_equal(1.05)
	# At the reference load it is the identity for any sensitivity — the reason every brake number
	# derived at the even static load still means what it said.
	for sens: float in [0.08, 0.10, 0.12]:
		assert_float(WheelScript.load_scaled_mu(1.05, REF_LOAD, REF_LOAD, sens)) \
				.is_equal_approx(1.05, 1e-6)
	# A degenerate reference cannot divide: fall back to the flat mu rather than to infinity.
	assert_float(WheelScript.load_scaled_mu(1.05, REF_LOAD, 0.0, 0.10)).is_equal(1.05)


func test_load_scaled_mu_falls_by_the_declared_fraction_per_doubling() -> void:
	# The declaration is "0.10 of mu lost per doubling of load", so a 2x load reads 0.90 * mu and a
	# half load reads 1.10 * mu. Below the reference grip is worth MORE per newton, not less.
	assert_float(WheelScript.load_scaled_mu(1.0, REF_LOAD * 2.0, REF_LOAD, 0.10)) \
			.is_equal_approx(0.90, 1e-6)
	assert_float(WheelScript.load_scaled_mu(1.0, REF_LOAD * 4.0, REF_LOAD, 0.10)) \
			.is_equal_approx(0.80, 1e-6)
	assert_float(WheelScript.load_scaled_mu(1.0, REF_LOAD * 0.5, REF_LOAD, 0.10)) \
			.is_equal_approx(1.10, 1e-6)
	# Monotone decreasing in load across the whole shipped range.
	var prev := 2.0
	for k: float in [0.3, 0.5, 1.0, 1.5, 2.0, 3.0, 6.0]:
		var mu := WheelScript.load_scaled_mu(1.0, REF_LOAD * k, REF_LOAD, 0.10)
		assert_float(mu).override_failure_message("mu rose with load at %.1fx" % k).is_less(prev)
		prev = mu


func test_load_scaled_mu_is_clamped_at_both_ends() -> void:
	# Neither bound binds on anything shipped (0.12 at the load floor reaches 1.24); they bound a
	# suspension spike or a runtime mass rewrite that leaves a corner far off its reference.
	assert_float(WheelScript.load_scaled_mu(1.0, REF_LOAD * 100.0, REF_LOAD, 0.10)).is_equal(0.5)
	# Below the ref*0.25 load floor the answer stops moving instead of running away.
	var at_floor := WheelScript.load_scaled_mu(1.0, REF_LOAD * 0.25, REF_LOAD, 0.10)
	assert_float(WheelScript.load_scaled_mu(1.0, REF_LOAD * 0.01, REF_LOAD, 0.10)) \
			.is_equal_approx(at_floor, 1e-6)
	assert_float(WheelScript.load_scaled_mu(1.0, 0.0, REF_LOAD, 0.10)).is_equal_approx(at_floor, 1e-6)


func test_weight_transfer_costs_the_pair_its_total_grip() -> void:
	# THE POINT OF THE WHOLE LAW. Capacity per wheel is `load_scaled_mu(..) * load`, which is
	# strictly concave in load, so a pair sharing a fixed total makes LESS force the further the
	# load is transferred toward one of them. Under the linear law (sensitivity 0) the two sums are
	# equal and transfer cannot move a body's balance at all.
	var even := 2.0 * WheelScript.load_scaled_mu(1.0, REF_LOAD, REF_LOAD, 0.10) * REF_LOAD
	var prev := even
	for frac: float in [0.2, 0.4, 0.6, 0.8]:
		var hi := REF_LOAD * (1.0 + frac)
		var lo := REF_LOAD * (1.0 - frac)
		var transferred := WheelScript.load_scaled_mu(1.0, hi, REF_LOAD, 0.10) * hi \
				+ WheelScript.load_scaled_mu(1.0, lo, REF_LOAD, 0.10) * lo
		assert_float(transferred) \
				.override_failure_message("transfer of %.0f%% did not cost the pair grip" % (frac * 100.0)) \
				.is_less(prev)
		prev = transferred
	# Sensitivity 0 is the control: the same transfer costs exactly nothing.
	var flat := WheelScript.load_scaled_mu(1.0, REF_LOAD * 1.8, REF_LOAD, 0.0) * REF_LOAD * 1.8 \
			+ WheelScript.load_scaled_mu(1.0, REF_LOAD * 0.2, REF_LOAD, 0.0) * REF_LOAD * 0.2
	assert_float(flat).is_equal_approx(2.0 * REF_LOAD, 1e-6)


func test_a_loaded_wheel_still_brakes_harder_in_newtons_than_the_reference_one() -> void:
	# Absolute capacity still rises with load: the axle that gains weight under braking grips more
	# newtons than at the even static load, never fewer. Locking is a property of the UNLOADED axle.
	for k: float in [1.1, 1.5, 2.0, 2.6]:
		var n := REF_LOAD * k
		var capacity := WheelScript.load_scaled_mu(1.0, n, REF_LOAD, 0.10) * n
		assert_float(capacity) \
				.override_failure_message("a wheel at %.1fx load lost grip in newtons" % k) \
				.is_greater(REF_LOAD)


# --- the equilibrium invariant ------------------------------------------------

func test_a_wheel_in_equilibrium_does_not_move() -> void:
	# Drive torque exactly balanced by the road reaction is a wheel rolling at a steady slip.
	# It must not accelerate or decelerate, at ANY reaction magnitude — this is the property a
	# clamp on the reaction alone destroys: it leaves (drive - clamped_reaction) pushing every
	# tick, walking the wheel to a slip the driveline never paid for.
	for torque: float in [10.0, 500.0, 3000.0, 20000.0]:
		var w := _wheel()
		w.omega = 30.0
		for _i in 120:
			w._integrate_spin(torque, -torque, 0.0, TICK, 0.4)
		assert_float(w.omega) \
			.override_failure_message("balanced %.0f Nm moved omega" % torque) \
			.is_equal_approx(30.0, 1e-6)


func test_the_reaction_never_overshoots_into_ringing() -> void:
	# A stationary-slip wheel handed a reaction far too big for its own inertia must settle,
	# not oscillate. Unclamped explicit integration flips the sign of the correction every
	# tick here; the semi-implicit step cannot, because its divisor only ever shrinks a step.
	var w := _wheel()
	w.omega = 30.0
	var prev_delta := 0.0
	for i in 60:
		var was := w.omega
		# Reaction opposing the spin, sized like a real tire (~10 kN at 0.36 m).
		w._integrate_spin(0.0, -3600.0, 0.0, TICK, 0.4)
		var step := w.omega - was
		assert_float(step).override_failure_message("step %d grew" % i) \
			.is_less_equal(0.0)
		if i > 0:
			assert_float(absf(step)).override_failure_message("step %d rang" % i) \
				.is_less_equal(absf(prev_delta) + 1e-9)
		prev_delta = step


func test_the_step_never_exceeds_the_plain_explicit_one() -> void:
	# "Only ever shrinks a correction" — the same rule every clamp in wheel.gd follows.
	var spec := _spec()
	for reaction: float in [0.0, -100.0, -3600.0, 12000.0]:
		var w := _wheel()
		w.omega = 5.0
		w._integrate_spin(800.0, reaction, 0.0, TICK, 0.4)
		var explicit := 5.0 + (800.0 + reaction) / spec.wheel_inertia * TICK
		assert_float(absf(w.omega - 5.0)) \
			.override_failure_message("reaction %.0f overshot the explicit step" % reaction) \
			.is_less_equal(absf(explicit - 5.0) + 1e-9)
		# ...and it never flips the sign of the correction either.
		assert_float(signf(w.omega - 5.0) * signf(explicit - 5.0)).is_greater_equal(0.0)


func test_it_relaxes_to_the_explicit_step_as_the_tick_shrinks() -> void:
	# The damping is a discretization fix, not a force model: at a fine enough tick it must
	# disappear, or it would be quietly changing the physics rather than integrating it.
	var spec := _spec()
	var fine := TICK / 64.0
	var w := _wheel()
	w.omega = 5.0
	w._integrate_spin(800.0, -400.0, 0.0, fine, 0.4)
	var explicit := 5.0 + (800.0 - 400.0) / spec.wheel_inertia * fine
	assert_float(w.omega).is_equal_approx(explicit, absf(explicit - 5.0) * 0.05)


# --- brakes: inside the same step, clamped at zero spin ----------------------

func test_a_brake_the_road_holds_up_does_not_move_the_wheel() -> void:
	# A braked wheel at a steady slip: the road spins it up exactly as hard as the brake slows it.
	# Both go through the semi-implicit step, so it must not move at any magnitude. A brake outside
	# the step falls (1 + k) times faster than the road can answer, and a firm pedal locks every
	# wheel.
	for torque: float in [10.0, 500.0, 3000.0, 20000.0]:
		var w := _wheel()
		w.omega = 30.0
		for _i in 120:
			w._integrate_spin(0.0, torque, torque, TICK, 0.4)
		assert_float(w.omega) \
			.override_failure_message("a held %.0f Nm brake moved omega" % torque) \
			.is_equal_approx(30.0, 1e-6)


func test_a_brake_under_the_tyre_settles_where_the_road_carries_it() -> void:
	# Closed loop on a linear tyre at a fixed road speed: the wheel settles where the road's torque
	# equals the brake's, slipping T / (C r) behind the ground. An explicit brake settles 1 + k times
	# further back (k = C r^2 dt / I, ~11 here).
	var spec := _spec()
	var v := 20.0
	var c := 20000.0  ## N per m/s of slip velocity: a gripping tyre
	var brake := 2000.0
	var w := _wheel()
	w.omega = v / spec.wheel_radius
	for _i in 600:
		var slip_vel := w.omega * spec.wheel_radius - v
		w._integrate_spin(0.0, -c * slip_vel * spec.wheel_radius, brake, TICK, slip_vel)
	assert_float(w.omega * spec.wheel_radius - v) \
			.is_equal_approx(-brake / (c * spec.wheel_radius), 1e-3)


func test_a_wheel_on_a_decelerating_body_pays_only_its_own_inertia() -> void:
	# The same linear tyre under a body slowing at a steady 9 m/s^2: the body takes the force at the
	# slip the step settles on (`RayWheel.apply_patch`), which carries the brake less the wheel's own
	# `I * a / r` with no predictor of the road. Settled, `s* = (a dt + tau) / k`, so `C s*` is
	# `I a / r^2 - brake / r`.
	var spec := _spec()
	var c := 20000.0
	var brake := 2000.0
	var a := 9.0
	var v := 30.0
	var w := _wheel()
	w.omega = v / spec.wheel_radius
	var road := 0.0
	for _i in 120:
		var slip_vel := w.omega * spec.wheel_radius - v
		w._integrate_spin(0.0, -c * slip_vel * spec.wheel_radius, brake, TICK, slip_vel, v)
		road = -c * (w.omega * spec.wheel_radius - v) * spec.wheel_radius
		v -= a * TICK
	assert_float(road).is_equal_approx(brake - spec.wheel_inertia * a / spec.wheel_radius, 1.0)


func test_abs_holds_an_over_strong_brake_at_its_slip() -> void:
	# A brake far past what the wheel can stop in a tick: without ABS the wheel locks in one step,
	# with it the wheel stops at the spin that leaves exactly ABS_SLIP of braking slip.
	var spec := _spec()
	var v := 20.0
	var locked := _wheel()
	locked.omega = v / spec.wheel_radius
	locked._integrate_spin(0.0, 0.0, 1.0e6, TICK, 0.0, v, 0.0)
	assert_float(locked.omega).is_equal(0.0)
	assert_bool(locked.abs_active).is_false()
	var held := _wheel()
	held.omega = v / spec.wheel_radius
	held._integrate_spin(0.0, 0.0, 1.0e6, TICK, 0.0, v, WheelScript.ABS_SLIP)
	assert_float(held.omega).is_equal_approx(v * (1.0 - WheelScript.ABS_SLIP) / spec.wheel_radius, 1e-6)
	assert_bool(held.abs_active).is_true()
	# A brake the wheel can carry is not touched, and ABS does not claim it.
	var light := _wheel()
	light.omega = v / spec.wheel_radius
	light._integrate_spin(0.0, 0.0, 10.0, TICK, 0.0, v, WheelScript.ABS_SLIP)
	assert_float(light.omega).is_equal_approx(v / spec.wheel_radius - 10.0 * TICK / spec.wheel_inertia, 1e-6)
	assert_bool(light.abs_active).is_false()


## Spin a brake may take off before ABS holds it: the room above the ABS floor.
func _abs_room(spin: float, v_long: float, r: float, abs_slip: float) -> float:
	return WheelScript.brake_room(spin, WheelScript.abs_floor_spin(v_long, r, abs_slip))


func test_abs_lets_a_stopping_or_stopped_wheel_hold() -> void:
	var r := 0.36
	# At walking pace the slip floor lets the brake stop the wheel: a vehicle must come to rest.
	assert_float(_abs_room(0.5, 0.18, r, WheelScript.ABS_SLIP)).is_equal(0.5)
	# Turning against its travel: braking only helps, so nothing is held back.
	assert_float(_abs_room(-3.0, 10.0, r, WheelScript.ABS_SLIP)).is_equal(3.0)
	# Reversing is the mirror image of rolling forward.
	assert_float(_abs_room(-10.0 / r, -10.0, r, WheelScript.ABS_SLIP)) \
			.is_equal_approx(_abs_room(10.0 / r, 10.0, r, WheelScript.ABS_SLIP), 1e-6)
	# Stopped with the brake on: nothing to take off, and no ABS event to report.
	var w := _wheel()
	w._integrate_spin(0.0, 0.0, 5000.0, TICK, 0.0, 0.0, WheelScript.ABS_SLIP)
	assert_float(w.omega).is_equal(0.0)
	assert_bool(w.abs_active).is_false()


# --- traction control: the drive's own share, capped at the peak ------------------

func test_tcs_ceiling_is_the_mirror_of_abs() -> void:
	var r := 0.36
	# At rest the slip floor leaves 0.18 m/s of drive slip, on the drive's side.
	assert_float(WheelScript.tcs_ceiling_spin(0.0, 1.0, r, WheelScript.TCS_SLIP)) \
			.is_equal_approx(0.18 / r, 1e-6)
	assert_float(WheelScript.tcs_ceiling_spin(0.0, -1.0, r, WheelScript.TCS_SLIP)) \
			.is_equal_approx(-0.18 / r, 1e-6)
	# Rolling, the ceiling sits as far over the road speed as the ABS floor sits under it.
	assert_float(WheelScript.tcs_ceiling_spin(10.0, 1.0, r, WheelScript.TCS_SLIP)
			+ WheelScript.abs_floor_spin(10.0, r, WheelScript.ABS_SLIP)) \
			.is_equal_approx(20.0 / r, 1e-5)
	# Reverse mirrors forward.
	var forward := WheelScript.tcs_ceiling_spin(10.0, 1.0, r, WheelScript.TCS_SLIP)
	assert_float(WheelScript.tcs_ceiling_spin(-10.0, -1.0, r, WheelScript.TCS_SLIP)) \
			.is_equal_approx(-forward, 1e-9)
	var ceiling := WheelScript.tcs_ceiling_spin(10.0, 1.0, r, WheelScript.TCS_SLIP)
	# Turning against the drive: the hold takes nothing, all the way back to the road speed.
	assert_float(WheelScript.tcs_take(-3.0, 50.0, ceiling)).is_equal(0.0)
	# Past the peak: back to the ceiling, never more than the drive's share.
	assert_float(WheelScript.tcs_take(20.0 / r, 50.0, ceiling)) \
			.is_equal_approx(20.0 / r - ceiling, 1e-9)
	assert_float(WheelScript.tcs_take(20.0 / r, 2.0, ceiling)).is_equal_approx(2.0, 1e-9)


func test_a_light_corner_keeps_the_low_speed_floor() -> void:
	# 3000 N on 400 kg: the curve's rise, 3000 / 0.12 / 1.5 N per m/s, is under 400 / TICK.
	assert_float(WheelScript.slip_floor_for(3000.0, 400.0, _curve(), TICK)) \
			.is_equal(WheelScript.LOW_SPEED_FLOOR)
	assert_float(WheelScript.slip_floor_for(3000.0, 0.0, _curve(), TICK)) \
			.is_equal(WheelScript.LOW_SPEED_FLOOR)


func test_on_its_slip_floor_a_crawling_tyre_reaches_its_budget_inside_the_one_tick_cap() -> void:
	# A TC-held crawl: 3900 N on a 250 kg cap mass. On the 1.5 m/s floor the peak sits at 0.18 m/s
	# of slip, where the cap passes only 2700 N; the raised floor moves the peak to where it passes
	# the whole budget, and keeps every slip short of it inside the cap too.
	var budget := 3900.0
	var m := 250.0
	assert_float(m * 0.12 * WheelScript.LOW_SPEED_FLOOR / TICK).is_less(budget)
	var floor_vel := WheelScript.slip_floor_for(budget, m, _curve(), TICK)
	assert_float(floor_vel).is_greater(WheelScript.LOW_SPEED_FLOOR)
	for i in range(1, 41):
		var slip_vel := 0.01 * i
		var f := WheelScript.combined_slip_force(slip_vel / floor_vel, 0.0, budget, budget,
				_curve()).x
		assert_float(f).override_failure_message("%.0f N past the cap at %.2f m/s" % [
				f - m * slip_vel / TICK, slip_vel]).is_less_equal(m * slip_vel / TICK + 1e-3)
	var peak := WheelScript.combined_slip_force(0.12, 0.0, budget, budget, _curve()).x
	assert_float(peak).is_equal_approx(budget, 1e-3)
	assert_float(m * 0.12 * floor_vel / TICK).is_greater_equal(budget - 1e-3)
	# The traction control holds the same peak: its ceiling reads the same floor.
	assert_float(WheelScript.tcs_ceiling_spin(0.0, 1.0, 0.36, WheelScript.TCS_SLIP, floor_vel)) \
			.is_equal_approx(WheelScript.TCS_SLIP * floor_vel / 0.36, 1e-6)


func test_tcs_holds_a_floored_drive_at_its_slip() -> void:
	var spec := _spec()
	var v := 10.0
	var c := 20000.0
	var slip_vel := 0.05 * v
	var held := _wheel()
	held.omega = (v + slip_vel) / spec.wheel_radius
	held._integrate_spin(1.0e6, -c * slip_vel * spec.wheel_radius, 0.0, TICK, slip_vel, v,
			0.0, WheelScript.TCS_SLIP)
	assert_float(held.omega).is_equal_approx(v * (1.0 + WheelScript.TCS_SLIP) / spec.wheel_radius,
			1e-6)
	assert_bool(held.tcs_active).is_true()
	# With a rolling moment on it the hold still ends on the peak's slip: the drive pays the moment,
	# which acts before the hold, and the moment's whole torque is reacted.
	var rolling := _wheel()
	rolling.omega = (v + slip_vel) / spec.wheel_radius
	rolling._integrate_spin(1.0e6, -c * slip_vel * spec.wheel_radius, 0.0, TICK, slip_vel, v,
			0.0, WheelScript.TCS_SLIP, 0.0, WheelScript.LOW_SPEED_FLOOR, 0.0, 300.0)
	assert_float(rolling.omega).is_equal_approx(held.omega, 1e-9)
	assert_float(rolling.roll_reacted).is_equal_approx(300.0, 1e-6)
	# A light drive under the peak is the plain step, and TC does not claim it.
	var light := _wheel()
	light.omega = (v + slip_vel) / spec.wheel_radius
	light._integrate_spin(50.0, -c * slip_vel * spec.wheel_radius, 0.0, TICK, slip_vel, v,
			0.0, WheelScript.TCS_SLIP)
	var plain := _wheel()
	plain.omega = (v + slip_vel) / spec.wheel_radius
	plain._integrate_spin(50.0, -c * slip_vel * spec.wheel_radius, 0.0, TICK, slip_vel, v)
	assert_float(light.omega).is_equal(plain.omega)
	assert_bool(light.tcs_active).is_false()


func test_tcs_reverse_mirrors_forward() -> void:
	var fwd := _wheel()
	fwd._integrate_spin(1.0e6, 0.0, 0.0, TICK, 0.0, 5.0, 0.0, WheelScript.TCS_SLIP)
	var rev := _wheel()
	rev._integrate_spin(-1.0e6, 0.0, 0.0, TICK, 0.0, -5.0, 0.0, WheelScript.TCS_SLIP)
	assert_float(rev.omega).is_equal_approx(-fwd.omega, 1e-6)
	assert_bool(rev.tcs_active).is_true()


func test_tcs_takes_back_no_more_than_the_drive_share() -> void:
	# Past the peak with a small drive: TC takes back the drive's share and no more; the road
	# reaction alone slows the wheel.
	var spec := _spec()
	var v := 10.0
	var slip_vel := 0.5 * v
	var reaction := -400.0
	var plain := _wheel()
	plain.omega = (v + slip_vel) / spec.wheel_radius
	plain._integrate_spin(20.0, reaction, 0.0, TICK, slip_vel, v)
	var capped := _wheel()
	capped.omega = (v + slip_vel) / spec.wheel_radius
	capped._integrate_spin(20.0, reaction, 0.0, TICK, slip_vel, v, 0.0,
			WheelScript.TCS_SLIP)
	assert_float(capped.omega).is_equal_approx(plain.omega - 20.0 * plain.spin_compliance, 1e-9)
	assert_bool(capped.tcs_active).is_true()


func test_tcs_only_removes_drive_and_never_brakes() -> void:
	# The drive reaches a wheel through the crank's coupling, so the hold's share is what the
	# coupling may pass it this tick (`tcs_drive`), latched before the solve, and it can outweigh
	# what the coupling then carries. However big, it only pulls the wheel down to its ceiling,
	# which sits above road speed: the tyre's force stays forward, never a brake.
	var spec := _spec()
	var v := 10.0
	var slip_vel := 0.5 * v
	var held := _wheel()
	held.omega = (v + slip_vel) / spec.wheel_radius
	held._integrate_spin(0.0, -400.0, 0.0, TICK, slip_vel, v, 0.0,
			WheelScript.TCS_SLIP, 1.0e6)
	var ceiling := WheelScript.tcs_ceiling_spin(v, 1.0, spec.wheel_radius, WheelScript.TCS_SLIP)
	assert_float(held.omega).is_equal_approx(ceiling, 1e-9)
	assert_bool(held.tcs_active).is_true()
	assert_float(held.omega * spec.wheel_radius).is_greater(v)
	# Under its ceiling a wheel loses nothing to the hold, however big the share.
	var slow := _wheel()
	slow.omega = (v + 0.05 * v) / spec.wheel_radius
	slow._integrate_spin(0.0, -100.0, 0.0, TICK, 0.05 * v, v, 0.0,
			WheelScript.TCS_SLIP, 1.0e6)
	var plain := _wheel()
	plain.omega = (v + 0.05 * v) / spec.wheel_radius
	plain._integrate_spin(0.0, -100.0, 0.0, TICK, 0.05 * v, v)
	assert_float(slow.omega).is_equal(plain.omega)
	assert_bool(slow.tcs_active).is_false()


func test_tcs_holds_an_airborne_wheel_at_the_body_speed_plus_the_peak() -> void:
	# Off the ground the step has no reaction, so the whole drive is the share; TC reads the hub's
	# own speed and holds the wheel at the peak over it (the spawn's flash gone).
	var spec := _spec()
	var v := 0.5
	var w := _wheel()
	w._integrate_spin(2000.0, 0.0, 0.0, TICK, 0.0, v, 0.0, WheelScript.TCS_SLIP)
	assert_float(w.omega).is_equal_approx(
			(v + WheelScript.TCS_SLIP * WheelScript.LOW_SPEED_FLOOR) / spec.wheel_radius, 1e-6)
	assert_bool(w.tcs_active).is_true()


func test_tcs_holds_a_lifted_wheel_on_the_body_s_slip_floor() -> void:
	# A driven wheel off the ground on a body at rest whose floor is raised (`size_cap_masses`): its
	# ceiling sits at the peak over that floor, where its grounded partners' sit.
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	var body := RigidBody3D.new()
	body.freeze = true
	root.add_child(body)
	var gd := _spec()
	gd.tyre_half_width = 0.1
	var w := _wheel()
	w.apply_suspension(gd)
	w.slip_floor = 4.0
	w.tick(body, gd, root.get_world_3d().direct_space_state, 2000.0, 0.0, TICK, [] as Array[Node],
			0.0, WheelScript.TCS_SLIP)
	assert_bool(w.in_contact).is_false()
	assert_float(w.omega).is_equal_approx(WheelScript.free_spin_omega(
			WheelScript.TCS_SLIP * 4.0 / gd.wheel_radius, TICK), 1e-6)
	assert_bool(w.tcs_active).is_true()


func test_tc_drives_through_settle_spin() -> void:
	# A coupled wheel leaves its step with the hold latched, not applied: the differentials solve it
	# first. Settled with no coupling torque it lands exactly where a lone wheel's own step does.
	var lone := _wheel()
	lone._integrate_spin(1.0e6, 0.0, 0.0, TICK, 0.0, 5.0, 0.0, WheelScript.TCS_SLIP)
	var coupled := _wheel()
	coupled.coupled_spin = true
	coupled._integrate_spin(1.0e6, 0.0, 0.0, TICK, 0.0, 5.0, 0.0, WheelScript.TCS_SLIP)
	assert_float(coupled.omega).is_greater(lone.omega)
	assert_bool(coupled.tcs_active).is_false()
	coupled.settle_spin(0.0)
	assert_float(coupled.omega).is_equal(lone.omega)
	assert_bool(coupled.tcs_active).is_true()


func test_brakes_decelerate_toward_zero_and_never_reverse_the_spin() -> void:
	var w := _wheel()
	w.omega = 1.0
	# A brake torque far bigger than one tick's worth stops the wheel dead, not backwards.
	w._integrate_spin(0.0, 0.0, 1.0e6, TICK, 0.0)
	assert_float(w.omega).is_equal(0.0)
	# Reverse spin brakes toward zero from the other side.
	w.omega = -1.0
	w._integrate_spin(0.0, 0.0, 1.0e6, TICK, 0.0)
	assert_float(w.omega).is_equal(0.0)


# --- brake heat: the reacted torque and the lump it heats ----------------------------

## A brake with cooling and radiation off, so the heat in is all `C ΔT`.
static func _insulated_brake() -> BrakeThermal.Figures:
	return BrakeThermal.Figures.new(4000.0, 0.0, 0.0, 0.0, 0.0, BrakeThermal.FadeCurve.PAD)


func test_the_settle_reports_the_torque_the_brake_reacted() -> void:
	# Too weak to stop the wheel: it reacts the whole commanded torque.
	var w := _wheel()
	w.omega = 50.0
	w._integrate_spin(0.0, 0.0, 300.0, TICK, 0.0)
	assert_float(w.brake_reacted).is_equal_approx(300.0, 1e-6)
	# Strong enough to stop it: only the spin it took, over the compliance.
	var stop := _wheel()
	stop.omega = 1.0
	stop._integrate_spin(0.0, 0.0, 1.0e6, TICK, 0.0)
	assert_float(stop.omega).is_equal(0.0)
	assert_float(stop.brake_reacted).is_equal_approx(1.0 / stop.spin_compliance, 1e-6)


func test_a_brake_heats_by_its_reacted_torque_at_the_settled_spin() -> void:
	var w := _wheel()
	w.brake_figures = _insulated_brake()
	w.omega = 50.0
	w._integrate_spin(0.0, 0.0, 300.0, TICK, 0.0)
	assert_float(w.brake_settled_spin).is_equal(absf(w.omega))
	w.heat_brake(20.0, TICK)
	assert_float((w.brake_temp - BrakeThermal.AMBIENT_C) * 4000.0) \
			.is_equal_approx(300.0 * absf(w.omega) * TICK, 1e-6)
	# Stopped by its brake this tick: it reacted torque, but at zero spin dissipates nothing.
	var stop := _wheel()
	stop.brake_figures = _insulated_brake()
	stop.omega = 1.0
	stop._integrate_spin(0.0, 0.0, 1.0e6, TICK, 0.0)
	assert_float(stop.brake_reacted).is_greater(0.0)
	stop.heat_brake(20.0, TICK)
	assert_float(stop.brake_temp).is_equal(BrakeThermal.AMBIENT_C)


func test_a_brake_takes_only_its_friction_share_as_heat() -> void:
	var w := _wheel()
	w.brake_figures = _insulated_brake()
	w.brake_friction_share = 0.75
	w.omega = 50.0
	w._integrate_spin(0.0, 0.0, 300.0, TICK, 0.0)
	var power := w.brake_reacted * 0.75 * w.brake_settled_spin
	w.heat_brake(20.0, TICK)
	assert_float((w.brake_temp - BrakeThermal.AMBIENT_C) * 4000.0).is_equal_approx(power * TICK, 1e-6)


func test_a_retarders_share_and_a_still_wheel_heat_nothing() -> void:
	var w := _wheel()
	w.brake_figures = _insulated_brake()
	w.brake_friction_share = 0.0
	w.omega = 50.0
	w._integrate_spin(0.0, 0.0, 300.0, TICK, 0.0)
	w.heat_brake(20.0, TICK)
	assert_float(w.brake_temp).is_equal(BrakeThermal.AMBIENT_C)
	# Held still under its brake, nothing turning: it dissipates nothing.
	var held := _wheel()
	held.brake_figures = _insulated_brake()
	held._integrate_spin(0.0, 0.0, 1.0e6, TICK, 0.0)
	held.heat_brake(0.0, TICK)
	assert_float(held.brake_temp).is_equal(BrakeThermal.AMBIENT_C)


func test_a_reset_brake_is_back_at_ambient() -> void:
	var w := _wheel()
	w.brake_figures = _insulated_brake()
	w.brake_temp = 700.0
	w.brake_reacted = 5.0
	w.brake_settled_spin = 5.0
	w.brake_friction_share = 0.5
	w.reset()
	assert_float(w.brake_temp).is_equal(BrakeThermal.AMBIENT_C)
	assert_float(w.brake_reacted).is_equal(0.0)
	assert_float(w.brake_settled_spin).is_equal(0.0)
	assert_float(w.brake_friction_share).is_equal(1.0)
	assert_float(w.brake_fade()).is_equal(1.0)


func test_each_axle_takes_its_own_brake_figures() -> void:
	var gd := _spec()
	gd.brake_heat_capacity = 4000.0
	gd.brake_fade_curve = BrakeThermal.FadeCurve.PAD
	gd.brake_heat_capacity_rear = 9000.0
	gd.brake_fade_curve_rear = BrakeThermal.FadeCurve.DRUM
	var front := WheelScript.new(Vector3(0.0, 0.0, -1.0), true, false, null, 300.0)
	front.apply_suspension(gd)
	var rear := WheelScript.new(Vector3(0.0, 0.0, 1.0), false, true, null, 300.0)
	rear.apply_suspension(gd)
	assert_float(front.brake_figures.capacity).is_equal(4000.0)
	assert_float(rear.brake_figures.capacity).is_equal(9000.0)
	assert_array(Array(rear.brake_figures.fade)) \
			.is_equal(Array(BrakeThermal.curve_points(BrakeThermal.FadeCurve.DRUM)))


func test_a_free_wheel_sheds_spin_and_never_reverses_or_gains() -> void:
	# Exponential toward zero at FREE_SPIN_DECAY: one tick off 80 rad/s.
	var decayed := WheelScript.free_spin_omega(80.0, TICK)
	assert_float(decayed).is_equal_approx(
			80.0 - 80.0 * WheelScript.FREE_SPIN_DECAY * TICK, 1e-9)
	assert_bool(decayed < 80.0).is_true()
	# Symmetric on a reversing wheel, and it stops at zero rather than crossing it.
	assert_float(WheelScript.free_spin_omega(-80.0, TICK)).is_equal_approx(-decayed, 1e-9)
	assert_float(WheelScript.free_spin_omega(0.0, TICK)).is_equal(0.0)
	# Even an absurd step lands on zero, never past it.
	assert_float(WheelScript.free_spin_omega(80.0, 1000.0)).is_equal(0.0)


# --- a WheelDrive on a bare body: the wheel set with no physics server --------

const Specs := preload("res://tests/catalog_specs.gd")
const RefuseBodyScript := preload("res://src/vehicles/truck/refuse_body.gd")


## WheelDrive only reads `get_node_or_null` / `add_child` off its body, so a bare Node3D builds a
## real wheel set with no physics server and no scene.
func _drive_for(spec: VehicleSpec) -> WheelDrive:
	var body: Node3D = auto_free(Node3D.new())
	return WheelDrive.new(body, spec)


func _bench_spec(mass: float) -> VehicleSpec:
	var gd := GroundDriveSpec.new()
	gd.wheel_positions = [
		Vector3(-0.8, 0.0, -1.3), Vector3(0.8, 0.0, -1.3),
		Vector3(-0.8, 0.0, 1.3), Vector3(0.8, 0.0, 1.3),
	]
	var spec := VehicleSpec.new()
	spec.mass = mass
	spec.ground_drive = gd
	return spec


# --- anti-roll bar: the pairing, not the force -------------------------------

## The force itself is `VehicleMath.anti_roll_force` (tests/test_vehicle_math.gd). What is asserted
## here is the WIRING — a bar whose partners never got set is silently inert, and the pure function
## passes either way.

func test_the_bar_pairs_every_wheel_with_the_one_across_its_axle() -> void:
	var spec := _bench_spec(2000.0)
	spec.ground_drive.anti_roll_rate = 7000.0
	var drive := _drive_for(spec)
	for w in drive.wheels:
		assert_object(w.anti_roll_partner).is_not_null()
		assert_object(w.anti_roll_partner).is_not_same(w)
		assert_float(w.anti_roll_partner.anchor.z).is_equal_approx(w.anchor.z, 1e-9)
		assert_float(signf(w.anti_roll_partner.anchor.x)).is_equal(-signf(w.anchor.x))


## The snapshot, not the pairing: after one shared latch, the first wheel of a pair updating its
## live compression (what its `tick` does before its partner's runs) must not move either bar
## force. A latch inside `tick` fails this — the partner's reading goes one tick stale for the
## first wheel only, a phantom left-side damper that the open split turns into ~1 m of drift.
func test_the_bar_reads_one_shared_snapshot_whatever_the_tick_order() -> void:
	var spec := _bench_spec(2000.0)
	spec.ground_drive.anti_roll_rate = 7000.0
	var drive := _drive_for(spec)
	var left: RayWheel = drive.wheels[0]
	var right: RayWheel = left.anti_roll_partner
	for w in [left, right]:
		w.in_contact = true
	left.compression = 0.050
	right.compression = 0.040
	for w in drive.wheels:
		w.latch_bar()
	left.compression = 0.058  # left ticks first and writes this tick's compression
	var f_left := left.bar_force(7000.0)
	right.compression = 0.047
	var f_right := right.bar_force(7000.0)
	assert_float(f_left).is_equal_approx(VehicleMath.anti_roll_force(0.050, 0.040, 7000.0), 1e-9)
	assert_float(f_left + f_right).is_equal_approx(0.0, 1e-9)


## Unequal bars: each wheel carries its own axle's rate, and each axle's pair stays equal and
## opposite off the one shared latch.
func test_each_axle_reads_its_own_bar_rate_off_the_shared_snapshot() -> void:
	var spec := _bench_spec(2000.0)
	spec.ground_drive.anti_roll_rate = 7000.0
	spec.ground_drive.anti_roll_rate_rear = 3000.0
	var drive := _drive_for(spec)
	for w in drive.wheels:
		w.in_contact = true
		w.compression = 0.050 if w.anchor.x < 0.0 else 0.040
		assert_float(w.bar_rate).is_equal(3000.0 if w.is_rear else 7000.0)
	for w in drive.wheels:
		w.latch_bar()
	for w in drive.wheels:
		w.compression += 0.008  # this tick's write must not move either axle's bar
	for w in drive.wheels:
		var f := w.bar_force(w.bar_rate)
		var mine := 0.050 if w.anchor.x < 0.0 else 0.040
		var theirs := 0.090 - mine
		assert_float(f).is_equal_approx(VehicleMath.anti_roll_force(mine, theirs, w.bar_rate), 1e-9)
		assert_float(f + w.anti_roll_partner.bar_force(w.anti_roll_partner.bar_rate)) \
				.is_equal_approx(0.0, 1e-9)


## A rear-only bar (front 0) still pairs the wheels, or it would never act.
func test_a_rear_only_bar_still_pairs_the_wheels() -> void:
	var spec := _bench_spec(2000.0)
	spec.ground_drive.anti_roll_rate_rear = 5000.0
	for w in _drive_for(spec).wheels:
		assert_object(w.anti_roll_partner).is_not_null()
		assert_float(w.bar_rate).is_equal(5000.0 if w.is_rear else 0.0)


func test_the_rear_bar_falls_back_to_the_front_rate_only_when_negative() -> void:
	var gd := _spec()
	gd.anti_roll_rate = 7000.0
	assert_float(gd.rear_anti_roll_rate()).is_equal(7000.0)
	gd.anti_roll_rate_rear = 0.0  # no rear bar: real hardware, not the sentinel
	assert_float(gd.rear_anti_roll_rate()).is_equal(0.0)
	assert_bool(gd.has_anti_roll_bar()).is_true()


## An airborne partner hangs on the bar where its spring balances it, so this corner keeps the bar
## in series with that spring, not nothing.
func test_the_bar_holds_an_airborne_partner_at_its_hang() -> void:
	var spec := _bench_spec(2000.0)
	spec.ground_drive.anti_roll_rate = 7000.0
	var drive := _drive_for(spec)  # holds the pair: a wheel holds its partner only weakly
	var left: RayWheel = drive.wheels[0]
	var right: RayWheel = left.anti_roll_partner
	left.compression = 0.05
	right.compression = 0.0
	right.in_contact = false
	left.latch_bar()
	right.latch_bar()
	var k := right.spring_rate
	assert_float(left.bar_force(7000.0)).is_equal_approx(0.05 * 7000.0 * k / (k + 7000.0), 1e-6)


## The lift is not a step: a partner still touching under its hang (its tyre at no load) reads the
## same bar as an airborne one, and a loaded partner the plain equal-and-opposite pair.
func test_the_bar_does_not_step_as_its_partner_leaves_the_road() -> void:
	var spec := _bench_spec(2000.0)
	spec.ground_drive.anti_roll_rate = 7000.0
	var drive := _drive_for(spec)
	var left: RayWheel = drive.wheels[0]
	var right: RayWheel = left.anti_roll_partner
	var forces: Array[float] = []
	for partner: float in [0.0, 0.001]:
		left.compression = 0.05
		right.compression = partner
		right.in_contact = partner > 0.0
		left.latch_bar()
		right.latch_bar()
		forces.append(left.bar_force(7000.0))
	assert_float(forces[1]).is_equal_approx(forces[0], 1e-6)
	right.compression = 0.04
	right.in_contact = true
	left.latch_bar()
	right.latch_bar()
	assert_float(left.bar_force(7000.0)).is_equal_approx(VehicleMath.anti_roll_force(0.05, 0.04, 7000.0), 1e-6)
	assert_float(left.bar_force(7000.0) + right.bar_force(7000.0)).is_equal_approx(0.0, 1e-6)


func test_no_bar_rate_leaves_every_partner_null() -> void:
	for w in _drive_for(_bench_spec(2000.0)).wheels:
		assert_object(w.anti_roll_partner).is_null()


# --- corner_mass sizes the one-tick contact clamps ----------------------------

func test_the_one_tick_caps_scale_with_a_rewritten_mass() -> void:
	# The damper's cap is `corner_mass * |v| / delta` and the patch's two are bounded by it (their
	# cap masses follow `body.mass` every tick), so re-sharing the LIVE mass is what makes the
	# clamps follow what the body weighs. Nothing here weakens a clamp: the cap is recomputed from
	# a bigger number, it is not widened by a factor.
	# Read through the damper's cap: no spring and a damper far past it, so the load the wheel
	# applies on its first touch is exactly `corner_mass * comp_vel / delta`.
	var spec := _bench_spec(2000.0)
	spec.ground_drive.tyre_half_width = 0.1
	var drive := _drive_for(spec)
	var w: RayWheel = drive.wheels[0]
	# A frozen body over a flat, the wheel's hub 5 mm into its travel.
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	_box(root, Vector3(20.0, 1.0, 20.0), Vector3(0.0, -0.5, 0.0))
	var body := RigidBody3D.new()
	body.freeze = true
	body.collision_layer = 0
	root.add_child(body)
	body.global_position = Vector3(0.0,
			spec.ground_drive.rest_length + w.wheel_radius - 0.005 - w.anchor.y, 0.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var cap_empty := _capped_damper_load(w, spec.ground_drive, body)
	assert_float(cap_empty).is_greater(0.0)
	drive.set_corner_mass_from(3000.0)
	for each in drive.wheels:
		assert_float(each.corner_mass).is_equal_approx(750.0, 1e-9)
	var cap_laden := _capped_damper_load(w, spec.ground_drive, body)
	assert_float(cap_laden / cap_empty).override_failure_message(
			"the one-tick cap did not follow the laden mass").is_equal_approx(1.5, 1e-5)
	# And it comes back down again, so a dumped hopper is not left over-clamped.
	drive.set_corner_mass_from(2000.0)
	assert_float(_capped_damper_load(w, spec.ground_drive, body)) \
			.is_equal_approx(cap_empty, cap_empty * 1e-5)


## The load `w` applies on its first touch, ticked once on `body` (frozen, in the tree) with the
## spring off and a damper that saturates the one-tick cap.
func _capped_damper_load(w: RayWheel, gd: GroundDriveSpec, body: RigidBody3D) -> float:
	w.spring_rate = 0.0
	w.damper_bump = 1e7
	w._prev_compression = 0.0
	var terrains: Array[Node] = []
	w.tick(body, gd, body.get_world_3d().direct_space_state, 0.0, 0.0, TICK, terrains)
	assert_bool(w.in_contact).is_true()
	assert_float(w.suspension_force).is_less(gd.max_suspension_force)
	return w.suspension_force


func test_a_full_refuse_hopper_moves_the_shipped_trucks_caps() -> void:
	# The real path: TruckVehicle hands `spec.mass + payload` to BaseVehicle.set_live_mass, which
	# calls set_corner_mass_from. Pinned on the shipped spec so a payload change is visible.
	var spec := Specs.spec_of("garbage-truck")
	var drive := _drive_for(spec)
	var empty: float = drive.wheels[0].corner_mass
	assert_float(empty).is_equal_approx(
			spec.mass / float(spec.ground_drive.wheel_positions.size()), 1e-6)
	var laden: float = spec.mass + RefuseBodyScript.hopper_mass_kg(100.0)
	drive.set_corner_mass_from(laden)
	assert_float(drive.wheels[0].corner_mass).override_failure_message(
			"a full hopper left the caps sized for the empty truck") \
			.is_equal_approx(laden / float(spec.ground_drive.wheel_positions.size()), 1e-6)
	assert_float(drive.wheels[0].corner_mass).is_greater(empty)
	# The tyre laws' reference stays the spec's: the laden corner reads down its load law.
	for w in drive.wheels:
		assert_float(w.reference_load).override_failure_message(
				"a full hopper moved the tyre's reference load").is_equal_approx(
				empty * BrakeSizing.G, 1e-3)


func test_a_rated_rear_reads_its_side_laws_at_its_own_rating() -> void:
	# `GroundDriveSpec.rear_tyre_rating`: the rear's side grip and stiffness law read against its own
	# rated load (MF `Fz0`), its longitudinal budget against the spec's even share, the front on it.
	var gd := GroundDriveSpec.new()
	gd.mu_long = 1.0
	gd.mu_lat = 0.95
	gd.load_sensitivity = 0.12
	gd.rear_tyre_rating = 1.557
	var front := RayWheel.new(Vector3(0.0, 0.0, -1.0), true, true, null, 1000.0)
	var rear := RayWheel.new(Vector3(0.0, 0.0, 1.0), false, true, null, 1000.0)
	var ref := 1000.0 * BrakeSizing.G
	for w: RayWheel in [front, rear]:
		w.apply_suspension(gd)
		w.suspension_force = 2.0 * ref
	assert_float(front.lateral_reference_load()).is_equal(front.reference_load)
	assert_float(rear.lateral_reference_load()).is_equal_approx(ref * 1.557, 1e-2)
	assert_float(rear.lat_budget(gd)).is_equal_approx(
			RayWheel.load_scaled_mu(0.95, 2.0 * ref, ref * 1.557, 0.12) * 2.0 * ref, 1e-2)
	assert_float(rear.long_budget(gd)).is_equal(front.long_budget(gd))
	assert_float(rear.lat_budget(gd)).is_greater(front.lat_budget(gd))
	# A towed body rewrites the reference after `apply_suspension` (`TowedBody`): the rating holds.
	rear.reference_load = 0.5 * ref
	assert_float(rear.lateral_reference_load()).is_equal_approx(0.5 * ref * 1.557, 1e-2)


# --- the foot brake split by axle ----------------------------------------------------------

func test_no_bias_brakes_every_wheel_alike_and_a_bias_keeps_the_total() -> void:
	var gd := _bench_spec(1500.0).ground_drive
	gd.brake_torque = 1000.0
	assert_float(gd.axle_brake_torque(false)).is_equal(1000.0)
	assert_float(gd.axle_brake_torque(true)).is_equal(1000.0)
	gd.brake_bias_front = 0.75
	assert_float(gd.axle_brake_torque(false)).is_equal_approx(1500.0, 1e-6)
	assert_float(gd.axle_brake_torque(true)).is_equal_approx(500.0, 1e-6)
	# The pedal's whole torque is unchanged: the bias only moves it between the axles.
	assert_float(2.0 * gd.axle_brake_torque(false) + 2.0 * gd.axle_brake_torque(true)) \
			.is_equal_approx(4.0 * gd.brake_torque, 1e-6)
	# 0 is a real share, rear only; only a negative bias means every wheel alike.
	gd.brake_bias_front = 0.0
	assert_float(gd.axle_brake_torque(false)).is_equal(0.0)
	assert_float(gd.axle_brake_torque(true)).is_equal_approx(2000.0, 1e-6)


# --- rear-axle spring/damper accessors: 0 falls back, dampers track the rate --------------

func test_rear_accessors_fall_back_to_the_front_values_at_zero() -> void:
	var gd := _spec()
	gd.spring_rate = 240000.0
	gd.damper_bump = 12000.0
	gd.damper_rebound = 15800.0
	assert_float(gd.rear_spring_rate()).is_equal_approx(240000.0, 1e-6)
	assert_float(gd.rear_damper_bump()).is_equal_approx(12000.0, 1e-6)
	assert_float(gd.rear_damper_rebound()).is_equal_approx(15800.0, 1e-6)


func test_rear_dampers_scale_by_sqrt_of_the_rate_ratio_when_only_the_rate_is_set() -> void:
	var gd := _spec()
	gd.spring_rate = 240000.0
	gd.damper_bump = 12000.0
	gd.damper_rebound = 15800.0
	gd.spring_rate_rear = 360000.0
	# sqrt(360000/240000) = sqrt(1.5) ~= 1.224745, keeping the front's damping ratio at 1.5x the rate.
	assert_float(gd.rear_spring_rate()).is_equal_approx(360000.0, 1e-6)
	assert_float(gd.rear_damper_bump()).is_equal_approx(14696.9, 0.1)
	assert_float(gd.rear_damper_rebound()).is_equal_approx(19351.0, 0.1)


func test_an_explicit_rear_damper_wins_over_the_rate_scaling() -> void:
	var gd := _spec()
	gd.spring_rate = 240000.0
	gd.damper_bump = 12000.0
	gd.damper_rebound = 15800.0
	gd.spring_rate_rear = 360000.0
	gd.damper_bump_rear = 13000.0
	gd.damper_rebound_rear = 17000.0
	assert_float(gd.rear_damper_bump()).is_equal_approx(13000.0, 1e-6)
	assert_float(gd.rear_damper_rebound()).is_equal_approx(17000.0, 1e-6)


## `link_slope * force_long` is the link force along the contact normal: drive lifts the rear
## (anti-squat) and pulls the front down (anti-lift); braking lifts the front (anti-dive).
func test_link_slopes_are_signed_per_axle() -> void:
	var gd := _spec()
	gd.anti_dive_slope = 0.12
	gd.anti_squat_slope = 0.15
	var front := WheelScript.new(Vector3(0.0, 0.0, -1.0), true, true, null, 300.0)
	var rear := WheelScript.new(Vector3(0.0, 0.0, 1.0), false, true, null, 300.0)
	front.apply_suspension(gd)
	rear.apply_suspension(gd)
	assert_float(rear.link_slope * 1000.0).is_equal_approx(150.0, 1e-4)    # drive: tail up
	assert_float(front.link_slope * 1000.0).is_equal_approx(-120.0, 1e-4)  # drive: nose down


# --- contact_masses: what a contact force really moves -------------------------------

## A lone contact's figure.
func _lone_mass(arm: Vector3, axis: Vector3, m: float, inv: Basis) -> float:
	return WheelScript.contact_masses(PackedVector3Array([arm]), axis, m, inv)[0]


func test_a_contact_at_the_centre_of_mass_moves_the_whole_body() -> void:
	var inv := Basis.from_scale(Vector3(1e-4, 1e-4, 1e-4))
	assert_float(_lone_mass(Vector3.ZERO, Vector3.RIGHT, 8000.0, inv)) \
			.is_equal_approx(8000.0, 1e-6)
	# A lever along X is the force's own line: no moment, still the whole body.
	assert_float(_lone_mass(Vector3(0.72, 0.0, 0.0), Vector3.RIGHT, 8000.0, inv)) \
			.is_equal_approx(8000.0, 1e-6)


func test_a_contact_below_the_centre_of_mass_rolls_the_body_and_moves_less() -> void:
	# 1.74 m under the COM on a 13500 kg*m^2 roll moment: the coupled box trailer's bogie.
	var m := 24000.0
	var inv := Basis.from_scale(Vector3(1.0 / 140000.0, 1.0 / 140000.0, 1.0 / 13500.0))
	var arm := Vector3(0.0, -1.74, 0.0)
	assert_float(_lone_mass(arm, Vector3.RIGHT, m, inv)) \
			.is_equal_approx(1.0 / (1.0 / m + 1.74 * 1.74 / 13500.0), 1e-2)  # float32 Basis
	# A fore-aft offset adds the yaw the force turns as well.
	var aft := _lone_mass(arm + Vector3(0.0, 0.0, 1.42), Vector3.RIGHT, m, inv)
	assert_float(aft).is_less(_lone_mass(arm, Vector3.RIGHT, m, inv))
	assert_float(aft).is_less(m / 6.0)


func test_a_contact_below_the_centre_of_mass_pitches_the_body_along_the_wheel() -> void:
	# The same lever along the wheel meets the PITCH moment (X), not the roll one.
	var m := 1500.0
	var inv := Basis.from_scale(Vector3(1.0 / 2200.0, 1.0 / 2500.0, 1.0 / 600.0))
	var arm := Vector3(0.0, -0.74, 0.0)
	assert_float(_lone_mass(arm, Vector3.BACK, m, inv)) \
			.is_equal_approx(1.0 / (1.0 / m + 0.74 * 0.74 / 2200.0), 1e-2)  # float32 Basis
	# The track's half-width adds the yaw a single wheel's push turns.
	assert_float(_lone_mass(arm + Vector3(0.63, 0.0, 0.0), Vector3.BACK, m, inv)) \
			.is_less(_lone_mass(arm, Vector3.BACK, m, inv))


func test_four_wheels_pushing_together_cancel_their_yaw_and_share_the_pitch() -> void:
	# A car's four contacts 0.74 m under the COM: pushed evenly along the wheel the sides' yaw
	# cancels, so each moves a quarter of the pitch-only figure, more than a lone wheel's quarter.
	var m := 1500.0
	var inv := Basis.from_scale(Vector3(1.0 / 2200.0, 1.0 / 2500.0, 1.0 / 600.0))
	var arms := PackedVector3Array([Vector3(-0.63, -0.74, -1.3), Vector3(0.63, -0.74, -1.3),
			Vector3(-0.63, -0.74, 1.3), Vector3(0.63, -0.74, 1.3)])
	var masses := WheelScript.contact_masses(arms, Vector3.BACK, m, inv)
	var even := 1.0 / (4.0 * (1.0 / m + 0.74 * 0.74 / 2200.0))
	for i in arms.size():
		assert_float(masses[i]).is_equal_approx(even, 1e-2)  # float32 Basis
	assert_float(masses[0]).is_greater(_lone_mass(arms[0], Vector3.BACK, m, inv) / 4.0)


func test_capped_contacts_never_overshoot_in_any_mode() -> void:
	# A is the contacts' coupled inverse mass, D the caps; a mode's one-tick response is the Rayleigh
	# quotient of D^1/2 A D^1/2, which must stay <= 1 (cancel at most): an even push, the sides
	# against each other, the axles against each other, one wheel alone.
	var m := 8000.0
	var inv := Basis.from_scale(Vector3(1.0 / 30000.0, 1.0 / 32000.0, 1.0 / 6000.0))
	var arms := PackedVector3Array([Vector3(-1.0, -1.4, -2.0), Vector3(1.0, -1.4, -2.0),
			Vector3(-1.0, -1.4, 2.5), Vector3(1.0, -1.4, 2.5)])
	for axis: Vector3 in [Vector3.BACK, Vector3.RIGHT]:
		var masses := WheelScript.contact_masses(arms, axis, m, inv)
		for u: Array in [[1.0, 1.0, 1.0, 1.0], [1.0, -1.0, 1.0, -1.0], [1.0, 1.0, -1.0, -1.0],
				[1.0, 0.0, 0.0, 0.0]]:
			var response := 0.0
			var norm := 0.0
			for i in arms.size():
				norm += u[i] * u[i]
				for j in arms.size():
					var a_ij := 1.0 / m + arms[i].cross(axis).dot(inv * arms[j].cross(axis))
					response += u[i] * sqrt(masses[i]) * a_ij * sqrt(masses[j]) * u[j]
			assert_float(response / norm).is_less_equal(1.0 + 1e-4)


# --- the contact: a cylinder swept down the travel -----------------------------------

func test_a_cylinder_rests_on_its_tread_or_its_end() -> void:
	# A normal square to the axle meets the tread at the radius; along it, the end face.
	assert_float(WheelScript.cylinder_support(Vector3.UP, Vector3.RIGHT, 0.36, 0.1)) \
			.is_equal_approx(0.36, 1e-6)
	assert_float(WheelScript.cylinder_support(Vector3.RIGHT, Vector3.RIGHT, 0.36, 0.1)) \
			.is_equal_approx(0.1, 1e-6)
	# Rolled 10 degrees on a flat: the rim corner, `r cos + w sin`.
	var n := Vector3(sin(deg_to_rad(10.0)), cos(deg_to_rad(10.0)), 0.0)
	assert_float(WheelScript.cylinder_support(n, Vector3.RIGHT, 0.36, 0.1)) \
			.is_equal_approx(0.36 * cos(deg_to_rad(10.0)) + 0.1 * sin(deg_to_rad(10.0)), 1e-6)
	# A rim rounded by 1 cm: the tread and the end face as before, the corner nearer by the
	# rounding's part, `c + (r - c) cos + (w - c) sin`.
	assert_float(WheelScript.cylinder_support(Vector3.UP, Vector3.RIGHT, 0.36, 0.1, 0.01)) \
			.is_equal_approx(0.36, 1e-6)
	assert_float(WheelScript.cylinder_support(n, Vector3.RIGHT, 0.36, 0.1, 0.01)).is_equal_approx(
			0.01 + 0.35 * cos(deg_to_rad(10.0)) + 0.09 * sin(deg_to_rad(10.0)), 1e-6)


func test_the_cylinder_support_is_where_the_engine_touches_across_the_axle() -> void:
	# The wheel's own query cylinder rolled on a flat: the rest test finds the flat 0.2 mm inside
	# `cylinder_support` and nothing 0.2 mm outside it, at every lean, the rim's rounded corner
	# included (the sharp rim's support is up to 3.3 mm further out on this wheel). On this 4 m slab
	# only: a box past the engine's switch to sharp shapes answers on the sharp rim.
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	_box(root, Vector3(4.0, 1.0, 4.0), Vector3(0.0, -0.5, 0.0))
	await get_tree().physics_frame
	var space := root.get_world_3d().direct_space_state
	var gd: GroundDriveSpecScript = GroundDriveSpecScript.new()
	gd.wheel_radius = 0.36
	gd.wheel_inertia = 1.0
	gd.tyre_half_width = 0.1
	gd.rest_length = 0.3
	var w := WheelScript.new(Vector3.ZERO, false, false, null, 300.0)
	w.apply_suspension(gd)
	var query: PhysicsShapeQueryParameters3D = w._query
	for roll: float in [0.0, 10.0, 30.0, 45.0, 60.0, 90.0]:
		var wheel_basis := Basis(Vector3.BACK, deg_to_rad(roll))
		var support := WheelScript.cylinder_support(Vector3.UP, wheel_basis.x, 0.36, 0.1,
				w._convex_radius)
		for off: float in [-2e-4, 2e-4]:
			query.transform = Transform3D(wheel_basis * Basis(Vector3.BACK, PI / 2.0),
					Vector3(0.0, support + off, 0.0))
			assert_bool(space.get_rest_info(query).is_empty()) \
					.override_failure_message("rolled %.0f, %+.4f off" % [roll, off]).is_equal(off > 0.0)


func test_the_settled_drop_backs_the_touching_stop_out_of_its_overlap() -> void:
	# Stopped 0.6 mm into a flat face: the hub sits that much higher, between the two stops.
	assert_float(WheelScript.settled_drop(0.2, 0.2012, -0.0006, 1.0)).is_equal_approx(0.2006, 1e-7)
	# A face leaning 60 degrees: an overlap is twice as far along `up`.
	assert_float(WheelScript.settled_drop(0.2, 0.2012, -0.0005, 0.5)).is_equal_approx(0.2002, 1e-7)
	# Never outside the bracket the sweep measured.
	assert_float(WheelScript.settled_drop(0.2, 0.2012, -0.01, 1.0)).is_equal(0.2)
	assert_float(WheelScript.settled_drop(0.2, 0.2012, 0.01, 1.0)).is_equal_approx(0.2012, 1e-7)
	# But for the reach past the touching stop: a tyre the gap reads 0.1 mm clear of it sits there.
	assert_float(WheelScript.settled_drop(0.2, 0.2012, 0.0001, 1.0, 0.0003)) \
			.is_equal_approx(0.2013, 1e-7)
	assert_float(WheelScript.settled_drop(0.2, 0.2012, 0.01, 1.0, 0.0003)) \
			.is_equal_approx(0.2015, 1e-7)


## A static box on TERRAIN, `size` at `center`, under `root`.
func _box(root: Node3D, size: Vector3, center: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1  # TERRAIN, inside Layers.SOLID
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = size
	body.add_child(shape)
	root.add_child(body)
	body.global_position = center
	return body


## One wheel (radius `r`, 0.3 m of travel, anchor 0.6 m up) ticked once on a frozen body whose hub
## sits at z 0, a 12 cm step's edge `edge_ahead` m in front of it (-Z, the wheel's forward).
func _wheel_at_a_step(r: float, edge_ahead: float) -> WheelScript:
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	_box(root, Vector3(4.0, 1.0, 20.0), Vector3(0.0, -0.5, 0.0))
	_box(root, Vector3(4.0, 0.12, 10.0), Vector3(0.0, 0.06, -edge_ahead - 5.0))
	var body := RigidBody3D.new()
	body.freeze = true
	body.collision_layer = 0
	root.add_child(body)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var gd: GroundDriveSpecScript = GroundDriveSpecScript.new()
	gd.wheel_radius = r
	gd.wheel_inertia = 1.0
	gd.tyre_half_width = 0.1
	gd.rest_length = 0.3
	var w := WheelScript.new(Vector3(0.0, 0.6, 0.0), false, false, null, 300.0)
	w.apply_suspension(gd)
	var terrains: Array[Node] = []
	w.tick(body, gd, root.get_world_3d().direct_space_state, 0.0, 0.0, TICK, terrains)
	return w


func test_the_cast_meets_a_step_where_the_disk_does() -> void:
	# The disk rests on the edge 0.15 m ahead: its hub `sqrt(r² - x²)` over the step's top, the
	# normal leaning back `asin(x / r)`, and the patch on the edge itself.
	var r := 0.36
	var x := 0.15
	var w: WheelScript = await _wheel_at_a_step(r, x)
	# Jolt rounds the box's edge by its collision margin, 8 % of the least half-extent (4.8 mm on
	# the 12 cm step): the disk rests `r + c` from the rounding's centre.
	var c := 0.08 * 0.06
	var hub_y := 0.12 - c + sqrt((r + c) * (r + c) - (x + c) * (x + c))
	assert_bool(w.in_contact).is_true()
	assert_float(w.compression).is_equal_approx(0.3 - (0.6 - hub_y), 5e-4)
	assert_float(rad_to_deg(w.contact_normal.angle_to(Vector3.UP))) \
			.is_equal_approx(rad_to_deg(asin(x / r)), 1.0)
	assert_float(w.contact_normal.z).is_greater(0.0)
	assert_vector(w.contact_point).is_equal_approx(Vector3(0.0, 0.12, -x), Vector3.ONE * 0.005)


func test_the_cast_on_a_face_reads_the_face() -> void:
	# The edge past the disk's reach: the tyre sits on the flat, under its hub. Within a fraction
	# of the sweep's 1/256 step (1.2 mm here): `settled_drop` closes it.
	var w: WheelScript = await _wheel_at_a_step(0.36, 0.5)
	assert_bool(w.in_contact).is_true()
	assert_float(w.compression).is_equal_approx(0.3 - (0.6 - 0.36), 1e-4)
	assert_vector(w.contact_normal).is_equal_approx(Vector3.UP, Vector3.ONE * 1e-3)
	assert_vector(w.contact_point).is_equal_approx(Vector3.ZERO, Vector3.ONE * 0.005)


func test_the_cast_reads_a_face_with_its_hub_on_a_sweep_stop() -> void:
	# A semi's steer wheel on a 40 m x 6 km slab, 2.7 km from its centre, the body
	# pitched 0.3 deg: its hub stepped 0.1 um at a time across 20 um around one of the sweep's stops
	# (0.75 of the travel), at twenty places along the strip. Where the stop lies within Jolt's
	# tolerance of the face, the sweep calls it touching and the rest test clear; the compression
	# must still read the face, never the stop before it (a whole 1.25 mm step).
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	_box(root, Vector3(40.0, 2.0, 6000.0), Vector3(0.0, -1.0, 0.0))
	var body := RigidBody3D.new()
	body.freeze = true
	body.collision_layer = 0
	root.add_child(body)
	var pitch := Basis(Vector3.RIGHT, deg_to_rad(-0.3))
	body.global_transform = Transform3D(pitch, Vector3(0.0, 0.0, 2743.0))
	await get_tree().physics_frame
	await get_tree().physics_frame
	var gd: GroundDriveSpecScript = GroundDriveSpecScript.new()
	gd.wheel_radius = 0.36
	gd.wheel_inertia = 1.0
	gd.tyre_half_width = 0.21
	gd.rest_length = 0.32
	var w := WheelScript.new(Vector3(0.72, 0.6, 0.0), false, false, null, 300.0)
	w.apply_suspension(gd)
	var terrains: Array[Node] = []
	var space := root.get_world_3d().direct_space_state
	var up := pitch * Vector3.UP
	var worst := 0.0
	for place in 20:
		body.global_transform = Transform3D(pitch, Vector3(0.0, 0.0, 2743.0 - 0.0137 * place))
		for i in 200:
			w.anchor.y = 0.6 + 0.00001 - 0.0000001 * i
			w.tick(body, gd, space, 0.0, 0.0, TICK, terrains)
			# On the flat the hub touches at `r` over it, `(y - r) / up.y` down the travel.
			var hub_y := (body.global_transform * w.anchor).y
			worst = maxf(worst, absf(w.compression - (0.32 - (hub_y - 0.36) / up.y)))
	assert_float(worst).is_less(1e-5)


func test_a_cast_stop_no_rest_test_confirms_is_no_contact() -> void:
	# `measure_vehicles -- firetruck 45 scrape onebody`'s FR at t 7.767, moved 2760 m to the origin:
	# the tyre's side parallel to a wall's face, its hub stepped one float32 ulp at a time across
	# it. At one pose the sweep's hull touches the face high up the travel and the rest test reads
	# the cylinder clear at the stop and a step on. That stop is no contact: every pose reads the
	# flat under the tyre, never the wall's stop near full bump.
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	_box(root, Vector3(40.0, 2.0, 200.0), Vector3(0.0, -1.0, 0.0))
	_box(root, Vector3(1.0, 2.0, 120.0), Vector3(2.4000001764297485, 1.0, 0.0))
	var body := RigidBody3D.new()
	body.freeze = true
	body.collision_layer = 0
	root.add_child(body)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var gd: GroundDriveSpecScript = GroundDriveSpecScript.new()
	gd.wheel_radius = 0.36
	gd.wheel_inertia = 1.0
	gd.tyre_half_width = 0.21
	gd.rest_length = 0.32
	var w := WheelScript.new(Vector3.ZERO, false, false, null, 300.0)
	w.apply_suspension(gd)
	var space := root.get_world_3d().direct_space_state
	# The run's query transform and travel, as `var_to_str` wrote them.
	var xf: Transform3D = str_to_var("Transform3D(9.202254e-08, -1, -1.8687472e-06, 1, "
			+ "9.202254e-08, 0, 1.7196687e-13, -1.8687472e-06, 1, 1.6899993, 0.62168145, 2764.7993)")
	var motion := Vector3(-2.0201147e-08, -0.31996176, -0.0049458514)
	var up := -motion.normalized()
	var axle := -xf.basis.y
	var wheel_basis := Basis(axle, up, axle.cross(up))
	var worst := 0.0
	var worst_at := 0
	for i in range(-40, 41):
		var from := xf.origin + Vector3(i * 1.1920929e-07, 0.0, -2760.0)
		var found: bool = w._contact_query(space, body, from, up, wheel_basis, motion.length())
		# The flat lies `r` under the hub, `(y - r) / up.y` down the travel.
		var off: float = absf(w._contact_drop - (from.y - 0.36) / up.y) if found else INF
		if off > worst:
			worst = off
			worst_at = i
	assert_float(worst).override_failure_message("+%d ulp: %.4f m off the flat" % [worst_at, worst]) \
			.is_less(1e-3)


## A slab whose top face passes through the origin, pitched `grade` rad; a frozen body on it
## leaned `lean` and pitched `rake` more, its wheel (a semi's) over the face's point `on` (slab
## frame); the hub lowered `step` m at a time, 240 times, across the sweep's stop at 166/256 of the
## travel. Returns [the worst move of the read drop less its hub's own (m), the distinct readings].
## One slab in the world at a time: one left behind answers the next case's queries.
func _stepped_across_a_stop(slab: Vector3, on: Vector3, grade: float, lean: float, rake: float,
		step: float) -> Array:
	var root := Node3D.new()
	add_child(root)
	var slope := Basis(Vector3.RIGHT, grade)
	var ground := _box(root, slab, Vector3.ZERO)
	ground.global_transform = Transform3D(slope, slope * Vector3(0.0, -slab.y * 0.5, 0.0))
	var body := RigidBody3D.new()
	body.freeze = true
	body.collision_layer = 0
	root.add_child(body)
	var tilt := Basis(Vector3.RIGHT, grade + rake) * Basis(Vector3.BACK, lean)
	body.global_transform = Transform3D(tilt, slope * on)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var gd: GroundDriveSpecScript = GroundDriveSpecScript.new()
	gd.wheel_radius = 0.36
	gd.wheel_inertia = 1.0
	gd.tyre_half_width = 0.21
	gd.rest_length = 0.32
	var w := WheelScript.new(Vector3(0.0, 0.6, 0.0), false, false, null, 300.0)
	w.apply_suspension(gd)
	var terrains: Array[Node] = []
	var space := root.get_world_3d().direct_space_state
	# The drop where the sharp tyre touches the face: the rounded one's is a constant further.
	var sharp := WheelScript.cylinder_support(slope.y, tilt.x, 0.36, 0.21)
	var worst := 0.0
	var seen := {}
	var last := NAN
	var last_touch := NAN
	# One tick in place first: the query's frame takes the slab's up from the tick after a touch.
	w.anchor = tilt.inverse() * (slope.y * sharp + tilt.y * (0.32 * 166.0 / 256.0 + step * 120))
	w.tick(body, gd, space, 0.0, 0.0, TICK, terrains)
	for i in 240:
		w.anchor = tilt.inverse() * (slope.y * sharp
				+ tilt.y * (0.32 * 166.0 / 256.0 + step * (120 - i)))
		w.tick(body, gd, space, 0.0, 0.0, TICK, terrains)
		var touch := ((body.global_transform * w.anchor).dot(slope.y) - sharp) / tilt.y.dot(slope.y)
		var read := 0.32 - w.compression
		if not is_nan(last):
			worst = maxf(worst, absf((read - last) - (touch - last_touch)))
		last = read
		last_touch = touch
		seen[snappedf(read, 1e-9)] = true
	remove_child(root)
	root.free()
	await get_tree().physics_frame
	await get_tree().physics_frame
	return [worst, seen.size()]


func test_a_leaned_wheel_reads_no_step_at_a_sweep_stop() -> void:
	# `measure_grade`'s ramp, past the engine's switch to sharp shapes, the wheel 60 m along it:
	# the sweep stops on the sharp rim and the gap reads the rounded one, 0.1 mm further at a
	# parked semi's 6.21 mrad and more than a whole stop at 0.1 rad. The hub going down 2 um at a
	# time, the read drop follows it through the stop: no 0.1 mm or 1.2 mm in one move.
	var ramp := Vector3(30.0, 2.0, 400.0)
	for lean: float in [0.00621, 0.035, 0.1]:
		var r: Array = await _stepped_across_a_stop(ramp, Vector3(0.0, 0.0, -60.0), 0.0, lean,
				0.0, 2e-6)
		assert_float(r[0]).override_failure_message("lean %.5f: a %.1f um step" % [lean, r[0] * 1e6]) \
				.is_less(1e-6)
	# An 8 m slab, where the engine answers from the rounded shapes, reads the same way.
	var small: Array = await _stepped_across_a_stop(Vector3(8.0, 1.0, 8.0), Vector3(-0.3, 0.0, 0.2),
			0.0, 0.00621, 0.0, 2e-6)
	assert_float(small[0]).is_less(1e-6)


func test_the_query_turns_about_its_axle_onto_the_frame_up() -> void:
	var wb := Basis(Vector3.RIGHT, -0.2) * Basis(Vector3.BACK, 0.05) * Basis(Vector3.UP, 0.3)
	var b := WheelScript.query_basis(wb, Vector3.UP)
	assert_vector(b.y).is_equal_approx(-wb.x, Vector3.ONE * 1e-6)
	assert_float(b.determinant()).is_equal_approx(1.0, 1e-5)
	assert_float(b.x.dot(b.z)).is_equal_approx(0.0, 1e-6)
	# x is the up's part across the axle: z, the third axis, has none of it.
	assert_float(b.z.dot(Vector3.UP)).is_equal_approx(0.0, 1e-6)
	# The wheel on its side keeps its own basis.
	var lying := Basis(Vector3.BACK, PI / 2.0)
	assert_bool(WheelScript.query_basis(lying, Vector3.UP)
			.is_equal_approx(lying * Basis(Vector3.BACK, PI / 2.0))).is_true()


func test_a_raked_wheel_reads_a_long_box_off_no_grid() -> void:
	# The tools' 6 km strip at its centre, the body raked as a parked semi's. A query posed with the
	# body's pitch puts the strip's far corners 27.5 m up its frame, where float32 holds 2^-19 m,
	# and the reading comes back on that grid (26 to 32 readings in 240); posed level about the
	# axle on the box's up, it follows the hub.
	var strip: Array = await _stepped_across_a_stop(Vector3(40.0, 2.0, 6000.0),
			Vector3(0.72, 0.0, 0.0), 0.0, 0.0, deg_to_rad(-0.525532), 2.4e-7)
	assert_int(strip[1]).override_failure_message("%d distinct readings" % strip[1]) \
			.is_greater_equal(200)
	# The ramp pitched 10 %, the body leaned and raked on it: the hub's own float32 floor, 6 m up.
	var ramp: Array = await _stepped_across_a_stop(Vector3(30.0, 2.0, 400.0),
			Vector3(0.0, 0.0, -60.0), atan(0.1), 0.00621, deg_to_rad(-0.525532), 2.4e-7)
	assert_float(ramp[0]).override_failure_message("ramp: %.3f um, %d distinct" % [ramp[0] * 1e6,
			ramp[1]]).is_less(1e-6)


# --- carries: a contact across the wheel's travel is not the spring's -----------------

func test_the_spring_carries_no_contact_past_the_overturned_tilt() -> void:
	assert_float(WheelScript.LYING_DEG).is_equal(BaseVehicle.OVERTURNED_DEG)
	# On the level, the body turned `deg` about its nose, then about its axle: [deg, lying].
	for c: Array in [[0.0, false], [45.0, false], [-45.0, false], [75.0, true], [-75.0, true],
			[90.0, true], [150.0, true], [180.0, true]]:
		var roll := Basis(Vector3.BACK, deg_to_rad(c[0]))
		assert_bool(WheelScript.carries(Vector3.UP, roll * Vector3.UP)) \
				.override_failure_message("rolled %.0f" % c[0]).is_equal(not c[1])
	# Pitched the same: on its nose the ground is ahead of the tyre, across its travel.
	for c: Array in [[45.0, false], [75.0, true], [90.0, true], [180.0, true]]:
		var pitch := Basis(Vector3.RIGHT, deg_to_rad(c[0]))
		assert_bool(WheelScript.carries(Vector3.UP, pitch * Vector3.UP)) \
				.override_failure_message("pitched %.0f" % c[0]).is_equal(not c[1])
	# A wall in an upright wheel's side or ahead of it, and a ceiling over it, are not the spring's.
	for wall: Vector3 in [Vector3.LEFT, Vector3.BACK, Vector3.DOWN]:
		assert_bool(WheelScript.carries(wall, Vector3.UP)).is_false()
	# On its side across a 30 degree slope it lies on the slope.
	var slope := Basis(Vector3.BACK, deg_to_rad(30.0)) * Vector3.UP
	assert_bool(WheelScript.carries(slope, Vector3.RIGHT)).is_false()


## `collide_shape`'s two points at `margin` for a contact of `normal`, `depth` m in (< 0: clear),
## on the test wheel (radius 0.36, 0.2 across, its axle along x) with its hub at `hub`.
func _pair(hub: Vector3, normal: Vector3, depth: float, margin: float) -> Array[Vector3]:
	var reach := WheelScript.cylinder_support(normal, Vector3.RIGHT, 0.36, 0.1)
	return [hub - normal * (reach + margin), hub - normal * (reach - depth)]


func _first_carried(pairs: Array[Vector3], hub: Vector3) -> int:
	return WheelScript.first_carried(pairs, 0.05, Vector3.UP, hub, Vector3.RIGHT, 0.36, 0.1)


func test_the_first_contact_the_spring_carries_is_read_off_the_pairs() -> void:
	var hub := Vector3(300.0, 20.0, -250.0)
	var wall := _pair(hub, Vector3.LEFT, 0.03, 0.05)
	var flat := _pair(hub, Vector3.UP, -0.02, 0.05)
	var bank := _pair(hub, Basis(Vector3.BACK, deg_to_rad(30.0)) * Vector3.UP, -0.01, 0.05)
	var none: Array[Vector3] = []
	assert_int(_first_carried(none, hub)).is_equal(-1)
	# A wall 3 cm into the wheel's side is not the spring's, however deep.
	assert_int(_first_carried(wall, hub)).is_equal(-1)
	assert_int(_first_carried(wall + flat, hub)).is_equal(2)
	# The bank is 1 cm off along its normal, 1 / cos 30 cm down the travel: before the flat's 2.
	assert_int(_first_carried(wall + flat + bank, hub)).is_equal(4)
	assert_int(_first_carried(bank + wall + flat, hub)).is_equal(0)
	# A flat the tread is 2 mm into comes before either.
	assert_int(_first_carried(bank + flat + _pair(hub, Vector3.UP, 0.002, 0.05), hub)).is_equal(4)


func test_a_pair_off_an_inactive_edge_is_no_contact() -> void:
	# Read off the engine (hub at (0, 0.6, 0), a wall of two triangles in the wheel's side): the
	# wall's diagonal, 3.8 cm over the tread, with the wall's normal for an axis. The pair's line
	# leans 37 degrees off the travel and is longer than the margin, so it reads as 1.3 cm in.
	var edge: Array[Vector3] = [Vector3(0.120001, 0.958213, 0.035822), Vector3(0.070001, 0.99604, 0.039605)]
	var hub := Vector3(0.0, 0.6, 0.0)
	assert_int(_first_carried(edge, hub)).is_equal(-1)
	assert_int(_first_carried(edge + _pair(hub, Vector3.UP, -0.02, 0.05), hub)).is_equal(2)


func test_the_engines_pairs_give_each_contact_its_own_normal_and_depth() -> void:
	# The fact `first_carried` stands on, far from the origin where float32 is coarse: the wheel's
	# cylinder 2 mm into a flat and 3 cm into a wall that is a shape of the flat's body. The rest
	# test names the wall; the pairs hold the flat's contact too, its normal and its depth.
	var at := Vector3(300.0, 20.0, -250.0)
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	var flat := _box(root, Vector3(4.0, 1.0, 20.0), at + Vector3(0.0, -0.5, 0.0))
	var wall := CollisionShape3D.new()
	wall.shape = BoxShape3D.new()
	(wall.shape as BoxShape3D).size = Vector3(1.0, 2.0, 20.0)
	flat.add_child(wall)
	wall.global_position = at + Vector3(0.57, 1.0, 0.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = CylinderShape3D.new()
	(query.shape as CylinderShape3D).radius = 0.36
	(query.shape as CylinderShape3D).height = 0.2
	var hub := at + Vector3(0.0, 0.358, 0.0)
	query.transform = Transform3D(Basis(Vector3.BACK, PI / 2.0), hub)
	query.margin = WheelScript.PAIR_MARGIN
	var space := root.get_world_3d().direct_space_state
	assert_vector(space.get_rest_info(query)["normal"]).is_equal_approx(Vector3.LEFT, Vector3.ONE * 1e-3)
	var pairs := space.collide_shape(query, WheelScript.PAIR_MAX)
	var first := _first_carried(pairs, hub)
	assert_int(first).is_greater_equal(0)
	var across := pairs[first + 1] - pairs[first]
	assert_vector(across.normalized()).is_equal_approx(Vector3.UP, Vector3.ONE * 1e-3)
	assert_float(across.length() - WheelScript.PAIR_MARGIN).is_equal_approx(0.002, 1e-4)


## One wheel (radius 0.36, 0.3 m of travel) ticked once on a frozen body rolled `roll_deg` about its
## nose over a flat at y 0, its anchor at `anchor_at` (world). `wall_x`: a wall's near face, to the
## body's right (NAN: none), a body of its own or, `one_body`, a second shape of the flat's;
## `welded`, the flat's top and the wall's face are one single-sided trimesh, the kind the bake's
## `Drivable` is. `under`: other ground, a body of its own, that many m below the flat (NAN: none).
func _wheel_on_a_rolled_body(roll_deg: float, anchor_at: Vector3, wall_x := NAN,
		one_body := false, welded := false, under := NAN) -> WheelScript:
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	if not is_nan(under):
		_box(root, Vector3(4.0, 0.5, 20.0), Vector3(0.0, -under - 0.25, 0.0))
	if welded:
		# Clockwise seen from its front, as Godot's trimesh takes it: the deck from above, the wall
		# from the wheel's side.
		var mesh := ConcavePolygonShape3D.new()
		mesh.set_faces(PackedVector3Array([
			Vector3(-2.0, 0.0, -10.0), Vector3(2.0, 0.0, -10.0), Vector3(2.0, 0.0, 10.0),
			Vector3(-2.0, 0.0, -10.0), Vector3(2.0, 0.0, 10.0), Vector3(-2.0, 0.0, 10.0),
			Vector3(wall_x, 0.0, -10.0), Vector3(wall_x, 2.0, -10.0), Vector3(wall_x, 0.0, 10.0),
			Vector3(wall_x, 2.0, -10.0), Vector3(wall_x, 2.0, 10.0), Vector3(wall_x, 0.0, 10.0)]))
		var deck := StaticBody3D.new()
		deck.collision_layer = 1  # TERRAIN, inside Layers.SOLID
		var deck_shape := CollisionShape3D.new()
		deck_shape.shape = mesh
		deck.add_child(deck_shape)
		root.add_child(deck)
	else:
		var flat := _box(root, Vector3(4.0, 1.0, 20.0), Vector3(0.0, -0.5, 0.0))
		if one_body:
			var wall := CollisionShape3D.new()
			wall.shape = BoxShape3D.new()
			(wall.shape as BoxShape3D).size = Vector3(1.0, 2.0, 20.0)
			flat.add_child(wall)
			wall.global_position = Vector3(wall_x + 0.5, 1.0, 0.0)
		elif not is_nan(wall_x):
			_box(root, Vector3(1.0, 2.0, 20.0), Vector3(wall_x + 0.5, 1.0, 0.0))
	return await _tick_one_wheel(root, roll_deg, anchor_at)


## The wheel of `_wheel_on_a_rolled_body`, ticked once over whatever ground `root` holds.
func _tick_one_wheel(root: Node3D, roll_deg: float, anchor_at: Vector3) -> WheelScript:
	var body := RigidBody3D.new()
	body.freeze = true
	body.collision_layer = 0
	root.add_child(body)
	body.global_transform = Transform3D(Basis(Vector3.BACK, deg_to_rad(roll_deg)), anchor_at)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var gd: GroundDriveSpecScript = GroundDriveSpecScript.new()
	gd.wheel_radius = 0.36
	gd.wheel_inertia = 1.0
	gd.tyre_half_width = 0.1
	gd.rest_length = 0.3
	var w := WheelScript.new(Vector3.ZERO, false, false, null, 300.0)
	w.apply_suspension(gd)
	var terrains: Array[Node] = []
	w.tick(body, gd, root.get_world_3d().direct_space_state, 0.0, 0.0, TICK, terrains)
	return w


func test_a_wheel_lying_on_its_side_is_off_the_ground() -> void:
	# The body on its side, the wheel's flat face 5 cm into the ground: under the travel (level
	# here) all the way, so the cast starts and ends inside it.
	var overlaps := WheelScript.start_overlaps
	var w: WheelScript = await _wheel_on_a_rolled_body(90.0, Vector3(0.0, 0.05, 0.0))
	assert_bool(w.in_contact).is_false()
	assert_float(w.compression).is_equal(0.0)
	assert_int(WheelScript.start_overlaps).is_equal(overlaps)


func test_a_wheel_landing_on_its_side_is_off_the_ground() -> void:
	# Rolled 80 degrees, the wheel's lower rim 2 cm clear at full bump (it hangs
	# `r cos 80 + half_width sin 80` under the hub) and 5 cm of drop along the travel: the sweep
	# lands the wheel's side on the flat.
	var hang := 0.36 * cos(deg_to_rad(80.0)) + 0.1 * sin(deg_to_rad(80.0))
	var w: WheelScript = await _wheel_on_a_rolled_body(80.0, Vector3(0.0, hang + 0.02, 0.0))
	assert_bool(w.in_contact).is_false()
	assert_float(w.compression).is_equal(0.0)


func test_a_wheel_on_its_back_is_off_the_ground() -> void:
	# The body on its roof, the tyre at full bump 5 cm into the ground from over its travel.
	var w: WheelScript = await _wheel_on_a_rolled_body(180.0, Vector3(0.0, 0.31, 0.0))
	assert_bool(w.in_contact).is_false()
	assert_float(w.compression).is_equal(0.0)


func test_a_wall_in_the_wheels_side_leaves_the_tread_on_the_ground() -> void:
	# Upright, the tread 6 cm into its travel on the flat, the wheel's right face 3 cm into a wall:
	# the wall is the deeper contact, and the flat's is the one the tread carries.
	var w: WheelScript = await _wheel_on_a_rolled_body(0.0, Vector3(0.0, 0.6, 0.0), 0.07)
	assert_bool(w.in_contact).is_true()
	assert_float(w.compression).is_equal_approx(0.06, 2e-3)
	assert_vector(w.contact_normal).is_equal_approx(Vector3.UP, Vector3.ONE * 1e-3)


func test_a_wall_in_the_side_of_a_wheel_off_the_ground_is_no_bump() -> void:
	# The same wall, the tread 24 cm clear of the flat at full droop: nothing under the tyre.
	var w: WheelScript = await _wheel_on_a_rolled_body(0.0, Vector3(0.0, 0.9, 0.0), 0.07)
	assert_bool(w.in_contact).is_false()
	assert_float(w.suspension_force).is_equal(0.0)


func test_a_wall_of_the_grounds_own_body_leaves_the_tread_on_the_ground() -> void:
	# The wall a shape of the flat's body, then welded to it in one trimesh: the engine's sweep
	# leaves out a body it starts inside, the flat with it (`cast_motion`), and the tread still
	# reads the flat.
	for welded: bool in [false, true]:
		var w: WheelScript = await _wheel_on_a_rolled_body(0.0, Vector3(0.0, 0.6, 0.0), 0.07, true,
				welded)
		assert_bool(w.in_contact).override_failure_message("welded %s" % welded).is_true()
		assert_float(w.compression).is_equal_approx(0.06, 2e-3)
		assert_vector(w.contact_normal).is_equal_approx(Vector3.UP, Vector3.ONE * 1e-3)
		# Off the ground beside the same wall: nothing under the tyre.
		w = await _wheel_on_a_rolled_body(0.0, Vector3(0.0, 0.9, 0.0), 0.07, true, welded)
		assert_bool(w.in_contact).override_failure_message("welded %s, in the air" % welded).is_false()
		assert_float(w.suspension_force).is_equal(0.0)


func test_ground_under_a_deck_leaves_the_tread_on_the_deck() -> void:
	# The wall of the deck's own body in the wheel's side, other ground `under` m below the deck
	# and within the travel: the engine's sweep leaves the deck out with its wall and stops on the
	# lower ground, and the tread still reads the deck, `c` into its travel.
	for welded: bool in [false, true]:
		for c: Array in [[0.06, 0.05], [0.24, 0.18]]:
			var w: WheelScript = await _wheel_on_a_rolled_body(0.0, Vector3(0.0, 0.66 - c[0], 0.0),
					0.07, true, welded, c[1])
			var at := "welded %s, %.2f over %.2f" % [welded, c[0], c[1]]
			assert_bool(w.in_contact).override_failure_message(at).is_true()
			assert_float(w.compression).append_failure_message(at).is_equal_approx(c[0], 2e-3)
			assert_vector(w.contact_normal).append_failure_message(at) \
					.is_equal_approx(Vector3.UP, Vector3.ONE * 1e-3)


func test_a_cliff_of_the_heightmap_leaves_the_tread_on_its_foot() -> void:
	# A heightmap of metre cells, level at 0 up to x 0, then 3 m up in one cell: a face 71.6 degrees
	# steep, past LYING_DEG. The wheel on the level at its foot, its right face 3 cm past x 0: from
	# 0.6 up the travel takes its corner into the face, from 0.4 it starts inside it.
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	var heights := PackedFloat32Array()
	for z in 5:
		heights.append_array(PackedFloat32Array([0.0, 0.0, 0.0, 3.0, 3.0]))
	var map := HeightMapShape3D.new()
	map.map_width = 5
	map.map_depth = 5
	map.map_data = heights
	var terrain := StaticBody3D.new()
	terrain.collision_layer = 1  # TERRAIN, inside Layers.SOLID
	var terrain_shape := CollisionShape3D.new()
	terrain_shape.shape = map
	terrain.add_child(terrain_shape)
	root.add_child(terrain)
	for c: Array in [[0.6, 0.06], [0.4, 0.26]]:
		var w: WheelScript = await _tick_one_wheel(root, 0.0, Vector3(-0.07, c[0], 0.0))
		assert_bool(w.in_contact).override_failure_message("anchor at %.1f" % c[0]).is_true()
		assert_float(w.compression).is_equal_approx(c[1], 2e-3)
		assert_vector(w.contact_normal).is_equal_approx(Vector3.UP, Vector3.ONE * 1e-3)


func test_a_welded_deck_with_no_wall_in_the_wheels_side_reads_as_a_flat() -> void:
	# The trimesh fixture's own check: the wall 1.4 m off, the tread 6 cm into its travel.
	var w: WheelScript = await _wheel_on_a_rolled_body(0.0, Vector3(0.0, 0.6, 0.0), 1.5, true, true)
	assert_bool(w.in_contact).is_true()
	assert_float(w.compression).is_equal_approx(0.06, 2e-3)
	assert_vector(w.contact_normal).is_equal_approx(Vector3.UP, Vector3.ONE * 1e-3)


func test_a_wheel_on_a_leaning_body_still_carries_on_its_tread() -> void:
	# Rolled 45 degrees: the tread's lower corner hangs its support (`cylinder_support`, the rim
	# rounded) under the hub, so it meets the flat that far short of the anchor's height, measured
	# down the leaning travel.
	var w: WheelScript = await _wheel_on_a_rolled_body(45.0, Vector3(0.0, 0.45, 0.0))
	var lean := cos(deg_to_rad(45.0))
	var hang := WheelScript.cylinder_support(Vector3.UP, Basis(Vector3.BACK, deg_to_rad(45.0)).x,
			0.36, 0.1, w._convex_radius)
	assert_bool(w.in_contact).is_true()
	assert_float(w.compression).is_equal_approx(0.3 - (0.45 - hang) / lean, 1e-4)
	assert_vector(w.contact_normal).is_equal_approx(Vector3.UP, Vector3.ONE * 1e-3)


# --- patch_offset: where a disk on the hub touches the road --------------------------

func test_a_level_wheel_touches_straight_below_its_hub() -> void:
	assert_vector(WheelScript.patch_offset(Vector3.UP, Vector3.UP, Vector3.RIGHT, 0.35)) \
			.is_equal_approx(Vector3(0.0, -0.35, 0.0), Vector3.ONE * 1e-5)


func test_a_rolled_wheel_still_touches_along_its_own_up() -> void:
	# A thin disk rolled on a flat touches the rim point in its own plane: body down, as before.
	var roll := Basis(Vector3.BACK, deg_to_rad(8.0))
	var up := roll * Vector3.UP
	assert_vector(WheelScript.patch_offset(Vector3.UP, up, roll * Vector3.RIGHT, 0.35)) \
			.is_equal_approx(-up * 0.35, Vector3.ONE * 1e-5)


func test_a_pitched_wheel_touches_straight_below_its_hub_in_the_world() -> void:
	var pitch := Basis(Vector3.RIGHT, deg_to_rad(5.0))
	var offset := WheelScript.patch_offset(Vector3.UP, pitch * Vector3.UP, pitch * Vector3.RIGHT,
			0.35)
	assert_vector(offset).is_equal_approx(Vector3(0.0, -0.35, 0.0), Vector3.ONE * 1e-5)


func test_a_steered_wheel_touches_in_its_own_plane() -> void:
	# Steered 30 degrees on a body pitched on a flat: the patch leaves the hub in the wheel's plane
	# only, and lands on the road's line under it.
	var pitch := Basis(Vector3.RIGHT, deg_to_rad(5.0))
	var up := pitch * Vector3.UP
	var axle := Basis(up, deg_to_rad(30.0)) * (pitch * Vector3.RIGHT)
	var offset := WheelScript.patch_offset(Vector3.UP, up, axle, 0.35)
	assert_float(offset.dot(axle)).is_equal_approx(0.0, 1e-5)
	assert_float(offset.length()).is_equal_approx(0.35, 1e-5)
	assert_float(offset.y).is_less(-0.35 * cos(deg_to_rad(5.0)))


func test_a_back_face_hit_keeps_the_patch_below_the_hub() -> void:
	var up := Vector3.UP
	assert_vector(WheelScript.patch_offset(Vector3.DOWN, up, Vector3.RIGHT, 0.35)) \
			.is_equal_approx(-up * 0.35, Vector3.ONE * 1e-5)
	# A normal along the axle has nothing in the wheel's plane.
	assert_vector(WheelScript.patch_offset(Vector3.RIGHT, up, Vector3.RIGHT, 0.35)) \
			.is_equal_approx(-up * 0.35, Vector3.ONE * 1e-5)


# --- rest ride height: the spawn placer's ground-clearance figure ------------------

func test_rest_ride_height_is_set_by_the_lowest_anchor_when_they_differ() -> void:
	var gd := GroundDriveSpecScript.new()
	gd.wheel_radius = 0.5
	gd.rest_length = 0.3
	gd.wheel_positions = PackedVector3Array([
		Vector3(-0.8, -0.05, -1.3), Vector3(0.8, -0.2, -1.3),
	])
	# The lower anchor (-0.2) reaches the ground first, so it sets the origin height.
	assert_float(gd.rest_ride_height()).is_equal_approx(0.5 + 0.3 + 0.2, 1e-6)


func test_rest_ride_height_takes_the_wheel_that_asks_the_most() -> void:
	var gd := GroundDriveSpecScript.new()
	gd.wheel_radius = 0.44
	gd.wheel_radius_rear = 0.66
	gd.rest_length = 0.1
	gd.wheel_positions = PackedVector3Array([
		Vector3(-0.8, -0.1, -1.3), Vector3(0.8, -0.1, -1.3),
		Vector3(-0.8, 0.1, 1.3), Vector3(0.8, 0.1, 1.3),
	])
	# Front 0.44 + 0.1 + 0.1 = 0.64; rear 0.66 + 0.1 - 0.1 = 0.66: the higher anchor on the bigger
	# tyre sets it, not the lowest anchor.
	assert_float(gd.rest_ride_height()).is_equal_approx(0.66, 1e-6)


func test_rest_ride_height_is_zero_with_no_wheel_positions() -> void:
	var gd := GroundDriveSpecScript.new()
	gd.wheel_positions = PackedVector3Array()
	assert_float(gd.rest_ride_height()).is_equal(0.0)


## BaseVehicle.rest_ride_height() forwards to the spec's ground drive, or 0.0 with none — built
## with no tree, since the method reads only `spec`.
func test_base_vehicle_forwards_rest_ride_height_and_is_zero_with_no_ground_drive() -> void:
	var gd := GroundDriveSpecScript.new()
	gd.wheel_radius = 0.32
	gd.rest_length = 0.25
	gd.wheel_positions = PackedVector3Array([Vector3(0.0, -0.1, -1.0)])
	var wheeled_spec := VehicleSpec.new()
	wheeled_spec.ground_drive = gd
	var wheeled: BaseVehicle = auto_free(BaseVehicle.new())
	wheeled.spec = wheeled_spec
	assert_float(wheeled.rest_ride_height()).is_equal_approx(gd.rest_ride_height(), 1e-6)

	var free_body: BaseVehicle = auto_free(BaseVehicle.new())
	free_body.spec = VehicleSpec.new()  # ground_drive left null, like the boat/drone/train
	assert_float(free_body.rest_ride_height()).is_equal(0.0)


# --- spin compliance: how a differential reaches the spin step ------------------

func test_a_torque_applied_through_the_compliance_is_the_one_inside_the_step() -> void:
	# The semi-implicit step is linear in the applied torque, so a coupling torque applied after it
	# through `spin_compliance` IS the same torque added to drive_t, at any reaction. That is what
	# lets `Differential` couple wheels after they tick without the explicit over-correction.
	for reaction: float in [0.0, -400.0, -3600.0, -20000.0]:
		var inside := _wheel()
		inside.omega = 20.0
		inside._integrate_spin(800.0 - 150.0, reaction, 0.0, TICK, 0.4)
		var outside := _wheel()
		outside.omega = 20.0
		outside._integrate_spin(800.0, reaction, 0.0, TICK, 0.4)
		outside.omega -= 150.0 * outside.spin_compliance
		assert_float(outside.omega) \
				.override_failure_message("reaction %.0f: post-tick torque diverged" % reaction) \
				.is_equal_approx(inside.omega, 1e-9)


func test_a_gripping_wheel_is_stiffer_than_a_free_one() -> void:
	var spec := _spec()
	var free_wheel := _wheel()
	free_wheel._integrate_spin(400.0, 0.0, 0.0, TICK, 0.0)
	assert_float(free_wheel.spin_compliance).is_equal_approx(TICK / spec.wheel_inertia, 1e-12)
	var gripping := _wheel()
	gripping._integrate_spin(400.0, -3600.0, 0.0, TICK, 0.4)
	assert_float(gripping.spin_compliance).is_less(free_wheel.spin_compliance)


func test_a_wheel_steps_on_its_own_axles_radius_and_inertia() -> void:
	# A rear axle at 2r and 4I: `apply_suspension` hands the wheel its axle's figures and the spin
	# step reads them, never the front's.
	var gd := _spec()
	gd.wheel_radius_rear = 2.0 * gd.wheel_radius
	gd.wheel_inertia_rear = 4.0 * gd.wheel_inertia
	var rear := WheelScript.new(Vector3(0.0, 0.0, 1.0), false, true, null, 300.0)
	rear.apply_suspension(gd)
	var r := gd.wheel_radius_rear
	var inertia := gd.wheel_inertia_rear
	rear.omega = 10.0
	rear._integrate_spin(800.0, -400.0, 0.0, TICK, 0.4)
	var k := 400.0 / (inertia * 0.4 / (TICK * r))
	assert_float(rear.omega).is_equal_approx(10.0 + 400.0 / (1.0 + k) / inertia * TICK, 1e-9)
	assert_float(rear.spin_compliance).is_equal_approx(TICK / (inertia * (1.0 + k)), 1e-12)
	var front := WheelScript.new(Vector3(0.0, 0.0, -1.0), false, true, null, 300.0)
	front.apply_suspension(gd)
	assert_float(front.wheel_radius).is_equal(gd.wheel_radius)
	assert_float(front.wheel_inertia).is_equal(gd.wheel_inertia)


# --- the differential passes in WheelDrive ---------------------------------------

## Hand-set spin and compliance on every wheel, as if they had just ticked: FL, FR, RL, RR.
func _set_spin(drive: WheelDrive, omegas: Array, compliances: Array) -> void:
	for i in drive.wheels.size():
		drive.wheels[i].omega = omegas[i]
		drive.wheels[i].spin_compliance = compliances[i]


func _mfwd_spec() -> VehicleSpec:
	var spec := _bench_spec(5500.0)
	spec.ground_drive.front_axle_engageable = true
	spec.ground_drive.rear_diff_lockable = true
	spec.ground_drive.centre_diff_rigid = true
	return spec


const SPREAD_OMEGAS := [10.0, 12.0, 30.0, 20.0]
const SPREAD_COMPLIANCE := [0.004, 0.002, 0.003, 0.0005]


func test_open_differentials_leave_every_wheel_exactly_as_it_ticked() -> void:
	# All open is the open-diff equal split, bit for bit: the passes must not touch a single omega.
	var spec := _bench_spec(1500.0)
	spec.ground_drive.driven_front = true  # AWD, open centre and axles
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, SPREAD_OMEGAS, SPREAD_COMPLIANCE)
	drive._couple_differentials(spec.ground_drive, input, 2000.0)
	for i in drive.wheels.size():
		assert_float(drive.wheels[i].omega).is_equal(SPREAD_OMEGAS[i])
	assert_bool(drive.rear_diff_locked).is_false()
	# All three ran, open: no capacity, nothing moved.
	assert_vector(drive.diff_capacity).is_equal(Vector3.ZERO)
	assert_vector(drive.diff_moved).is_equal(Vector3.ZERO)


func test_engaged_mfwd_ties_the_front_axle_to_the_rear() -> void:
	var spec := _mfwd_spec()
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	input.fwd_drive = true
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, SPREAD_OMEGAS, SPREAD_COMPLIANCE)
	drive._couple_differentials(spec.ground_drive, input, 4000.0)
	var w := drive.wheels
	assert_float((w[0].omega + w[1].omega) * 0.5) \
			.is_equal_approx((w[2].omega + w[3].omega) * 0.5, 1e-9)
	# Both axles stay open inside: the rear pair keeps a spread, only the axle means are tied.
	assert_float(w[2].omega - w[3].omega).is_greater(0.0)
	assert_bool(is_inf(drive.diff_capacity.z)).is_true()
	assert_float(drive.diff_capacity.x).is_equal(0.0)
	assert_float(drive.diff_capacity.y).is_equal(0.0)


func test_disengaged_mfwd_couples_nothing_across_the_axles() -> void:
	var spec := _mfwd_spec()
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, SPREAD_OMEGAS, SPREAD_COMPLIANCE)
	drive._couple_differentials(spec.ground_drive, input, 4000.0)
	for i in drive.wheels.size():
		assert_float(drive.wheels[i].omega).is_equal(SPREAD_OMEGAS[i])
	# No centre and no front diff ran: only the driven rear's, open.
	assert_bool(is_nan(drive.diff_capacity.x) and is_nan(drive.diff_capacity.z)).is_true()
	assert_float(drive.diff_capacity.y).is_equal(0.0)


func test_the_shaft_frame_gears_spin_and_holds_by_n_and_compliance_by_n_squared() -> void:
	# [spin, compliance, brake_spin, abs_floor, tcs_spin, tcs_ceiling, roll_spin], scaled in place.
	var outputs: Array[PackedFloat64Array] = []
	for k in 7:
		outputs.append(PackedFloat64Array([2.0, 3.0]))
	WheelDrive.shaft_frame(outputs, PackedFloat64Array([1.0, 0.5]))
	for k in 7:
		assert_float(outputs[k][0]).is_equal(2.0)
		assert_float(outputs[k][1]).is_equal(3.0 * (0.25 if k == 1 else 0.5))


func test_a_rigid_centre_lands_axles_of_two_radii_on_one_road_speed() -> void:
	# Fronts at r, rears at 2r: the shaft is quoted at the driven rears, so a front turns n = 0.5 of
	# it (`WheelDrive.shaft_frame`). The rigid centre lands both axles on one road speed, the 2r
	# wheels at half the fronts' spin, and the slipping clutch reaches the road as its shaft torque
	# over the drive radius, whatever the centre moved between the axles.
	var spec := _crank_spec()
	spec.clutch_reserve = 0.1
	var gd := spec.ground_drive
	gd.wheel_radius = 0.36
	gd.wheel_radius_rear = 0.72
	gd.front_axle_engageable = true
	gd.centre_diff_rigid = true
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	input.fwd_drive = true
	drive.drive_omega(gd, input)
	var dt := _crank_in_d1(spec, Drivetrain.CouplingState.LOCKED, 40.0, 0.0, 1.0)
	# Fronts rolling at 3.6 m/s, rears at 2.88 m/s.
	_set_spin(drive, [10.0, 10.0, 4.0, 4.0], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	drive._couple_differentials(gd, input, 0.0, PackedInt32Array(), 0.0, dt)
	var w := drive.wheels
	assert_float((w[2].omega + w[3].omega) * 0.5) \
			.is_equal_approx((w[0].omega + w[1].omega) * 0.5 * 0.5, 1e-9)
	var road_force := 0.0
	for each in w:
		road_force += each.coupled_torque / each.wheel_radius
	var carried := Drivetrain.clutch_rating(spec) * Drivetrain.ratio_for_byte(spec, 1) \
			* spec.efficiency
	assert_float(road_force).is_equal_approx(carried / gd.drive_radius(), 1e-6)


func test_the_diff_lock_puts_the_rear_pair_on_one_shaft() -> void:
	var spec := _mfwd_spec()
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	input.diff_lock = true
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, SPREAD_OMEGAS, SPREAD_COMPLIANCE)
	drive._couple_differentials(spec.ground_drive, input, 4000.0)
	var w := drive.wheels
	assert_float(w[2].omega).is_equal_approx(w[3].omega, 1e-9)
	# The stiff (gripping) RR moves less than the soft RL: the compliance-weighted mean.
	assert_float(w[2].omega).is_equal_approx((0.0005 * 30.0 + 0.003 * 20.0) / 0.0035, 1e-9)
	assert_bool(drive.rear_diff_locked).is_true()
	assert_bool(is_inf(drive.diff_capacity.y)).is_true()
	assert_float(drive.diff_moved.y).is_greater(0.0)  # from the faster RL to RR
	# Undriven front, untouched.
	assert_float(w[0].omega).is_equal(10.0)


func test_a_limited_slip_axle_moves_no_more_than_its_capacity() -> void:
	var spec := _bench_spec(1500.0)
	spec.ground_drive.diff_bias_rear = 2.5
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	# A wide spread on stiff wheels asks far more torque than a 2.5 bias carries at 1000 N·m in.
	_set_spin(drive, [0.0, 0.0, 60.0, 5.0], [0.001, 0.001, 0.0001, 0.0001])
	drive._couple_differentials(spec.ground_drive, input, 1000.0)
	var moved := (60.0 - drive.wheels[2].omega) / 0.0001
	assert_float(moved).is_equal_approx(Differential.bias_capacity(1000.0, 2.5), 1e-6)
	assert_float((drive.wheels[3].omega - 5.0) / 0.0001).is_equal_approx(moved, 1e-6)
	# The readouts are a Vector3's, float32.
	assert_float(drive.diff_moved.y).is_equal_approx(moved, 1e-4)
	assert_float(drive.diff_capacity.y).is_equal_approx(Differential.bias_capacity(1000.0, 2.5), 1e-4)


func test_the_lab_axle_switch_keeps_opens_or_locks_the_driven_axle() -> void:
	# FWD on a 2.5 Torsen front (`hatchback-sports`' layout), the rear undriven. A wide spread on
	# stiff wheels asks far more torque than the Torsen carries at 1000 N·m in.
	var spec := _bench_spec(1500.0)
	var gd := spec.ground_drive
	gd.driven_front = true
	gd.driven_rear = false
	gd.diff_bias_front = 2.5
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(gd, input)
	var omegas := [60.0, 5.0, 30.0, 20.0]
	var compliance := [0.0001, 0.0004, 0.001, 0.001]
	assert_bool(drive.lab_axle_diff_fitted(gd)).is_true()
	# STOCK: the spec's Torsen, at its capacity.
	_set_spin(drive, omegas, compliance)
	drive._couple_differentials(gd, input, 1000.0)
	assert_float((60.0 - drive.wheels[0].omega) / 0.0001) \
			.is_equal_approx(Differential.bias_capacity(1000.0, 2.5), 1e-6)
	# OPEN: nothing moves, bit for bit.
	input.axle_diff = VehicleInput.AxleDiff.OPEN
	_set_spin(drive, omegas, compliance)
	drive._couple_differentials(gd, input, 1000.0)
	for i in drive.wheels.size():
		assert_float(drive.wheels[i].omega).is_equal(omegas[i])
	# LOCKED: one shaft, on the compliance-weighted mean; the undriven rear untouched.
	input.axle_diff = VehicleInput.AxleDiff.LOCKED
	_set_spin(drive, omegas, compliance)
	drive._couple_differentials(gd, input, 1000.0)
	var w := drive.wheels
	assert_float(w[0].omega).is_equal_approx(w[1].omega, 1e-9)
	assert_float(w[0].omega).is_equal_approx((0.0004 * 60.0 + 0.0001 * 5.0) / 0.0005, 1e-9)
	assert_bool(drive.front_diff_locked).is_true()
	assert_bool(drive.rear_diff_locked).is_false()
	assert_float(w[2].omega).is_equal(30.0)
	assert_float(w[3].omega).is_equal(20.0)


func test_the_lab_lock_locks_a_driven_rear_and_never_a_tractor() -> void:
	var spec := _bench_spec(1500.0)  # RWD, open
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	input.axle_diff = VehicleInput.AxleDiff.LOCKED
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, SPREAD_OMEGAS, SPREAD_COMPLIANCE)
	drive._couple_differentials(spec.ground_drive, input, 4000.0)
	assert_float(drive.wheels[2].omega).is_equal_approx(drive.wheels[3].omega, 1e-9)
	assert_bool(drive.rear_diff_locked).is_true()
	assert_bool(drive.front_diff_locked).is_false()
	# A body with its own DIFF LOCK key runs stock: the switch neither locks nor opens it.
	var tractor := _mfwd_spec()
	var t_drive := _drive_for(tractor)
	assert_bool(t_drive.lab_axle_diff_fitted(tractor.ground_drive)).is_false()
	assert_int(WheelDrive.axle_diff_mode(tractor.ground_drive, input)) \
			.is_equal(VehicleInput.AxleDiff.STOCK)
	t_drive.drive_omega(tractor.ground_drive, input)
	_set_spin(t_drive, SPREAD_OMEGAS, SPREAD_COMPLIANCE)
	t_drive._couple_differentials(tractor.ground_drive, input, 4000.0)
	for i in t_drive.wheels.size():
		assert_float(t_drive.wheels[i].omega).is_equal(SPREAD_OMEGAS[i])
	assert_bool(t_drive.rear_diff_locked).is_false()


## Each wheel's latched traction-control hold, as if it had just ticked (FL, FR, RL, RR): the drive
## share it may take back and the spin it holds at.
func _set_tcs(drive: WheelDrive, shares: Array, ceilings: Array) -> void:
	for i in drive.wheels.size():
		drive.wheels[i].tcs_spin = shares[i]
		drive.wheels[i].tcs_ceiling = ceilings[i]


func test_a_tc_held_wheel_stays_at_its_ceiling_through_a_limited_slip_axle() -> void:
	# RL spins past its ceiling (32 against 30, 4 rad/s of drive share), RR grips. The 2.5 LSD
	# carries its capacity into RR, and RL stays held at its ceiling, never pulled under it.
	var spec := _bench_spec(1500.0)
	spec.ground_drive.diff_bias_rear = 2.5
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	var cap := Differential.bias_capacity(1000.0, 2.5)
	_set_spin(drive, [0.0, 0.0, 32.0, 28.0], [0.001, 0.001, 0.002, 0.0002])
	_set_tcs(drive, [0.0, 0.0, 4.0, 4.0], [0.0, 0.0, 30.0, 30.0])
	drive._couple_differentials(spec.ground_drive, input, 1000.0)
	var w := drive.wheels
	assert_float(w[2].omega).is_equal_approx(30.0, 1e-9)
	assert_bool(w[2].tcs_active).is_true()
	assert_float(w[3].omega).is_equal_approx(28.0 + cap * 0.0002, 1e-9)
	assert_bool(w[3].tcs_active).is_false()
	# Both spinning, RL on the outside of a turn (ceiling 34): the LSD may not lift the slower RR
	# past its own ceiling. Between the two held wheels it carries its capacity and holds both.
	_set_spin(drive, [0.0, 0.0, 36.0, 31.0], [0.001, 0.001, 0.002, 0.002])
	_set_tcs(drive, [0.0, 0.0, 4.0, 4.0], [0.0, 0.0, 34.0, 30.0])
	drive._couple_differentials(spec.ground_drive, input, 1000.0)
	assert_float(w[2].omega).is_equal_approx(34.0, 1e-9)
	assert_float(w[3].omega).is_equal_approx(30.0, 1e-9)
	assert_bool(w[3].tcs_active).is_true()


## Each wheel's latched brake, as if it had just ticked (FL, FR, RL, RR): the spin it can take off.
func _set_brakes(drive: WheelDrive, brake_spins: Array) -> void:
	for i in drive.wheels.size():
		drive.wheels[i].brake_spin = brake_spins[i]
		drive.wheels[i].abs_floor = 0.0


func test_an_awd_body_holds_on_its_brake_total_through_the_centre() -> void:
	# The rears' own brakes cannot stop their drive (1.0 rad/s of spin against 0.8), the fronts'
	# have spare: the Torsen centre carries the rears' 2 x 200 N·m forward, under its 1000 N·m at
	# 4000 N·m in, and every wheel is held.
	var spec := _bench_spec(1600.0)
	spec.ground_drive.driven_front = true
	spec.ground_drive.centre_diff_bias = 3.0
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, [0.5, 0.5, 1.0, 1.0], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [3.0, 3.0, 0.8, 0.8])
	drive._couple_differentials(spec.ground_drive, input, 4000.0)
	for w in drive.wheels:
		assert_float(w.omega).is_equal_approx(0.0, 1e-12)
	# The fronts hold with spare; the rears' brakes sit at their limit, the centre carrying only
	# what holding them takes.
	assert_bool(drive.wheels[0]._spin_held).is_true()
	assert_bool(drive.wheels[1]._spin_held).is_true()
	# The torque each wheel's brake now holds besides its own drive: what the patch hold reads.
	assert_float(drive.wheels[2].coupled_torque).is_equal_approx(-200.0, 1e-6)
	assert_float(drive.wheels[0].coupled_torque).is_equal_approx(200.0, 1e-6)
	# An open centre carries nothing: the rears turn against their brakes.
	spec.ground_drive.centre_diff_bias = 1.0
	_set_spin(drive, [0.5, 0.5, 1.0, 1.0], [0.001, 0.001, 0.001, 0.001])
	drive._couple_differentials(spec.ground_drive, input, 4000.0)
	assert_float(drive.wheels[2].omega).is_equal_approx(0.2, 1e-9)
	assert_bool(drive.wheels[2]._spin_held).is_false()
	assert_float(drive.wheels[0].omega).is_equal(0.0)


func test_the_mfwd_shaft_brakes_the_fronts_on_the_rear_brakes() -> void:
	# The tractor's pedal: rear-only brakes, the fronts tied on by the rigid shaft. The fronts'
	# drive goes through the shaft into the rears' spare brake and the whole body holds.
	var spec := _mfwd_spec()
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	input.fwd_drive = true
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, [0.6, 0.6, 0.6, 0.6], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 2.0, 2.0])
	drive._couple_differentials(spec.ground_drive, input, 4000.0)
	var w := drive.wheels
	assert_float(w[2].omega).is_equal(0.0)
	assert_float(w[3].omega).is_equal(0.0)
	assert_bool(w[2]._spin_held).is_true()
	assert_float(w[0].omega + w[1].omega).is_equal_approx(0.0, 1e-9)
	# The brakes under the drive in total (2 x 0.5 against 4 x 0.6): the shaft turns, the rears'
	# brakes slipping, the axle means still tied.
	_set_spin(drive, [0.6, 0.6, 0.6, 0.6], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 0.5, 0.5])
	drive._couple_differentials(spec.ground_drive, input, 4000.0)
	assert_float(w[2].omega).is_equal_approx(0.35, 1e-9)
	assert_float((w[0].omega + w[1].omega) * 0.5).is_equal_approx(0.35, 1e-9)
	assert_bool(w[2]._spin_held).is_false()


## The pawl in, as `WheelDrive.tick` sets it: each driven wheel takes `rating`, and the pass locks
## them all to the case at `rating` times their count.
func _couple_in_park(drive: WheelDrive, gd: GroundDriveSpec, input: VehicleInput,
		rating: float) -> void:
	var locked := PackedInt32Array()
	for i in drive.wheels.size():
		drive.wheels[i].lock_torque = rating if drive.wheels[i].driven else 0.0
		if drive.wheels[i].driven:
			locked.append(i)
	drive._couple_differentials(gd, input, 0.0, locked, rating * locked.size())


func test_the_pawl_locks_the_driveline_and_holds_every_driven_wheel() -> void:
	# A parked RWD body rolling back a touch on its open rear axle: the pawl stops both rears and
	# they hold, its torque kept out of what the brake-and-lock hold is measured against.
	var spec := _bench_spec(1500.0)
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, [-0.3, -0.3, -0.2, -0.2], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	_couple_in_park(drive, spec.ground_drive, input, 3000.0)
	var w := drive.wheels
	for i in [2, 3]:
		assert_float(w[i].omega).is_equal(0.0)
		assert_bool(w[i]._spin_held).is_true()
		assert_float(w[i].coupled_torque).is_equal_approx(0.0, 1e-9)
	# The undriven fronts roll on, unheld.
	assert_float(w[0].omega).is_equal(-0.3)
	assert_bool(w[0]._spin_held).is_false()


func test_an_open_axle_counter_rotates_under_the_pawl() -> void:
	# One rear on ice spun back hard, its partner gripping: the pawl stops their mean, never each
	# wheel, so they turn against each other and neither holds, as a real one in P lets go.
	var spec := _bench_spec(1500.0)
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, [0.0, 0.0, -4.0, 0.0], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	_couple_in_park(drive, spec.ground_drive, input, 3000.0)
	var w := drive.wheels
	assert_float(w[2].omega + w[3].omega).is_equal_approx(0.0, 1e-9)
	assert_float(w[2].omega).is_equal_approx(-2.0, 1e-9)
	assert_bool(w[2]._spin_held).is_false()
	assert_bool(w[3]._spin_held).is_false()
	# The diff lock makes the pair one shaft: the pawl holds them both.
	spec.ground_drive.rear_diff_lockable = true
	input.diff_lock = true
	_set_spin(drive, [0.0, 0.0, -4.0, 0.0], [0.001, 0.001, 0.001, 0.001])
	_couple_in_park(drive, spec.ground_drive, input, 3000.0)
	assert_bool(w[2]._spin_held).is_true()
	assert_bool(w[3]._spin_held).is_true()


func test_an_awd_body_rolling_back_holds_on_the_pawl() -> void:
	# `suv` in P after a roll-back (sessions/2026-11-26-pawl-rollback-diagnose.md): every wheel
	# pulled near rolling speed, the fronts twice the rears' compliance. The lock alone would leave
	# the axles counter-rotating; solved over the Torsen centre, it lands the driven mean on the case
	# and the driveline holds.
	var spec := _bench_spec(1600.0)
	spec.ground_drive.driven_front = true
	spec.ground_drive.centre_diff_bias = 3.0
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, [-0.29116, -0.29116, -0.30232, -0.30232],
			[0.001078, 0.001078, 0.000543, 0.000543])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	_couple_in_park(drive, spec.ground_drive, input, 3000.0)
	for w in drive.wheels:
		assert_float(w.omega).is_equal(0.0)
		assert_bool(w._spin_held).is_true()


func test_a_pawl_under_its_load_holds_nothing() -> void:
	# A rating far under what stopping the shaft takes: the lock slips, no wheel is held.
	var spec := _bench_spec(1500.0)
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	_set_spin(drive, [0.0, 0.0, -2.0, -2.0], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	_couple_in_park(drive, spec.ground_drive, input, 100.0)
	# 2 x 100 N·m through the shaft, 100 each: 0.1 rad/s back off each rear.
	assert_float(drive.wheels[2].omega).is_equal_approx(-1.9, 1e-9)
	assert_bool(drive.wheels[2]._spin_held).is_false()


# --- the crank, solved first in the WheelDrive pass ------------------------------------

## A rear-driven bench body whose engine drives its wheels: a car's crank (0.2 kg·m²) behind a
## 1.5x-peak clutch, on VehicleSpec's default curve and gearing.
func _crank_spec() -> VehicleSpec:
	var spec := _bench_spec(1500.0)
	spec.engine_inertia = 0.2
	spec.coupling = VehicleSpec.Coupling.CLUTCH
	return spec


## A Drivetrain on `spec` in D1, its crank at `crank_axle` rad/s through the gear, its coupling in
## `state`, and this tick's `process` already run against the driven wheels' `wheel_mean`.
func _crank_in_d1(spec: VehicleSpec, state: Drivetrain.CouplingState, crank_axle: float,
		wheel_mean: float, throttle: float) -> Drivetrain:
	var dt := Drivetrain.new(spec)
	dt.gear_byte = 1
	dt.coupling_state = state
	dt.rpm = crank_axle * Drivetrain.ratio_for_byte(spec, 1) * Drivetrain.RADS_TO_RPM
	dt.process(TICK, throttle, wheel_mean, wheel_mean * spec.ground_drive.wheel_radius, 1, false)
	return dt


func test_a_locked_crank_lands_on_the_compliance_weighted_mean_with_its_wheels() -> void:
	# Crank 20 rad/s through gear 1, the open rear pair 18 each: one rigid shaft, the crank's
	# reflected compliance against the pair's mean (`delta / (J G^2 eta)` driving).
	var spec := _crank_spec()
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	var dt := _crank_in_d1(spec, Drivetrain.CouplingState.LOCKED, 20.0, 18.0, 0.0)
	_set_spin(drive, [0.0, 0.0, 18.0, 18.0], [0.001, 0.001, 0.002, 0.002])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	drive._couple_differentials(spec.ground_drive, input, 0.0, PackedInt32Array(), 0.0, dt)
	var g := Drivetrain.ratio_for_byte(spec, 1)
	var c_crank := TICK / (spec.engine_inertia * g * g * spec.efficiency)
	var c_pair := (0.002 + 0.002) / 4.0
	var mean := (20.0 / c_crank + 18.0 / c_pair) / (1.0 / c_crank + 1.0 / c_pair)
	var w := drive.wheels
	assert_float(w[2].omega).is_equal_approx(mean, 1e-6)
	assert_float(w[3].omega).is_equal_approx(mean, 1e-6)
	assert_float(dt.rpm / Drivetrain.RADS_TO_RPM / g).is_equal_approx(mean, 1e-6)
	# Undriven fronts, untouched.
	assert_float(w[0].omega).is_equal(0.0)


## The driven wheels' mean spin in the shaft frame: what a locked crank turns with.
func _shaft_mean(drive: WheelDrive) -> float:
	var sum := 0.0
	var n := 0
	for i in drive.wheels.size():
		if drive.wheels[i].driven:
			sum += drive._ratio[i] * drive.wheels[i].omega
			n += 1
	return sum / n


func test_a_locked_crank_above_a_rigid_coupling_turns_with_its_wheels() -> void:
	# A light free wheel beside a loaded one (compliance 20:1), under the rigid MFWD centre and under
	# the rear lock: the coupling settles them on its compliance-weighted mean, and the locked crank
	# lands there with them, never on their arithmetic mean before it.
	for mfwd: bool in [true, false]:
		var spec := _crank_spec()
		var gd := spec.ground_drive
		gd.front_axle_engageable = true
		gd.centre_diff_rigid = true
		gd.rear_diff_lockable = true
		var drive := _drive_for(spec)
		var input := VehicleInput.new()
		input.fwd_drive = mfwd
		input.diff_lock = not mfwd
		drive.drive_omega(gd, input)
		var dt := _crank_in_d1(spec, Drivetrain.CouplingState.LOCKED, 20.0, 18.0, 1.0)
		var soft := 0.02
		var stiff := 0.001
		_set_spin(drive, [18.0, 18.0, 18.0, 18.0], [soft, soft, stiff, soft if not mfwd else stiff])
		_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
		drive._couple_differentials(gd, input, 0.0, PackedInt32Array(), 0.0, dt)
		var g := Drivetrain.ratio_for_byte(spec, 1)
		assert_int(dt.coupling_state).is_equal(Drivetrain.CouplingState.LOCKED)
		assert_float(dt.rpm / Drivetrain.RADS_TO_RPM / g).is_equal_approx(_shaft_mean(drive), 1e-6)


func test_a_locked_crank_above_a_lab_locked_front_turns_with_its_wheels() -> void:
	# FWD (`sedan`'s layout), the LAB's lock on the front pair, a light free wheel beside a loaded
	# one: the crank is solved nested, as above the rear lock.
	var spec := _crank_spec()
	var gd := spec.ground_drive
	gd.driven_front = true
	gd.driven_rear = false
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	input.axle_diff = VehicleInput.AxleDiff.LOCKED
	drive.drive_omega(gd, input)
	var dt := _crank_in_d1(spec, Drivetrain.CouplingState.LOCKED, 20.0, 18.0, 1.0)
	_set_spin(drive, [18.0, 18.0, 18.0, 18.0], [0.02, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	drive._couple_differentials(gd, input, 0.0, PackedInt32Array(), 0.0, dt)
	var g := Drivetrain.ratio_for_byte(spec, 1)
	assert_int(dt.coupling_state).is_equal(Drivetrain.CouplingState.LOCKED)
	assert_float(dt.rpm / Drivetrain.RADS_TO_RPM / g).is_equal_approx(_shaft_mean(drive), 1e-6)


func test_the_falling_root_is_exact_on_a_line_and_finds_a_kinked_one() -> void:
	var line := func(t: float) -> float: return 3.0 - 0.002 * t
	assert_float(Differential.falling_root(line, 5000.0)).is_equal_approx(1500.0, 1e-9)
	# Past the bound the coupling carries its capacity, either way round.
	assert_float(Differential.falling_root(line, 1000.0)).is_equal(1000.0)
	var below := func(t: float) -> float: return -3.0 - 0.002 * t
	assert_float(Differential.falling_root(below, 1000.0)).is_equal(-1000.0)
	# A flat stretch (a held wheel) between two slopes.
	var kinked := func(t: float) -> float:
		return 2.0 - 0.01 * minf(t, 100.0) - 0.0005 * maxf(t - 400.0, 0.0)
	assert_float(kinked.call(Differential.falling_root(kinked, 1e5))).is_equal_approx(0.0, 1e-9)
	assert_float(Differential.falling_root(func(_t: float) -> float: return 0.0, 10.0)).is_equal(0.0)


func test_a_slipping_coupling_carries_only_its_capacity() -> void:
	# A weak coupling (0.1x peak) locked onto a wide spread: it carries its rating through the
	# ratio and the driveline loss, split over the open pair, and no more.
	var spec := _crank_spec()
	spec.clutch_reserve = 0.1
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	var dt := _crank_in_d1(spec, Drivetrain.CouplingState.LOCKED, 40.0, 0.0, 1.0)
	_set_spin(drive, [0.0, 0.0, 0.0, 0.0], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	drive._couple_differentials(spec.ground_drive, input, 0.0, PackedInt32Array(), 0.0, dt)
	var g := Drivetrain.ratio_for_byte(spec, 1)
	var carried := Drivetrain.clutch_rating(spec) * g * spec.efficiency
	assert_float(drive.wheels[2].coupled_torque + drive.wheels[3].coupled_torque) \
			.is_equal_approx(carried, 1e-6)
	assert_float(drive.wheels[2].omega).is_equal_approx(carried / 2.0 * 0.001, 1e-9)


func test_a_lifted_driven_pair_spins_up_with_the_crank_through_the_ratio_squared() -> void:
	# Floored, locked, both driven wheels off the ground (no tyre: compliance delta / I_w): one tick
	# moves them `G eta T / (n I_w + eta J G^2)` per second, where the wheels' own inertia alone made
	# it `G eta T / (n I_w)`. The crank is what keeps a low gear from flashing a tyre.
	for j: float in [0.2, Drivetrain.MIN_ENGINE_INERTIA]:
		var spec := _crank_spec()
		spec.engine_inertia = j
		var gd := spec.ground_drive
		var drive := _drive_for(spec)
		var input := VehicleInput.new()
		drive.drive_omega(gd, input)
		var w0 := 30.0
		var g := Drivetrain.ratio_for_byte(spec, 1)
		var dt := _crank_in_d1(spec, Drivetrain.CouplingState.LOCKED, w0, w0, 1.0)
		var c_free := TICK / gd.wheel_inertia
		_set_spin(drive, [0.0, 0.0, w0, w0], [c_free, c_free, c_free, c_free])
		_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
		drive._couple_differentials(gd, input, 0.0, PackedInt32Array(), 0.0, dt)
		var torque := Drivetrain.engine_torque(spec, w0 * g * Drivetrain.RADS_TO_RPM)
		var expected := g * spec.efficiency * torque \
				/ (2.0 * gd.wheel_inertia + spec.efficiency * j * g * g)
		assert_float((drive.wheels[2].omega - w0) / TICK).is_equal_approx(expected, 1e-6 * expected)
		if j < 0.01:
			# J -> 0 is the wheels' own inertia alone.
			var bare := g * spec.efficiency * torque / (2.0 * gd.wheel_inertia)
			assert_float((drive.wheels[2].omega - w0) / TICK).is_equal_approx(bare, 0.02 * bare)


func test_in_park_the_pawl_holds_and_the_crank_revs_free() -> void:
	var spec := _crank_spec()
	spec.ground_drive.park_pawl_torque = 3000.0
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	var dt := Drivetrain.new(spec)
	var idle_rpm := dt.rpm
	dt.process(TICK, 1.0, 0.0, 0.0, Drivetrain.GEAR_P, false)
	_set_spin(drive, [-0.3, -0.3, -0.2, -0.2], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	var locked := PackedInt32Array([2, 3])
	for i in locked:
		drive.wheels[i].lock_torque = 3000.0
	drive._couple_differentials(spec.ground_drive, input, 0.0, locked, 6000.0, dt)
	for i in locked:
		assert_float(drive.wheels[i].omega).is_equal(0.0)
		assert_bool(drive.wheels[i]._spin_held).is_true()
	# The pedal revs the crank, which drives nothing in P.
	assert_float(dt.rpm).is_greater(idle_rpm)


func test_a_converter_settles_its_crank_and_wheels_on_its_law() -> void:
	# Floored behind a converter, crank at 20 rad/s through gear 1 against a resting open pair: the
	# impeller torque is the law at the two sides' END speeds, and the pair takes it through the
	# ratio and the driveline loss, half each.
	var spec := _crank_spec()
	spec.coupling = VehicleSpec.Coupling.CONVERTER
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	var dt := _crank_in_d1(spec, Drivetrain.CouplingState.SLIPPING, 20.0, 0.0, 1.0)
	assert_bool(dt.converting).is_true()
	_set_spin(drive, [0.0, 0.0, 0.0, 0.0], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	drive._couple_differentials(spec.ground_drive, input, 0.0, PackedInt32Array(), 0.0, dt)
	var g := Drivetrain.ratio_for_byte(spec, 1)
	var w := drive.wheels
	var axle := w[2].coupled_torque + w[3].coupled_torque
	assert_float(axle).is_equal_approx(dt.coupling_torque * g * spec.efficiency, 1e-6)
	assert_float(w[2].omega).is_equal_approx(axle / 2.0 * 0.001, 1e-9)
	var turbine := (w[2].omega + w[3].omega) / 2.0 * g
	var coef := TorqueConverter.capacity_coefficient(spec)
	assert_float(dt.coupling_torque).is_equal_approx(TorqueConverter.impeller_torque(coef,
			dt.rpm / Drivetrain.RADS_TO_RPM, turbine, TorqueConverter.idle_band(spec)), 1e-3)
	assert_float(dt.coupling_torque).is_greater(0.0)


func test_a_tc_held_wheel_behind_a_converter_stays_at_its_ceiling() -> void:
	# The same launch with RL's traction control holding it at 0.5 rad/s: it settles there, and the
	# converter's law reads the held wheel, so the crank is loaded by what the pair turns at.
	var spec := _crank_spec()
	spec.coupling = VehicleSpec.Coupling.CONVERTER
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	var dt := _crank_in_d1(spec, Drivetrain.CouplingState.SLIPPING, 20.0, 0.0, 1.0)
	_set_spin(drive, [0.0, 0.0, 0.0, 0.0], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [0.0, 0.0, 0.0, 0.0])
	_set_tcs(drive, [0.0, 0.0, 4.0, 0.0], [0.0, 0.0, 0.5, 0.0])
	drive._couple_differentials(spec.ground_drive, input, 0.0, PackedInt32Array(), 0.0, dt)
	var w := drive.wheels
	assert_float(w[2].omega).is_equal_approx(0.5, 1e-9)
	assert_bool(w[2].tcs_active).is_true()
	assert_float(w[3].omega).is_greater(0.5)
	var g := Drivetrain.ratio_for_byte(spec, 1)
	var turbine := (w[2].omega + w[3].omega) / 2.0 * g
	var coef := TorqueConverter.capacity_coefficient(spec)
	assert_float(dt.coupling_torque).is_equal_approx(TorqueConverter.impeller_torque(coef,
			dt.rpm / Drivetrain.RADS_TO_RPM, turbine, TorqueConverter.idle_band(spec)), 1e-3)


## The axle torque a converter in D1 passes `drive`'s braked, stopped wheels this tick, its crank at
## `crank_axle` rad/s through the gear with `throttle`: what the hill hold weighs next tick.
func _held_converter_drive(spec: VehicleSpec, drive: WheelDrive, input: VehicleInput,
		crank_axle: float, throttle: float) -> Drivetrain:
	var dt := _crank_in_d1(spec, Drivetrain.CouplingState.SLIPPING, crank_axle, 0.0, throttle)
	_set_spin(drive, [0.0, 0.0, 0.0, 0.0], [0.001, 0.001, 0.001, 0.001])
	_set_brakes(drive, [10.0, 10.0, 10.0, 10.0])
	drive._couple_differentials(spec.ground_drive, input, 0.0, PackedInt32Array(), 0.0, dt)
	return dt


func test_hill_start_assist_holds_until_the_converter_carries_the_grade() -> void:
	# Released on a grade its idle creep cannot hold but its floored drive can: the held application
	# stays on (`foot_pedal`, what a trailer is sent too) while the converter creeps, and lets go the
	# tick after the floored drive passes the grade's pull.
	var spec := _crank_spec()
	spec.coupling = VehicleSpec.Coupling.CONVERTER
	var gd := spec.ground_drive
	gd.hill_hold = HillHold.Kind.ASSIST
	gd.hill_hold_s = 1.0
	var drive := _drive_for(spec)
	var body: RigidBody3D = auto_free(RigidBody3D.new())
	add_child(body)
	var input := VehicleInput.new()
	drive.drive_omega(gd, input)
	var g := Drivetrain.ratio_for_byte(spec, 1)
	var idle_axle := spec.idle_rpm / Drivetrain.RADS_TO_RPM / g
	_held_converter_drive(spec, drive, input, idle_axle, 0.0)
	var creep := drive._drive_torque
	var floored_dt := _held_converter_drive(spec, drive, input, 20.0, 1.0)
	var floored := drive._drive_torque
	assert_float(creep).is_greater(0.0)
	assert_float(floored).is_greater(2.0 * creep)
	# The grade whose pull sits halfway between: the ground rises toward the body's forward (-Z).
	var gravity := body.get_gravity().length()
	var sin_a := (creep + floored) * 0.5 / (gravity * spec.mass * gd.wheel_radius)
	var normal := Vector3(0.0, sqrt(1.0 - sin_a * sin_a), sin_a)
	for w in drive.wheels:
		w.in_contact = true
		w.contact_normal = normal
	var creep_dt := _held_converter_drive(spec, drive, input, idle_axle, 0.0)
	input.brake = 0.6
	drive.hold_step(body, gd, input, creep_dt, 0.0, TICK)
	# The driver still supplies the entire pedal application.
	assert_bool(drive.hill_holding).is_false()
	input.brake = 0.0
	drive.hold_step(body, gd, input, creep_dt, 0.0, TICK)
	assert_bool(drive.hill_holding).is_true()
	assert_float(drive.foot_pedal(input)).is_equal_approx(0.6, 1e-6)
	# Floored: the converter's drive passes the pull, and the next tick's hold lets go.
	input.throttle = 1.0
	_held_converter_drive(spec, drive, input, 20.0, 1.0)
	drive.hold_step(body, gd, input, floored_dt, 0.0, TICK)
	assert_bool(drive.hill_holding).is_false()
	assert_float(drive.foot_pedal(input)).is_equal(0.0)


func test_the_wheels_report_abs_and_overrun_slip_to_the_controller() -> void:
	var spec := _crank_spec()
	spec.ground_drive.tcs_equipped = true
	var drive := _drive_for(spec)
	var input := VehicleInput.new()
	drive.drive_omega(spec.ground_drive, input)
	var dt := Drivetrain.new(spec)
	dt.gear_byte = 1
	drive.wheels[2].abs_active = true
	drive._report_to_controller(spec.ground_drive, input, dt)
	assert_bool(dt.abs_release).is_true()
	drive.wheels[2].abs_active = false
	# Engine braking dragging the driven pair past the floor: drag-torque control, while TC is on.
	dt.overrun = true
	drive.wheels[2].long_slip = -0.3
	drive.wheels[3].long_slip = -0.3
	drive._report_to_controller(spec.ground_drive, input, dt)
	assert_bool(dt.abs_release).is_false()
	assert_bool(dt.drag_control).is_true()
	input.tcs_off = true
	drive._report_to_controller(spec.ground_drive, input, dt)
	assert_bool(dt.drag_control).is_false()


# --- the fitted tyre: a class factor on the budget ----------------------------------------

## A ground patch painting one surface everywhere, duck-typed as a terrain (`RayWheel.terrain_at`).
class PaintedPatch extends Node:
	var surface := Surface.ASPHALT
	var drag := 0.0

	func contains_xz(_p: Vector3) -> bool:
		return true

	func height_at(_p: Vector3) -> float:
		return 0.0

	func grip_at(_p: Vector3, response: PackedFloat32Array) -> float:
		return Surface.grip_in(response, surface)

	func drag_at(_p: Vector3) -> float:
		return drag


## A `PaintedPatch` of mud: its grip and its drag.
func _mud() -> Array[Node]:
	var patch: PaintedPatch = auto_free(PaintedPatch.new())
	patch.surface = Surface.MUD
	patch.drag = Surface.drag(Surface.MUD)
	return [patch]


## One wheel fitted with `fitted` on a `stock` spec (null, null: no class), on flat ground under a
## frozen body, spun far past its grip peak so the force sits on the curve's tail whatever the
## budget, and ticked once.
func _spun_wheel(fitted: TyreClass, stock: TyreClass, terrains: Array[Node],
		lift := 0.0) -> WheelScript:
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	_box(root, Vector3(4.0, 1.0, 4.0), Vector3(0.0, -0.5, 0.0))
	var body := RigidBody3D.new()
	body.freeze = true
	body.collision_layer = 0
	root.add_child(body)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var gd: GroundDriveSpecScript = GroundDriveSpecScript.new()
	gd.wheel_radius = 0.36
	gd.wheel_inertia = 1.0
	gd.tyre_half_width = 0.1
	gd.rest_length = 0.3
	var w := WheelScript.new(Vector3(0.0, 0.6 + lift, 0.0), false, true, null, 300.0)
	w.apply_suspension(gd)
	w.apply_tyre(fitted, stock)
	w.omega = 100.0
	w.tick(body, gd, root.get_world_3d().direct_space_state, 0.0, 0.0, TICK, terrains)
	return w


func test_a_side_slide_shows_in_slip_size_and_not_in_slip() -> void:
	# A front axle washing wide: rolling, no spin, the contact sliding sideways. The contract's
	# 'slip' (`slip_size`) must see it; the longitudinal `slip` must not.
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	_box(root, Vector3(4.0, 1.0, 4.0), Vector3(0.0, -0.5, 0.0))
	var body := RigidBody3D.new()
	body.freeze = true
	body.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	body.collision_layer = 0
	root.add_child(body)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var gd: GroundDriveSpecScript = GroundDriveSpecScript.new()
	gd.wheel_radius = 0.36
	gd.wheel_inertia = 1.0
	gd.tyre_half_width = 0.1
	gd.rest_length = 0.3
	var w := WheelScript.new(Vector3(0.0, 0.6, 0.0), false, true, null, 300.0)
	w.apply_suspension(gd)
	# Forward is -Z: 10 m/s ahead, rolling at road speed, and 2 m/s to the side.
	body.linear_velocity = Vector3(2.0, 0.0, -10.0)
	w.omega = 10.0 / gd.wheel_radius
	w.tick(body, gd, root.get_world_3d().direct_space_state, 0.0, 0.0, TICK, [] as Array[Node])
	assert_bool(w.in_contact).is_true()
	assert_float(w.slip).is_less(0.01)
	# Side slip 2 / 10 over a zero slip ratio.
	assert_float(w.slip_size).is_equal_approx(0.2, 0.01)


## `dry` 1.2 and 1.5 on snow, over the reference.
static func _fixture_tyre() -> TyreClass:
	var cls := TyreClass.new()
	cls.fits = [TyreClass.Fit.PASSENGER]
	cls.dry = 1.2
	cls.surface_grip = {"Snow": 1.5}
	cls.crr_factor = 1.3
	return cls


func test_a_stock_fit_is_the_unfitted_tyre_bit_for_bit() -> void:
	var stock := TyreCatalog.by_id("all_season")
	var patch: PaintedPatch = auto_free(PaintedPatch.new())
	patch.surface = Surface.SNOW
	var bare: Array[Node] = []
	var snow: Array[Node] = [patch]
	for terrains: Array[Node] in [bare, snow]:
		var unfitted: WheelScript = await _spun_wheel(null, null, terrains)
		var fitted: WheelScript = await _spun_wheel(stock, stock, terrains)
		assert_bool(fitted.in_contact).is_true()
		assert_float(absf(fitted.force_long)).is_greater(0.0)
		# Off asphalt the response is float32 (`tyre_grip`) and the bare table a double: equal to
		# float32's resolution, bit for bit only where the figure is binary-exact (asphalt's 1).
		var tol := 0.0 if terrains.is_empty() else 1e-6
		assert_float(fitted.surface_grip).is_equal_approx(unfitted.surface_grip, tol)
		assert_float(fitted.force_long).is_equal_approx(unfitted.force_long,
				tol * absf(unfitted.force_long))
	assert_float((await _spun_wheel(stock, stock, bare)).surface_grip).is_equal(1.0)


func test_a_class_scales_the_budget_on_a_painted_surface_and_on_bare_ground() -> void:
	var stock := TyreClass.new()
	var cls := _fixture_tyre()
	var patch: PaintedPatch = auto_free(PaintedPatch.new())
	patch.surface = Surface.SNOW
	var bare: Array[Node] = []
	var snow: Array[Node] = [patch]
	# On snow: the reference's snow grip, x the dry ratio, x the class's snow factor.
	var ref_snow: WheelScript = await _spun_wheel(stock, stock, snow)
	var on_snow: WheelScript = await _spun_wheel(cls, stock, snow)
	var want := Surface.ref_grip(Surface.SNOW) * 1.2 * 1.5
	assert_float(ref_snow.surface_grip).is_equal_approx(Surface.ref_grip(Surface.SNOW), 1e-6)
	assert_float(on_snow.surface_grip).is_equal_approx(want, 1e-6)
	assert_float(on_snow.force_long / ref_snow.force_long) \
			.is_equal_approx(want / Surface.ref_grip(Surface.SNOW), 1e-5)
	# No terrain under it: asphalt, the dry ratio alone.
	var ref_bare: WheelScript = await _spun_wheel(stock, stock, bare)
	var on_bare: WheelScript = await _spun_wheel(cls, stock, bare)
	assert_float(on_bare.surface_grip).is_equal_approx(1.2, 1e-6)
	assert_float(on_bare.force_long / ref_bare.force_long).is_equal_approx(1.2, 1e-5)


func test_fitting_a_class_reaches_every_wheel_and_the_rolling_resistance() -> void:
	var spec := _bench_spec(1200.0)
	var gd := spec.ground_drive
	gd.rolling_resistance = 0.012
	gd.tyre = TyreClass.new()
	gd.tyre.fits = [TyreClass.Fit.PASSENGER]
	gd.tyre_fit = TyreClass.Fit.PASSENGER
	var drive := _drive_for(spec)
	assert_object(drive.tyre).is_same(gd.tyre)
	assert_float(drive.rolling_resistance()).is_equal(0.012)
	var cls := _fixture_tyre()
	assert_bool(drive.fit_tyre(gd, cls)).is_true()
	assert_object(drive.tyre).is_same(cls)
	assert_float(drive.rolling_resistance()).is_equal_approx(0.012 * 1.3, 1e-9)
	for w in drive.wheels:
		assert_float(w.rolling_crr).is_equal(drive.rolling_resistance())
	var want := Array(TyreClass.grip_response(cls, gd.tyre))
	for w in drive.wheels:
		assert_array(Array(w.tyre_grip)).is_equal(want)
	# The gearbox's flat road reads it too: the spec's stock until the hill hold's tick hands it over.
	var dt := Drivetrain.new(spec)
	assert_float(dt.rolling_crr).is_equal(0.012)
	var body: RigidBody3D = auto_free(RigidBody3D.new())
	drive.hold_step(body, gd, VehicleInput.new(), dt, 0.0, TICK)
	assert_float(dt.rolling_crr).is_equal(drive.rolling_resistance())
	# A session choice, not state: a respawn keeps it.
	drive.respawn()
	assert_object(drive.tyre).is_same(cls)
	for w in drive.wheels:
		assert_array(Array(w.tyre_grip)).is_equal(want)
	# A class not made in this fit, or none, reads as the stock.
	var truck_only := TyreClass.new()
	truck_only.fits = [TyreClass.Fit.TRUCK]
	assert_bool(drive.fit_tyre(gd, truck_only)).is_false()
	assert_object(drive.tyre).is_same(gd.tyre)
	assert_float(drive.rolling_resistance()).is_equal(0.012)
	assert_bool(drive.fit_tyre(gd, null)).is_false()
	assert_object(drive.tyre).is_same(gd.tyre)


# --- stability control: the wiring, not the law --------------------------------------------

## The law is `StabilityControl` (tests/test_stability_control.gd). Asserted here: the sensors
## reach it with their signs, its torque lands on the right corner and adds to the pedal's, and
## off it brakes and caps nothing.

## A 1500 kg body in the physics space (a box, so the solver has a yaw inertia), weightless, at
## rest until a test sets its motion, and a bench drive on it, ESC fitted when `esc`.
func _esc_rig(esc: bool) -> Array:
	var spec := _bench_spec(1500.0)
	spec.ground_drive.esc_equipped = esc
	spec.ground_drive.esc_reference_k = PackedVector2Array([Vector2(0.1, 1.0)])
	var body: RigidBody3D = auto_free(RigidBody3D.new())
	body.mass = spec.mass
	body.gravity_scale = 0.0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.8, 1.4, 4.4)
	shape.shape = box
	body.add_child(shape)
	add_child(body)
	await get_tree().physics_frame
	return [WheelDrive.new(body, spec), body, spec]


func test_esc_brakes_the_outer_front_against_a_spin_to_the_left() -> void:
	var rig: Array = await _esc_rig(true)
	var drive: WheelDrive = rig[0]
	var body: RigidBody3D = rig[1]
	var gd: GroundDriveSpec = (rig[2] as VehicleSpec).ground_drive
	var dt := Drivetrain.new(rig[2])
	# Straight ahead at 72 km/h, the steer centred, the body yawing left: oversteer.
	body.linear_velocity = Vector3(0.0, 0.0, -20.0)
	body.angular_velocity = Vector3(0.0, 0.5, 0.0)
	var input := VehicleInput.new()
	drive.esc_step(body, gd, input, dt, 20.0, TICK)
	assert_bool(drive.esc_active).is_true()
	assert_float(drive._esc_torque[1]).is_greater(0.0)
	for corner: int in [0, 2, 3]:
		assert_float(drive._esc_torque[corner]).is_equal(0.0)
	# Its first tick rises no faster than the modulator lets it.
	assert_float(drive._esc_torque[1]).is_less_equal(
			gd.axle_brake_torque(false) / StabilityControl.RISE_S * TICK + 1e-6)
	assert_float(dt.esc_cap).is_equal_approx(1.0 - drive._esc_torque[1] / gd.axle_brake_torque(false),
			1e-6)
	assert_float(dt.esc_cap).is_less(1.0)
	# The front-right wheel takes it.
	var fr := -1
	for i in drive.wheels.size():
		if not drive.wheels[i].is_rear and drive.wheels[i].anchor.x > 0.0:
			fr = i
	assert_int(drive._corner[fr]).is_equal(1)
	# Switched off: nothing braked, nothing capped, the estimate forgotten.
	input.esc_off = true
	drive.esc_step(body, gd, input, dt, 20.0, TICK)
	assert_bool(drive.esc_active).is_false()
	assert_that(drive._esc_torque).is_equal(Vector4.ZERO)
	assert_float(dt.esc_cap).is_equal(1.0)
	assert_float(drive._slip_est).is_equal(0.0)


func test_esc_unfitted_or_slow_does_nothing() -> void:
	var rig: Array = await _esc_rig(false)
	var drive: WheelDrive = rig[0]
	var body: RigidBody3D = rig[1]
	var gd: GroundDriveSpec = (rig[2] as VehicleSpec).ground_drive
	var dt := Drivetrain.new(rig[2])
	body.linear_velocity = Vector3(0.0, 0.0, -20.0)
	body.angular_velocity = Vector3(0.0, 0.5, 0.0)
	drive.esc_step(body, gd, VehicleInput.new(), dt, 20.0, TICK)
	assert_bool(drive.esc_active).is_false()
	assert_float(dt.esc_cap).is_equal(1.0)
	# Fitted, under StabilityControl.MIN_SPEED.
	gd.esc_equipped = true
	body.linear_velocity = Vector3(0.0, 0.0, -4.0)
	drive.esc_step(body, gd, VehicleInput.new(), dt, 4.0, TICK)
	assert_bool(drive.esc_active).is_false()
	assert_float(dt.esc_cap).is_equal(1.0)


## Straight steer and zero yaw leave only the slip estimate to ask for a correction.
func test_esc_acts_on_accumulated_lateral_acceleration_alone() -> void:
	var rig: Array = await _esc_rig(true)
	var drive: WheelDrive = rig[0]
	var body: RigidBody3D = rig[1]
	var gd: GroundDriveSpec = (rig[2] as VehicleSpec).ground_drive
	var dt := Drivetrain.new(rig[2])
	var input := VehicleInput.new()
	# A steady push to the left at 5 m/s². Seed the velocity at tick zero.
	for i in 25:
		body.linear_velocity = Vector3(-5.0 * i * TICK, 0.0, -20.0)
		drive.esc_step(body, gd, input, dt, 20.0, TICK)
		if i == 22:
			# The true angle has crossed the limit, the leaky estimate has yet to.
			assert_float(atan2(-body.linear_velocity.x, 20.0)).is_greater(StabilityControl.SLIP_LIMIT)
			assert_float(drive._slip_est).is_less(StabilityControl.SLIP_LIMIT)
			assert_bool(drive.esc_yaw_active).is_false()
	assert_float(drive._slip_est).is_greater(StabilityControl.SLIP_LIMIT)
	assert_float(drive._esc_torque.z).is_greater(0.0)  # left rear turns the nose left
	assert_float(dt.esc_cap).is_less(1.0)


func test_esc_reads_the_whole_ground_speed_in_a_spin() -> void:
	# 72 km/h at ~75 deg of body slip: the nose's own part of it is under MIN_SPEED, the whole
	# speed is not, and the body is still travelling nose first.
	var rig: Array = await _esc_rig(true)
	var drive: WheelDrive = rig[0]
	var body: RigidBody3D = rig[1]
	var gd: GroundDriveSpec = (rig[2] as VehicleSpec).ground_drive
	var dt := Drivetrain.new(rig[2])
	body.linear_velocity = Vector3(19.3, 0.0, -5.2)
	body.angular_velocity = Vector3(0.0, 1.0, 0.0)
	drive.esc_step(body, gd, VehicleInput.new(), dt, 5.2, TICK)
	assert_float(5.2).is_less(StabilityControl.MIN_SPEED)
	assert_bool(drive.esc_active).is_true()


## The controller uses direction of travel. Keep D1 selected while crossing sideways
## at 72 km/h, then check reverse motion and forward motion with R still selected.
func test_esc_yaw_follows_the_direction_of_travel_through_a_sideways_slide() -> void:
	var rig: Array = await _esc_rig(true)
	var drive: WheelDrive = rig[0]
	var body: RigidBody3D = rig[1]
	var gd: GroundDriveSpec = (rig[2] as VehicleSpec).ground_drive
	var dt := Drivetrain.new(rig[2])
	var input := VehicleInput.new()
	body.angular_velocity = Vector3.UP
	for nose: float in [0.01, 0.0, -0.01, -20.0, 20.0]:
		input.gear_request = Drivetrain.GEAR_R if absf(nose) == 20.0 else 1
		dt.gear_byte = input.gear_request
		body.linear_velocity = Vector3(sqrt(400.0 - nose * nose), 0.0, -nose)
		drive._esc_velocity = body.linear_velocity  # isolate direction from acceleration
		drive.esc_step(body, gd, input, dt, nose, TICK)
		if nose > 0.0:
			assert_bool(drive.esc_yaw_active).is_true()
			assert_float(dt.esc_cap).is_less(1.0)
			assert_float(drive._slip_est).is_less(0.0)
		else:
			assert_that(drive._esc_torque).is_equal(Vector4.ZERO)
			assert_float(dt.esc_cap).is_equal(1.0)
			assert_float(drive._slip_est).is_equal(0.0)


## Unlike the yaw command, the truck's roll demand ramps down and its chambers
## retain pressure. Keep lateral acceleration high through the change of direction.
func test_roll_brakes_release_gradually_when_a_slide_crosses_sideways() -> void:
	var rig: Array = await _esc_rig(true)
	var drive: WheelDrive = rig[0]
	var body: RigidBody3D = rig[1]
	var gd: GroundDriveSpec = (rig[2] as VehicleSpec).ground_drive
	gd.esc_roll_lift_g = PackedVector2Array([Vector2(body.mass, 0.5)])
	var dt := Drivetrain.new(rig[2])
	var input := VehicleInput.new()
	body.linear_velocity = Vector3(20.0, 0.0, -0.1)
	for i in 6:
		body.linear_velocity += Vector3.LEFT * StabilityControl.G * TICK
		drive.esc_step(body, gd, input, dt, 0.1, TICK)
	var initial_roll := drive.roll_application()
	assert_float(initial_roll).is_greater(TICK / StabilityControl.RELEASE_S)
	body.linear_velocity += Vector3(-StabilityControl.G * TICK, 0.0, 0.2)
	drive.esc_step(body, gd, input, dt, -0.1, TICK)
	assert_float(drive.roll_application()).is_equal_approx(initial_roll - TICK / StabilityControl.RELEASE_S, 1e-6)
	assert_float(dt.esc_cap).is_equal_approx(1.0 - drive.roll_application(), 1e-6)
	assert_float(drive.service_level(input)).is_greater(0.0)


func test_esc_torque_adds_to_the_pedal_capped_at_the_declared_brake() -> void:
	# No ESC torque: exactly the pedal's, bit for bit.
	assert_float(WheelDrive.service_torque(0.37, 2100.0, 0.0)).is_equal(0.37 * 2100.0)
	assert_float(WheelDrive.service_torque(0.2, 2000.0, 500.0)).is_equal_approx(900.0, 1e-9)
	assert_float(WheelDrive.service_torque(0.9, 2000.0, 500.0)).is_equal(2000.0)
	assert_float(WheelDrive.service_torque(0.0, 2000.0, 5000.0)).is_equal(2000.0)


# --- oscillating front axle --------------------------------------------------

func test_the_beam_swings_its_unloaded_end_down() -> void:
	# The left wheel off the ground: the loaded right patch turns the beam right end up, so the left
	# end drops toward the road.
	var points := PackedVector3Array([Vector3(-0.8, -0.6, 0.0), Vector3(0.8, -0.6, 0.0)])
	var forces := PackedVector3Array([Vector3.ZERO, Vector3(0.0, 10000.0, 0.0)])
	var moment := RayWheel.swing_moment(points, forces, Vector3.ZERO)
	assert_float(moment).is_equal_approx(8000.0, 1e-3)
	assert_float(RayWheel.swing_step(0.0, moment, 0.0, 330000.0, 20300.0, 0.8, 1.0 / 60.0, 1.0)) \
			.is_greater(0.0)


func test_a_left_turns_side_force_balances_on_a_heavier_right_wheel() -> void:
	# Side force at the patches, `drop` under the pivot, turns the beam: it balances where the right
	# wheel carries `F drop / half` more than the left, the front's roll centre at the pivot.
	var half := 0.8
	var drop := 0.6
	var side := -3000.0  ## each patch, + = right: a left turn pushes the body left
	var shift := -2.0 * side * drop / (2.0 * half)
	var points := PackedVector3Array([Vector3(-half, -drop, 0.0), Vector3(half, -drop, 0.0)])
	var forces := PackedVector3Array([Vector3(side, 10000.0 - shift, 0.0),
			Vector3(side, 10000.0 + shift, 0.0)])
	assert_float(shift).is_greater(0.0)
	assert_float(RayWheel.swing_moment(points, forces, Vector3.ZERO)).is_equal_approx(0.0, 1e-3)


const BEAM_RATE := 330000.0
const BEAM_DAMPER := 20300.0
const BEAM_HALF := 0.78


## Two tyre spring-dampers on a beam under a body that rolls their compressions apart at
## `roll_rate` (m/s, the left in, the right out) from `c_left` / `c_right` (m), the beam stepped off
## each tick's whole loads as `WheelDrive._step_swing` steps it. Per tick, the loads' difference
## (left less right, N) from the springs alone and in all, then the beam's last angle.
func _beam_toy(c_left: float, c_right: float, roll_rate: float, ticks: int) -> Array:
	var theta := 0.0
	var turn := 0.0
	var prev := Vector2(c_left, c_right)
	var springs := PackedFloat64Array()
	var totals := PackedFloat64Array()
	for tick in ticks:
		var rolled := roll_rate * TICK * tick
		var c := Vector2(c_left + rolled + BEAM_HALF * theta, c_right - rolled - BEAM_HALF * theta)
		var loads := BEAM_RATE * c + BEAM_DAMPER * (c - prev) / TICK
		prev = c
		springs.append(BEAM_RATE * (c.x - c.y))
		totals.append(loads.x - loads.y)
		var points := PackedVector3Array([Vector3(-BEAM_HALF, -0.6, 0.0),
				Vector3(BEAM_HALF, -0.6, 0.0)])
		var forces := PackedVector3Array([Vector3(0.0, loads.x, 0.0), Vector3(0.0, loads.y, 0.0)])
		var next := RayWheel.swing_step(theta, RayWheel.swing_moment(points, forces, Vector3.ZERO),
				turn, BEAM_RATE, BEAM_DAMPER, BEAM_HALF, TICK, 1.0)
		turn = next - theta
		theta = next
	return [springs, totals, theta]


func test_with_the_body_held_the_beam_settles_to_equal_loads() -> void:
	# A body held still at a roll: the beam closes the springs' difference by
	# `rate / (rate + damper / delta)` a tick, never reversing it, its dampers' share balanced from
	# the first step on, and settles where the compressions match.
	var c_left := 0.05  ## the body rolled left: the left tyre carries more
	var c_right := 0.03
	var toy := _beam_toy(c_left, c_right, 0.0, 40)
	var springs: PackedFloat64Array = toy[0]
	var totals: PackedFloat64Array = toy[1]
	var first := springs[0]
	var keep := BEAM_DAMPER / TICK / (BEAM_RATE + BEAM_DAMPER / TICK)
	for tick in springs.size():
		assert_float(springs[tick]).is_equal_approx(first * pow(keep, tick), 1e-6 * first)
		if tick > 0:
			# Vector2's float32 loads: ~0.01 N of rounding on 16 kN.
			assert_float(totals[tick]).is_equal_approx(0.0, 1e-5 * first)
	assert_float(springs[springs.size() - 1]).is_less(1e-3 * first)
	assert_float(float(toy[2])).is_equal_approx((c_right - c_left) / (2.0 * BEAM_HALF), 1e-5)


func test_a_rolling_body_gets_no_front_roll_damping_off_the_beam() -> void:
	# The beam balances its tyres' dampers too, so a steadily rolling body feels only the one tick
	# the beam lags it, `2 rate v delta`, never the dampers' `2 damper v` a beam balancing its
	# springs alone would pass on.
	var v := 0.01
	var totals: PackedFloat64Array = _beam_toy(0.04, 0.04, v, 120)[1]
	var lag := 2.0 * BEAM_RATE * v * TICK
	assert_float(totals[totals.size() - 1]).is_equal_approx(lag, 1e-2 * lag)
	assert_float(lag).is_less(2.0 * BEAM_DAMPER * v)


func test_the_beam_rests_on_its_stop() -> void:
	var stop := deg_to_rad(10.0)
	assert_float(RayWheel.swing_step(0.0, 1e9, 0.0, 330000.0, 20300.0, 0.78, 1.0 / 60.0, stop)) \
			.is_equal(stop)
	assert_float(RayWheel.swing_step(0.0, -1e9, 0.0, 330000.0, 20300.0, 0.78, 1.0 / 60.0, stop)) \
			.is_equal(-stop)
	assert_float(RayWheel.swing_step(stop, 0.0, 0.0, 330000.0, 20300.0, 0.78, 1.0 / 60.0, stop)) \
			.is_equal(stop)


## The wiring: the drive steps the beam off last tick's front contacts before its wheels tick, both
## front wheels take the one angle, and a respawn re-centres it. A frozen body high above nothing,
## so every wheel then ticks airborne.
func test_the_drive_steps_the_beam_before_its_wheels_tick() -> void:
	var spec := _bench_spec(2000.0)
	var gd := spec.ground_drive
	gd.front_axle_swing_deg = 10.0
	gd.wheel_radius = 0.36
	gd.tyre_half_width = 0.1
	gd.rest_length = 0.3
	var root: Node3D = auto_free(Node3D.new())
	add_child(root)
	var body := RigidBody3D.new()
	body.freeze = true
	body.collision_layer = 0
	root.add_child(body)
	body.global_position = Vector3(0.0, 100.0, 0.0)
	await get_tree().physics_frame
	var drive := WheelDrive.new(body, spec)
	var front: Array[RayWheel] = []
	for w in drive.wheels:
		if not w.is_rear:
			front.append(w)
	# Last tick: the right front alone loaded.
	for w in front:
		w.patch_point = Vector3(w.anchor.x, -0.6, w.anchor.z)
		w.patch_force = Vector3(0.0, 5000.0 if w.anchor.x > 0.0 else 0.0, 0.0)
	var input := VehicleInput.new()
	var terrains: Array[Node] = []
	drive.drive_omega(gd, input)
	drive.tick(body, spec, input, 0.0, 0.0, 0.0, TICK, terrains)
	assert_float(front[0].swing).is_greater(0.0)
	assert_float(front[1].swing).is_equal(front[0].swing)
	for w in drive.wheels:
		assert_bool(w.on_beam).is_equal(not w.is_rear)
		if w.is_rear:
			assert_float(w.swing).is_equal(0.0)
		# Airborne, so this tick's contact force is none.
		assert_vector(w.patch_force).is_equal(Vector3.ZERO)
	drive.respawn()
	for w in drive.wheels:
		assert_float(w.swing).is_equal(0.0)


func test_no_swing_axle_leaves_every_mount_on_its_anchor() -> void:
	var drive := _drive_for(_bench_spec(2000.0))
	var b := Basis(Vector3.UP, 0.3)
	for w in drive.wheels:
		assert_float(w.swing).is_equal(0.0)
		assert_vector(w.mount_anchor()).is_equal(w.anchor)
		assert_bool(w.mount_basis(b) == b).is_true()


func test_the_beam_pivots_mid_track_on_the_front_anchor_line() -> void:
	var spec := _bench_spec(2000.0)
	spec.ground_drive.front_axle_swing_deg = 10.0
	var drive := _drive_for(spec)
	var theta := 0.1
	for w in drive.wheels:
		if w.is_rear:
			continue
		assert_vector(w.swing_pivot).is_equal_approx(Vector3(0.0, 0.0, -1.3), Vector3.ONE * 1e-6)
		w.swing = theta
		# Right end up: x + = right, so the right mount rises `half sin(theta)`.
		assert_float(w.mount_anchor().y).is_equal_approx(signf(w.anchor.x) * 0.8 * sin(theta), 1e-6)
		assert_vector(w.mount_basis(Basis.IDENTITY).y).is_equal_approx(
				Vector3(-sin(theta), cos(theta), 0.0), Vector3.ONE * 1e-6)
