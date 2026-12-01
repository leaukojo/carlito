extends GdUnitTestSuite
## BalanceModel: the static handling-balance prediction (understeer gradient, LLTD, roll, limit).

const VehicleSpecScript := preload("res://src/vehicles/base/vehicle_spec.gd")


## A 1150 kg body on a 2.5 m wheelbase and 1.5 m tracks, `front_share` of its weight on the front,
## springs per axle off one ride frequency (as the generator derives them), one bar on both axles.
func _spec(front_share: float, sensitivity: float, bar := 10000.0) -> VehicleSpecScript:
	var spec := VehicleSpecScript.new()
	var gd := GroundDriveSpec.new()
	spec.ground_drive = gd
	spec.mass = 1150.0
	gd.wheel_positions = PackedVector3Array([Vector3(-0.75, 0.0, -1.25), Vector3(0.75, 0.0, -1.25),
			Vector3(-0.75, 0.0, 1.25), Vector3(0.75, 0.0, 1.25)])
	spec.center_of_mass = Vector3(0.0, 0.2, 1.25 - front_share * 2.5)
	var omega_sq := pow(TAU * 1.39, 2.0)
	gd.spring_rate = spec.mass * front_share / 2.0 * omega_sq
	gd.spring_rate_rear = spec.mass * (1.0 - front_share) / 2.0 * omega_sq
	gd.anti_roll_rate = bar
	gd.mu_lat = 0.97
	gd.load_sensitivity = sensitivity
	return spec


func test_linear_laws_steer_neutral_whatever_the_weight_split() -> void:
	# Stiffness proportional to load: `Wf / Cf` and `Wr / Cr` are the same peak slip over mu.
	for share: float in [0.4, 0.5, 0.6]:
		var m := BalanceModel.axles(_spec(share, 0.0))
		assert_float(BalanceModel.understeer_gradient(m, 0.2)).is_equal_approx(0.0, 1e-4)


func test_load_sensitivity_tilts_toward_the_heavier_axle() -> void:
	# The heavier axle's tyres carry their load on less mu per newton: understeer front-heavy,
	# oversteer rear-heavy, neutral at 50/50.
	assert_float(BalanceModel.understeer_gradient(BalanceModel.axles(_spec(0.6, 0.1)), 0.15)) \
			.is_greater(0.2)
	assert_float(BalanceModel.understeer_gradient(BalanceModel.axles(_spec(0.4, 0.1)), 0.15)) \
			.is_less(-0.2)
	# At 50/50 only the transfer acts, on both axles alike.
	assert_float(BalanceModel.understeer_gradient(BalanceModel.axles(_spec(0.5, 0.1)), 0.15)) \
			.is_equal_approx(0.0, 0.01)


func test_the_static_split_reproduces_the_hand_figure() -> void:
	# 60/40 at s 0.10, mu 0.97, peak slip 0.12: 0.12 / 0.97 * (1 / 0.9737 - 1 / 1.0322) = 0.41 deg/g at
	# vanishing g; `rear_lat_grip` 1.08 takes it to ~0.92.
	var m := BalanceModel.axles(_spec(0.6, 0.1))
	assert_float(BalanceModel.understeer_gradient(m, 0.001)).is_equal_approx(0.41, 0.01)
	(m["rear"] as Dictionary)["mu"] = 0.97 * 1.08
	assert_float(BalanceModel.understeer_gradient(m, 0.001)).is_equal_approx(0.92, 0.01)


func test_lltd_is_the_roll_stiffness_split_on_equal_tracks() -> void:
	var spec := _spec(0.6, 0.1)
	var gd := spec.ground_drive
	var m := BalanceModel.axles(spec)
	var front := gd.spring_rate / 2.0 + gd.anti_roll_rate
	var rear := gd.rear_spring_rate() / 2.0 + gd.rear_anti_roll_rate()
	assert_float(BalanceModel.lltd(m)).is_equal_approx(front / (front + rear), 1e-5)
	# And the springs carry the side force's moment plus the rolled COM's weight, `m g h phi`: roll
	# comes off the summed stiffness less the weight's.
	var h: float = m["h"]
	var phi := deg_to_rad(BalanceModel.roll_deg(m, 0.5))
	assert_float(phi * (front + rear) * 1.5 * 1.5).is_equal_approx(
			spec.mass * BalanceModel.G * h * (0.5 + phi), 1.0)
	# Which is `phi / ay` over the side force's alone (~8 % at this stiffness).
	assert_float(phi * (front + rear) * 1.5 * 1.5 / (spec.mass * BalanceModel.G * 0.5 * h)) \
			.is_equal_approx(1.0 + phi / 0.5, 1e-5)


func test_a_roll_stiffness_under_the_weights_moment_tips() -> void:
	# `sum(K) <= m g h`: the rolled COM's weight out-turns the springs, so any side force tips it.
	var m := BalanceModel.axles(_spec(0.6, 0.1))
	for key in ["front", "rear"]:
		(m[key] as Dictionary)["spring"] = 1.0
		(m[key] as Dictionary)["bar"] = 0.0
	assert_float(BalanceModel.roll_deg(m, 0.05)).is_equal(INF)


func test_the_hand_figures_for_peak_grip_under_transfer() -> void:
	# At s 0.10 an axle at 1.5x / 0.5x its static load loses ~1.9 % of its peak grip; with
	# the inner wheel lifted, 10 %.
	var ref := 3000.0
	assert_float(BalanceModel.pair_grip(1.0, ref, ref, ref, 0.1) / (2.0 * ref)) \
			.is_equal_approx(0.981, 0.001)
	assert_float(BalanceModel.pair_grip(1.0, ref, 2.0 * ref, ref, 0.1) / (2.0 * ref)) \
			.is_equal_approx(0.9, 1e-5)
	# A transfer past lift-off moves nothing more.
	assert_float(BalanceModel.pair_grip(1.0, ref, 3.0 * ref, ref, 0.1) / (2.0 * ref)) \
			.is_equal_approx(0.9, 1e-5)


func test_a_lifted_axle_hands_the_rest_of_the_moment_to_the_other() -> void:
	# A front bar stiff enough to lift the inner front wheel: the front carries twice its static
	# wheel load across it and no more, the rear the rest of `m ay h` plus the rolled COM's weight
	# `m g h phi`, and the body rolls on the rear.
	var m := BalanceModel.axles(_spec(0.6, 0.1, 400000.0))
	(m["rear"] as Dictionary)["bar"] = 0.0
	var g := 0.9
	var state := BalanceModel._roll_state(m, g)
	var front: Dictionary = m["front"]
	assert_float(float(state["front"])).is_equal_approx(2.0 * float(front["load"]), 1e-3)
	var moment := (float(state["front"]) + float(state["rear"])) * 1.5 / 2.0
	var phi := float(state["phi"])
	assert_float(moment).is_equal_approx(float(m["mass"]) * BalanceModel.G * (g + phi) * float(m["h"]),
			0.5)
	assert_float(BalanceModel.roll_deg(m, g)).is_greater(BalanceModel.roll_deg(m, 0.5) * g / 0.5)


func test_a_lifted_axle_over_springs_under_the_weights_moment_tips() -> void:
	# The stiff front bar lifts the inner front; the rear, its roll stiffness under `m g h`, cannot
	# hold the rolled COM's weight alone, so the body tips. Its own transfer stays far under its
	# cap, so this is the lifted-axle branch, not both axles past theirs.
	var m := BalanceModel.axles(_spec(0.6, 0.1, 400000.0))
	var rear: Dictionary = m["rear"]
	rear["bar"] = 0.0
	rear["spring"] = 1.0
	var weight_h := float(m["mass"]) * BalanceModel.G * float(m["h"])
	assert_float(BalanceModel._roll_stiffness(rear)).is_less(weight_h)
	# Below lift-off the front bar holds it elastically.
	assert_bool(is_finite(BalanceModel.roll_deg(m, 0.1))).is_true()
	assert_float(BalanceModel.roll_deg(m, 1.5)).is_equal(INF)


func test_the_limit_settles_on_the_first_axle_to_saturate() -> void:
	var m := BalanceModel.axles(_spec(0.6, 0.1))
	var lim := BalanceModel.limit(m)
	assert_float(float(lim["g"])).is_equal_approx(minf(lim["front"], lim["rear"]), 1e-4)
	# Front-heavy at s > 0: the front washes out first.
	assert_float(float(lim["margin"])).is_greater(0.0)


func test_the_cornering_load_shape() -> void:
	# Identity at the reference load and when off; it peaks at `peak_load` times the reference.
	assert_float(RayWheel.cornering_load_shape(3000.0, 3000.0, 2.8)).is_equal_approx(1.0, 1e-6)
	assert_float(RayWheel.cornering_load_shape(5000.0, 3000.0, 0.0)).is_equal(1.0)
	var at_peak := RayWheel.cornering_load_shape(2.8 * 3000.0, 3000.0, 2.8)
	assert_float(RayWheel.cornering_load_shape(2.6 * 3000.0, 3000.0, 2.8)).is_less(at_peak)
	assert_float(RayWheel.cornering_load_shape(3.0 * 3000.0, 3000.0, 2.8)).is_less(at_peak)
	# Concave below the peak: an axle's two wheels under transfer give less than twice the static.
	assert_float(RayWheel.cornering_load_shape(4500.0, 3000.0, 2.8)
			+ RayWheel.cornering_load_shape(1500.0, 3000.0, 2.8)).is_less(2.0)


func test_with_the_law_on_the_heavier_axle_loses_stiffness_per_newton() -> void:
	# Equal tyres, no peak-mu law: the load law alone makes a front-heavy body understeer.
	var m := BalanceModel.axles(_spec(0.6, 0.0))
	m["peak_load"] = 2.8
	assert_float(BalanceModel.understeer_gradient(m, 0.15)).is_greater(0.3)


func test_the_runtime_tyre_and_the_model_share_one_law() -> void:
	# `axles` reads the law off the spec, and RayWheel's small-slip side force over its slip is the
	# model's wheel stiffness at every load.
	var spec := _spec(0.6, 0.1)
	spec.ground_drive.cornering_peak_load = 2.56
	var m := BalanceModel.axles(spec)
	assert_float(float(m["peak_load"])).is_equal(2.56)
	var ref: float = m["ref"]
	var mu := 0.97
	for ratio: float in [0.4, 1.0, 1.7, 2.6]:
		var n_load := ratio * ref
		var budget := RayWheel.load_scaled_mu(mu, n_load, ref, 0.1) * n_load
		var side := RayWheel.combined_slip_force(0.0, 0.01, budget, budget,
				spec.ground_drive.grip_curve, RayWheel.lateral_peak_slip(n_load, ref, 0.1, 2.56)).y
		var model := BalanceModel.wheel_stiffness(m, m["front"], n_load)
		assert_float(side / 0.01).is_equal_approx(model, model * 1e-4)


func test_a_rated_rear_reads_its_side_laws_at_its_own_rating() -> void:
	# `rear_tyre_rating`: the rear axle's side laws read against `ref` times it, the front's and the
	# longitudinal `ref` stay; the model's stiffness is RayWheel's small-slip force at that reference.
	var spec := _spec(0.4, 0.12)
	spec.ground_drive.cornering_peak_load = 3.0
	spec.ground_drive.rear_tyre_rating = 1.557
	var m := BalanceModel.axles(spec)
	var ref: float = m["ref"]
	assert_float(float((m["front"] as Dictionary)["ref"])).is_equal(ref)
	assert_float(float((m["rear"] as Dictionary)["ref"])).is_equal_approx(ref * 1.557, 1e-3)
	var rated := ref * 1.557
	var mu := 0.97
	for ratio: float in [0.4, 1.0, 2.0, 3.0]:
		var n_load := ratio * ref
		var budget := RayWheel.load_scaled_mu(mu, n_load, rated, 0.12) * n_load
		var side := RayWheel.combined_slip_force(0.0, 0.01, budget, budget,
				spec.ground_drive.grip_curve, RayWheel.lateral_peak_slip(n_load, rated, 0.12, 3.0)).y
		var model := BalanceModel.wheel_stiffness(m, m["rear"], n_load)
		assert_float(side / 0.01).is_equal_approx(model, model * 1e-4)
	# The rated rear's capacity at rest: its mu read at a smaller share of its rating.
	assert_float(BalanceModel.axle_capacity_g(m, 0.0).y).is_equal_approx(
			RayWheel.load_scaled_mu(mu, float((m["rear"] as Dictionary)["load"]), rated, 0.12), 1e-5)


func test_a_twin_rear_is_two_tyres_at_half_the_load() -> void:
	# RayWheel reads a twin corner's side grip and law at `tyre_share` 0.5 on the whole corner's
	# budget: its small-slip stiffness is two single tyres' at half the load (`2 C(L / 2)`), its peak
	# `1 + load_sensitivity` over one tyre's at the reference, and the model matches both.
	var spec := _spec(0.4, 0.08)
	spec.ground_drive.cornering_peak_load = 1.92
	spec.ground_drive.rear_twin_tyres = true
	var m := BalanceModel.axles(spec)
	assert_float(float((m["rear"] as Dictionary)["share"])).is_equal(0.5)
	assert_float(float((m["front"] as Dictionary)["share"])).is_equal(1.0)
	var ref: float = m["ref"]
	var mu := 0.97
	var curve := spec.ground_drive.grip_curve
	for ratio: float in [0.4, 1.0, 1.7, 2.6]:
		var n_load := ratio * ref
		var budget := RayWheel.load_scaled_mu(mu, n_load * 0.5, ref, 0.08) * n_load
		var pair := RayWheel.combined_slip_force(0.0, 0.01, budget, budget, curve,
				RayWheel.lateral_peak_slip(n_load * 0.5, ref, 0.08, 1.92)).y
		var one_budget := RayWheel.load_scaled_mu(mu, n_load * 0.5, ref, 0.08) * n_load * 0.5
		var one := RayWheel.combined_slip_force(0.0, 0.01, one_budget, one_budget, curve,
				RayWheel.lateral_peak_slip(n_load * 0.5, ref, 0.08, 1.92)).y
		assert_float(pair).is_equal_approx(2.0 * one, absf(pair) * 1e-5)
		var model := BalanceModel.wheel_stiffness(m, m["rear"], n_load)
		assert_float(pair / 0.01).is_equal_approx(model, model * 1e-4)
	assert_float(BalanceModel.pair_grip(mu, ref, 0.0, ref, 0.08, 0.5)
			/ BalanceModel.pair_grip(mu, ref, 0.0, ref, 0.08)).is_equal_approx(1.08, 1e-5)


func test_angular_damping_adds_understeer_falling_with_speed() -> void:
	# The moment `I c r` at a steady yaw rate loads the front and unloads the rear: + understeer, and
	# `r = a / v` halves it at twice the speed.
	var m := BalanceModel.axles(_spec(0.5, 0.0))
	m["yaw_inertia"] = 1800.0
	m["yaw_damp"] = 0.1
	var slow := BalanceModel.yaw_damping_gradient(m, 0.15, 30.0 / 3.6)
	assert_float(slow).is_greater(0.0)
	assert_float(BalanceModel.yaw_damping_gradient(m, 0.15, 60.0 / 3.6)).is_equal_approx(slow / 2.0,
			1e-5)
	assert_float(BalanceModel.understeer_gradient(m, 0.15, 30.0 / 3.6)).is_equal_approx(slow, 1e-4)
	m["yaw_damp"] = 0.0
	assert_float(BalanceModel.understeer_gradient(m, 0.15, 30.0 / 3.6)).is_equal_approx(0.0, 1e-4)
	# No damping is no term, whatever the inertia: an undeclared one (NAN) must not poison K.
	m["yaw_inertia"] = NAN
	assert_float(BalanceModel.yaw_damping_gradient(m, 0.15, 30.0 / 3.6)).is_equal(0.0)
	assert_bool(is_nan(BalanceModel.understeer_gradient(m, 0.15, 30.0 / 3.6))).is_false()


func test_bodies_off_two_pairs_are_not_predicted() -> void:
	var spec := _spec(0.6, 0.1)
	spec.ground_drive.wheel_positions[3].z = 1.6  # a staggered rear: no single rear axle
	var m := BalanceModel.axles(spec)
	assert_bool(m.is_empty()).is_true()
	assert_bool(is_nan(BalanceModel.understeer_gradient(m, 0.2))).is_true()


func test_at_rest_the_model_carries_no_downforce() -> void:
	# Speed 0 is the static model exactly: a winged spec reads its weight alone.
	var spec := _spec(0.42, 0.1)
	spec.ground_drive.downforce_area = 2.24
	spec.ground_drive.downforce_front = 0.40
	var m := BalanceModel.axles(spec)
	assert_float(float(m["front"]["aero"])).is_equal(0.0)
	assert_float(float(m["rear"]["aero"])).is_equal(0.0)
	spec.ground_drive.downforce_area = 0.0
	assert_dict(BalanceModel.limit(m)).is_equal(BalanceModel.limit(BalanceModel.axles(spec)))


func test_downforce_splits_by_the_declared_share_and_adds_grip_not_demand() -> void:
	var spec := _spec(0.42, 0.1)
	spec.ground_drive.downforce_area = 2.24
	spec.ground_drive.downforce_front = 0.40
	var still := BalanceModel.axles(spec)
	var fast := BalanceModel.axles(spec, 200.0 / 3.6)
	var f := float(fast["front"]["aero"])
	var r := float(fast["rear"]["aero"])
	assert_float(f / (f + r)).is_equal_approx(0.40, 1e-6)
	assert_float(2.0 * (f + r)).is_equal_approx(
			VehicleMath.aero_downforce(200.0 / 3.6, 2.24), 1e-3)
	# The weight the side force is made against is unchanged; the limit in g of it rises.
	assert_float(float(fast["front"]["load"])).is_equal(float(still["front"]["load"]))
	assert_float(float(BalanceModel.limit(fast)["g"])) \
			.is_greater(float(BalanceModel.limit(still)["g"]))


func test_unset_share_splits_downforce_by_weight() -> void:
	var spec := _spec(0.6, 0.1)
	spec.ground_drive.downforce_area = 2.0
	var fast := BalanceModel.axles(spec, 50.0)
	var f := float(fast["front"]["aero"])
	assert_float(f / (f + float(fast["rear"]["aero"]))).is_equal_approx(0.6, 1e-5)


func test_zero_roll_steer_reproduces_the_model_exactly() -> void:
	# Explicit zeros against a model built without the key: K, LLTD and the limit, bit for bit.
	var m := BalanceModel.axles(_spec(0.6, 0.1))
	var bare := m.duplicate(true)
	(bare["front"] as Dictionary).erase("roll_steer")
	(bare["rear"] as Dictionary).erase("roll_steer")
	assert_float(BalanceModel.roll_steer_gradient(m, 0.15)).is_equal(0.0)
	assert_float(BalanceModel.understeer_gradient(m, 0.15)).is_equal(
			BalanceModel.understeer_gradient(bare, 0.15))
	assert_float(BalanceModel.lltd(m)).is_equal(BalanceModel.lltd(bare))
	assert_dict(BalanceModel.limit(m)).is_equal(BalanceModel.limit(bare))


func test_roll_steer_adds_the_coefficients_times_the_roll_gradient() -> void:
	var spec := _spec(0.6, 0.1)
	var base := BalanceModel.understeer_gradient(BalanceModel.axles(spec), 0.15)
	spec.ground_drive.roll_steer_front = 0.2
	spec.ground_drive.roll_steer_rear = 0.13
	var m := BalanceModel.axles(spec)
	var term := 0.33 * BalanceModel.roll_deg(m, 0.15) / 0.15
	assert_float(BalanceModel.roll_steer_gradient(m, 0.15)).is_equal_approx(term, 1e-9)
	assert_float(BalanceModel.understeer_gradient(m, 0.15)).is_equal_approx(base + term, 1e-9)
	# The same term at speed: it is steady state, not a speed term.
	m["yaw_inertia"] = 1800.0
	m["yaw_damp"] = 0.0
	assert_float(BalanceModel.understeer_gradient(m, 0.15, 30.0 / 3.6)).is_equal_approx(base + term,
			1e-4)


func test_roll_steer_never_moves_the_limit() -> void:
	var spec := _spec(0.6, 0.1)
	var plain := BalanceModel.limit(BalanceModel.axles(spec))
	spec.ground_drive.roll_steer_front = 0.2
	spec.ground_drive.roll_steer_rear = 0.13
	assert_dict(BalanceModel.limit(BalanceModel.axles(spec))).is_equal(plain)


func test_a_tipping_body_reads_infinite_roll_steer_and_none_without_it() -> void:
	# Far past the tipping g both inner wheels are up and roll reads INF: 0 times it must not be NAN.
	var m := BalanceModel.axles(_spec(0.6, 0.1))
	assert_float(BalanceModel.roll_deg(m, 10.0)).is_equal(INF)
	assert_float(BalanceModel.roll_steer_gradient(m, 10.0)).is_equal(0.0)
	assert_bool(is_nan(BalanceModel.understeer_gradient(m, 10.0))).is_false()
	(m["front"] as Dictionary)["roll_steer"] = 0.1
	assert_float(BalanceModel.roll_steer_gradient(m, 10.0)).is_equal(INF)


func test_zero_compliance_steer_reproduces_the_model_exactly() -> void:
	# Explicit zeros against a model built without the key: K, LLTD, the limit and the turn, bit for
	# bit.
	var m := BalanceModel.axles(_spec(0.6, 0.1))
	var bare := m.duplicate(true)
	(bare["front"] as Dictionary).erase("compliance_steer")
	(bare["rear"] as Dictionary).erase("compliance_steer")
	assert_float(BalanceModel.compliance_steer_gradient(m)).is_equal(0.0)
	assert_float(BalanceModel.compliance_loop_gain(m)).is_equal(0.0)
	assert_float(BalanceModel.understeer_gradient(m, 0.15)).is_equal(
			BalanceModel.understeer_gradient(bare, 0.15))
	assert_float(BalanceModel.lltd(m)).is_equal(BalanceModel.lltd(bare))
	assert_dict(BalanceModel.limit(m)).is_equal(BalanceModel.limit(bare))
	var driven := _driven(0.6, 0.1, "rear")
	var driven_bare := driven.duplicate(true)
	(driven_bare["front"] as Dictionary).erase("compliance_steer")
	(driven_bare["rear"] as Dictionary).erase("compliance_steer")
	var turn := BalanceModel.corner(driven, CORNER_V, deg_to_rad(6.0))
	var turn_bare := BalanceModel.corner(driven_bare, CORNER_V, deg_to_rad(6.0))
	assert_float(float(turn["beta"])).is_equal(float(turn_bare["beta"]))
	assert_float(float(turn["yaw_rate"])).is_equal(float(turn_bare["yaw_rate"]))


func test_compliance_steer_adds_the_coefficient_times_the_load_per_wheel() -> void:
	# Per g each rear patch carries its static weight per wheel: `coeff * load / 1000` deg/g, the same
	# at every g and speed.
	var spec := _spec(0.6, 0.1)
	var base := BalanceModel.understeer_gradient(BalanceModel.axles(spec), 0.15)
	spec.ground_drive.compliance_steer_rear = -0.0625
	var m := BalanceModel.axles(spec)
	var term := -0.0625 * float((m["rear"] as Dictionary)["load"]) / 1000.0
	assert_float(BalanceModel.compliance_steer_gradient(m)).is_equal_approx(term, 1e-12)
	assert_float(BalanceModel.understeer_gradient(m, 0.15)).is_equal_approx(base + term, 1e-9)
	# 1150 kg at 40 % rear: 2.26 kN a patch, -0.14 deg/g (the saloons' figure).
	assert_float(term).is_equal_approx(-0.141, 0.001)


func test_compliance_steer_never_moves_the_limit() -> void:
	var spec := _spec(0.6, 0.1)
	var plain := BalanceModel.limit(BalanceModel.axles(spec))
	spec.ground_drive.compliance_steer_rear = 0.06
	assert_dict(BalanceModel.limit(BalanceModel.axles(spec))).is_equal(plain)


func test_the_loop_gain_is_the_coefficient_times_the_patch_stiffness() -> void:
	var spec := _spec(0.6, 0.1)
	spec.ground_drive.compliance_steer_rear = -0.0625
	var m := BalanceModel.axles(spec)
	var patch := BalanceModel._axle_stiffness(m, "rear", 0.0) / 2.0
	assert_float(BalanceModel.compliance_loop_gain(m)).is_equal_approx(
			deg_to_rad(0.0625) / 1000.0 * patch, 1e-12)
	# Sign-blind: the understeer sign rings, the oversteer one creeps, at the same |g|.
	(m["rear"] as Dictionary)["compliance_steer"] = 0.0625
	assert_float(BalanceModel.compliance_loop_gain(m)).is_equal_approx(
			deg_to_rad(0.0625) / 1000.0 * patch, 1e-12)

# --- the corner pass's turn (`corner`, `corner_limit`) ---------------------------------------------

const CORNER_V := 11.11  ## m/s, the corner pass's 40 km/h


## `_spec` driven as the corner pass drives it on `drive` ("front" / "rear"), with a lock, full
## Ackermann and traction control, as every shipped road body (an open diff's light inner wheel caps
## the drive without it; parallel steer loads the outer front, whose rearward pull at the track yaws
## the body out of the turn).
func _driven(front_share: float, sensitivity: float, drive: String, bar := 10000.0) -> Dictionary:
	var spec := _spec(front_share, sensitivity, bar)
	spec.ground_drive.tcs_equipped = true
	spec.ground_drive.ackermann = 1.0
	spec.ground_drive.driven_front = drive == "front"
	spec.ground_drive.driven_rear = drive == "rear"
	spec.ground_drive.max_steer_deg = 35.0
	return BalanceModel.axles(spec, CORNER_V)


## The front tyres' summed side force (N, along each wheel's own side) in a `corner` result.
static func _front_side(turn: Dictionary) -> float:
	var sum := 0.0
	for w: Dictionary in turn["wheels"]:
		if w["axle"] == "front":
			sum += float(w["fy"])
	return sum


func test_a_neutral_turn_at_a_small_steer_is_the_kinematic_one() -> void:
	# Linear laws steer neutral (K 0): at a small angle the yaw rate is `v tan(delta) / L`, and with
	# no rolling resistance or drag the drive is the tyres' tilt alone, a few newtons.
	var m := _driven(0.6, 0.0, "rear")
	var steer := deg_to_rad(0.5)
	var turn := BalanceModel.corner(m, CORNER_V, steer)
	assert_bool(turn.is_empty()).is_false()
	var kinematic := CORNER_V * tan(steer) / 2.5
	assert_float(float(turn["yaw_rate"])).is_equal_approx(kinematic, 0.01 * kinematic)
	assert_float(float(turn["drive"])).is_less(0.002 * float(m["mass"]) * BalanceModel.G)


func test_nothing_driven_holds_no_steady_turn() -> void:
	# With nothing driven the drive unknown moves no force, so nothing balances the rolling drag and
	# the tyres' tilt: the solve has no steady turn (`_solve_corner`'s `drive`).
	var m := _driven(0.6, 0.1, "rear")
	(m["rear"] as Dictionary)["driven"] = false
	assert_bool(BalanceModel.corner(m, CORNER_V, deg_to_rad(2.0)).is_empty()).is_true()
	assert_str(str(BalanceModel._solve_corner(m, CORNER_V, deg_to_rad(2.0)).get("fails", ""))) \
			.is_equal("drive")


func test_at_a_small_steer_the_shares_are_the_demand_over_the_capacity() -> void:
	# Near straight the drive is a few newtons, so each axle's ellipse share is its side force over
	# its grip (`axle_capacity_g` at that g): `limit`'s picture, which `corner` reduces to.
	var m := _driven(0.6, 0.1, "rear")
	var turn := BalanceModel.corner(m, CORNER_V, deg_to_rad(2.0))
	var g := float(turn["lat_g"])
	var caps := BalanceModel.axle_capacity_g(m, g)
	# Both axles carry `g` of their own weight (yaw balance), so each share is `g / capacity`.
	assert_float(float(turn["front"])).is_equal_approx(g / caps.x, 0.02 * g / caps.x)
	assert_float(float(turn["rear"])).is_equal_approx(g / caps.y, 0.02 * g / caps.y)


func test_a_steered_front_carries_its_share_over_the_cosine() -> void:
	# Rear-driven: the front's side force must still make its static share of `m a`, but across the
	# body only its cosine counts, so it carries `m a (b / L) / cos(delta)` to the track moments' 1 %.
	# A tight slow turn, where the cosine is 5 % of it.
	var m := _driven(0.6, 0.0, "rear")
	var turn := BalanceModel.corner(m, 6.0, deg_to_rad(18.0))
	var demand := float(m["mass"]) * float(turn["lat_g"]) * BalanceModel.G * 0.6
	var tilt := 1.0 / cos(deg_to_rad(18.0))
	assert_float(_front_side(turn)).is_between(demand * tilt, demand * (tilt + 0.03))


func test_a_driven_front_carries_side_force_on_its_drive() -> void:
	# The same turn front-driven: the drive's tilt `Fx sin(delta)` carries part of the side force.
	var steer := deg_to_rad(8.0)
	var rear := BalanceModel.corner(_driven(0.6, 0.0, "rear"), CORNER_V, steer)
	var front := BalanceModel.corner(_driven(0.6, 0.0, "front"), CORNER_V, steer)
	var per_g_rear := _front_side(rear) / float(rear["lat_g"])
	var per_g_front := _front_side(front) / float(front["lat_g"])
	assert_float(float(front["drive_front"])).is_greater(100.0)
	assert_float(per_g_front).is_less(per_g_rear)
	# To 5 %: the rest is the two turns' slightly different loads and slips.
	var tilt := float(front["drive_front"]) * sin(steer) / float(front["lat_g"])
	assert_float(per_g_rear - per_g_front).is_equal_approx(tilt, 0.05 * tilt)


func test_the_drive_spends_the_driven_axles_ellipse() -> void:
	# The turn's drive (the front's tilted side force) spends the ellipse of the axle that makes it:
	# per g, the rear's share is higher driven on the rear than on the front.
	var steer := deg_to_rad(8.0)
	var front := BalanceModel.corner(_driven(0.6, 0.1, "front"), CORNER_V, steer)
	var rear := BalanceModel.corner(_driven(0.6, 0.1, "rear"), CORNER_V, steer)
	assert_float(float(rear["drive_rear"])).is_greater(500.0)
	assert_float(float(rear["rear"]) / float(rear["lat_g"])) \
			.is_greater(float(front["rear"]) / float(front["lat_g"]))


func test_the_drive_slip_carries_the_target_on_the_runtime_law() -> void:
	# One law: the slip `corner` solves for gives the target back through `combined_slip_force`, on
	# the rising side and past a side peak alike; a target no slip carries returns the most it pulls.
	var curve := GroundDriveSpec.new().grip_curve
	for side: float in [0.0, 0.05, 0.2]:
		var k := BalanceModel._drive_slip(1500.0, side, 5000.0, 4500.0, curve, 1.0, 0.12)
		var fx := RayWheel.combined_slip_force(k, side, 5000.0, 4500.0, curve, 1.0).x
		assert_float(fx).is_equal_approx(1500.0, 1.5)
	var most := BalanceModel._drive_slip(9000.0, 0.05, 5000.0, 4500.0, curve, 1.0, 0.12)
	assert_float(RayWheel.combined_slip_force(most, 0.05, 5000.0, 4500.0, curve, 1.0).x) \
			.is_less(5000.0)


func test_the_corner_limit_calls_the_front_on_a_front_heavy_body() -> void:
	# Front-heavy, load-sensitive and front-driven: the front saturates first, as `limit` reads it.
	var m := _driven(0.6, 0.1, "front")
	var turn := BalanceModel.corner_limit(m, CORNER_V)
	assert_float(float(turn["margin"])).is_greater(0.0)
	assert_float(float(BalanceModel.limit(m)["margin"])).is_greater(0.0)
	assert_float(float(turn["front"])).is_greater(0.95)
	assert_bool(bool(turn["at_lock"])).is_false()


## A driven front pair for `_split_drive`, inner first as `_corner_wheels` builds it: the inner wheel
## light (`inner_budget` N along it), both at a little side slip.
static func _front_pair(inner_budget: float) -> Array[Dictionary]:
	var pair: Array[Dictionary] = []
	for w: Array in [[true, 10.5, inner_budget], [false, 11.0, 6000.0]]:
		pair.append({"axle": "front", "inner": w[0], "v_long": w[1], "slip_lat": 0.02,
				"budget_long": w[2], "budget_lat": 0.94 * float(w[2]), "lat_peak": 1.0})
	return pair


func test_traction_control_holds_the_light_inner_wheel_and_leaves_its_partner_its_half() -> void:
	# An open diff splits 1600 N evenly; the inner wheel cannot carry its 800 N, so the hold keeps it
	# at TCS_SLIP and takes the rest off, while the outer carries its whole 800 N.
	var m := _driven(0.6, 0.0, "front")
	var pair := _front_pair(700.0)
	BalanceModel._split_drive(m, pair, 1600.0)
	var curve: PackedVector2Array = m["grip_curve"]
	assert_bool(bool(pair[0]["tc"])).is_true()
	assert_float(float(pair[0]["kappa"])).is_equal(RayWheel.TCS_SLIP)
	assert_float(float(pair[0]["target"])).is_equal(800.0)
	assert_bool(bool(pair[1]["tc"])).is_false()
	assert_float(float(pair[1]["target"])).is_equal(800.0)
	assert_float(RayWheel.combined_slip_force(float(pair[1]["kappa"]), 0.02, 6000.0, 5640.0, curve,
			1.0).x).is_equal_approx(800.0, 0.8)


func test_a_lifted_driven_wheel_is_held_and_its_partner_keeps_its_half() -> void:
	# No load, no budget: the wheel spins up to the hold (the runtime's ceiling), carrying nothing.
	var m := _driven(0.6, 0.0, "front")
	var pair := _front_pair(0.0)
	BalanceModel._split_drive(m, pair, 1600.0)
	assert_bool(bool(pair[0]["tc"])).is_true()
	assert_float(float(pair[0]["kappa"])).is_equal(RayWheel.TCS_SLIP)
	assert_float(float(pair[1]["target"])).is_equal(800.0)
	# Without traction control the lifted wheel holds nothing, which is no steady drive.
	m["tcs"] = false
	BalanceModel._split_drive(m, pair, 1600.0)
	assert_bool(bool(pair[0]["tc"])).is_false()


func test_a_biased_diff_sends_the_drive_outward_past_a_wheel_on_its_traction_slip() -> void:
	# The held inner wheel spins at TCS_SLIP over the road, faster than the loaded outer: the slow
	# side is the outer, which takes `bias / (1 + bias)` of the axle's drive.
	var m := _driven(0.6, 0.0, "front")
	(m["front"] as Dictionary)["diff_bias"] = 3.0
	var pair := _front_pair(200.0)
	BalanceModel._split_drive(m, pair, 1600.0)
	assert_bool(bool(pair[0]["tc"])).is_true()
	assert_float(float(pair[0]["target"])).is_equal_approx(400.0, 1e-6)
	assert_float(float(pair[1]["target"])).is_equal_approx(1200.0, 1e-6)
	var spin_in := 10.5 * (1.0 + float(pair[0]["kappa"]))
	assert_float(11.0 * (1.0 + float(pair[1]["kappa"]))).is_less(spin_in)


func test_a_turn_holds_on_a_lifted_driven_wheel_under_traction_control() -> void:
	# A tall body on a stiff front bar and no rear one lifts its inner front before the front
	# saturates: the turn carries on to the front's grip on the outer wheel alone, the rear still
	# holding the body up.
	var m := _driven(0.6, 0.1, "front", 60000.0)
	(m["rear"] as Dictionary)["bar"] = 0.0
	m["h"] = 0.7
	var turn := BalanceModel.corner_limit(m, CORNER_V)
	assert_bool(bool(turn["tips"])).is_false()
	var inner: Dictionary = turn["wheels"][0]
	var outer: Dictionary = turn["wheels"][1]
	assert_float(float(inner["load"])).is_equal(0.0)
	assert_bool(bool(inner["tc"])).is_true()
	assert_float(float(inner["fx"])).is_equal(0.0)
	assert_float(float(outer["fx"])).is_equal_approx(float(outer["target"]),
			1e-3 * float(outer["target"]))
	assert_float(float(turn["front"])).is_greater(0.98)


func test_the_corner_limit_reads_a_tip_under_its_peak() -> void:
	# On a stiff front bar, raise the COM and the model tips under its peak; the plain body never does.
	var m := _driven(0.6, 0.1, "front", 60000.0)
	var low := BalanceModel.corner_limit(m, CORNER_V)
	assert_bool(bool(low["tips"])).is_false()
	assert_float(float(low["tip_g"])).is_greater(float(low["lat_g"]))
	m["h"] = 1.0
	var tall := BalanceModel.corner_limit(m, CORNER_V)
	assert_bool(bool(tall["tips"])).is_true()
	# `tip_g` is where the roll law first reads INF, to its 1e-4 g bisection.
	var tip := float(tall["tip_g"])
	assert_bool(is_finite(BalanceModel.roll_deg(m, tip - 2e-4))).is_true()
	assert_float(BalanceModel.roll_deg(m, tip)).is_equal(INF)
	# Past the tip no turn is steady: the sweep ends on it, its last turn at it (the roll reads the
	# lateral `v r cos(beta)`, a hair under the turn's `v r`).
	assert_str(str(tall["end"])).is_equal("tip")
	assert_float(float(tall["lat_g"])).is_equal_approx(tip, 0.01)
	assert_bool(BalanceModel.corner(m, CORNER_V, float(tall["steer"]) + deg_to_rad(1.0)).is_empty()) \
			.is_true()


func test_a_cold_call_holds_wherever_the_sweep_does() -> void:
	# A tall body whose turn kinks as its inner wheels lift: called cold at any steer the sweep
	# reaches, `corner` winds on to it (halving its step where one fails, as the sweep does) and lands
	# on the turn a call continued from its neighbour finds.
	var m := _driven(0.6, 0.0, "front", 60000.0)
	m["h"] = 1.0
	var top := float(BalanceModel.corner_limit(m, CORNER_V)["steer"])
	var prev := {}
	var steer := deg_to_rad(0.37)
	while steer < top:
		var continued := BalanceModel.corner(m, CORNER_V, steer, prev)
		var cold := BalanceModel.corner(m, CORNER_V, steer)
		assert_bool(cold.is_empty()).override_failure_message(
				"no cold turn at %.2f deg" % rad_to_deg(steer)).is_false()
		if cold.is_empty() or continued.is_empty():
			return
		assert_float(float(cold["lat_g"])).is_equal_approx(float(continued["lat_g"]), 1e-3)
		assert_float(float(cold["beta"])).is_equal_approx(float(continued["beta"]), 1e-4)
		prev = continued
		steer += deg_to_rad(0.37)


func test_roll_steer_in_the_turn_adds_its_angle_to_the_steer() -> void:
	# At one g the tyres need the same slips, so the mean steer rises by the roll-steer angle each
	# axle's suspension roll gives it: the front out of the turn, the rear into it (both understeer).
	var g := 0.5
	for key: String in ["front", "rear"]:
		var m := _driven(0.6, 0.1, "rear")
		var plain := BalanceModel.corner_at(m, CORNER_V, g)
		(m[key] as Dictionary)["roll_steer"] = 0.1
		var steered := BalanceModel.corner_at(m, CORNER_V, g)
		var rolled := BalanceModel._axle_rolled(m, key, BalanceModel._roll_state(m, g))
		var angle := 0.1 * atan(rolled / float((m[key] as Dictionary)["track"]))
		assert_float(float(steered["steer"]) - float(plain["steer"])).is_equal_approx(angle, 0.05 * angle)
	# No coefficient, no angle: the same turn to the bit.
	var bare := _driven(0.6, 0.1, "rear")
	var zeroed := _driven(0.6, 0.1, "rear")
	(zeroed["front"] as Dictionary)["roll_steer"] = 0.0
	(zeroed["rear"] as Dictionary)["roll_steer"] = 0.0
	assert_float(float(BalanceModel.corner(zeroed, CORNER_V, deg_to_rad(6.0))["steer"])) \
			.is_equal(float(BalanceModel.corner(bare, CORNER_V, deg_to_rad(6.0))["steer"]))
	assert_float(float(BalanceModel.corner(zeroed, CORNER_V, deg_to_rad(6.0))["beta"])) \
			.is_equal(float(BalanceModel.corner(bare, CORNER_V, deg_to_rad(6.0))["beta"]))


func test_compliance_steer_in_the_turn_reads_the_rears_own_force() -> void:
	# Each rear wheel's angle is the pure law at its axle's own tyre force, the same on both: the
	# runtime latch's fixed point, to the loop gain squared after the passes. The fore-aft forces
	# across the track yaw the body out of the turn, so that force sits under the rear's equilibrium
	# share of `m a_y`.
	var m := _driven(0.6, 0.1, "rear")
	(m["rear"] as Dictionary)["compliance_steer"] = 0.0625
	var turn := BalanceModel.corner_at(m, CORNER_V, 0.5)
	var fy := 0.0
	for w: Dictionary in turn["wheels"]:
		if w["axle"] == "rear":
			fy += float(w["fy"])
	var patch := -fy / 2.0
	var expected := RayWheel.compliance_steer_angle(patch, patch, 0.0625)
	assert_float(expected).is_greater(0.0)  # into the left turn
	for w: Dictionary in turn["wheels"]:
		if w["axle"] == "rear":
			assert_float(float(w["complied"])).is_equal_approx(expected, 1e-4 * expected)
	var acc_lat := CORNER_V * float(turn["yaw_rate"]) * cos(float(turn["beta"]))
	var share := float(m["mass"]) * acc_lat * float(m["front_arm"]) / float(m["wheelbase"]) / 2.0
	assert_float(absf(patch)).is_less(share)
	assert_float(absf(patch)).is_greater(0.9 * share)


func test_the_turn_carries_the_air_at_its_centre() -> void:
	# At one state: drag along the body on `drag_area`, the side force on `side_area`, as
	# `VehicleMath.air_force` puts them. The centre's height pitches drag's `aero_u * h / L` off the
	# front, and its arm adds the side force's yaw moment.
	var m := _driven(0.6, 0.1, "front")
	m["drag_area"] = 0.65
	m["side_area"] = 4.0
	m["aero_h"] = 0.5
	m["aero_arm"] = 0.0
	var v := 27.0
	var beta := deg_to_rad(-3.0)
	var x := PackedFloat64Array([beta, 0.19, 900.0])
	var low := BalanceModel._corner_state(m, v, deg_to_rad(1.5), x)
	m["aero_h"] = 1.5
	m["aero_arm"] = 0.3
	var high := BalanceModel._corner_state(m, v, deg_to_rad(1.5), x)
	var q_over_v := 0.5 * VehicleMath.AIR_DENSITY * v
	var aero_u := -q_over_v * 0.65 * v * cos(beta)
	var aero_w := -q_over_v * 4.0 * v * sin(beta)
	assert_float(aero_w).is_greater(0.0)  # the outward-slipping body is pushed into the turn
	var shift := 0.0
	for i in 4:
		var w_low: Dictionary = (low["wheels"] as Array)[i]
		var w_high: Dictionary = (high["wheels"] as Array)[i]
		if w_low["axle"] == "front":
			shift += float(w_high["load"]) - float(w_low["load"])
	assert_float(shift).is_equal_approx(aero_u * 1.0 / float(m["wheelbase"]), 1.0)
	assert_float(shift).is_less(0.0)
	# The side force: its share of the lateral balance, and its moment at the arm.
	var bare := m.duplicate(true)
	bare["side_area"] = 0.0
	var plain := BalanceModel._corner_state(bare, v, deg_to_rad(1.5), x)
	assert_float(float((plain["residual"] as PackedFloat64Array)[1]) - float((high["residual"]
			as PackedFloat64Array)[1])).is_equal_approx(-aero_w, 30.0)
	# The arm moves nothing but the yaw balance, by the side force times it.
	var armless := m.duplicate(true)
	armless["aero_arm"] = 0.0
	var centred := BalanceModel._corner_state(armless, v, deg_to_rad(1.5), x)
	assert_float(float((high["residual"] as PackedFloat64Array)[2])
			- float((centred["residual"] as PackedFloat64Array)[2])).is_equal_approx(aero_w * 0.3, 1e-6)
	assert_that(high["residual"][1]).is_equal(centred["residual"][1])


func test_the_rolled_body_moves_every_patchs_arm_inboard() -> void:
	# A left turn rolls the body right about the ground, carrying its COM `h sin(phi)` outboard: each
	# patch's arm about it is `x cos(phi) - h sin(phi)`, the outer's the shorter, at the state's roll.
	var m := _driven(0.6, 0.1, "rear")
	m["drag_area"] = 0.0
	var x := PackedFloat64Array([deg_to_rad(-2.0), 0.4, 600.0])
	var state := BalanceModel._corner_state(m, CORNER_V, deg_to_rad(4.0), x)
	var phi := float(BalanceModel._roll_state(m, CORNER_V * 0.4 * cos(x[0]) / BalanceModel.G)["phi"])
	assert_float(phi).is_greater(0.01)
	var shift := float(m["h"]) * sin(phi)
	for w: Dictionary in state["wheels"]:
		var half := float((m[w["axle"]] as Dictionary)["track"]) / 2.0
		var x_right := -half if bool(w["inner"]) else half
		assert_float(float(w["x"])).is_equal_approx(x_right * cos(phi) - shift, 1e-6)


func test_a_changing_speed_moves_the_turns_balance_and_none_reproduces_it() -> void:
	# `accel` along the path adds `m accel` to the balance along and across it; absent or 0, the
	# steady turn bit for bit.
	var m := _driven(0.6, 0.1, "rear")
	var x := PackedFloat64Array([deg_to_rad(1.0), 0.5, 400.0])
	var steady := BalanceModel._corner_state(m, CORNER_V, deg_to_rad(5.0), x)
	var zero := m.duplicate(true)
	zero["accel"] = 0.0
	assert_that(BalanceModel._corner_state(zero, CORNER_V, deg_to_rad(5.0), x)["residual"]) \
			.is_equal(steady["residual"])
	var turn := BalanceModel.corner_at(m, CORNER_V, 0.4)
	var faster := m.duplicate(true)
	faster["accel"] = 0.2
	var gaining := BalanceModel.corner_at(faster, CORNER_V, 0.4)
	# The drive that also speeds the body up: m accel more at the wheels, near enough.
	assert_float(float(gaining["drive"]) - float(turn["drive"])).is_equal_approx(
			float(m["mass"]) * 0.2, 0.1 * float(m["mass"]) * 0.2)


func test_the_axles_roll_reads_its_rays_until_the_inner_one_lifts() -> void:
	# Both corners loaded, an axle's compressions part by the body's roll over its track. Its inner
	# corner unloaded, the outer holds the compression it lifted at (the bar in series with the
	# hanging inner's spring, `RayWheel.bar_force`) and the inner's link hangs at the bar's hang point
	# (`RayWheel.roll_steer`): the pair holds the difference it lifted at, no step, up to the tip.
	var m := BalanceModel.axles(_spec(0.6, 0.1, 400000.0))
	(m["rear"] as Dictionary)["bar"] = 0.0
	var front: Dictionary = m["front"]
	var track := float(front["track"])
	var state := BalanceModel._roll_state(m, 0.3)
	for key: String in ["front", "rear"]:
		assert_float(BalanceModel._axle_rolled(m, key, state)).is_equal_approx(
				float((m[key] as Dictionary)["track"]) * float(state["phi"]), 1e-6)
	# The lift: bisect the g where the front's transfer reaches its cap.
	var cap := 2.0 * float(front["load"])
	var lo := 0.3
	var hi := 1.5
	for _i in 40:
		var mid := (lo + hi) / 2.0
		if float(BalanceModel._roll_state(m, mid)["front"]) < cap:
			lo = mid
		else:
			hi = mid
	var below := BalanceModel._axle_rolled(m, "front", BalanceModel._roll_state(m, lo))
	var above := BalanceModel._axle_rolled(m, "front", BalanceModel._roll_state(m, hi))
	assert_float(above).is_equal_approx(below, 1e-4)
	# Further on, while the body still stands on its rear, and once it tips: the same difference,
	# though the body's roll over the track runs on past it.
	var spring := float(front["spring"])
	var bar := float(front["bar"])
	var lifted := cap / (spring + 2.0 * bar)
	var tip := BalanceModel.tip_g(m)
	var late := BalanceModel._roll_state(m, (hi + tip) / 2.0)
	assert_float(track * float(late["phi"])).is_greater(lifted)
	assert_float(BalanceModel._axle_rolled(m, "front", late)).is_equal_approx(lifted, 1e-9)
	assert_float(BalanceModel._axle_rolled(m, "front", BalanceModel._roll_state(m, tip + 0.1))) \
			.is_equal_approx(lifted, 1e-9)


func test_corner_at_lands_on_the_asked_g_and_is_empty_past_the_peak() -> void:
	var m := _driven(0.6, 0.1, "rear")
	for g: float in [0.3, 0.6]:
		assert_float(float(BalanceModel.corner_at(m, CORNER_V, g)["lat_g"])).is_equal_approx(g, 1e-3)
	var peak := float(BalanceModel.corner_limit(m, CORNER_V)["lat_g"])
	assert_bool(BalanceModel.corner_at(m, CORNER_V, peak + 0.05).is_empty()).is_true()


func test_k_curve_is_corner_at_s_k_ascending_to_the_peak() -> void:
	var m := _driven(0.6, 0.1, "rear")
	var curve := BalanceModel.k_curve(m, CORNER_V)
	assert_int(curve.size()).is_greater(3)
	var wheelbase := float(m["wheelbase"])
	# `corner_at` bisects the steer, and lands past the asked g where a probe fails (a kink); only a
	# landing on the same g is the same turn (7 of 22 here, the low-g ones among them). Newton from another guess settles
	# up to ~0.003 deg/g off it here (the TC hold's branch); 0.01 deg/g moves a reference yaw <0.5 %.
	var same := 0
	for i in curve.size():
		if i > 0:
			assert_float(curve[i].x).is_greater(curve[i - 1].x)
			assert_float(curve[i].y).is_greater_equal(curve[i - 1].y)
		var at := BalanceModel.corner_at(m, CORNER_V, curve[i].x)
		if absf(float(at["lat_g"]) - curve[i].x) > 1e-5:
			continue
		same += 1
		var k := rad_to_deg((float(at["steer"]) - wheelbase * float(at["yaw_rate"]) / CORNER_V)
				/ float(at["lat_g"]))
		assert_float(curve[i].y).is_equal_approx(k, 0.01)
	assert_int(same).is_greater_equal(3)
	assert_float(curve[0].x).is_greater_equal(BalanceModel.K_CURVE_MIN_G)
	var peak := float(BalanceModel.corner_limit(m, CORNER_V)["lat_g"])
	assert_float(curve[curve.size() - 1].x).is_less_equal(peak + 1e-6)
	assert_bool(BalanceModel.k_curve({}, CORNER_V).is_empty()).is_true()


func test_a_right_turn_is_not_modelled() -> void:
	# `corner` is a left turn on a steer >= 0; the pass's right turn is its mirror.
	var m := _driven(0.6, 0.1, "rear")
	assert_bool(BalanceModel.corner(m, CORNER_V, -0.05).is_empty()).is_true()


## `_spec` at 40 % front with no bar and a swinging front axle (stop `stop_deg`); `stiff` > 0 sets
## both axles' springs to it (N/m), the rigid limit.
func _swing_spec(stop_deg: float, stiff := 0.0) -> VehicleSpecScript:
	var spec := _spec(0.4, 0.0, 0.0)
	spec.ground_drive.front_axle_swing_deg = stop_deg
	if stiff > 0.0:
		spec.ground_drive.spring_rate = stiff
		spec.ground_drive.spring_rate_rear = stiff
	return spec


## The front's share of the side force at `lat_g` (N), `m a_y b / L`.
func _front_side_share(m: Dictionary, lat_g: float) -> float:
	var wheelbase := float(m["wheelbase"])
	return float(m["mass"]) * BalanceModel.G * lat_g * (wheelbase - float(m["front_arm"])) / wheelbase


## The g (rigid limit) at which the rear inner wheel lifts on the stability triangle: the tip axis
## from the rear outer patch to the pivot passes `(t_r / 2) a / L` outboard of the COM and
## `h_p b / L` over the road under it.
func _triangle_g(m: Dictionary) -> float:
	var wheelbase := float(m["wheelbase"])
	var a := float(m["front_arm"])
	return float((m["rear"] as Dictionary)["track"]) / 2.0 * a / wheelbase \
			/ (float(m["h"]) - float((m["front"] as Dictionary)["pivot_h"]) * (wheelbase - a) / wheelbase)


## The front's load times its pivot's height (N*m per rad): what the swinging front's load takes
## off the rolled weight's moment (`BalanceModel._roll_state`).
func _pivot_w(m: Dictionary) -> float:
	var f: Dictionary = m["front"]
	return 2.0 * float(f["load"]) * float(f["pivot_h"])


## The front's free beam's transfer (N) at `lat_g`: its tilt on its own tyres under the pivot's
## moment, its load at the pivot.
func _free_front(m: Dictionary, lat_g: float) -> float:
	var f: Dictionary = m["front"]
	var k_f := BalanceModel._roll_stiffness(f)
	var pivot_m := _front_side_share(m, lat_g) * float(f["pivot_h"])
	return 2.0 * pivot_m * k_f / ((k_f - _pivot_w(m)) * float(f["track"]))


func test_inside_its_stop_a_swinging_front_carries_only_its_pivots_moment() -> void:
	var m := BalanceModel.axles(_swing_spec(10.0))
	var f: Dictionary = m["front"]
	var g := 0.1
	var state := BalanceModel._roll_state(m, g)
	var pivot_m := _front_side_share(m, g) * float(f["pivot_h"])
	assert_float(float(state["front"])).is_equal_approx(_free_front(m, g), 1e-3)
	# The rear's springs hold the rest of the moment, the rolled COM's weight with it less what the
	# front's load takes at the pivot.
	var weight_h := float(m["mass"]) * BalanceModel.G * float(m["h"])
	var phi := float(state["phi"])
	assert_float(float(state["rear"]) * float((m["rear"] as Dictionary)["track"]) / 2.0) \
			.is_equal_approx(weight_h * (g + phi) - _pivot_w(m) * phi - pivot_m, 1e-2)


func test_inside_its_stop_the_side_force_and_the_weight_share_one_lever() -> void:
	# The body rolls about the line from the rear's ground centre to the pivot: the side force and
	# the rolled weight both act on the COM's height over it, `h - h_p b / L`.
	var m := BalanceModel.axles(load("res://src/vehicles/kenney/tractor-kenney_spec.tres"))
	var wheelbase := float(m["wheelbase"])
	var lever := float(m["h"]) - float((m["front"] as Dictionary)["pivot_h"]) \
			* (wheelbase - float(m["front_arm"])) / wheelbase
	var weight := float(m["mass"]) * BalanceModel.G
	for g: float in [0.1, 0.3, 0.5]:
		var phi_one := weight * g * lever / (BalanceModel._roll_stiffness(m["rear"]) - weight * lever)
		assert_float(float(BalanceModel._roll_state(m, g)["phi"])).is_equal_approx(phi_one,
				1e-4 * phi_one)
	assert_float(BalanceModel.lltd(m)).is_less(BalanceModel.lltd(BalanceModel.axles(
			_spec(0.4, 0.0, 0.0))))


func test_the_front_takes_up_roll_without_a_step_at_its_stop() -> void:
	var m := BalanceModel.axles(_swing_spec(0.5))
	var past := func(g: float) -> bool:
		var front := float(BalanceModel._roll_state(m, g)["front"])
		return front > _free_front(m, g) * (1.0 + 1e-6)
	var lo := 0.0
	var hi := 0.5
	assert_bool(bool(past.call(hi))).is_true()
	for _i in 50:
		var mid := (lo + hi) / 2.0
		if bool(past.call(mid)):
			hi = mid
		else:
			lo = mid
	var below := BalanceModel._roll_state(m, hi - 1e-5)
	var above := BalanceModel._roll_state(m, hi + 1e-5)
	assert_float(float(above["front"])).is_equal_approx(float(below["front"]),
			1e-3 * float(below["front"]))
	assert_float(float(above["phi"])).is_equal_approx(float(below["phi"]), 1e-3 * float(below["phi"]))


func test_on_stiff_tyres_the_rear_inner_lifts_on_the_stability_triangle() -> void:
	var m := BalanceModel.axles(_swing_spec(2.0, 1e9))
	var cap_r := 2.0 * float((m["rear"] as Dictionary)["load"])
	var lo := 0.0
	var hi := 2.0
	for _i in 50:
		var mid := (lo + hi) / 2.0
		var state := BalanceModel._roll_state(m, mid)
		if is_finite(float(state["phi"])) and float(state["rear"]) < cap_r * (1.0 - 1e-9):
			lo = mid
		else:
			hi = mid
	assert_float(hi).is_equal_approx(_triangle_g(m), 1e-3)


func test_past_its_stop_a_rolled_body_tips_on_the_wider_base() -> void:
	# The rear inner lifted, the body rolls on to the stop and the front's outer patch takes over:
	# it tips once both inner wheels are off, `(t_r a + t_f b) / (2 L h)` less the stop's own roll,
	# of which the front's load at the pivot takes back `pivot_w / (m g h)`.
	var m := BalanceModel.axles(_swing_spec(2.0, 1e9))
	assert_float(_trapezoid_g(m, 2.0)).is_greater(_triangle_g(m))
	assert_float(BalanceModel.tip_g(m)).is_equal_approx(_trapezoid_g(m, 2.0), 2e-3)
	# A stop wide enough to roll the COM past that base tips the body at the rear's first lift.
	var wide := BalanceModel.axles(_swing_spec(15.0, 1e9))
	assert_float(_trapezoid_g(wide, 15.0)).is_less(_triangle_g(wide))
	assert_float(BalanceModel.tip_g(wide)).is_equal_approx(_triangle_g(wide), 2e-3)


## The g (rigid limit) at which a body rolled on to its `stop_deg` stop tips on the trapezoid.
func _trapezoid_g(m: Dictionary, stop_deg: float) -> float:
	var wheelbase := float(m["wheelbase"])
	var a := float(m["front_arm"])
	var weight_h := float(m["mass"]) * BalanceModel.G * float(m["h"])
	return (float((m["rear"] as Dictionary)["track"]) * a
			+ float((m["front"] as Dictionary)["track"]) * (wheelbase - a)) / (2.0 * wheelbase
			* float(m["h"])) - deg_to_rad(stop_deg) * (1.0 - _pivot_w(m) / weight_h)
