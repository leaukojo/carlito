# Same hatch, different converter stall torque ratio

At d4bf224, follow the [architecture study](2026-12-29-architecture.md)
and [bridge baseline](2027-01-01-bridge-baseline.md). **The 2.0 trial
fails the existing brake hold requirement.** A private change works with
the present solver, but a valid scalar alone cannot certify a build.

[Pilot follow-up](2027-01-01-hatch-pilot.md) repeats the comparison on
4.7.1. The drivetrain constructs a converter that owns its capacity and
idle band. Its tick preparation supplies the ratio for both TC and the
wheel solve. The brake result and private build limits below still apply.

## What changed on the strip

Godot 4.7.2 stable Linux, 60 Hz, bare full-grip plane, hatchback-sports,
stock aids. After 90 ticks on the brake in manual D1, floor the pedal at
tick 0, command D2 at 108 and lift at 240. Sample after BaseVehicle.
A/B pairs are stock 1.0 / trial 2.0. Speeds in rpm, torques in N·m.

| Tick | Crank | Driven shaft | Gearbox input equivalent | Crank coupling torque | Axle torque | Max driven tyre slip |
|---|---|---|---|---|---|---|
| −1 held idle | 893/893 | 0/0 | 0/0 | 8.46/8.46 | 144/288 | 0/0 |
| 5 launch | 1410/1411 | 3.91/7.79 | 74/147 | 35/34 | 596/1117 | .032/.063 |
| 30 | 2470/2495 | 53.54/60.45 | 1012/1143 | 166/165 | 2816/4235 | .12/.12 |
| 107 | 4441/4601 | 234.95/243.46 | 4441/4601 | 153/153 | 2594/2597 | .12/.12 |
| 108 shift | 4353/4511 | 237.32/245.83 | 2894/2997 | 203/203 | 2230/2232 | .12/.12 |
| 299 coast | 5481/5551 | 449.55/455.26 | 5481/5551 | −34/−35 | −463/−467 | .026/.025 |

Use [MeasureRig.shaft_omega](2027-01-01-shaft-speed.md) times engaged
overall ratio for turbine-equivalent speed. During handover this is
the incoming gear's synchronous speed, with no separate turbine state.
Crank minus that speed at tick 30 was 1459/1353 rpm. The extra axle
torque at low speed falls away as the speed ratio rises. Once locked
at 107, axle / coupling torque is about 17.01 for both (4.5 × 4.2 ×
0.9). TC active on 93/99 of 108 launch ticks, peak slip .12 in both.
At lift the forward body speeds were 18.41/18.67 m/s. This measures
one traction-controlled launch, no general acceleration ranking.

First LOCKED at 76/73, first absolute gap below 1 rpm while locked
at 78/74. Stock still had 138.5 rpm gap at 76. TorqueConverter.solve
tests capacity headroom and the converter path still ran that tick.
Keep the state flag and measured gap separate. Both entered slipping
handover at 108 with converting false and locked again at 121.
Full pedal at 108 yielded only .587/.574 applied throttle.

## Constraint exposed by the second build

Drivetrain.stall_axle_torque at full fuel rises from 3057 to 6114 N·m.
BrakeSizing.stall_hold_margin goes from INF (no net pushing wheel)
to 0.773, below the 1.0 minimum in test_vehicle_catalog. Confirmed
with the existing parked pass, both pedals full in D1, TC off for
both. Stock HOLDS 0.000 m in 10 s at 2375 rpm. Trial CREEPS 2.753 m,
peak 0.311 m/s, ending at 2425 rpm. Neither printed brake override.
Read verdicts even on exit 0.

- Rig.spawn calls prep before add_child. Copy VehicleSpec and
  GroundDriveSpec there. The catalog and retained builds stayed distinct
  at those two levels. Nested resources such as the tyre remain shared
  and read-only here. A fresh private stock spawn after B exactly
  reproduced all 390 sampled rows of A. Same-body respawn replaced the
  drivetrain and retained each build, including B. It resets existing
  wheels. Returning to stock used a new body.
- Construct each drivetrain anew. Cached road radius, capacity coefficient
  and idle/stall band have unchanged inputs here. Rebuild for relevant
  geometry or engine changes. Per-tick converter ratio and TC torque
  bound follow the new law. Recheck stall drive and brake margin for
  each build. Freeze brakes, tyre fit, chassis, engine, gearing, lock
  schedule and authored ESC tables. The parked host's reference K
  rebuild matched the ten shipped points for both. Reassess tables
  for chassis/load changes. No brake resizing or lateral validation.
- WheelDrive.tick and Drivetrain.couple exchange trial torques and
  wheel speeds within the tick. Keep the [coupled solve](2027-01-01-coupling.md).
  A spawn-time check could reject this combination cheaply, or an
  experiment could allow a labelled failure for teaching. Matching
  brakes would change another variable and require brake balance and
  stopping checks. Leave that choice open. This case alone gives no
  reason to split every part or run more sweeps.

The rig feeds the local bridge stash before routing. It cannot prove
producer freshness across RETRY. Attempt lifetime, expiry and rearm
remain paired decisions. These are internal tick observations. Keep
truth, routed demand, actuation and [sensor readings](2026-12-29-sensor-fidelity.md)
distinct, including frames, time and validity. No Web, peer, hardware,
real CAN or full-suite rerun.

## Reproduce

From an imported checkout with a debug editor binary in PATH, run
this Bash block. It stages temporary scenes using the measurement
scene shell. Require PASS, no script errors and both stall verdicts.
Rows give run, tick, gear, crank, shaft, synchronous rpm, gap, coupling
and axle torque, slip, state (1 slipping, 2 locked), converting, TC,
applied throttle and forward m/s. The private torque field is a probe
of this revision only.

```bash
set -e
note=.claude/review_journal/sessions/hatch-converter.md
tmp=$(mktemp -d ./hatch.XXXXXXXX)
for pass in replay hold; do
  awk -v pass="$pass" '$0 == "# " pass {copy=1; next} /^\x60\x60\x60/ {copy=0} copy' "$note" > "$tmp/$pass.gd"
  sed -e 's/ uid="[^"]*"//g' -e "s@res://tools/measure_vehicles.gd@res://${tmp#./}/$pass.gd@" tools/measure_vehicles.tscn > "$tmp/$pass.tscn"
done
run=(godot --headless --fixed-fps 60 --path . --quit-after 1300)
"${run[@]}" "$tmp/replay.tscn"
for scene in tools/measure_vehicles.tscn "$tmp/hold.tscn"; do
  "${run[@]}" "$scene" -- hatchback-sports 20 stall
done
rm "$tmp"/{replay,hold}.{gd,tscn}
rmdir "$tmp"
```

```gdscript
# replay
extends Node3D

const Rig := preload("res://tools/measure_rig.gd")
const HATCH := "hatchback-sports"
const RATIOS := [1.0, 2.0, 1.0]
var stock := Rig.Catalog.spec_of(HATCH)
var builds: Array[VehicleSpec] = []
var car: BaseVehicle
var run := 0
var tick := -90
var traces := [[], [], []]


func _ready() -> void:
	process_physics_priority = 1 # Sample after BaseVehicle, queue the next router command.
	assert(Engine.physics_ticks_per_second == 60)
	var ground := Rig.add_ground(self, "Ground", 500.0)
	assert(ground != null)


func _prepare(body: BaseVehicle) -> void:
	assert(body.spec == stock)
	Rig.own_ground_drive(body)
	var spec := body.spec
	for other in builds + [stock]:
		assert(spec != other and spec.ground_drive != other.ground_drive)
	if run == 1:
		spec.converter_stall_ratio = 2.0
	builds.append(spec)


func _physics_process(_delta: float) -> void:
	if car == null:
		car = Rig.spawn(self, HATCH, _prepare) as BaseVehicle
		Rig.place(car, Transform3D(Basis.IDENTITY, Vector3.UP * car.rest_ride_height()))
		InputRouter.set_manual_gearbox(true)
		var s := car.spec
		assert(car.drivetrain.spec == s and s == builds[run])
		print("build ", run, " stall Nm ", Drivetrain.stall_axle_torque(s),
				" hold ", BrakeSizing.stall_hold_margin(s))
	else:
		_sample()
		tick += 1
		if tick == 300:
			var previous := car.drivetrain
			car.respawn()
			assert(car.drivetrain != previous and car.drivetrain.spec == builds[run])
			assert(car.spec.converter_stall_ratio == RATIOS[run])
			Rig.free_body(self, car)
			car = null
			run += 1
			tick = -90
			if run == RATIOS.size():
				assert(traces[0] == traces[2] and traces[0] != traces[1])
				print("PASS stock replay")
				get_tree().quit()
			return
	Rig.drive(100.0 if tick >= 0 and tick < 240 else 0.0,
			100.0 if tick < 0 else 0.0, 0.0, false, 1 if tick < 108 else 2)


func _sample() -> void:
	assert(stock.converter_stall_ratio == 1.0)
	for i in builds.size():
		assert(builds[i].converter_stall_ratio == RATIOS[i])
	var cmd := InputRouter.get_vehicle_input()
	assert(cmd.steer == 0.0 and cmd.key == 3 and not cmd.handbrake)
	assert(cmd.throttle == (1.0 if tick >= 0 and tick < 240 else 0.0))
	assert(cmd.brake == (1.0 if tick < 0 else 0.0))
	assert(not cmd.gear_auto and cmd.gear_request == (1 if tick < 108 else 2))
	var dt := car.drivetrain
	assert(dt.gear_byte == cmd.gear_request)
	var shaft := Rig.shaft_omega(car.drive) * Drivetrain.RADS_TO_RPM
	var sync := shaft * Drivetrain.ratio_for_byte(car.spec, dt.gear_byte)
	var slip := 0.0
	var tc := false
	for w in car.wheels:
		if w.driven:
			slip = maxf(slip, w.slip)
			tc = tc or w.tcs_active
	var row := [tick, dt.gear_byte, dt.rpm, shaft, sync, dt.rpm - sync,
			dt.coupling_torque, dt._axle_torque, slip, dt.coupling_state,
			dt.converting, tc, dt.applied_throttle, -car.linear_velocity.z]
	traces[run].append(row)
	print("row ", run, " ", row)
```

```gdscript
# hold
extends "res://tools/measure_vehicles.gd"


func _spec_overrides(car: BaseVehicle) -> void:
	MeasureRig.own_ground_drive(car)
	car.spec.converter_stall_ratio = 2.0
```
