extends Node
## InputRouter autoload — merges input sources into one normalized VehicleInput. All
## arbitration lives here: brake > accel > handbrake; bridge-active, gear-owns-direction.
## Sources pass Dictionary[StringName, Variant]; arbitrate_* are pure/static. Toggle owners
## (_lights, _pto, _armed, etc.) live here so keyboard and touch share state. Vehicles never
## know which source is active.

const KEY_LOCK := 1
const KEY_ON := 2
const KEY_IGNITION := 3

const GEAR_N := 0x00
const GEAR_D1 := 0x01
## The tallest drive byte, the bus's (`Drivetrain.TOP_GEAR`).
const GEAR_TOP := Drivetrain.TOP_GEAR
const GEAR_R := 0xFF
## P: a byte RAMN never sends, so every byte it does send keeps its meaning (`Drivetrain.GEAR_P`;
## a body without a park pawl reads it as N).
const GEAR_P := 0xFE
## `arbitrate_local`'s `manual_gear` when the local driver drives automatic (no byte is ever -1).
const LOCAL_AUTOMATIC := -1

## One press of a hand-throttle step key moves it this far (0..1).
const HAND_THROTTLE_STEP := 0.1

## m/s below which S (held with no accel) swaps D->R and W swaps R->D.
const REVERSE_ENGAGE_SPEED := 0.5

## Brake-throttle override, an engine ECU's (honest model): with both pedals held in a gear, the
## brake wins once the body moves faster than this (m/s). A wheel stays put only if its own brake
## beats its own drive, and in gear 1 a rear-driven van's or truck's converter stall torque is 3-4x
## its driven axle's grip-sized brake (docs/vehicles.md). A standstill press still revs (a stall
## test); past this speed the throttle cuts, and stays cut until either pedal lifts.
const BRAKE_OVERRIDE_SPEED := 1.0

## Auto hold, for the local path: keys, touch and gamepad (`auto_hold`), on only by the AUTO HOLD
## setting (`set_auto_hold_on`): at a standstill in a drive gear with no throttle, the foot brake
## holds at this application until the throttle asks to move, so a converter body never creeps off
## while the pedals are up. The whole service brake.
const AUTO_HOLD_BRAKE := 1.0

## Cycle lengths, declared once in a leaf module (router must not depend on a vehicle
## class, so these can't be read off RefuseBody.Cmd / DroneBus.NODES / DroneModes directly).
const Counts := preload("res://src/input/subsystem_counts.gd")
const Cycles := preload("res://src/input/cycles.gd")
const BODY_CMD_COUNT := Counts.BODY_CMD
const SHEET_DETENT_COUNT := Counts.SHEET_DETENTS

const LocalSource := preload("res://src/input/sources/local_source.gd")
const PadSource := preload("res://src/input/sources/pad_source.gd")
const BridgeSource := preload("res://src/input/sources/bridge_source.gd")
const KeyShaper := preload("res://src/input/key_shaper.gd")


var _local_source := LocalSource.new()
var _pad_source := PadSource.new()
var _bridge_source := BridgeSource.new()
var _touch_source: Object = null  ## optional on-screen source (touch_controls.gd), if present
var _vehicle: Node3D = null
var _current := VehicleInput.new()
## The keyboard's shaped steer and the two shaped local pedals (KeyShaper), owned here like the
## toggles. Zero whenever local input is not being polled, so it never resumes mid-travel.
var _key_steer := 0.0
var _pedal_accel := 0.0
var _pedal_brake := 0.0
## How much of KeyShaper's timing applies (the KEY RESPONSE setting), set by the shell.
var _key_softening := KeyShaper.DEFAULT_SOFTENING
## The player's TRACTION CONTROL setting, set by the shell: local driving only (the bridge sends
## its own `tcs_off`).
var _local_tcs_off := false
## The player's STABILITY CONTROL setting, set by the shell: local driving only, like `tcs_off`.
var _local_esc_off := false
## The LAB's ANTI-LOCK BRAKES switch (pause ▸ SANDBOX), set by the shell: session-only, whoever
## drives (`_apply_lab`), and never in a challenge nor on a body without ABS (`lab_raw`). Driver
## state: a respawn and a body change keep it.
var _lab_abs_off := false
## The LAB's DIFFERENTIALS switch (`VehicleInput.AxleDiff`), as `_lab_abs_off`.
var _lab_axle_diff := VehicleInput.AxleDiff.STOCK
## The LAB's STEERING switch (true = PARALLEL), as `_lab_abs_off`.
var _lab_parallel_steer := false
var _brake_override := false  ## latched by `brake_override`, both sources alike
## The player's AUTO HOLD setting, set by the shell. Off by default: a real car's auto hold is a
## button the driver turns on, and off is where converter creep and roll-back are felt.
var _auto_hold_on := false
var _auto_hold := false  ## latched by `auto_hold`, local path only (keys, touch, gamepad; no bridge live)
var _lights := 1  ## headlight level owned here so keyboard + touch share one state
## Local parking-brake latch, flipped by its key, the pad's R1 and touch HAND; `handbrake` reads the
## stronger of it and the held control. Airframe state: `reset_vehicle_cycles` releases it.
var _parking_brake := false
# Local tractor implement state, owned here so keyboard + touch share it; bridge path ignores these.
var _hitch_up := true  ## true = raised (transport), toggled by the local hitch key
var _pto := false      ## local PTO engage, toggled by the local PTO key
var _pto_mode := 0     ## local PTO speed (contract 'pto_mode': 0 = 540, 1 = 1000), cycled by its key
## Local hand throttle, 0..1 (contract 'hand_throttle'), stepped by its two keys and set by the PTO
## preset key. Driver state like _pto: it persists across a respawn and a body change (a body
## without an all-speed governor ignores it, `PedalMap.demand`).
var _hand_throttle := 0.0
## Local hydraulic-remote spool, toggled by the local SCV key; shut is the default resting state.
## Has a key because the SCV is the drawbar tipping trailer's only control (no key = no way to tip
## it locally). Not proportional: 0 or 1, and the far end slews (GATE_TRAVEL_TIME / TIP_TRAVEL_S)
## to match the bridge's percentage ramp without a keyboard axis.
var _scv := false      ## local SCV spool open, toggled by the local SCV key
var _diff_lock := false   ## local rear diff lock, toggled by the local diff-lock key
var _fwd_drive := false   ## local MFWD engage, toggled by the local MFWD key
var _armed := false    ## local drone motor arm, toggled by the local arm key (like _pto)
var _flaps_down := false  ## local plane flaps extended, toggled by the local flaps key
## Drone cargo hook, owned here like _pto so key and touch share one switch. Released is the
## default: spawning with HOLD commanded would grab the first crate hovered over.
var _hardpoint := false   ## local hook HOLD command, toggled by the local hardpoint key
## Local DroneCAN failure injection, cycled (more than two states). Contract 'node_fail'; 0 = every
## node online. Bridge path ignores it — sloppyCAN is authoritative there.
var _node_fail := 0       ## bit i = DroneBus roster index i is off the bus
## Local flight-mode request, cycled (five positions). Contract 'flight_mode'; 0 = STABILIZE, the
## hand-flown default. Bridge path ignores it.
var _flight_mode := 0     ## DroneModes ladder position, cycled by the local flight-mode key (Z)
## Local autopilot request, cycled (two positions). Contract 'nav_mode'; 0 = STANDBY, the
## hand-steered default. Bridge path ignores it. There is no local `heading_cmd` beside it — no
## keyboard types a bearing, so a locally-engaged pilot holds the heading it captured on engage.
var _nav_mode := 0        ## BoatAutopilot ladder position, cycled by the local autopilot key (2)
## Local sheet request, cycled (SHEET_DETENT_COUNT detents). Contract 'sheet'; 0 = hauled in hard.
## Owned here like _lights and _pto so keyboard and touch share one switch. Bridge path ignores it
## and may send any value in the range — the detents exist only because a keyboard has no axis.
var _sheet := 0           ## detent index, walked by the local sheet key (3)
## Raised by default so a locally-driven train spawns able to move; lowering it cuts traction.
var _pantograph := true   ## local train pantograph raised, toggled by the local pantograph key
var _doors := false       ## local train door open request, toggled by the local doors key
## Local refuse body command, cycled (Idle -> Lift -> Dump -> Lower -> Idle). Owned here like
## _pto; bridge path ignores it. Position count is BODY_CMD_COUNT.
var _body_cmd := 0        ## RefuseBody.Cmd, contract 'body_cmd'
## Seconds the "ignition off" notice stays up — long, since the driver must go move the key.
const IGNITION_NOTICE_DWELL_S := 20.0
## Const because it is raised and cleared by text match — see GameState.notice_cleared.
const IGNITION_NOTICE_TEXT := "IGNITION OFF - MOVE THE ENGINE KEY"

## Edge latch for the "ignition off" notice — see _warn_if_ignition_off.
var _ignition_warned := false
## Raised sticky and cleared by text match, like the ignition notice.
const FALLBACK_NOTICE_TEXT := "NO DRIVING CONTROLS FROM SLOPPYCAN - LOCAL CONTROLS DRIVE"
## Edge latch for the fallback notice — see _set_fallback_notice.
var _fallback_warned := false
## Raised sticky while the local manual box sits in N under a near-full accelerator, cleared by
## text match; the shell names the device's shift-up control beside it (`Boot.neutral_notice`).
const NEUTRAL_NOTICE_TEXT := "NEUTRAL GEAR SELECTED"
## The accelerator past which N reads as a mistake rather than a blip of the throttle.
const NEUTRAL_NOTICE_PEDAL := 0.9
## Edge latch for the neutral notice — see _set_neutral_notice.
var _neutral_warned := false
## This tick's answer to "who drives": true while the bridge's values drive the vehicle outright.
## False with no bridge and in fallback (a live bridge carrying no driving control).
var _bridge_drives := false

## Set by the shell for a challenge attempt: local and touch are never merged, and with no live
## bridge the vehicle gets `locked_idle()`. A live bridge drives exactly as it does in free play.
var _bridge_only := false
## Debug-build override that lets the keyboard drive a challenge anyway (BootParams.challenge_keys),
## so a course can be authored and checked without sloppyCAN. Never true in a release export.
var _dev_keys := false
const DEV_KEYS_NOTICE_TEXT := "DEV: KEYBOARD DRIVES THIS CHALLENGE"
const KEYS_LOCKED_NOTICE_TEXT := "LOCAL DRIVING OFF IN CHALLENGES - DRIVE OVER SLOPPYCAN"
## The driving actions (keys and the pad's axes) whose press raises KEYS_LOCKED_NOTICE_TEXT under
## the lock.
const DRIVING_ACTIONS: Array[StringName] = [&"accel", &"brake_reverse", &"steer_left", &"steer_right"]
## Gearbox mode, set by the shell (vehicle selector in free play, ChallengeDef.transmission in an
## attempt). It decides how `arbitrate_bridge` reads the gear byte and, with no bridge live, whether
## the local driver shifts by hand (`_local_gear`). A live bridge's gearbox wins: in fallback local
## input drives automatic.
var _manual_gearbox := false
## The local driver's manual gear (R, N, D1 .. the body's top), stepped by the shift edges while
## `_manual_gearbox` holds and no bridge is live. Airframe state: `reset_vehicle_cycles` puts it in N.
var _local_gear := GEAR_N
## The local manual gear acted last tick: on the tick it starts to (MANUAL picked, the bridge gone)
## it is seeded afresh (`local_gear_seed`), so the box never jumps to a stale gear.
var _local_gear_live := false


func _ready() -> void:
	_dev_keys = BootParams.challenge_keys()


func set_bridge_only(on: bool) -> void:
	_bridge_only = on
	if on and _dev_keys:
		GameState.notice.emit(DEV_KEYS_NOTICE_TEXT, 0.0)


func set_manual_gearbox(on: bool) -> void:
	_manual_gearbox = on


func manual_gearbox() -> bool:
	return _manual_gearbox


func set_key_softening(amount: float) -> void:
	_key_softening = clampf(amount, 0.0, 1.0)


func key_softening() -> float:
	return _key_softening


func set_local_tcs_off(off: bool) -> void:
	_local_tcs_off = off


func local_tcs_off() -> bool:
	return _local_tcs_off


func set_local_esc_off(off: bool) -> void:
	_local_esc_off = off


func local_esc_off() -> bool:
	return _local_esc_off


func set_lab_abs_off(off: bool) -> void:
	_lab_abs_off = off


func lab_abs_off() -> bool:
	return _lab_abs_off


func set_lab_axle_diff(mode: VehicleInput.AxleDiff) -> void:
	_lab_axle_diff = mode


func lab_axle_diff() -> VehicleInput.AxleDiff:
	return _lab_axle_diff


func set_lab_parallel_steer(on: bool) -> void:
	_lab_parallel_steer = on


func lab_parallel_steer() -> bool:
	return _lab_parallel_steer


## The LAB switches as they reach a tick's input (`abs_off`, `axle_diff`, `parallel_steer`), pure
## for tests: stock under the challenge lock, dev keys included, so an attempt always drives the
## stock hardware (`Boot._fit_tyre`'s rule), and stock on a body without the hardware (`caps`,
## `BaseVehicle.vehicle_capabilities`), so a switch kept through a body change never acts, nor
## cascades (`lab_cascade`), on hardware the new body lacks.
static func lab_raw(abs_off: bool, axle_diff: VehicleInput.AxleDiff, parallel_steer: bool,
		caps: Dictionary, bridge_only: bool) -> Dictionary[StringName, Variant]:
	var live := not bridge_only
	var out: Dictionary[StringName, Variant] = {
		&"abs_off": live and abs_off and bool(caps.get("abs", false)),
		&"axle_diff": axle_diff if live and bool(caps.get("axle_diff", false))
				else VehicleInput.AxleDiff.STOCK,
		&"parallel_steer": live and parallel_steer and bool(caps.get("ackermann", false)),
	}
	return out


## The LAB switches onto a bridge-arbitrated `_current`, cascade included: they are the machine's
## hardware, not a driver's control, so they act whoever drives.
func _apply_lab() -> void:
	var lab := lab_raw(_lab_abs_off, _lab_axle_diff, _lab_parallel_steer, _vehicle_caps(),
			_bridge_only)
	_current.abs_off = bool(lab[&"abs_off"])
	_current.axle_diff = int(lab[&"axle_diff"]) as VehicleInput.AxleDiff
	_current.parallel_steer = bool(lab[&"parallel_steer"])
	lab_cascade(_current)


func _vehicle_caps() -> Dictionary:
	return _vehicle.call(&"vehicle_capabilities") \
			if _vehicle != null and _vehicle.has_method(&"vehicle_capabilities") else {}


## A chassis or its current attachment can supply a control. Share this
## union with the shell so an unavailable key cannot arm a later attachment.
static func add_fitted_controls(vehicle: Node3D, caps: Dictionary) -> void:
	if vehicle == null:
		return
	for method: StringName in [&"vehicle_capabilities", &"attachment_controls"]:
		if vehicle.has_method(method):
			var extra: Dictionary = vehicle.call(method)
			for k in extra:
				caps[k] = bool(caps.get(k, false)) or bool(extra[k])


## Gate presses only. A setting made with the control available stays with the driver.
func _apply_implement_edges(raw: Dictionary[StringName, Variant]) -> void:
	var hitch := bool(raw.get(&"hitch_toggle", false))
	var pto := bool(raw.get(&"pto_toggle", false))
	var body := bool(raw.get(&"body_cmd_toggle", false))
	if not (hitch or pto or body):
		return
	var caps := {}
	add_fitted_controls(_vehicle, caps)
	if hitch and caps.get("lift", false):
		_hitch_up = not _hitch_up
	if pto and caps.get("pto", false):
		_pto = not _pto
	if body and caps.get("body_cmd", false):
		_body_cmd = Cycles.body_cmd(_body_cmd)


## What a LAB switch takes stability control (and so TC) off with, pure: "ABS" (a real ESC brakes
## through the ABS modulator), "LOCKED DIFFS" (a locked axle passes ESC's one-wheel brake to its
## partner, cancelling the yaw moment), else "". Read on `lab_raw`'s gated values.
static func lab_esc_cause(abs_off: bool, axle_diff: VehicleInput.AxleDiff) -> String:
	if abs_off:
		return "ABS"
	if axle_diff == VehicleInput.AxleDiff.LOCKED:
		return "LOCKED DIFFS"
	return ""


## `out`'s ESC and TC off where its LAB switches take them (`lab_esc_cause`). Shared by
## `arbitrate_local` and the measure tools, which set the switches on the bridge's input.
static func lab_cascade(out: VehicleInput) -> void:
	if lab_esc_cause(out.abs_off, out.axle_diff) != "":
		out.esc_off = true
		out.tcs_off = true


func set_auto_hold_on(on: bool) -> void:
	_auto_hold_on = on
	if not on:
		_auto_hold = false


func auto_hold_on() -> bool:
	return _auto_hold_on


## The auto hold is holding the foot brake this tick (the dashboard's lamp).
func auto_hold_holding() -> bool:
	return _auto_hold


## Vehicles register on _ready to read speed/gear.
func register_vehicle(vehicle: Node3D) -> void:
	_vehicle = vehicle
	reset_vehicle_cycles()


## The cycles that belong to the AIRFRAME rather than the driver, cleared whenever a machine
## starts over — a new body (`register_vehicle`) and a respawn (`BaseVehicle.reset_session_state`)
## alike. The keys are bound globally, so a press in a car must not follow you into a drone. The
## other toggles (_lights, _pto, _armed, _hitch_up, _pantograph, …) are driver state and stay put
## through both. Local latches only: what the bridge sends is sloppyCAN's to say.
func reset_vehicle_cycles() -> void:
	_node_fail = 0
	_flight_mode = 0
	# A hull must not start with an engaged autopilot steering to the course it held before.
	_nav_mode = 0
	# Nor with the last trim: on a hull with no rig the sheet is inert but still latched.
	_sheet = 0
	# Cargo hook clears for the same reason: global key, no local indication.
	_hardpoint = false
	# A respawned or new body starts with its parking brake off, whatever held the old one.
	_parking_brake = false
	# And with its manual gearbox in N, as the drivetrain itself comes back.
	_local_gear = GEAR_N
	# A machine starting over starts with the wheel centred and the feet off the pedals.
	_reset_key_shaping()
	_brake_override = false


## Zero the shaped keyboard steer and local pedals (KeyShaper), and let go the auto hold.
func _reset_key_shaping() -> void:
	_key_steer = 0.0
	_pedal_accel = 0.0
	_pedal_brake = 0.0
	_auto_hold = false


## The touch UI registers itself as a second local source. It is
## polled and merged with the keyboard whenever the bridge is not driving.
func set_touch_source(source: Object) -> void:
	_touch_source = source


func clear_touch_source(source: Object) -> void:
	if _touch_source == source:
		_touch_source = null


func unregister_vehicle(vehicle: Node3D) -> void:
	if _vehicle == vehicle:
		_vehicle = null


func _physics_process(delta: float) -> void:
	# Autoloads tick before scene nodes, ahead of every vehicle's frame.
	# A fresh bridge carrying a driving control drives outright. A fresh bridge carrying none
	# (traffic with no driver demand) keeps every field it owns but hands the driving group to local input —
	# except under the challenge lock, where it drives as sent. No bridge: local, untouched.
	var bridge_raw := _bridge_source.poll()
	var live := bool(bridge_raw.get(&"active", false))
	_bridge_drives = live and (bool(bridge_raw.get(&"drive_sourced", false)) or (_bridge_only and not _dev_keys))
	if _bridge_only and not _dev_keys:
		_warn_if_keys_locked()
	if _bridge_drives:
		_reset_key_shaping()
		_local_gear_live = false
		_set_neutral_notice(false)
		_set_fallback_notice(false)
		_current = arbitrate_bridge(bridge_raw, _manual_gearbox,
				_vehicle.get_gear_byte() if _vehicle != null else GEAR_N, _vehicle is TrainVehicle)
		_apply_lab()
		_apply_brake_override()
		_warn_if_ignition_off(bridge_raw)
		return
	_clear_ignition_notice()
	_set_fallback_notice(live)
	if not live and _bridge_only and not _dev_keys:
		# Neither local source is polled, so no router toggle advances under the lock either.
		_reset_key_shaping()
		_local_gear_live = false
		_set_neutral_notice(false)
		_current = locked_idle()
		return
	var local := _local_tick(delta, live)
	_set_neutral_notice(neutral_warning(_local_gear_live, local))
	_current = blend_local_driving(bridge_raw, local, _manual_gearbox) if live else local
	if live:
		_apply_lab()  # the local path's arrive through `arbitrate_local`
	_apply_auto_hold(live)
	_apply_brake_override()
	_apply_brake_light_request()


## Light the local STOP lamp on the body's own brake-light request (roll stability,
## `BaseVehicle.brake_light_request`, last tick's), as the foot brake does. Never while the bridge
## drives: sloppyCAN owns the lamp there and mirrors the request off the status bit.
func _apply_brake_light_request() -> void:
	if _vehicle != null and _vehicle.has_method(&"brake_light_request"):
		_current.lamps.brake_lamp = local_brake_lamp(_current.lamps.brake_lamp,
				bool(_vehicle.call(&"brake_light_request")))


## The local STOP lamp, pure for tests: the foot brake's (or the auto hold's) or the request.
static func local_brake_lamp(pedal_lamp: bool, request: bool) -> bool:
	return pedal_lamp or request


## Cut the throttle while the brake override holds (BRAKE_OVERRIDE_SPEED). The cut rides
## `throttle`, so the contract's applied throttle reads it on the bus.
func _apply_brake_override() -> void:
	var speed: float = _vehicle.get_speed() if _vehicle != null else 0.0
	_brake_override = brake_override(_brake_override, _current, speed)
	if _brake_override:
		_current.throttle = 0.0


## Hold the foot brake while the auto hold is latched (`auto_hold`), on a body whose engine drives
## road wheels (`key_auto_hold`: a drone's pedals are a stick). After `arbitrate_local`, so the held
## brake never reads as S at a standstill (which selects R). Off while a bridge is `live`, fallback
## included: an auto hold is the car's own function, so sloppyCAN implements it; the game's never
## stacks on the bus.
func _apply_auto_hold(live: bool) -> void:
	if live or not _auto_hold_on or _vehicle == null or not _vehicle.key_auto_hold():
		_auto_hold = false
		return
	_auto_hold = auto_hold(_auto_hold, _current, _vehicle.get_speed())
	if _auto_hold:
		_current.brake = maxf(_current.brake, AUTO_HOLD_BRAKE)
		_current.lamps.brake_lamp = true


## Next tick's auto-hold latch, pure for tests: set at a standstill (REVERSE_ENGAGE_SPEED, the
## router's own) in a drive gear (D or R) with no throttle, kept until the throttle asks to move or
## the box leaves gear: any throttle at all, so a feathered trigger lets go as a key does. Never with
## the LAB's ABS off: it holds through the ABS modulator, as hill-start assist does
## (`WheelDrive.hill_hold_kind`). It holds what it caught, so a body sliding on a grade its brakes
## cannot hold stays held. Hill-start assist (`WheelDrive.hold_step`) takes the handover when the
## throttle lets it go.
static func auto_hold(latched: bool, input: VehicleInput, speed: float) -> bool:
	var in_gear := input.gear_request == GEAR_R \
			or (input.gear_request >= GEAR_D1 and input.gear_request <= GEAR_TOP)
	if not in_gear or input.throttle != 0.0 or input.abs_off:
		return false
	return latched or absf(speed) <= REVERSE_ENGAGE_SPEED


## Next tick's brake-override latch, pure for tests: set past BRAKE_OVERRIDE_SPEED with both pedals
## held, kept until either lifts. N and P never latch: no drive reaches the wheels there, so a
## braked machine may still rev (the tractor's PTO with the brakes on).
static func brake_override(latched: bool, input: VehicleInput, speed: float) -> bool:
	if input.brake <= 0.0 or input.throttle == 0.0 or input.gear_request == GEAR_N \
			or input.gear_request == GEAR_P:
		return false
	return latched or absf(speed) > BRAKE_OVERRIDE_SPEED


## The local path: poll keyboard + touch, shape the keys, advance the router-owned toggles,
## arbitrate. In fallback (`driving_only`) only the driving group's own edges advance: a toggle whose
## field the bridge still owns would otherwise latch unseen and take effect the moment the bridge
## goes away.
func _local_tick(delta: float, driving_only := false) -> VehicleInput:
	var speed := 0.0
	var steer_speed := 0.0
	var gear := GEAR_N
	var brake_apply_s := KeyShaper.BRAKE_APPLY_S
	if _vehicle != null:
		speed = _vehicle.get_speed()
		steer_speed = _vehicle.key_steer_speed()
		gear = _vehicle.get_gear_byte()
		if _vehicle.key_pedals_are_a_stick():
			brake_apply_s = KeyShaper.ACCEL_APPLY_S
	var raw := _local_source.poll(delta)
	# Keys are on/off (KeyShaper). The keyboard's steer is shaped before the touch merge, since the
	# touch stick is analog and passes through; both pedals after it, since every key and touch pedal
	# is on/off. The gamepad is analog throughout, so it merges last, unshaped.
	_key_steer = KeyShaper.steer_step(_key_steer, float(raw.get(&"steer", 0.0)), steer_speed,
			delta, _key_softening)
	raw[&"steer"] = _key_steer
	if _touch_source != null:
		raw = merge_local(raw, _touch_source.poll())
	_pedal_accel = KeyShaper.pedal_step(_pedal_accel, float(raw.get(&"accel", 0.0)),
			KeyShaper.ACCEL_APPLY_S, delta, _key_softening)
	_pedal_brake = KeyShaper.pedal_step(_pedal_brake, float(raw.get(&"brake_reverse", 0.0)),
			brake_apply_s, delta, _key_softening)
	raw[&"accel"] = _pedal_accel
	raw[&"brake_reverse"] = _pedal_brake
	raw = merge_local(raw, _pad_source.poll())
	if driving_only:
		raw = driving_edges_only(raw)
	# Single headlight owner: either source's cycle edge advances the shared level.
	if bool(raw.get(&"lights_cycle", false)):
		_lights = Cycles.lights(_lights)
	raw[&"lights"] = _lights
	if bool(raw.get(&"parking_brake_toggle", false)):
		_parking_brake = not _parking_brake
	raw[&"handbrake"] = maxf(float(raw.get(&"handbrake", 0.0)), 1.0 if _parking_brake else 0.0)
	_apply_implement_edges(raw)
	if bool(raw.get(&"pto_mode_toggle", false)):
		_pto_mode = 1 - _pto_mode  # two modes, so the cycle is a flip
	# The PTO preset is the machine's to say (its governor and PTO gearing): a capability probe,
	# asked only on the preset key's edge.
	var preset_edge := bool(raw.get(&"hand_throttle_pto_toggle", false))
	var preset := NAN
	if preset_edge and _vehicle != null and _vehicle.has_method(&"pto_hand_throttle"):
		preset = float(_vehicle.call(&"pto_hand_throttle"))
	_hand_throttle = hand_throttle_step(_hand_throttle,
			bool(raw.get(&"hand_throttle_down_cycle", false)),
			bool(raw.get(&"hand_throttle_up_cycle", false)), preset_edge, preset)
	if bool(raw.get(&"scv_toggle", false)):
		_scv = not _scv
	if bool(raw.get(&"diff_lock_toggle", false)):
		_diff_lock = not _diff_lock
	if bool(raw.get(&"fwd_drive_toggle", false)):
		_fwd_drive = not _fwd_drive
	if bool(raw.get(&"arm_toggle", false)):
		_armed = not _armed
	if bool(raw.get(&"flaps_toggle", false)):
		_flaps_down = not _flaps_down
	if bool(raw.get(&"hardpoint_toggle", false)):
		_hardpoint = not _hardpoint
	if bool(raw.get(&"node_fail_cycle", false)):
		_node_fail = Cycles.node_fail(_node_fail)
	if bool(raw.get(&"flight_mode_cycle", false)):
		_flight_mode = Cycles.flight_mode(_flight_mode)
	if bool(raw.get(&"nav_mode_cycle", false)):
		_nav_mode = Cycles.nav_mode(_nav_mode)
	if bool(raw.get(&"sheet_cycle", false)):
		_sheet = Cycles.sheet(_sheet)
	if bool(raw.get(&"pantograph_toggle", false)):
		_pantograph = not _pantograph
	if bool(raw.get(&"doors_toggle", false)):
		_doors = not _doors
	raw[&"hitch_request"] = 1.0 if _hitch_up else 0.0
	raw[&"pto"] = _pto
	raw[&"pto_mode"] = _pto_mode
	raw[&"hand_throttle"] = _hand_throttle
	raw[&"scv_flow"] = 1.0 if _scv else 0.0
	raw[&"diff_lock"] = _diff_lock
	raw[&"fwd_drive"] = _fwd_drive
	raw[&"arm"] = _armed
	raw[&"flaps"] = 1.0 if _flaps_down else 0.0
	raw[&"hardpoint_cmd"] = _hardpoint
	raw[&"node_fail"] = _node_fail
	raw[&"flight_mode"] = _flight_mode
	raw[&"nav_mode"] = _nav_mode
	raw[&"sheet"] = sheet_fraction(_sheet)
	raw[&"pantograph"] = _pantograph
	raw[&"doors"] = _doors
	raw[&"body_cmd"] = _body_cmd
	raw[&"tcs_off"] = _local_tcs_off
	raw[&"esc_off"] = _local_esc_off
	raw.merge(lab_raw(_lab_abs_off, _lab_axle_diff, _lab_parallel_steer, _vehicle_caps(),
			_bridge_only), true)
	# The local manual gearbox, only with no bridge live (a live bridge's gearbox wins, D2).
	var manual_gear := LOCAL_AUTOMATIC
	if _manual_gearbox and not driving_only:
		if not _local_gear_live:
			_local_gear = local_gear_seed(gear, speed)
		var top: int = _vehicle.call(&"top_gear") \
				if _vehicle != null and _vehicle.has_method(&"top_gear") else 0
		_local_gear = shift_step(_local_gear, bool(raw.get(&"shift_down_cycle", false)),
				bool(raw.get(&"shift_up_cycle", false)), top)
		manual_gear = _local_gear
	_local_gear_live = manual_gear != LOCAL_AUTOMATIC
	return arbitrate_local(raw, speed, gear, KEY_IGNITION, manual_gear)


## Tell the driver why throttle does nothing: `arbitrate_bridge` zeroes it silently whenever
## the key is off Ignition. Bridge-only (local input is always Ignition); fires on the edge,
## since emitting per tick would pin the message up for as long as the pedal is down.
func _warn_if_ignition_off(bridge_raw: Dictionary[StringName, Variant]) -> void:
	var wants_throttle := float(bridge_raw.get(&"accel", 0.0)) > 0.0
	if _current.key != KEY_IGNITION and wants_throttle:
		if not _ignition_warned:
			_ignition_warned = true
			GameState.notice.emit(IGNITION_NOTICE_TEXT, IGNITION_NOTICE_DWELL_S)
	elif _current.key == KEY_IGNITION:
		_clear_ignition_notice()


## Drop the notice the moment the key reaches Ignition rather than let the dwell run out.
## Also called when the bridge goes away, since local input is always at Ignition.
func _clear_ignition_notice() -> void:
	if _ignition_warned:
		_ignition_warned = false
		GameState.notice_cleared.emit(IGNITION_NOTICE_TEXT)


## Say why a driving key does nothing under the challenge lock. Raised on each press, not held,
## so the notice's dwell restarts per press without being pinned up while a key stays down.
func _warn_if_keys_locked() -> void:
	for action in DRIVING_ACTIONS:
		if Input.is_action_just_pressed(action):
			GameState.notice.emit(KEYS_LOCKED_NOTICE_TEXT, 0.0)
			return


## Say why the keyboard drives while sloppyCAN is connected. Edge-triggered like the ignition
## notice, and dropped the moment the bridge sends a driving control or goes away.
func _set_fallback_notice(on: bool) -> void:
	if on == _fallback_warned:
		return
	_fallback_warned = on
	if on:
		GameState.notice.emit(FALLBACK_NOTICE_TEXT, GameState.NOTICE_STICKY)
	else:
		GameState.notice_cleared.emit(FALLBACK_NOTICE_TEXT)


## Whether the local manual box sits in N under a near-full accelerator, pure for tests: the
## engine revs free and nothing moves, which reads as broken to a driver used to the automatic.
static func neutral_warning(manual_live: bool, input: VehicleInput) -> bool:
	return manual_live and not input.gear_auto and input.gear_request == GEAR_N \
			and input.throttle >= NEUTRAL_NOTICE_PEDAL


## Raise the neutral notice on the edge and hold it sticky while it applies (re-raising each tick
## would restart its dwell); dropped the moment the pedal lifts or the box leaves N.
func _set_neutral_notice(on: bool) -> void:
	if on == _neutral_warned:
		return
	_neutral_warned = on
	if on:
		GameState.notice.emit(NEUTRAL_NOTICE_TEXT, GameState.NOTICE_STICKY)
	else:
		GameState.notice_cleared.emit(NEUTRAL_NOTICE_TEXT)


## Whether the bridge drives the vehicle outright this tick — the "who drives" question, where
## `Bridge.is_active()` only says a peer is connected. False in fallback, where the driving
## group (see `blend_local_driving`) is local and every other bridge-owned field is not.
func bridge_drives() -> bool:
	return _bridge_drives


## The merged input for this tick. Returns the router's own struct, read-only by convention —
## no defensive copy, since a hand-written field mirror is a field that silently goes missing.
## `arbitrate_local` / `arbitrate_bridge` build a fresh struct every tick, so a held reference
## reads stale, never live. A caller that needs to keep or change one copies it itself.
func get_vehicle_input() -> VehicleInput:
	return _current


## Next tick's local hand throttle, pure for tests: each step edge moves it HAND_THROTTLE_STEP,
## clamped 0..1; the preset edge sets `preset` (the machine's PTO preset, NAN on a body with none),
## or drops it to 0 if it already sits there, so one key sets and clears it.
static func hand_throttle_step(current: float, down: bool, up: bool, preset_edge: bool,
		preset: float) -> float:
	var out := current
	if down:
		out -= HAND_THROTTLE_STEP
	if up:
		out += HAND_THROTTLE_STEP
	if preset_edge and not is_nan(preset):
		out = 0.0 if is_equal_approx(current, preset) else preset
	return clampf(out, 0.0, 1.0)


## Next local manual gear, pure for tests: one rung per edge on the ladder R, N, D1 .. `top`, held
## at both ends (no wrap, so a held key never runs from top gear into R); both edges in one tick
## cancel. P is not on the ladder: the parking-brake latch parks.
static func shift_step(gear: int, down: bool, up: bool, top: int) -> int:
	var high := maxi(top, 0)
	var rung := 0  # N, and P (off the ladder) reads as N
	if gear == GEAR_R:
		rung = -1
	elif gear >= GEAR_D1 and gear <= GEAR_TOP:
		rung = mini(gear, high)
	rung = clampi(rung + int(up) - int(down), -1, high)
	return GEAR_R if rung < 0 else rung


## The local manual gear as it starts to act, pure for tests: N at a standstill
## (REVERSE_ENGAGE_SPEED, the router's own), as after a respawn; rolling, the engaged drive gear or
## R, so the drive is never cut nor the engine over-revved mid-run. N or P engaged gives N.
static func local_gear_seed(engaged: int, speed: float) -> int:
	if absf(speed) <= REVERSE_ENGAGE_SPEED:
		return GEAR_N
	if engaged == GEAR_R or (engaged >= GEAR_D1 and engaged <= GEAR_TOP):
		return engaged
	return GEAR_N


## The detent as the 0..1 the wire and VehicleInput carry. Spread across the whole range so the
## ends are reachable, which is why the divisor is COUNT - 1 and not COUNT.
static func sheet_fraction(detent: int) -> float:
	return float(posmod(detent, SHEET_DETENT_COUNT)) / float(maxi(1, SHEET_DETENT_COUNT - 1))


## Analog axes merge_local takes the stronger of.
const MERGE_MAX: Array[StringName] = [&"accel", &"brake_reverse", &"handbrake"]
## Signed axes (-1..1) merge_local sums, clamped.
const MERGE_SUM: Array[StringName] = [&"steer", &"elevator", &"climb"]


## Merge two local raw-intent dicts (keyboard + touch, then + gamepad) before arbitration: the
## MERGE_MAX / MERGE_SUM axes as named there (always present, 0 when neither side reports one),
## every other key ORed over the union of both, so a new edge or held bit needs no entry here.
## Pure/static so it is unit-tested without the autoload. `lights` is not merged here —
## InputRouter owns the level and reads the merged `lights_cycle` edge.
static func merge_local(a: Dictionary[StringName, Variant],
		b: Dictionary[StringName, Variant]) -> Dictionary[StringName, Variant]:
	var out: Dictionary[StringName, Variant] = {}
	for k: StringName in MERGE_MAX:
		out[k] = maxf(float(a.get(k, 0.0)), float(b.get(k, 0.0)))
	for k: StringName in MERGE_SUM:
		out[k] = clampf(float(a.get(k, 0.0)) + float(b.get(k, 0.0)), -1.0, 1.0)
	for k: StringName in a.keys() + b.keys():
		if not out.has(k):
			out[k] = bool(a.get(k, false)) or bool(b.get(k, false))
	return out


## What a bridge-only vehicle gets with no live bridge: key at Lock, P, handbrake on, every other
## field at its struct default. Also what the rig falls back to when the bridge goes stale
## mid-attempt, so a lost connection parks it rather than coasting.
static func locked_idle() -> VehicleInput:
	var out := VehicleInput.new()
	out.key = KEY_LOCK
	out.gear_request = GEAR_P
	out.handbrake = 1.0
	return out


## Local (keyboard/gamepad) arbitration, pure for tests. Throttle only from accel; brake
## never throttle; full accel + full brake both pass through (the router's `brake_override`
## settles them); key gates throttle. Reverse UX (automatic): S brakes while moving, engages R near
## standstill; W in R brakes, then re-engages D1 near standstill. A `manual_gear` (the router's local
## manual gear, else LOCAL_AUTOMATIC) is taken exactly, as the bridge's manual byte is: W is the
## accelerator signed by the gear, S only the brake.
static func arbitrate_local(raw: Dictionary, speed: float, gear_byte: int,
		key: int = KEY_IGNITION, manual_gear := LOCAL_AUTOMATIC) -> VehicleInput:
	var out := VehicleInput.new()
	out.steer = clampf(float(raw.get(&"steer", 0.0)), -1.0, 1.0)
	out.handbrake = clampf(float(raw.get(&"handbrake", 0.0)), 0.0, 1.0)
	out.key = key  # local key is always Ignition until the bridge owns it
	out.gear_auto = manual_gear == LOCAL_AUTOMATIC
	out.horn = bool(raw.get(&"horn", false))
	out.lights = int(raw.get(&"lights", 1))  # local headlight cycle (turn/warning bits stay off)
	# The semi reads hitch_request as a tipper valve. Trucks also use the chassis PTO.
	out.hitch_request = clampf(float(raw.get(&"hitch_request", 1.0)), 0.0, 1.0)
	out.pto = bool(raw.get(&"pto", false))
	out.pto_mode = int(raw.get(&"pto_mode", 0))
	out.hand_throttle = clampf(float(raw.get(&"hand_throttle", 0.0)), 0.0, 1.0)
	out.diff_lock = bool(raw.get(&"diff_lock", false))
	out.fwd_drive = bool(raw.get(&"fwd_drive", false))
	# Traction control and stability control, from the player's settings (bodies fitted with them
	# only). ESC off takes TC with it, as a car's long press does; TC off alone leaves ESC on. The LAB
	# switches arrive gated (`lab_raw`); ABS off or a locked axle takes ESC and TC (`lab_cascade`).
	out.abs_off = bool(raw.get(&"abs_off", false))
	out.esc_off = bool(raw.get(&"esc_off", false))
	out.tcs_off = bool(raw.get(&"tcs_off", false)) or out.esc_off
	# The LAB's axle diff switch (`WheelDrive.axle_diff_mode` keeps a body with its own lock stock).
	out.axle_diff = int(raw.get(&"axle_diff", VehicleInput.AxleDiff.STOCK)) as VehicleInput.AxleDiff
	# The LAB's steering switch (`WheelDrive.ackermann_fraction`).
	out.parallel_steer = bool(raw.get(&"parallel_steer", false))
	lab_cascade(out)
	# The refuse stalk also reaches the semi through its Lift/Dump compatibility mapping.
	out.body_cmd = int(raw.get(&"body_cmd", 0))
	# Hydraulic remote spool (tractor only). See _scv declaration for why it earns a key.
	out.scv_flow = clampf(float(raw.get(&"scv_flow", 0.0)), 0.0, 1.0)
	# The truck's `retarder` stays 0: no keyboard analogue worth inventing. The three DM1 lamp
	# bits stay false too, like turnL/turnR — no local source, off is correct.
	# Flight controls pass through (plane/drone only; ground vehicles ignore them).
	out.elevator = clampf(float(raw.get(&"elevator", 0.0)), -1.0, 1.0)
	out.climb = clampf(float(raw.get(&"climb", 0.0)), -1.0, 1.0)
	out.arm = bool(raw.get(&"arm", false))
	out.node_fail = int(raw.get(&"node_fail", 0))
	out.flight_mode = int(raw.get(&"flight_mode", 0))
	# Boat autopilot request (boat only; ignored elsewhere). `heading_cmd` stays at
	# HEADING_CMD_NONE: no keyboard types a bearing, and holding the heading captured on engage is
	# what the local path is FOR — see BoatVehicle.
	out.nav_mode = int(raw.get(&"nav_mode", 0))
	# The sheet, from the InputRouter-owned detent (sailboat only; inert on a hull with no rig).
	out.sheet = clampf(float(raw.get(&"sheet", 0.0)), 0.0, 1.0)
	# `led`/`beep` are indication, not control: no local source, stay at 0/false (arm tips dark).
	out.flaps = clampf(float(raw.get(&"flaps", 0.0)), 0.0, 1.0)
	# Cargo hook, from the InputRouter-owned local toggle (drone only; ignored elsewhere).
	out.hardpoint_cmd = bool(raw.get(&"hardpoint_cmd", false))
	# `gimbal_pitch`/`gimbal_yaw` stay at rest pose (bridge-only, camera looks straight ahead).
	# `beacon`/`strobe` stay false — no local source, bus is their only authority.
	# Train controls from the InputRouter-owned local toggles (train only; ignored elsewhere).
	out.pantograph = bool(raw.get(&"pantograph", false))
	out.doors = bool(raw.get(&"doors", false))

	var accel := clampf(float(raw.get(&"accel", 0.0)), 0.0, 1.0)
	var brake_rev := clampf(float(raw.get(&"brake_reverse", 0.0)), 0.0, 1.0)
	var near_standstill := absf(speed) <= REVERSE_ENGAGE_SPEED

	if not out.gear_auto:
		out.gear_request = manual_gear
		out.throttle = -accel if manual_gear == GEAR_R else accel
		out.brake = brake_rev
	elif gear_byte == GEAR_R:
		if accel > 0.0 and near_standstill and brake_rev <= 0.0:
			out.gear_request = GEAR_D1
			out.throttle = accel
		else:
			out.gear_request = GEAR_R
			out.throttle = -brake_rev
			out.brake = accel
	else:
		if brake_rev > 0.0 and near_standstill and accel <= 0.0:
			out.gear_request = GEAR_R
			out.throttle = -brake_rev
		else:
			if gear_byte >= GEAR_D1 and gear_byte <= GEAR_TOP:
				out.gear_request = gear_byte
			elif gear_byte == GEAR_P and accel <= 0.0:
				# Parked by the bridge or `locked_idle`: stays in P until the driver asks to move.
				out.gear_request = GEAR_P
			else:
				out.gear_request = GEAR_D1 if accel > 0.0 else GEAR_N
			out.throttle = accel
			out.brake = brake_rev

	if out.key != KEY_IGNITION:
		out.throttle = 0.0
	# Local rear STOP follows the foot brake; sloppyCAN owns it once the bridge is live.
	out.lamps.brake_lamp = out.brake > 0.0
	return out


## The toggle/cycle edges whose latched field `blend_local_driving` takes from local.
const DRIVING_EDGES: Array[StringName] = [&"lights_cycle", &"arm_toggle", &"parking_brake_toggle"]


## Drop every toggle/cycle edge outside DRIVING_EDGES. Keyed on the edge naming (`*_toggle`,
## `*_cycle`), so a toggle added later is dropped in fallback by default — the safe direction.
static func driving_edges_only(raw: Dictionary[StringName, Variant]) -> Dictionary[StringName, Variant]:
	var out: Dictionary[StringName, Variant] = {}
	for k: StringName in raw:
		var edge := String(k).ends_with("_toggle") or String(k).ends_with("_cycle")
		if not edge or DRIVING_EDGES.has(k):
			out[k] = raw[k]
	return out


## Fallback arbitration, pure for tests: a live bridge that carries no driving control. Every
## field is the bridge's except the driving group, which is `local`'s: pedals, steer, handbrake,
## key, gear (so local drives automatic — throttle is signed by it and cannot split from it), the
## foot-brake STOP lamp, and the controls RAMN is the only bridge source of and a key exists for
## (lights level, horn). The drone's arm and vertical axis and the plane's elevator join it: the
## drone's DroneCAN arm is always sourced, off while nobody flies from sloppyCAN, so without them
## a drone could never leave the ground. `steer` stays the bridge's when it sends `guidance` or
## `rudder` — an auto-steer holding the wheel is a command the bridge actually makes.
static func blend_local_driving(vals: Dictionary, local: VehicleInput,
		manual := false) -> VehicleInput:
	var out := arbitrate_bridge(vals, manual)
	out.throttle = local.throttle
	out.brake = local.brake
	if not (vals.has("guidance") or vals.has("rudder")):
		out.steer = local.steer
	out.handbrake = local.handbrake
	out.key = local.key
	out.gear_request = local.gear_request
	out.gear_auto = local.gear_auto
	out.lights = local.lights
	out.horn = local.horn
	out.lamps.brake_lamp = local.lamps.brake_lamp
	out.arm = local.arm
	out.climb = local.climb
	out.elevator = local.elevator
	return out


## Bridge (sloppyCAN) arbitration, pure for tests. The gear byte owns direction — throttle is
## `accel` signed by it (-R, + otherwise), local reverse UX ignored. How much more it owns is the
## gearbox mode: `manual` takes the byte exactly (0 = N, 1-24, R, P; gear_auto = false); automatic
## reads it as a PRND lever (P parks, R reverses, 1-24 is D and the gearbox picks the gear; byte 0
## is N on a train reverser, otherwise "no gear opinion" like an absent byte).
## A body parked in P stays in P until a D or R byte or the accelerator asks it to move.
## Brake is never throttle. The key gates throttle. Steering, handbrake, lights and horn pass
## through. Values arrive pre-normalized to VehicleInput ranges from bridge_source.
static func arbitrate_bridge(vals: Dictionary, manual := false,
		gear_byte := GEAR_N, reverser := false) -> VehicleInput:
	var out := VehicleInput.new()
	# Steer overrides, both pre-normalized to -1..1 from bridge_source: 'guidance' (tractor
	# auto-steer) wins as an external computer holding the wheel; 'rudder' (boat) IS steer.
	# Neither vehicle sends the other's key, so their order is arbitrary; absent both,
	# cars/trucks are untouched.
	out.steer = clampf(float(vals.get("guidance", vals.get("rudder", vals.get("steer", 0.0)))),
			-1.0, 1.0)
	out.handbrake = clampf(float(vals.get("handbrake", 0.0)), 0.0, 1.0)
	out.brake = clampf(float(vals.get("brake", 0.0)), 0.0, 1.0)
	out.key = int(vals.get("key", KEY_IGNITION))
	out.lights = int(vals.get("lights", 1))
	out.horn = bool(vals.get("horn", false))
	# Lamp/warning bits mirrored verbatim; absent bit defaults off.
	out.lamps.turn_left = bool(vals.get("turnL", false))
	out.lamps.turn_right = bool(vals.get("turnR", false))
	out.lamps.brake_lamp = bool(vals.get("brakeLamp", false))
	out.lamps.check_engine = bool(vals.get("checkEngine", false))
	out.lamps.battery_warn = bool(vals.get("battery", false))
	# ISOBUS implement request; absent → raised/off. bridge_source clamps hitch_pos to 0..100.
	out.hitch_request = clampf(float(vals.get("hitch_pos", 100.0)) / 100.0, 0.0, 1.0)
	out.pto = bool(vals.get("pto", false))
	# Driveline requests; absent → open diff, 2WD, 540 PTO (a real tractor's rest state).
	out.pto_mode = int(vals.get("pto_mode", 0))
	# Hand throttle, already %→fraction in bridge_source; absent → 0. The local latch is not read.
	out.hand_throttle = clampf(float(vals.get("hand_throttle", 0.0)), 0.0, 1.0)
	out.diff_lock = bool(vals.get("diff_lock", false))
	out.fwd_drive = bool(vals.get("fwd_drive", false))
	# Car traction control: absent → on (the fitted system's rest state); the local setting never
	# reaches a live bridge.
	# Stability control likewise, absent → on; ESC off takes TC with it.
	out.esc_off = bool(vals.get("esc_off", false))
	out.tcs_off = bool(vals.get("tcs_off", false)) or out.esc_off
	# Hydraulic remote: bridge-only, absent → valve closed.
	out.scv_flow = clampf(float(vals.get("scv_flow", 0.0)), 0.0, 1.0)
	# Flight controls, already %→unit normalized in bridge_source; absent → neutral/disarmed/
	# retracted. arm/flaps authoritative here, no local toggles.
	out.elevator = clampf(float(vals.get("elevator", 0.0)), -1.0, 1.0)
	out.climb = clampf(float(vals.get("climb", 0.0)), -1.0, 1.0)
	out.arm = bool(vals.get("arm", false))
	# Mirrored verbatim; local _node_fail latch not read, so a keyboard-injected failure
	# cannot survive sloppyCAN taking the bus.
	out.node_fail = int(vals.get("node_fail", 0))
	# Mirrored verbatim; local Z latch not read for the same reason as node_fail.
	out.flight_mode = int(vals.get("flight_mode", 0))
	# Boat autopilot, mirrored verbatim; local 2 latch not read for the same reason. `heading_cmd`
	# follows the `rudder` PRESENCE rule instead of a default: bridge_source writes the key only
	# when sloppyCAN sends it, and absent means "no course commanded", not a bearing of 0.
	out.nav_mode = int(vals.get("nav_mode", 0))
	out.heading_cmd = float(vals.get("heading_cmd", VehicleInput.HEADING_CMD_NONE))
	# Tractor guidance curvature, same presence rule: bridge_source writes the key only while
	# sloppyCAN sends it. Read by WheelDrive, not by any vehicle family check (rule 5).
	out.guidance_curvature = float(vals.get("guidance_curvature", VehicleInput.GUIDANCE_CURVATURE_NONE))
	# The sheet, already %→fraction normalized in bridge_source; local 3 detent not read, for the
	# same reason as nav_mode. Absent → 0 → hauled in hard, which is a real trim, not a sentinel.
	out.sheet = clampf(float(vals.get("sheet", 0.0)), 0.0, 1.0)
	# DroneCAN indication, mirrored verbatim, no local timer — LEDs pulse only if sloppyCAN
	# toggles the colour.
	out.lamps.led = int(vals.get("led", 0))
	out.lamps.beep = bool(vals.get("beep", false))
	out.flaps = clampf(float(vals.get("flaps", 0.0)), 0.0, 1.0)
	# Flashing lamps, mirrored verbatim, no local timer.
	out.lamps.beacon = bool(vals.get("beacon", false))
	out.lamps.strobe = bool(vals.get("strobe", false))
	# Cargo hook, mirrored verbatim; local latch not read (same rule as arm/node_fail).
	out.hardpoint_cmd = bool(vals.get("hardpoint_cmd", false))
	# Gimbal command in contract degrees, bridge-only; absent → rest pose (camera forward).
	out.gimbal_pitch = float(vals.get("gimbal_pitch", 0.0))
	out.gimbal_yaw = float(vals.get("gimbal_yaw", 0.0))
	# Train controls mirrored from sloppyCAN; absent → lowered/shut.
	out.pantograph = bool(vals.get("pantograph", false))
	out.doors = bool(vals.get("doors", false))
	# J1939 chassis (truck). Retarder bridge-only, absent → released; DM1 lamps mirrored
	# verbatim, no blink timer.
	out.retarder = clampf(float(vals.get("retarder", 0.0)), 0.0, 1.0)
	out.lamps.red_stop = bool(vals.get("red_stop", false))
	out.lamps.amber_warn = bool(vals.get("amber_warn", false))
	out.lamps.protect_lamp = bool(vals.get("protect_lamp", false))
	# ISO 11992 trailer fault lamp, mirrored the same way — absent → off, no local timer.
	out.lamps.trailer_ebs_fault = bool(vals.get("trailer_ebs_fault", false))
	# SAE J2497 trailer bit (power-line only), same rule — absent → off, no local timer.
	out.lamps.trailer_abs_lamp = bool(vals.get("trailer_abs_lamp", false))
	# CiA 422 body command, mirrored while the bridge is live; absent → 0 Idle (stows the
	# body — an unpowered body network cannot be holding an arm up).
	out.body_cmd = int(vals.get("body_cmd", 0))
	var gear := int(vals.get("gear", GEAR_N))
	var accel := clampf(float(vals.get("accel", 0.0)), 0.0, 1.0)
	out.gear_auto = not manual
	# The contract gives the boat no `gear` in, so a bridge-driven boat never goes astern; astern is
	# local-only (`brake_reverse`), the user's call. A boat `gear` in would make it a paired change.
	out.throttle = -accel if gear == GEAR_R else accel
	if manual:
		# Exact byte: 0 is a real N (free revs), and nothing ever shifts on its own.
		out.gear_request = gear if gear == GEAR_R or gear == GEAR_P \
				or (gear >= GEAR_D1 and gear <= GEAR_TOP) else GEAR_N
	elif reverser and gear == GEAR_N and bool(vals.get("gear_sourced", false)):
		out.gear_request = GEAR_N
	elif gear == GEAR_R or gear == GEAR_P:
		out.gear_request = gear
	elif gear >= GEAR_D1 and gear <= GEAR_TOP:
		# A D intent: the drivetrain keeps the drive gear it is in and auto-shifts from there.
		out.gear_request = GEAR_D1
	else:
		# Byte 0 means "no gear opinion" (not park): hardware that never sends 0x077 would
		# otherwise leave the accelerator dead with no explanation. Gearbox drives itself as
		# with no bridge: forward, auto-shifting. Reverse still needs the explicit R byte. A parked
		# body is not unparked by silence: it stays in P until the accelerator asks it to move.
		if accel > 0.0:
			out.gear_request = GEAR_D1
		else:
			out.gear_request = GEAR_P if gear_byte == GEAR_P else GEAR_N

	if out.key != KEY_IGNITION:
		out.throttle = 0.0
	return out
