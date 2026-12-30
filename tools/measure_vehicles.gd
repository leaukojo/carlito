extends Node3D
## Drives a vehicle down a flat full-grip strip and reports acceleration, top speed and
## straight-line tracking, plus an opt-in cornering pass on a skid pad. Game-mode tool scene
## (needs autoloads + a physics step).
## `track strict` is the CI gate and exits nonzero on a FAIL; the accel/top-speed report
## always exits 0.
## Driven through the bridge stash, as measure_semi_launch / measure_grade / measure_rough are: the
## keyboard path shapes its keys (src/input/key_shaper.gd), which would measure the shaper instead of
## the vehicle.
## `tyre=<id>` fits that `TyreCatalog` class on each body (`MeasureRig.fit_tyre`; the stock where it
## is not made in the body's fit); `surface=<name>` paints the strip one `Surface`
## (`MeasureRig.GripPatch`). Without it the strip is bare ground, which reads the tyre's asphalt.
## A pass with state of its own lives beside this file (`measure_vehicles_<pass>.gd`: hitch, plough,
## kerb, side, scrape, arm, parked), handed each body and tick through the same run line.

const Catalog := preload("res://src/vehicles/vehicle_catalog.gd")
const MeasureRig := preload("res://tools/measure_rig.gd")
const HitchPass := preload("res://tools/measure_vehicles_hitch.gd")
const PloughPass := preload("res://tools/measure_vehicles_plough.gd")
const KerbPass := preload("res://tools/measure_vehicles_kerb.gd")
const SidePass := preload("res://tools/measure_vehicles_side.gd")
const ScrapePass := preload("res://tools/measure_vehicles_scrape.gd")
const ArmPass := preload("res://tools/measure_vehicles_arm.gd")
const ParkedPass := preload("res://tools/measure_vehicles_parked.gd")

## The strip: `MeasureRig.add_ground`'s plane. The spawn is at the origin, where float32 positions
## are finest; the body faces -Z.
const START_Z := 0.0
## Metres ahead of the spawn a run may use; using all of it means the run ran out of road.
const RUN_LENGTH := 5800.0
const DEFAULT_SECONDS := 90.0

## Top speed is called once gains stop meaningfully over SETTLE_WINDOW; relative threshold
## since the approach to terminal speed is asymptotic.
const SETTLE_REL := 0.002     ## fraction of current speed gained over the window
const SETTLE_ABS := 0.02      ## m/s floor, so a near-stationary vehicle still terminates
const SETTLE_WINDOW := 3.0    ## s

# --- tracking pass ---------------------------------------------------------
## Measured from a latched origin once up to speed, so the launch transient is not counted as drift.
const TRACK_START_SPEED := 16.7   ## m/s (~60 km/h) before the origin is latched
const TRACK_DISTANCE := 200.0     ## m of straight running measured after that
## Set well above what shipped vehicles do; a FAIL means a real asymmetry (docs/vehicle_measurements.md).
const MAX_LATERAL_DRIFT := 1.0    ## m off the latched forward axis over TRACK_DISTANCE
const MAX_HEADING_DRIFT := 1.0    ## deg of heading change over the same stretch
## Ticks the whole front axle may spend off the ground over the pass, launch included: a wheelie.
## The Kenney wheelbases are toy-scale under real COM heights (docs/handling.md § Pitch), so a COM
## or damper edit can tip a rear-driven body onto its rear axle with no other test noticing.
const MAX_FRONT_LIFT_TICKS := 0
## Variants whose tracking FAIL is a KNOWN, open defect: still measured, still printed as FAIL,
## but excluded from `strict`'s exit code so one unfixed body does not block every deploy. A
## variant that is not on this list gates CI as before, so a NEW asymmetry still turns the job
## red. Each entry names the plan that owns the fix; delete the entry with the plan. Empty today.
const KNOWN_TRACKING_FAILS: Array[String] = []

# --- coast-down pass (opt-in: pass the `coast` flag) ----------------------
## Cuts throttle at the end of acceleration. Compare declared resistance plus the tyre force
## beyond rolling with measured deceleration. On stepped boxes also show the zero-fuel, in-gear
## overrun estimate. A slipping coupling need not transmit that torque.
## Also reports chassis contacts: RayWheel is a raycast, so any contact is the hull scraping.
const COAST_SECONDS := 5.0

# --- cornering pass (opt-in: pass the `corner` flag) ----------------------
## The only lateral measurement there is — the tracking pass runs at zero steer, so nothing else
## can see a grip change that only shows up in a corner. Holds a speed, then winds the lock on
## until the tyres give up, and reports the peak lateral acceleration with the axle that
## saturated first. Off by default: CI needs only the tracking gate.
const CORNER_SPEED := 11.11        ## m/s (~40 km/h) held through the pass
const CORNER_RAMP_S := 10.0        ## s from zero steer to full lock
## A 0.25 s mean on the lateral-g, tyre-force and `acc_lat` peaks: once the front axle saturates the
## body hunts in yaw (`sedan`: raw `v r` swings 0.80 to 0.93 g over ~0.6 s, the peak 0.03 g above the
## smoothed one), and the pass reports the swing's mean, not its crest.
const CORNER_SMOOTH_S := 0.25
## Past this slip angle the body is sliding, not cornering: `v * yaw_rate` there measures a spin,
## not a grip limit, so the peak stops being sampled and the report says the gate tripped.
const CORNER_MAX_SLIP_ANGLE := 0.5  ## |v_lat| / |v|
## An axle's ellipse share (`_axle_saturation`) that reads as saturated: the pass's peaks sit at
## 0.98-1.00.
const CORNER_SATURATED := 0.98
## Both of `BalanceModel.corner_limit`'s shares under this at its peak: the sweep ended on something
## other than a tyre (`end`), and the pass prints the call as unsaturated.
const CORNER_UNSATURATED := 0.95
## The ramp's opening the first-saturation reading skips: the PI's settle off the run-up's full
## pedal, which saturates a driven axle on its drive alone at ~0 g.
const CORNER_FIRST_AFTER_S := 1.0
## The speed hold is a PI pedal, never bang-bang: full-pedal pulses through a torque-biasing diff
## send the whole engine to the slower wheel or axle, and the pass then reads power-on oversteer
## instead of grip (`race` spun at a reported 1.62 g; the SUV's rear saturated first).
## The PI's output is a fuel fraction, fed through `MeasureRig.pi_pedal`: one loop gain on every
## pedal map. Every pass's speed hold shares the gains (`MeasureRig.PiHold`).
const SPEED_HOLD_KP := 0.8       ## fuel per m/s of speed error
const SPEED_HOLD_KI := 0.5       ## fuel per second per m/s of speed error
const SPEED_HOLD_SEED := 0.35      ## integral seed when a hold begins, roughly a car's cruise

# --- braking pass (opt-in: pass the `brake` flag) --------------------------
## Straight stops on the strip, one per pedal in BRAKE_PEDALS: full throttle up to BRAKE_SPEED (or
## 90 % of the top the accel pass found, whichever is lower), then throttle off and the pedal held
## to a stop. Reports distance, mean deceleration (or, where the time cap ends a stop never
## finished, the speed the rig still rolls at: a converter's creep can out-push a light pedal), the
## seconds any wheel of the rig spent past BRAKE_LOCK_SLIP (skidding rather than rolling), and the
## seconds any wheel's ABS held it back.
const BRAKE_SPEED := 27.78         ## m/s (100 km/h)
const BRAKE_PEDALS: Array[float] = [0.3, 0.6, 1.0]
const BRAKE_LOCK_SLIP := 0.3
const BRAKE_STOP_SPEED := 0.3      ## m/s counted as stopped

## --- step steer (`step`, instead of every other pass) ---
## At each speed of the body's STEP_SETS row (run up floored, then STEP_SETTLE_S on the PI pedal,
## SPEED_HOLD_KP / _KI), the bridge steer is stepped in one tick to each of STEP_LOCKS and held
## STEP_HOLD_S: once with the PI pedal still holding the entry speed, once with the pedal lifted on
## the step. The body's own `steer_speed` slews the wheels behind the input, as for a driver. A held
## run that neither spins nor rolls holds on until its last STEP_STEADY_S settles (`tail_settled`),
## up to STEP_HOLD_MAX_S (`UNSETTLED` there): K is the steady state's.
## Reports the steady yaw rate (mean of the last STEP_STEADY_S) against the neutral-steer
## `v * delta / L` off the bicycle angle (under 1 understeers), the rise to 90 % of
## it, the overshoot past it, the peak body slip and roll, the most wheels lifted at once, a spin
## (slip past STEP_SPIN_DEG) and a rollover (up axis past STEP_ROLL_DEG from vertical).
const STEP_SETS := {
	"car": [30.0, 60.0, 100.0],
	"truck": [30.0, 50.0, 70.0],
	"tractor": [15.0, 25.0, 34.0],
}
const STEP_LOCKS: Array[float] = [10.0, 20.0, 30.0]  ## % of lock, + = right
const STEP_SETTLE_S := 3.0
const STEP_HOLD_S := 3.0
const STEP_STEADY_S := 0.5
const STEP_HOLD_MAX_S := 8.0
## `tail_settled`'s gates. 3 s into `suv`'s 100 km/h 10 % held step (2026-10-23) the PI pedal still
## gains 0.136 m/s^2 and beta' / r reads 0.009, its K 0.14 deg/g over the 6 s tail's (0.008 m/s^2).
const STEP_SETTLE_ACCEL := 0.02    ## m/s^2
const STEP_SETTLE_SHARE := 0.003   ## of the turn's side force (beta' / r) and its yaw rate
const STEP_SETTLE_ENDS := 6        ## ticks averaged at each end of the tail
const STEP_RISE := 0.9
const STEP_SPIN_DEG := 20.0
const STEP_ROLL_DEG := 45.0
## --- sine with dwell (`sine`, instead of every other pass) ---
## FMVSS 126 S7.6 / S7.9 and R140 9.6 / 9.9 (`docs/sources.md` § Stability control), on the
## strip. A: the steer for a steady SINE_A_G in a steer wound on at SINE_RAMP_RATE of full lock per
## second, SINE_KMH held on the PI pedal. Then each run coasts (pedal lifted) from SINE_KMH into a
## SINE_HZ sine of amplitude k·A with a SINE_DWELL_S dwell at its second peak, k from SINE_FIRST_A
## by SINE_STEP_A to SINE_LAST_A, on to SINE_MIN_LOCK if that is more, never past full lock; each
## left first, then right. Carlito has no hand wheel: full lock reads as 300 deg of it (the
## regulation's cap), so 13.5 deg/s and 270 deg become the shares below (estimates).
const SINE_KMH := 80.0
const SINE_HZ := 0.7
const SINE_DWELL_S := 0.5
const SINE_A_G := 0.3
const SINE_RAMP_RATE := 13.5 / 300.0
const SINE_FIRST_A := 1.5
const SINE_STEP_A := 0.5
const SINE_LAST_A := 6.5
const SINE_MIN_LOCK := 270.0 / 300.0
const SINE_SETTLE_S := 2.0
## Pass: the yaw rate SINE_YAW_1_S after the steer completes at most SINE_YAW_1 of its first peak
## after the steer changes sign, SINE_YAW_2 at SINE_YAW_2_S; the lateral displacement SINE_DISP_S
## after the steer begins at least SINE_DISP_M (SINE_DISP_HEAVY_M over SINE_LIGHT_KG) on runs of
## SINE_DISP_FROM_A times A or more.
const SINE_YAW_1_S := 1.0
const SINE_YAW_1 := 0.35
const SINE_YAW_2_S := 1.75
const SINE_YAW_2 := 0.20
const SINE_DISP_S := 1.07
const SINE_DISP_M := 1.83
const SINE_DISP_HEAVY_M := 1.52
const SINE_LIGHT_KG := 3500.0
const SINE_DISP_FROM_A := 5.0
## FMVSS 126's scope (kg GVWR), read on the spec mass: Carlito carries no rating (an estimate).
const SINE_MAX_KG := 4536.0
## --- full-lock circle (`circle`, instead of every other pass) ---
## Full right lock from a standstill on the PI pedal (SPEED_HOLD_KP / _KI) at CIRCLE_SPEED,
## CIRCLE_SETTLE_S to settle, then averaged over CIRCLE_HOLD_S: the rear axle centre's speed over
## the yaw rate (the radius driven) against `L / tan δ` off the bicycle angle, and each steered
## wheel's slip angle off its contact velocity (+ = it points further into the turn than its patch
## travels): the front scrub Ackermann removes. The outer steered wheel's contact patch speed over
## the yaw rate is its path radius, the figure a tractor's turning circle quotes. Every body runs
## with no attachment unless `trailer=` names one.
const CIRCLE_SPEED := 1.39         ## m/s (5 km/h)
const CIRCLE_LOCK := 100.0         ## % of lock, + = right
const CIRCLE_SETTLE_S := 8.0
const CIRCLE_HOLD_S := 4.0

# --- launch breakdown (accel pass) -----------------------------------------
## Where the time to each LAUNCH_MARKS mark goes, in seconds since the pass began. The buckets
## overlap (a spinning wheel can be in the fuel cut too), except `torque-bound`, which excludes the
## rest: pedal floored, no cut, every driven wheel on the ground under the grip peak, so the tyres
## had grip to spare and more torque would have bought speed. Its `stall` share has the wheel side
## under the launch target (`Drivetrain.launch_target_rpm` at full pedal): the only ticks converter
## torque multiplication could act in.
const LAUNCH_MARKS: Array[float] = [50.0, 100.0]
## Slip that counts as wheelspin: well past the 0.12 grip peak, so `tc` holding the peak reads none.
const SPIN_SLIP := 0.2
const LAUNCH_FLOORED := 0.98       ## pedal (a PI hold's fuel command) at or above this is floored
const TcPedal := preload("res://tools/tc_pedal.gd")

# --- launch trace (`trace`, accel pass) ------------------------------------
## A per-tick line of the launch (`_trace_line`) and the launch gates, judged over the launch: to the
## last LAUNCH_MARKS mark, to the held gear's full-pedal upshift point (`ShiftPolicy.upshift_rpm`)
## on road speed under `gear=`, or to the end of the pass for a body that never gets there (the
## 40 km/h tractor, traced to its top). The gates are a report of what reads as wrong from the
## seat, never CI.
## On the foot brake first, so the front axle's parked load is a settled one (and a trailer couples).
const TRACE_SETTLE_S := 1.5
const TRACE_PRINT_S := 3.0         ## default `trace_s=`: seconds of lines printed
## Two shifts closer than this read as one busy shift.
const GATE_MIN_GEAR_S := 1.0
## An upshift lands (road speed, new gear) at least this far over the downshift point at the pedal
## it was taken at (`ShiftPolicy.down_rpm`), or the box would hunt back down: the policy's own floor.
const GATE_LANDING_MARGIN := ShiftPolicy.LANDING_MARGIN
## The front axle's share of its parked load falls past what steady transfer predicts
## (`_transfer_share`), once the gap is cleared of road resistance, the trace's tick-late
## acceleration and the pitched pose's steady lean (`_gap_split`'s `over`), by at most what a body
## damped at GATE_XFER_ZETA overshoots a step of the event's own swing (the steady share's change
## since the event began), and never less than this floor (in shares, 0.05 = 5 points). So the gate
## judges damping and the drive's shape; a short, tall body's larger swing is its footprint's.
const GATE_XFER_GAP := 0.05
## The reference damping ratio: the low end of the road band (0.3-0.4 of critical, § Pitch). A step
## overshoots `exp(-ζπ / sqrt(1 - ζ²))` of itself, 37 % here; a ramped drive overshoots less.
const GATE_XFER_ZETA := 0.3
## The pitch-per-g reading averages the launch gear's middle stretch, this share of its time
## dropped at each end: the take-up's pitch ring before it, the shift's handover after.
const PITCH_TRIM := 0.25

# --- part-pedal probes (`cruise`, `kickdown`, `pulse`, instead of every other pass) ----------
## Each runs at every speed of the body's CRUISE_SETS row, from a standstill, in automatic D: the
## PI pedal (SPEED_HOLD_KP / _KI, a fuel command through `MeasureRig.pi_pedal`) follows a setpoint
## ramped from the speed it is at to the target at the row's m/s², then holds it until the speed stays
## within CRUISE_TOL for CRUISE_SETTLE_S with no shift and under CRUISE_DRIFT; that settle prints
## the cruise line (gear, rpm, pedal and `engine_load` averaged over it; a hold whose mean fuel
## command reaches LAUNCH_FLOORED is flagged as the body's top). `kickdown` then steps the pedal
## to 1 until KICK_GAIN_KMH more; `pulse` (re-settled first) drives the hold's PI pedal as on/off for PULSE_S,
## its duty latched at each period's start (or fixed by `duty=`): a keyboard holding a speed, the
## worst case. A row's speeds within GOVERNOR_BAND of a governor are dropped (its fade would hold
## them, not the pedal). Every window (approach and hold, kick, pulse) gets the hunting, landing and
## limiter gates.
const CRUISE_SETS := {
	"car": {"kmh": [50.0, 60.0, 90.0, 100.0, 120.0], "ramp": 1.0},
	"truck": {"kmh": [30.0, 50.0, 70.0, 85.0], "ramp": 0.5},
	"tractor": {"kmh": [15.0, 25.0, 34.0], "ramp": 0.5},
}
const CRUISE_TOL := 0.3            ## m/s off the target that still counts as held
const CRUISE_SETTLE_S := 5.0
## m/s the speed may drift over the hold's CRUISE_SETTLE_S, else the hold starts again: inside
## CRUISE_TOL alone a 32 t rig coasting at 0.08 m/s² crosses the band in ~5 s on a fraction of its
## road load. 0.05 over 5 s is 0.01 m/s², ~10 % of the laden semi's road load at 70 km/h.
const CRUISE_DRIFT := 0.05
const KICK_GAIN_KMH := 20.0
const PULSE_PERIOD_S := 1.0        ## default `pulse=<s>`
const PULSE_S := 30.0              ## s of pulsing at each speed
## `xwind[=<m/s>]` (with `cruise`): one speed per family, settled in the `wind=` flag's air (still by
## default), then a steady crosswind from the body's right for XWIND_S, pedal held at the settle's
## and steer at zero: lateral drift, heading, yaw rate and roll. The default speed is STRONG's
## steady 9 + its 4 m/s gust ceiling (`WorldConditions`). `headtail` (with `cruise`) runs the same
## speed twice more, each from a fresh standstill: into, then with, STRONG's steady WIND_HEADTAIL
## along the heading (a re-settle would inherit the gear the last wind left).
const XWIND_KMH := {"car": 90.0, "truck": 70.0, "tractor": 25.0}
const WIND_HEADTAIL := 9.0
const XWIND_SPEED := 13.0
const XWIND_S := 2.0
## s into the crosswind window that print a checkpoint: a driver corrects within about a second, so
## the first is the figure a wheel held straight is judged on; later ones show where it goes.
const XWIND_MARKS: Array[float] = [1.0]

# --- doc presets (`doc=<id>` as arg 1) -------------------------------------
## Each runs a fixed set and rewrites its `docs/vehicle_measurements.md` region (`doc_region.gd`). Cornering
## and accel run every wheel-driven variant but their DOC_*_SKIP twins (accel twice, floored then
## `tc`, each only to 100 km/h), top every one once to its settled speed; braking the set below,
## heavies from 90 % of their top.
const DocRegion := preload("res://tools/doc_region.gd")
const DOC_BRAKING: Array[String] = ["sedan", "pickup", "delivery", "garbage-truck", "semi", "race"]
## doc=cruise: one body per shift map (the car's, the sports car's, the governed light
## commercial's, the heavy van's, the Kenney truck's, the semi's AMT on its spawn trailer, the
## tractor's powershift and its CVT).
const DOC_CRUISE: Array[String] = ["sedan", "sedan-sports", "van", "delivery", "garbage-truck",
		"semi", "tractor-kenney", "tractor-cvt"]
## doc=steer: a FWD, a RWD and an AWD car, an open-wheeler, a light and a heavy van, a Kenney truck.
const DOC_STEER: Array[String] = ["sedan", "sedan-sports", "suv", "race", "van", "delivery",
		"garbage-truck"]
## doc=wind: a car, a heavy van, a Kenney truck and the semi on its spawn trailer, each `cruise
## headtail xwind` at its XWIND_KMH speed.
const DOC_WIND: Array[String] = ["sedan", "delivery", "garbage-truck", "semi"]
## doc=freerev: one body per pedal map's free crank (PETROL, a light and a heavy LINEAR, ALL_SPEED).
const DOC_FREEREV: Array[String] = ["sedan", "delivery", "semi", "tractor-kenney"]
## Twin bodies left out of a table where they read as their twin does (doc=top keeps every body).
## doc=accel: `semi` runs 0-50 as `semi-conventional`, which also carries a 0-100 ref; `taxi` and
## `delivery-flat` differ from their twins (0-100, refs).
const DOC_ACCEL_SKIP: Array[String] = ["pickup-flat", "semi"]
const DOC_CORNERING_SKIP: Array[String] = ["taxi", "pickup-flat", "delivery-flat", "semi-conventional"]
## doc=esc: `taxi`'s ESC-off series differs from `sedan`'s.
const DOC_ESC_SKIP: Array[String] = ["pickup-flat", "delivery-flat"]
## doc=accel: a `tc` mark within this of the floored one prints as `=` (an ideal TC car's).
const DOC_TC_SAME_S := 0.05
const DOC_SECONDS := 60.0
## doc=cruise, doc=wind: the laden semi's 70 km/h hold settles ~60 s in (CRUISE_DRIFT).
const DOC_CRUISE_SECONDS := 90.0
## doc=top: every wheel-driven variant floored until its speed settles; the cap leaves a body at
## 250 km/h inside RUN_LENGTH.
const DOC_TOP_SECONDS := 90.0
## doc=tyres: a passenger car, a light truck and a heavy truck, each on every class its fit takes
## (`TyreCatalog.fitting`) over each of DOC_TYRE_SURFACES. A run is three passes: a `tc` launch to
## TYRES_LAUNCH_KMH, the cornering pass, and a full-pedal stop from TYRES_STOP_KMH.
const DOC_TYRES: Array[String] = ["sedan", "pickup", "garbage-truck"]
const DOC_TYRE_SURFACES: Array[int] = [Surface.ASPHALT, Surface.WET, Surface.SNOW, Surface.ICE,
		Surface.MUD, Surface.FIELD]
const TYRES_LAUNCH_KMH := 30.0
const TYRES_STOP_KMH := 50.0

const REFERENCE_SPECS_PATH := "res://tools/vehicle_reference_specs.json"
const REPORT_DIR := "res://reports/specs_sweep/"

enum Phase { ACCEL, COAST, TRACKING, CORNERING, BRAKING, STEP, CRUISE, CIRCLE, PROBE, SINE, DONE }
## Where a step-steer run is (`_tick_step`).
enum Step { RUN_UP, SETTLE, STEPPED }
## Where a sine-with-dwell run is (`_tick_sine`): RAMP finds A, STEER is a run of the series.
enum Sine { RUN_UP, SETTLE, RAMP, STEER }
## What a part-pedal probe window is doing (`_tick_cruise`).
enum Cruise { APPROACH, KICK, PULSE, XWIND }
## The air a cruise speed runs in (`headtail`): the `wind=` flag's, or WIND_HEADTAIL against or
## along the heading on top of it.
enum Air { STILL, HEAD, TAIL }
var _queue: Array[String] = []
## The first body spawns on the first physics tick, as every later one does (`_finish_vehicle`):
## spawned from `_ready` instead it launched a tick early (`sedan,sedan,sedan 30 tc` 0-50 km/h:
## 3.62 / 3.63 / 3.63 s).
var _first_pending := false
var _seconds := DEFAULT_SECONDS
var _strip_text := ""  ## the run's strip, surface, steer and cap, for the console and the report
var _car: BaseVehicle
var _variant := ""
var _phase := Phase.ACCEL
var _tracking_failures := 0
var _droop_failures := 0
## FAILs that were on KNOWN_TRACKING_FAILS, counted apart so they never reach the exit code.
var _known_failures := 0
## Allowlisted variants that PASSED: the entry is stale and should be deleted with its plan.
var _stale_allowances: Array[String] = []
var _coast := false
## `corner`: run the skid-pad pass after tracking. Off by default so the CI invocation and the
## default dev report are unchanged.
var _corner := false
## `brake`: run the braking pass last. Off by default, like `corner`.
var _brake := false
## `stall` / `freerev` / `rest` / `handbrake`: run only that probe on each body
## (`measure_vehicles_parked.gd`).
var _stall := false
var _hb_turn := false
var _freerev := false
var _rest := false
var _rest_state := ""         ## "" (D, pedals up), "n", "brake" or "handbrake"
var _rest_crr := NAN          ## `crr=`: every wheel's rolling resistance for the pass
var _step := false
var _st_runs: Array[Dictionary] = []  ## {kmh, lock, lifted} still to run, this body
var _st_run := {}                     ## the run in progress
var _st_stage := Step.RUN_UP
var _st_t := 0.0                      ## s into the current stage
var _st_target := 0.0                 ## m/s held into the step
var _st_hold := MeasureRig.PiHold.new(SPEED_HOLD_KP, SPEED_HOLD_KI)  ## the PI pedal
## One per tick of the step: the yaw rate about the road normal (rad/s, in the steered direction),
## `v_long` (m/s), the bicycle steer (rad, its size), the COM's speed (m/s), the body slip (rad).
var _st_yaw: PackedFloat32Array = []
var _st_v: PackedFloat32Array = []
var _st_delta: PackedFloat32Array = []
var _st_speed: PackedFloat32Array = []
var _st_beta: PackedFloat32Array = []
var _st_slip_peak := 0.0              ## deg
var _st_spin_t := -1.0                ## s into the step the body passed STEP_SPIN_DEG
var _st_roll_peak := 0.0              ## deg
var _st_lifted := 0                   ## most wheels off the ground in one tick of the step
var _st_roll_t := -1.0                ## s into the step the body passed STEP_ROLL_DEG
var _st_xfer0 := Vector2.ZERO         ## `_axle_transfer` on the step's first tick
var _st_xfer: PackedVector2Array = [] ## `_axle_transfer`, one per tick of the step
## Each axle's mean roll-steer angle (rad; x front, y rear; + = toward understeer), one per tick of
## the step (`_axle_roll_steer`).
var _st_rs: PackedVector2Array = []
## The rear's compliance-steer angle (x, rad) and the half-axle side force that angle's pred reads
## (y, N: the rear wheels' mean live `force_lat`), one per tick of the step
## (`_rear_compliance`), both signed + toward understeer.
var _st_cs: PackedVector2Array = []
## Stability control's yaw moment as a share of one wheel's declared brake (+ = left: its torque on
## a left corner over that brake, less a right one's), one per tick of the step (`_esc_share`).
var _st_esc := PackedFloat64Array()
## Roll stability's application per tick of the step (`WheelDrive.roll_application`).
var _st_roll := PackedFloat64Array()
## The reference ESC would read (`_sample_reference`), on a body whose spec carries
## `esc_reference_k`, with ESC on or off: per candidate K table (`_reference_k`), built once per
## body (`_build_reference`), each tick of a step or the corner ramp's yaw error `ref − r` signed
## into the turn (+ reads understeer) and the dead-band about that `ref`. `flat` is the table ESC
## reads (`WheelDrive.esc_reference_k`: the shipped, or a laden one under `mass=`).
var _rf_tables := {}               ## candidate -> PackedVector2Array
var _rf_err := {}                  ## candidate -> Array of rad/s
var _rf_band := {}                 ## candidate -> Array of rad/s
var _rf_g: Array[float] = []       ## the sensed lateral g, unsigned
var _rf_velocity := Vector3(NAN, NAN, NAN)
## `sine`: the sine-with-dwell series (§ sine with dwell) on each body in FMVSS 126's mass range.
var _sine := false
var _sn_runs: Array = []       ## the runs still to drive: {"amp", "k", "dir"} (the first finds A)
var _sn_run: Dictionary = {}
var _sn_stage := Sine.RUN_UP
var _sn_t := 0.0
var _sn_hold := MeasureRig.PiHold.new(SPEED_HOLD_KP, SPEED_HOLD_KI)  ## the PI pedal
var _sn_yaw := PackedFloat32Array()  ## yaw rate per tick of the steer, rad/s, + = right
var _sn_origin := Vector3.ZERO
var _sn_left := Vector3.ZERO
var _sn_disp := NAN            ## lateral displacement (m) at SINE_DISP_S
var _sn_rolled := false
## doc=esc: whether each queued body's run has stability control off (popped with the queue).
var _esc_offs: Array[bool] = []
## A coupled trailer over the corner pass's ramp and each step (doc=trailer_roll's figures).
var _tr_watch := MeasureRig.TrailerWatch.new()
## `circle`: run only the full-lock circle (§ full-lock circle) on each body.
var _circle := false
var _ci_hold := MeasureRig.PiHold.new(SPEED_HOLD_KP, SPEED_HOLD_KI)  ## the circle's PI pedal
var _ci_sums := {}                    ## the circle's figures summed over the hold (`_tick_circle`)
## `hitch`: run only the hitch statics (`measure_vehicles_hitch.gd`) on each body.
var _hitch_pass := false
## `plough`: run only the draft pass (`measure_vehicles_plough.gd`) on each body.
var _plough_pass := false
## `plough course`: the plough pass's course variant; here for its implement (`trailer=` default).
var _course := false
## `kerb`: run only the kerb runs (`measure_vehicles_kerb.gd`) on each body.
var _kerb := false
## `arm`: run only the refuse body's arm cycle (`measure_vehicles_arm.gd`) on each body.
var _arm_pass := false
## `side`: run only the laid-over holds (`measure_vehicles_side.gd`) on each body.
var _side_pass := false
## `scrape`: run only the drive along a wall (`measure_vehicles_scrape.gd`) on each body.
var _scrape := false
## The `stall`, `freerev`, `rest`, `handbrake`, `hitch`, `plough`, `kerb`, `side`, `scrape` or `arm`
## pass, built once (null otherwise): each body is handed to its `start`, each tick in Phase.PROBE
## to its `tick`.
var _probe: Variant = null
## `RayWheel.start_overlaps` as this body spawned (`_finish_vehicle` prints any since).
var _body_overlaps := 0
var _body_sweeps := 0                 ## `RayWheel.contact_sweeps`, the same
## `track`: skip the accel/top-speed pass — CI only needs the tracking gate.
var _track_only := false
## `strict`: exit nonzero on a tracking FAIL. Off by default so dev invocation stays a report.
var _strict := false
## `trailer=<name>`: what a body with an attachment axis spawns carrying, by the attachment
## scene's file name (`box`, `flatbed`, `farm_tipper`...) or `bobtail` / `none` for nothing.
## Empty: the catalog's own first entry; the tractor's none.
var _trailer := ""
## `nosurge`: a coupled tanker's surge pinned at 0 (`MeasureRig.SurgePin`), else null.
var _surge_pin: Node = null
## `doc=<braking|cornering|accel|cruise|steer|tyres>`: the preset that ran, its region rewritten at
## the end; empty otherwise.
var _doc := ""
## doc=tyres: each run's {tyre, surface}, popped beside its variant in `_queue`.
var _runs: Array[Dictionary] = []
## `tyre=<id>`: the class fitted on each body ("": its stock). Per run under doc=tyres.
var _tyre := ""
## `surface=<name>`: the `Surface` the strip is painted (-1: bare). Per run under doc=tyres.
var _surface := -1
var _patch: MeasureRig.GripPatch
## `tc`: the accel pass slip-limits the worst driven wheel (`tc_pedal.gd`) instead of flooring.
var _tc := false
## This accel pass is slip-limited: `tc`, or doc=accel's second run of a body.
var _tc_run := false
var _tc_fuel := 1.0  ## the delivered fuel `tc` holds, sent through `PedalMap.pedal_for`
var _loss := {}     ## launch-breakdown seconds so far this pass (`_sample_launch`)
## The limiter and shift cuts that shaped the car's last tick (`_latch_cuts`), and what judging the
## shift cut needs from the tick before: the gear, a shift cut still pending.
var _limiter_cut := false
var _shift_cut := false
var _cut_gear := -1
var _cut_pending := false
var _launch := {}   ## `_loss` snapshotted as each LAUNCH_MARKS mark latched, keyed by km/h
## `trace[=n]`: a trace line every n ticks for `trace_s=<s>` seconds, plus every gear change, and
## the launch gates at the end of the accel pass.
var _trace := false
var _trace_every := 1
var _trace_s := TRACE_PRINT_S
var _trace_contact := false   ## `contact`: each wheel's load and contact under a trace line
var _trace_settling := false  ## still on the foot brake before the traced launch
var _trace_ticks := 0
var _parked_front := 0.0      ## N on the front axle at the end of the settle
var _parked_pitch := 0.0      ## deg of body pitch at the end of the settle
var _parked_kingpin := 0.0    ## N a coupled trailer rests on the hitch at the end of the settle
## N·m of `_transfer_moment` at the end of the settle, at a = 0: the push a coupling holds between
## two braked bodies (0 with nothing coupled). `_transfer_share` counts the transfer since it.
var _parked_moment := 0.0
var _gate := {}               ## the gates' running state this pass (`_sample_gates`)
## `notc`: the accel pass with the body's traction control off, as the bridge's `tcs_off` does.
var _notc := false
## `gear=<1-24>`: the accel pass, or the `cruise` probe, in the bridge's manual mode, held in that
## byte (0: automatic D): one speed read in two gears.
var _held_gear := 0
## `j=<kg·m²>`: the crank's inertia overridden on a copy of the spec, in memory, never shipped: the
## anchor run that compares the coupled crank against the wheels' own inertia (NAN: the spec's).
var _engine_inertia := NAN
## `rear_lat_grip=<x>`: the rear side-grip factor overridden the same way, the step pass's probe of
## a rear tyre's grip (NAN: the spec's).
var _rear_lat_grip := NAN
## `bar_rear=<N/m>`: the rear anti-roll bar rate overridden the same way (NAN: the spec's).
var _bar_rear := NAN
## `bar_front=<N/m>`: the front anti-roll bar rate overridden the same way, the rear pinned at the
## spec's own rate where it follows the front (NAN: the spec's).
var _bar_front := NAN
## `cornering_peak=<x>`: the tyre's cornering-stiffness law (`GroundDriveSpec.cornering_peak_load`)
## overridden the same way (NAN: the spec's).
var _cornering_peak := NAN
## `speeds=<km/h>,<km/h>`: the step pass runs these instead of its family's STEP_SETS row (a
## winged body's balance at speed).
var _step_speeds: Array[float] = []
## `ackermann=<0..1>`: the Ackermann fraction (`GroundDriveSpec.ackermann`) overridden the same way
## (NAN: the spec's).
var _ackermann := NAN
## `rollsteer=<front>,<rear>`: the roll-steer coefficients overridden the same way
## (`MeasureRig.apply_roll_steer`; NAN: the spec's).
var _roll_steer := Vector2(NAN, NAN)
## `compliance=<deg/kN>`: the rear compliance-steer coefficient overridden the same way
## (`MeasureRig.apply_compliance`; NAN: the spec's).
var _compliance := NAN
## `angdamp=<1/s>`: the body's angular damping REPLACEd with this, and every towed body's as it
## couples (`MeasureRig.apply_angdamp`); 0 = none (NAN: as the body sets it).
var _angdamp := NAN
## `mass=<kg>`: the body's live mass (`BaseVehicle.set_live_mass`, the spec COM, as the refuse
## hopper's mass-only path) after every respawn (NAN: the spec's).
var _live_kg := NAN
## `pedal=<0..1>`: the accel pass held at this pedal instead of floored (it implies the trace's
## settle and gates).
var _pedal := 1.0

# part-pedal probes (`cruise`, `kickdown`, `pulse`)
var _cruise := false
var _kickdown := false
var _pulse := false
var _pulse_period := PULSE_PERIOD_S
var _pulse_duty := NAN             ## `duty=<0..1>`; NAN: the PI pedal, latched each period
var _cr_speeds: Array[float] = []  ## km/h still to run, this body
var _cr_actions: Array[Cruise] = []  ## what follows each settle at the current speed
var _cr_stage := Cruise.APPROACH
var _cr_target := 0.0              ## m/s
var _cr_set := 0.0                 ## m/s, the ramped setpoint
var _cr_ramp := 1.0                ## m/s²
var _cr_hold := MeasureRig.PiHold.new(SPEED_HOLD_KP, SPEED_HOLD_KI)  ## the PI pedal
var _cr_pedal := 0.0               ## the pedal that drove the last tick
var _cr_fuel := 0.0                ## the PI's fuel command behind it (`_cruise_pi`)
var _cr_settled := false           ## this speed's cruise line printed
var _cr_hold_t := 0.0              ## s within CRUISE_TOL with no shift
var _cr_hold_v0 := NAN             ## m/s at the hold's first tick: the drift test (CRUISE_DRIFT)
var _cr_sums := Vector3.ZERO       ## pedal, rpm and engine_load summed over the hold
var _cr_ticks := 0
var _cr_fuel_sum := 0.0            ## the fuel command summed over the hold: the floored test
var _cr_burn_sum := 0.0            ## `fuel_rate` (L/h) summed over the hold
var _cr_fuel_peak := 0.0           ## the approach's highest fuel command: 1.00 is floored
var _cr_gear := -1                 ## gear byte at the last tick, to catch a shift
var _cr_shifts: Array = []         ## this window's shifts (`MeasureRig.shift_record`)
var _cr_limiter := 0               ## limiter ticks this window
var _cr_v0 := 0.0                  ## m/s at the start of this window
var _cr_g0 := 0                    ## gear at the start of a window (a kick's cruise gear)
var _cr_t0 := 0.0                  ## `_t` at the start of this window
var _cr_duty := 0.0                ## this pulse period's on share
var _cr_duty_sum := 0.0            ## summed over the pulse's periods, for its mean
var _cr_periods := 0
var _cr_band := Vector2(INF, -INF)  ## m/s, the slowest and fastest of the pulse
var _xwind := false
var _headtail := false
var _cr_airs: Array[Air] = []      ## the air each of `_cr_speeds` runs in
var _cr_air := Air.STILL
var _xwind_speed := XWIND_SPEED    ## m/s
var _xw_origin := Vector3.ZERO     ## the body's position as the crosswind starts
var _xw_right := Vector3.ZERO      ## its flat right axis then: drift is measured along it
var _xw_heading := 0.0             ## rad
var _xw_yaw_peak := 0.0            ## rad/s
var _xw_pedal := 0.0
var _xw_marks: Array[float] = []    ## s into the window still to print a checkpoint at

## `wind=<from_deg>:<m/s>` (`MeasureRig.wind_flag`): the steady wind every body in this tool reads,
## through `wind_vector()` (the duck-typed contract `WindField.at` walks up to).
var _wind_base := Vector3.ZERO
var _wind := Vector3.ZERO

# coast pass
var _coast_v0 := 0.0
var _coast_declared := 0.0   ## N, declared resistance summed over the coast's ticks
var _coast_overrun := 0.0    ## N at the road, `Drivetrain.overrun_torque` summed the same way
## kg the crank adds to the rig while its coupling is locked, `J G^2 / (eta r^2)` (the overrun
## direction's reflection), summed the same way
var _coast_crank_kg := 0.0
var _coast_locked := 0
var _coast_ticks := 0
var _coast_tyres := 0.0      ## N, retarding tyre force beyond rolling, summed over the rig
var _contact_peak := 0
var _contact_t0 := -1.0
var _contact_t1 := -1.0

# accel pass
var _t := 0.0
var _peak := 0.0
var _peak_gear := -1
var _peak_rpm := 0.0
var _dist := 0.0
var _marks := {}
var _settle_t := 0.0
var _settle_v := 0.0
var _prev_settle_t := 0.0  ## start of the last complete settle window
var _prev_settle_v := 0.0
var _prev_v := 0.0
var _inst_a := 0.0   ## body's own acceleration last tick, for the balance audit

# tracking pass
var _latched := false
var _track_origin := Vector3.ZERO
var _track_right := Vector3.ZERO
var _track_forward := Vector3.ZERO
var _track_heading := 0.0
var _track_dist := 0.0
var _drift_peak := 0.0
var _drift_final := 0.0
var _heading_peak := 0.0
var _front_lift_ticks := 0

# cornering pass
var _corner_ramping := false   ## false while still getting up to _corner_speed
## m/s held through this body's pass (`_corner_target`).
var _corner_speed := CORNER_SPEED
var _corner_ramp_t := 0.0
var _corner_lat := 0.0         ## smoothed lateral acceleration, m/s^2
var _corner_peak := 0.0
var _corner_front := 0.0       ## front-axle saturation at the peak (`_corner_first`'s fallback)
var _corner_rear := 0.0
var _corner_slid := false      ## the slip-angle gate tripped at some point
## The body passed STEP_ROLL_DEG (the step pass's rollover): the peaks and `_corner_slid` end there,
## for `slip_angle` reads a body on its side as its COM's vertical speed.
var _corner_rolled := false
var _corner_roll := 0.0        ## chassis roll (deg) at the lateral-g peak
## The tyres' summed side force across the body over the mass (m/s^2), under the `v r` smoothing:
## what the springs carry, so what the roll answers, where `v r` also counts a yaw swing past an
## axle's saturation. `_corner_peak_tyre` is it at the peak.
var _corner_tyre := 0.0
var _corner_peak_tyre := 0.0
var _corner_drive := 0.0       ## the tyres' summed longitudinal force (N) at the peak
## The first tick, both axles grounded and the body not yet tipping (`_corner_tip`), an axle's share
## reaches CORNER_SATURATED: `axle` (the one that did), both shares, the smoothed g and that tick's
## (`g_tick`), the mean steer, the body slip `beta` (rad, + = the velocity inside the nose), the
## drive per axle (N), the horizontal `speed` and its rate `accel`, the path's g, the contacts per
## axle `loaded` / `grounded` and `t` into the ramp then; empty until one does.
var _corner_first := {}
var _corner_xfer0 := Vector2.ZERO  ## `_axle_transfer` as the lock starts winding on
var _corner_lltd := NAN        ## front share of the lateral load transfer at the peak (`_lltd`)
var _corner_lifted := 0        ## most wheels off the ground in any one tick of the pass
var _corner_swing := 0.0       ## an oscillating front axle's largest beam swing (rad) in the pass
## Most wheels touching at no load in any one tick: an inner corner the bar has unloaded while its
## ray still reaches the road (the bar holds it at no load before it lifts, `RayWheel.bar_force`).
var _corner_unloaded := 0
## The first tick both axles carry an inner corner at no load, touching or not (the runtime's tip
## onset, `BalanceModel.tip_g`'s): `g_tick` (`v r`), `g` (smoothed), `path` (`acc_lat`), the roll
## (deg) and its rate (deg/s), `t` (s into the ramp); empty until one does.
var _corner_tip := {}
## The first tick a wheel leaves the road: `g` the body's own sensor then (`telemetry.acc_lat`, the
## figure `GroundDriveSpec.esc_roll_lift_g` keys on, as `measure_semi_launch`'s "rig's first lift"),
## `t` (s into the ramp); empty until one does.
var _corner_lift := {}
var _corner_prev_speed := NAN  ## last tick's horizontal speed, for the latch's dv/dt
## `ramp=<s>`: the wind-on from zero to full lock (CORNER_RAMP_S), a probe of the pass's lag.
var _corner_ramp_s := CORNER_RAMP_S
var _corner_hold := MeasureRig.PiHold.new(SPEED_HOLD_KP, SPEED_HOLD_KI)  ## the PI speed hold
## `telemetry.acc_lat` (the path's own lateral acceleration) under the same smoothing, and its peak
## below the slip-angle gate. `v * yaw_rate` also counts the yaw a body overshoots into a slip
## angle: on ice (`sedan`, `surface=ice`) it peaks at 0.22 g against a 0.10 g path.
var _corner_path := 0.0
var _corner_path_peak := 0.0

# braking pass
var _top_seen := 0.0           ## m/s, the accel pass's peak (0 when it did not run)
var _brake_i := 0              ## index into BRAKE_PEDALS
var _brake_target := 0.0       ## m/s the stop starts from
var _brake_on := false         ## false while still getting up to speed
var _brake_v0 := 0.0
var _brake_t := 0.0
var _brake_x0 := Vector3.ZERO
var _brake_lock_t := 0.0       ## s any wheel spent past BRAKE_LOCK_SLIP
var _brake_abs_t := 0.0        ## s any wheel's ABS held its brake back
var _brake_rows: Array[Dictionary] = []
var _brake_from := BRAKE_SPEED     ## m/s; doc=tyres stops from TYRES_STOP_KMH
var _brake_pedals := BRAKE_PEDALS  ## doc=tyres: full pedal alone

# sweep report: per-vehicle measured figures, buffered as each pass reports, plus the
# real-world comparison figures loaded once from REFERENCE_SPECS_PATH.
var _reference := {}
var _sweep: Array[Dictionary] = []
var _current := {}


## The air every body under this tool moves through (`WindField.at`).
func wind_vector() -> Vector3:
	return _wind


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var which := String(args[0]) if args.size() > 0 else "sedan-sports"
	if args.size() > 1:
		_seconds = maxf(5.0, float(args[1]))
	var flags := args.slice(2)
	_coast = flags.has("coast")
	_corner = flags.has("corner")
	_brake = flags.has("brake")
	_stall = flags.has("stall")
	_hb_turn = flags.has("handbrake")
	_freerev = flags.has("freerev")
	_rest_state = MeasureRig.flag(flags, "rest=").to_lower()
	_rest = flags.has("rest") or _rest_state != ""
	if not _rest_state in ["", "n", "brake", "handbrake"]:
		printerr("rest=%s: expected rest, rest=n, rest=brake or rest=handbrake" % _rest_state)
		get_tree().quit(1)
		return
	_rest_crr = MeasureRig.float_flag(flags, "crr=", NAN)
	_step = flags.has("step")
	_sine = flags.has("sine")
	_circle = flags.has("circle")
	_hitch_pass = flags.has("hitch")
	_plough_pass = flags.has("plough")
	_course = _plough_pass and flags.has("course")
	_kerb = flags.has("kerb")
	_side_pass = flags.has("side")
	_scrape = flags.has("scrape")
	_arm_pass = flags.has("arm")
	_track_only = flags.has("track")
	_strict = flags.has("strict")
	_tc = flags.has("tc")
	_notc = flags.has("notc")
	MeasureRig.common_flags(flags)
	_surge_pin = MeasureRig.add_surge_pin(self)
	_cruise = flags.has("cruise")
	_kickdown = flags.has("kickdown")
	_trace_contact = flags.has("contact")
	_trailer = MeasureRig.flag(flags, "trailer=").to_lower()
	var surface := MeasureRig.flag(flags, "surface=")
	if surface != "":
		_surface = Surface.from_key(surface)
		if _surface < 0:
			printerr("surface=%s: expected one of %s" % [surface, ", ".join(Surface.NAMES)])
			get_tree().quit(1)
			return
	_trace = flags.has("trace") or MeasureRig.flag(flags, "trace=") != ""
	_trace_every = maxi(1, int(MeasureRig.float_flag(flags, "trace=", 1.0)))
	_trace_s = MeasureRig.float_flag(flags, "trace_s=", _trace_s)
	_engine_inertia = MeasureRig.float_flag(flags, "j=", NAN)
	_rear_lat_grip = MeasureRig.float_flag(flags, "rear_lat_grip=", NAN)
	_bar_rear = MeasureRig.float_flag(flags, "bar_rear=", NAN)
	_bar_front = MeasureRig.float_flag(flags, "bar_front=", NAN)
	_cornering_peak = MeasureRig.float_flag(flags, "cornering_peak=", NAN)
	for kmh in MeasureRig.flag(flags, "speeds=").split(",", false):
		_step_speeds.append(float(kmh))
	if MeasureRig.flag(flags, "ackermann=") != "":
		_ackermann = clampf(MeasureRig.float_flag(flags, "ackermann=", NAN), 0.0, 1.0)
	_corner_ramp_s = maxf(MeasureRig.float_flag(flags, "ramp=", _corner_ramp_s), 1.0)
	_pedal = clampf(MeasureRig.float_flag(flags, "pedal=", _pedal), 0.05, 1.0)
	_pulse = flags.has("pulse") or MeasureRig.flag(flags, "pulse=") != ""
	_pulse_period = maxf(MeasureRig.float_flag(flags, "pulse=", _pulse_period), 0.1)
	if MeasureRig.flag(flags, "mass=") != "":
		_live_kg = maxf(MeasureRig.float_flag(flags, "mass=", NAN), 1.0)
	if MeasureRig.flag(flags, "duty=") != "":
		_pulse_duty = clampf(MeasureRig.float_flag(flags, "duty=", NAN), 0.0, 1.0)
	_headtail = flags.has("headtail")
	_xwind = flags.has("xwind") or MeasureRig.flag(flags, "xwind=") != ""
	_xwind_speed = maxf(MeasureRig.float_flag(flags, "xwind=", _xwind_speed), 0.0)
	_held_gear = MeasureRig.gear_flag(flags)
	if _held_gear < 0:
		get_tree().quit(1)
		return
	_roll_steer = MeasureRig.roll_steer_flag(flags)
	_compliance = MeasureRig.compliance_flag(flags)
	_angdamp = MeasureRig.angdamp_flag(flags)
	_tyre = MeasureRig.tyre_flag(flags)
	if _tyre == "?":
		get_tree().quit(1)
		return
	if not MeasureRig.axle_flag(flags):
		get_tree().quit(1)
		return
	_wind_base = MeasureRig.wind_flag(flags)
	if is_nan(_wind_base.x):
		get_tree().quit(1)
		return
	_wind = _wind_base
	if (_xwind or _headtail) and not _cruise:
		printerr("xwind / headtail run inside the cruise probe: add `cruise`")
		get_tree().quit(1)
		return
	if _held_gear > 0 and (_kickdown or _pulse):
		printerr("gear= holds one byte: a kickdown or a pulse's shifts cannot happen in it")
		get_tree().quit(1)
		return
	if _surface >= 0 and _plough_pass:
		printerr("surface= and plough both paint the strip: plough runs on level 1's field")
		get_tree().quit(1)
		return
	if _trace_contact and not _trace:
		printerr("contact prints under the trace's lines: add `trace`")
		get_tree().quit(1)
		return
	if _pedal < 1.0 and _tc:
		printerr("pedal= and tc both set the accel pass's pedal: pick one")
		get_tree().quit(1)
		return
	if _pedal < 1.0 and not _trace:
		# The gates and each shift's line; per-tick lines only when `trace` asks for them.
		_trace = true
		_trace_s = 0.0
	if which.begins_with("doc="):
		_doc = which.substr(4)
		_seconds = DOC_SECONDS
		if _doc == "braking":
			_brake = true
		elif _doc == "cornering":
			_track_only = true
			_corner = true
		elif _doc == "accel":
			_tc = false  # the preset runs each body floored, then `tc`
		elif _doc == "top":
			_seconds = DOC_TOP_SECONDS
		elif _doc == "cruise" or _doc == "wind":
			_seconds = DOC_CRUISE_SECONDS
		elif _doc == "steer":
			_step = true
		elif _doc == "tyres":
			# A `tc` launch, the cornering pass, a full-pedal stop (`_end_tyre_launch`).
			_tc = true
			_corner = true
			_brake = true
			_brake_from = TYRES_STOP_KMH / 3.6
			_brake_pedals = [1.0]
		elif _doc == "esc":
			# The sine pass on each ESC body in its range, ESC on then off (`_esc_offs`).
			_sine = true
		elif _doc == "freerev":
			_freerev = true
		elif _doc == "trailer_roll":
			# The laden box rig's corner and step passes per `MeasureRig.TRAILER_ROLL_CONFIGS`
			# (`_runs`).
			_trailer = "box"
		elif _doc != "cruise" and _doc != "wind":
			printerr(("unknown doc preset '%s' — expected doc=braking, doc=cornering, doc=accel,"
					+ " doc=top, doc=cruise, doc=wind, doc=steer, doc=tyres, doc=esc, doc=freerev or"
					+ " doc=trailer_roll") % _doc)
			get_tree().quit(1)
			return
		# The chassis tables are recorded with stability control off, the trailer's own too: they
		# measure the chassis.
		var chassis := _doc in ["cornering", "steer", "tyres"]
		if MeasureRig.surge_off or MeasureRig.abs_off \
				or MeasureRig.axle_diff != VehicleInput.AxleDiff.STOCK \
				or ((MeasureRig.esc_off or MeasureRig.trailer_roll_off) and not chassis):
			printerr(("noesc / noabs / axle= / notrsp / nosurge change what doc=%s tabulates: run it"
					+ " per body") % _doc)
			get_tree().quit(1)
			return
		MeasureRig.esc_off = chassis
		MeasureRig.trailer_roll_off = chassis
		if _trace or _notc or _held_gear > 0 or not is_nan(_engine_inertia) \
				or not is_nan(_rear_lat_grip) or not is_nan(_bar_rear) or not is_nan(_cornering_peak) \
				or not is_nan(_bar_front) or not is_nan(_compliance) \
				or not is_nan(_ackermann) or not is_nan(_roll_steer.x) or not is_nan(_angdamp) \
				or _corner_ramp_s != CORNER_RAMP_S \
				or _circle or _hitch_pass or _plough_pass or _kerb or _side_pass or _scrape \
				or _arm_pass \
				or _rest or _cruise_probe() \
				or _tyre != "" or _surface >= 0 or not _step_speeds.is_empty() or _xwind or _headtail \
				or _wind_base != Vector3.ZERO:
			printerr("trace / notc / gear= / j= / rear_lat_grip= / bar_rear= / bar_front= /"
					+ " cornering_peak= / speeds= / ackermann= / rollsteer= / compliance= / angdamp= /"
					+ " ramp= / circle / hitch / plough / kerb / side / scrape / rest /"
					+ " pedal= / cruise /"
					+ " kickdown / pulse / xwind / headtail / wind= / tyre= / surface= change the passes a"
					+ " doc preset tabulates:"
					+ " run them per body")
			get_tree().quit(1)
			return
		# After the check above: each preset is the cruise probe alone.
		_cruise = _doc == "cruise" or _doc == "wind"
		_xwind = _doc == "wind"
		_headtail = _doc == "wind"
	var ref_file := FileAccess.open(REFERENCE_SPECS_PATH, FileAccess.READ)
	_reference = JSON.parse_string(ref_file.get_as_text())
	# Do not speed up with Engine.time_scale: it enlarges the physics step and breaks the
	# locked-60-Hz tuning (default car's 0-100 went 5.30 s -> 6.40 s at time_scale 8).
	if MeasureRig.add_ground(self, "Ground", RUN_LENGTH) == null:
		get_tree().quit(1)
		return
	if _surface >= 0 or _doc == "tyres":
		# Before the first body ticks, as the field below.
		_patch = MeasureRig.GripPatch.new()
		_patch.name = "GripPatch"
		add_child(_patch)
	if _circle and _trailer == "":
		_trailer = "bobtail"
	# Before the first body ticks: the plough pass lays its strip, where its wheels find the painted
	# terrains once.
	var restart := _reset_pass.bind(Phase.PROBE)
	var parked := -1
	if _stall:
		parked = ParkedPass.Kind.STALL
	elif _freerev:
		parked = ParkedPass.Kind.FREEREV
	elif _rest:
		parked = ParkedPass.Kind.REST
	elif _hb_turn:
		parked = ParkedPass.Kind.HANDBRAKE
	if parked >= 0:
		_probe = ParkedPass.new(parked, START_Z, _seconds, BRAKE_LOCK_SLIP, _trailer, _rest_state,
				_rest_crr, restart, _finish_vehicle)
	elif _hitch_pass:
		if not HitchPass.valid_filter(_trailer):
			get_tree().quit(1)
			return
		_probe = HitchPass.new(_trailer, restart, _finish_vehicle)
	elif _plough_pass:
		var selected := PloughPass.select_implements(flags)
		if selected.is_empty():
			get_tree().quit(1)
			return
		if _course:
			_trailer = selected[0].get_file().get_basename()
		_probe = PloughPass.new(self, flags, START_Z, selected, _held_gear, _trace, _trace_every,
				_trace_s, MeasureRig.PiHold.new(SPEED_HOLD_KP, SPEED_HOLD_KI), restart,
				_finish_vehicle, _gate_line, _hunting_gate, func() -> void: _droop_failures += 1)
	elif _kerb:
		_probe = KerbPass.new(self, START_Z, _seconds,
				MeasureRig.PiHold.new(SPEED_HOLD_KP, SPEED_HOLD_KI), restart, _finish_vehicle)
	elif _side_pass:
		_probe = SidePass.new(START_Z, _trace, restart, _finish_vehicle)
	elif _scrape:
		_probe = ScrapePass.new(self, START_Z, _trace, flags.has("onebody"),
				clampf(MeasureRig.float_flag(flags, "steer=", 0.0), -100.0, 100.0),
				MeasureRig.PiHold.new(SPEED_HOLD_KP, SPEED_HOLD_KI), restart, _finish_vehicle)
	elif _arm_pass:
		_probe = ArmPass.new(restart, _finish_vehicle)
	if which == "all" or _doc == "cornering" or _doc == "accel" or _doc == "top":
		var skip: Array = DOC_ACCEL_SKIP if _doc == "accel" \
				else DOC_CORNERING_SKIP if _doc == "cornering" else []
		_queue.assign(MeasureRig.wheel_driven_variants().filter(
				func(v: String) -> bool: return not skip.has(v)))
	elif _doc == "braking":
		_queue = DOC_BRAKING.duplicate()
	elif _doc == "cruise":
		_queue = DOC_CRUISE.duplicate()
	elif _doc == "wind":
		_queue = DOC_WIND.duplicate()
	elif _doc == "steer":
		_queue = DOC_STEER.duplicate()
	elif _doc == "freerev":
		_queue = DOC_FREEREV.duplicate()
	elif _doc == "esc":
		for v in _sine_variants():
			if DOC_ESC_SKIP.has(v):
				continue
			_queue.append_array([v, v])
			_esc_offs.append_array([false, true])
	elif _doc == "trailer_roll":
		for cfg: Array in MeasureRig.TRAILER_ROLL_CONFIGS:
			for pass_name in ["corner", "step"]:
				_queue.append("semi")
				_runs.append({"esc_off": cfg[0], "trsp_off": cfg[1], "pass": pass_name})
	elif _doc == "tyres":
		for v in DOC_TYRES:
			for cls in TyreCatalog.fitting(_tyre_fit(v)):
				for s in DOC_TYRE_SURFACES:
					_queue.append(v)
					_runs.append({"tyre": cls.id, "surface": s})
	else:
		_queue.assign(MeasureRig.variants_arg(which, MeasureRig.wheel_driven_variants()))
		if _queue.is_empty():
			get_tree().quit(1)
			return
	var steer_label := "steer stepped" if _step else "zero steer input"
	if _sine:
		steer_label = "sine with dwell"
	elif _circle:
		steer_label = "full right lock"
	elif _hitch_pass:
		steer_label = "parked"
	if _probe is PloughPass:
		_strip_text = "a flat plane, %.0f m of run, %s" % [RUN_LENGTH, _probe.strip_label()]
	else:
		_strip_text = "a flat plane, %.0f m of run, %s, %s, %.0f s cap per pass" % [
				RUN_LENGTH, _surface_label(), steer_label, _seconds]
	print("strip: %s\n" % _strip_text)
	MeasureRig.drive(100.0, 0.0)
	_first_pending = true


## `variant`'s `GroundDriveSpec.tyre_fit` (`TyreClass.Fit.NONE` on a body with no ground drive).
static func _tyre_fit(variant: String) -> int:
	var spec := Catalog.spec_of(variant)
	return spec.ground_drive.tyre_fit if spec != null and spec.ground_drive != null \
			else TyreClass.Fit.NONE


func _tyre_surface_label(surface: int) -> String:
	if _probe is PloughPass:
		return _probe.field_label()
	return Surface.display_name(surface) if surface >= 0 else "bare ground"


## What the strip is painted: per run under doc=tyres, else `surface=` or bare ground.
func _surface_label() -> String:
	if _doc == "tyres":
		return "painted per run"
	if _surface >= 0:
		return "painted %s (grip %.2f, drag %.2f)" % [Surface.display_name(_surface),
				Surface.ref_grip(_surface), Surface.drag(_surface)]
	return "bare (the tyre's asphalt)"


## `spawn`'s prep: the spec flags (`j=`, `rear_lat_grip=`, `bar_rear=`, `bar_front=`,
## `cornering_peak=`, `ackermann=`) on `car`'s own spec; none set leaves the shipped one.
func _spec_overrides(car: BaseVehicle) -> void:
	if [_engine_inertia, _rear_lat_grip, _bar_rear, _bar_front, _cornering_peak, _ackermann].all(
			func(f: float) -> bool: return is_nan(f)):
		return
	var gd := MeasureRig.own_ground_drive(car)
	if not is_nan(_engine_inertia):
		car.spec.engine_inertia = _engine_inertia
	if not is_nan(_rear_lat_grip):
		gd.rear_lat_grip = _rear_lat_grip
	if not is_nan(_bar_rear):
		gd.anti_roll_rate_rear = _bar_rear
	if not is_nan(_bar_front):
		# A rear that follows the front (-1) keeps the spec's rate: the flag moves the front alone.
		gd.anti_roll_rate_rear = gd.rear_anti_roll_rate()
		gd.anti_roll_rate = _bar_front
	if not is_nan(_cornering_peak):
		gd.cornering_peak_load = _cornering_peak
	if not is_nan(_ackermann):
		gd.ackermann = _ackermann


## CI reads the success prefix and failure phrase. Count only rows that reached tracking.
static func tracking_summary(rows: Array[Dictionary], failures: int, known: int) -> String:
	var measured := 0
	var skipped := 0
	for row in rows:
		if not row.has("tracking"):
			continue
		if row["tracking"]["skipped"]:
			skipped += 1
		else:
			measured += 1
	if measured == 0:
		return "no tracking measurements (%d skipped)" % skipped if skipped else ""
	var result := "all vehicles tracked straight"
	if failures > 0:
		result = "%d vehicle(s) with a tracking FAIL" % failures
	elif known > 0:
		result += " except %d known FAIL(s)" % known
	if skipped > 0:
		result += " in completed runs (%d measured, %d skipped)" % [measured, skipped]
	return result


func _next_vehicle() -> void:
	MeasureRig.free_body(self, _car)
	_car = null
	if _queue.is_empty():
		var summary := tracking_summary(_sweep, _tracking_failures, _known_failures)
		if summary != "":
			print(summary)
		if _droop_failures > 0:
			print("%d governor run(s) with a droop FAIL" % _droop_failures)
		if _known_failures > 0:
			print("  known FAIL(s) allowed by KNOWN_TRACKING_FAILS - see the plan named there")
		for allowed in _stale_allowances:
			print("  NOTE: %s is on KNOWN_TRACKING_FAILS but PASSED - delete the entry" % allowed)
		_write_report()
		if _doc == "braking":
			DocRegion.write(_doc, _braking_table())
		elif _doc == "cornering":
			DocRegion.write(_doc, _cornering_table())
		elif _doc == "accel":
			DocRegion.write(_doc, _accel_table())
		elif _doc == "top":
			DocRegion.write(_doc, _top_table())
		elif _doc == "cruise":
			DocRegion.write(_doc, _cruise_table())
		elif _doc == "wind":
			DocRegion.write(_doc, _wind_table())
		elif _doc == "steer":
			DocRegion.write(_doc, _steer_table())
		elif _doc == "tyres":
			DocRegion.write(_doc, _tyres_table())
		elif _doc == "esc":
			DocRegion.write(_doc, _esc_table())
		elif _doc == "freerev":
			DocRegion.write(_doc, _freerev_table())
		elif _doc == "trailer_roll":
			DocRegion.write(_doc, _trailer_roll_table())
		get_tree().quit(1 if _strict and (_tracking_failures + _droop_failures) > 0 else 0)
		return
	_variant = _queue.pop_front()
	if not _runs.is_empty():
		var run: Dictionary = _runs.pop_front()
		if run.has("pass"):
			# doc=trailer_roll: this run's configuration and its one pass.
			MeasureRig.esc_off = run["esc_off"]
			MeasureRig.trailer_roll_off = run["trsp_off"]
			_corner = run["pass"] == "corner"
			_track_only = _corner
			_step = not _corner
		else:
			_tyre = run["tyre"]
			_surface = run["surface"]
	if _patch != null:
		_patch.surface = _surface
	_current = {"variant": _variant, "family": String(Catalog.VARIANTS[_variant]["family"])}
	if not _esc_offs.is_empty():
		MeasureRig.esc_off = _esc_offs.pop_front()
	_current["noesc"] = MeasureRig.esc_off
	_current["notrsp"] = MeasureRig.trailer_roll_off
	_top_seen = 0.0
	_brake_i = 0
	_brake_rows = []
	_body_overlaps = RayWheel.start_overlaps
	_body_sweeps = RayWheel.contact_sweeps
	_car = MeasureRig.spawn(self, _variant, _spec_overrides) as BaseVehicle
	_current["abs"] = _car.spec.ground_drive.abs_equipped
	if _surge_pin != null:
		_surge_pin.set("body", _car)
	MeasureRig.apply_roll_steer(_car, _roll_steer)
	MeasureRig.apply_compliance(_car, _compliance)
	var tyre := MeasureRig.fit_tyre(_car, _tyre)
	if _tyre != "" or _surface >= 0:
		_current["tyre"] = tyre
		_current["stock"] = _car.drive != null and _car.drive.tyre == _car.spec.ground_drive.tyre
		_current["surface"] = _surface
		print("--- %s: tyre %s, on %s ---" % [_variant, tyre,
				_tyre_surface_label(_surface)])
	# Strip top is y=0; wheels just touching, no spawn drop onto the springs.
	MeasureRig.place(_car, Transform3D(Basis.IDENTITY, Vector3(0.0, _car.rest_ride_height(), START_Z)))
	_apply_trailer()
	_build_reference()
	if _coast:
		_car.contact_monitor = true
		_car.max_contacts_reported = 8
	_tc_run = _tc
	if _cruise_probe():
		_start_cruise()
	elif _sine:
		_start_sine()
	elif _step:
		_start_step()
	elif _circle:
		_start_circle()
	elif _probe != null:
		_probe.start(_car, "%s (%s)" % [_variant, _drive_label(_car.spec)], _current)
	elif _track_only:
		_reset_pass(Phase.TRACKING)
	else:
		_start_accel()


## The accel pass from a standstill: floored at once, or with `trace` held on the foot brake for
## TRACE_SETTLE_S first (`_tick_accel` floors it and restarts the clock).
func _start_accel() -> void:
	_reset_pass(Phase.ACCEL)
	InputRouter.set_manual_gearbox(_held_gear > 0)
	_trace_settling = _trace
	if _trace_settling:
		_drive_accel(0.0, 100.0)
	else:
		_drive_accel(_pedal * 100.0)


## The accel pass's bridge stash: `gear=` and `notc` ride it; every other pass drives D with TC.
func _drive_accel(accel_pct: float, brake_pct := 0.0) -> void:
	MeasureRig.drive(accel_pct, brake_pct, 0.0, false, maxi(_held_gear, 1), _notc)


## Swap the spawn attachment for `trailer=`'s before the first tick: set_attachment only remembers
## an id until the coupling countdown has run, then couples it (TowHost.SPAWN_COUPLE_TICKS).
func _apply_trailer(body: BaseVehicle = null) -> void:
	if body == null:
		body = _car
	if _trailer == "" and body is TractorVehicle:
		# Bare tractor by default: a carried implement's weight moves its axle loads.
		body.call(&"set_attachment", AttachmentCatalog.NONE)
		return
	if _trailer == "" or not body.has_method(&"attachment_ids"):
		return
	var found := _trailer in ["bobtail", "none"]
	var want := AttachmentCatalog.NONE
	if not found:
		for id: String in body.call(&"attachment_ids"):
			if id.get_file().get_basename() == _trailer:
				want = id
				found = true
	if not found:
		print("  %s has no attachment '%s'; measured on its spawn attachment" % [_variant, _trailer])
		return
	body.call(&"set_attachment", want)
	_current["trailer"] = _trailer


func _reset_pass(phase: Phase) -> void:
	# A respawn resets the live mass to the spec's.
	if not is_nan(_live_kg) and _car != null and _car.is_inside_tree():
		_car.set_live_mass(_live_kg)
		if _rf_tables.has("flat") and _rf_tables["flat"] != _car.drive.esc_reference_k:
			_rf_tables["flat"] = _car.drive.esc_reference_k
			_print_reference_pick()
	_phase = phase
	_t = 0.0
	_peak = 0.0
	_peak_gear = -1
	_peak_rpm = 0.0
	_dist = 0.0
	_marks = {}
	_settle_t = 0.0
	_settle_v = 0.0
	_prev_settle_t = 0.0
	_prev_settle_v = 0.0
	# Must reset: a stale _prev_v reads the first tick of a new pass as the last vehicle's terminal speed falling to zero.
	_prev_v = 0.0
	_tc_fuel = 1.0
	_loss = {"spin": 0.0, "limiter": 0.0, "shift": 0.0, "torque": 0.0, "stall": 0.0, "gears": {},
			"force": 0.0, "budget": 0.0, "under_peak": 0.0, "past_peak": 0.0, "tick_cap": 0.0,
			"tcs": 0.0}
	_launch = {}
	_limiter_cut = false
	_shift_cut = false
	_cut_gear = -1
	_cut_pending = false
	_gate = {}
	_trace_ticks = 0
	_coast_v0 = 0.0
	_coast_declared = 0.0
	_coast_overrun = 0.0
	_coast_crank_kg = 0.0
	_coast_tyres = 0.0
	_coast_locked = 0
	_coast_ticks = 0
	_contact_peak = 0
	_contact_t0 = -1.0
	_contact_t1 = -1.0
	_latched = false
	_track_dist = 0.0
	_drift_peak = 0.0
	_drift_final = 0.0
	_heading_peak = 0.0
	_front_lift_ticks = 0
	_corner_ramping = false
	_corner_speed = _corner_target(_car.spec)
	_corner_ramp_t = 0.0
	_corner_lat = 0.0
	_corner_peak = 0.0
	_corner_front = 0.0
	_corner_rear = 0.0
	_corner_slid = false
	_corner_rolled = false
	_corner_roll = 0.0
	_corner_tyre = 0.0
	_corner_peak_tyre = 0.0
	_corner_drive = 0.0
	_corner_first = {}
	_corner_xfer0 = Vector2.ZERO
	_corner_lltd = NAN
	_corner_lifted = 0
	_corner_swing = 0.0
	_corner_unloaded = 0
	_corner_tip = {}
	_corner_lift = {}
	_corner_prev_speed = NAN
	_corner_hold.integral = 0.0
	_corner_path = 0.0
	_corner_path_peak = 0.0
	_brake_on = false
	_brake_v0 = 0.0
	_brake_t = 0.0
	_brake_lock_t = 0.0
	_brake_abs_t = 0.0


func _physics_process(delta: float) -> void:
	MeasureRig.apply_lab(_car)
	if _first_pending:
		_first_pending = false
		_next_vehicle()
		return
	if _car == null or _phase == Phase.DONE:
		return
	_t += delta
	MeasureRig.apply_angdamp(_car, _angdamp)
	# A trailer couples after the spawn countdown: `notrsp` unfits it once it is there.
	if MeasureRig.trailer_roll_off:
		MeasureRig.towed(_car)
	if _coast:
		var n := _car.get_contact_count()
		_contact_peak = maxi(_contact_peak, n)
		# First/last timestamps distinguish a scraping hull (long window) from a spawn bounce.
		if n > 0:
			if _contact_t0 < 0.0:
				_contact_t0 = _t
			_contact_t1 = _t
	if _phase == Phase.ACCEL:
		_tick_accel(delta)
	elif _phase == Phase.COAST:
		_tick_coast()
	elif _phase == Phase.CORNERING:
		_tick_cornering(delta)
	elif _phase == Phase.BRAKING:
		_tick_braking(delta)
	elif _phase == Phase.STEP:
		_tick_step(delta)
	elif _phase == Phase.SINE:
		_tick_sine(delta)
	elif _phase == Phase.CRUISE:
		_tick_cruise(delta)
	elif _phase == Phase.CIRCLE:
		_tick_circle(delta)
	elif _phase == Phase.PROBE:
		_probe.tick(delta, _t)
	else:
		_tick_tracking()


## Keep the first sample at the maximum. A shift or slowdown can follow before settling.
func _sample_peak(speed: float, gear: int, rpm: float) -> void:
	if speed > _peak or (_peak_gear < 0 and speed == _peak):
		_peak = speed
		_peak_gear = gear
		_peak_rpm = rpm


func _tick_accel(delta: float) -> void:
	if _trace_settling:
		if _t < TRACE_SETTLE_S:
			return
		_trace_settling = false
		_parked_front = _front_axle_load()
		_parked_pitch = _car.telemetry.pitch
		_parked_kingpin = _kingpin_load(0.0)
		_parked_moment = _transfer_moment(0.0)
		# The clock starts on the pedal: a line at t has had t of floored ticks.
		_reset_pass(Phase.ACCEL)
		_drive_accel(_pedal * 100.0)
		_print_trace_header()
		return
	# The demand that drove this tick (tc: its fuel), then next tick's.
	var pedal := _tc_fuel if _tc_run else _pedal
	if _tc_run:
		# Held through a shift cut: the wheels unload there, and the integral would wind up.
		if not _car.drivetrain.shift_cut_active():
			_tc_fuel = TcPedal.step(_tc_fuel, _car.wheels, delta, _car.drivetrain)
		_drive_accel(PedalMap.pedal_for(_car.spec, _tc_fuel, _car.drivetrain.rpm) * 100.0)
	var v: float = _car.telemetry.speed  # signed m/s, read out of the sim
	_inst_a = (v - _prev_v) / delta
	_prev_v = v
	_dist += absf(v) * delta
	_sample_peak(maxf(0.0, v), _car.telemetry.gear_byte, _car.telemetry.rpm)
	for kmh in [50.0, 96.56, 100.0, 150.0, 200.0]:
		if not _marks.has(kmh) and v * 3.6 >= kmh:
			_marks[kmh] = _t
	if not _marks.has("quarter") and _dist >= 402.34:
		_marks["quarter"] = Vector2(_t, v * 3.6)
	_latch_cuts(delta)
	_sample_launch(delta, pedal)
	if _trace:
		_sample_gates()
	if _doc == "accel":
		if _marks.has(LAUNCH_MARKS[-1]) or _t >= _seconds:
			_end_launch_run()
		return
	if _doc == "tyres":
		if v * 3.6 >= TYRES_LAUNCH_KMH or _t >= _seconds:
			_end_tyre_launch(v * 3.6 >= TYRES_LAUNCH_KMH)
		return
	# Plateaued: call it rather than idling at terminal speed for the rest of the budget.
	var settled := _t - _settle_t >= SETTLE_WINDOW
	if settled and _peak - _settle_v < maxf(SETTLE_ABS, _peak * SETTLE_REL):
		_report_accel(false)
		return
	if settled:
		# Kept for the cap note: a cap just past a restart would otherwise report a gain over 0 s.
		_prev_settle_t = _settle_t
		_prev_settle_v = _settle_v
		_settle_t = _t
		_settle_v = _peak
	if _t >= _seconds:
		_report_accel(true)


## The cuts that shaped the car's last tick. The limiter's is the drivetrain's own record
## (`Drivetrain.on_limiter`: its hard cut, or a crossing landed on the redline). A shift cut ran if
## one was still pending from the tick before or a shift latched it in this one (`shift_cut_active`
## reads the count after its decrement, so it misses a cut's last tick).
func _latch_cuts(delta: float) -> void:
	var spec: VehicleSpec = _car.spec
	var dt: Drivetrain = _car.drivetrain
	_limiter_cut = dt.on_limiter
	_shift_cut = _cut_pending or (Drivetrain.is_shift(_cut_gear, dt.gear_byte)
			and Drivetrain.shift_cut_ticks(spec.shift_cut_s, delta) > 0)
	_cut_gear = dt.gear_byte
	_cut_pending = dt.shift_cut_active()


## One tick of the launch breakdown (§ launch breakdown), until the last LAUNCH_MARKS mark latches.
## The cuts are the ones that shaped the tick (`_latch_cuts`).
func _sample_launch(delta: float, pedal: float) -> void:
	if _launch.has(LAUNCH_MARKS[-1]):
		return
	var spec: VehicleSpec = _car.spec
	var gd := spec.ground_drive
	var dt: Drivetrain = _car.drivetrain
	var spinning := false
	var spare_grip := true
	var tcs := false
	var omega := 0.0
	var driven := 0
	for w in _car.wheels:
		if not w.driven:
			continue
		omega += w.omega
		driven += 1
		# The body's own TC acts off the ground too (`RayWheel.tick`).
		tcs = tcs or w.tcs_active
		if not w.in_contact:
			spare_grip = false
			continue
		var budget := w.long_budget(gd)
		_loss["force"] += w.force_long * delta
		_loss["budget"] += budget * delta
		_split_deficit(w, gd, budget, delta)
		if w.slip >= TcPedal.TARGET_SLIP:
			spare_grip = false
			if w.slip > SPIN_SLIP:
				spinning = true
	var wheel_rpm := _wheel_rpm(omega / maxf(1.0, driven), dt.gear_byte)
	var cut := _limiter_cut
	var shifting := _shift_cut
	if spinning:
		_loss["spin"] += delta
	if cut:
		_loss["limiter"] += delta
	if shifting:
		_loss["shift"] += delta
	if tcs:
		_loss["tcs"] += delta
	# TC holds the slip just under the peak, which reads as spare grip; a held wheel is not
	# torque-bound.
	if pedal >= LAUNCH_FLOORED and spare_grip and not cut and not shifting and not tcs:
		_loss["torque"] += delta
		if wheel_rpm < Drivetrain.launch_target_rpm(spec, 1.0):
			_loss["stall"] += delta
	var gears: Dictionary = _loss["gears"]
	gears[dt.gear_byte] = float(gears.get(dt.gear_byte, 0.0)) + delta
	for kmh in LAUNCH_MARKS:
		if _marks.has(kmh) and not _launch.has(kmh):
			_launch[kmh] = _loss.duplicate(true)


## Splits one driven contact's `budget - force_long` into `_loss`'s three deficit buckets, which sum
## to it exactly: `tick_cap`, what the one-tick cap (`RayWheel.long_cap`) took off the curve force
## where it bound; the
## rest, the curve short of its 1.0 peak (plus the share lateral slip takes), is `under_peak` or
## `past_peak` by the slip's side of TcPedal.TARGET_SLIP. The wheel's fields are from its last tick,
## the body's velocity one step on: the slip denominator is exact under the wheel's `slip_floor`,
## which is where the cap binds.
func _split_deficit(w: RayWheel, gd: GroundDriveSpec, budget: float, delta: float) -> void:
	var up := _car.global_transform.basis.y
	var wheel_forward := Basis(up, w.steer_angle) * -_car.global_transform.basis.z
	var forward := (wheel_forward - w.contact_normal * wheel_forward.dot(w.contact_normal)).normalized()
	var vel := VehicleMath.point_velocity(_car, w.contact_point)
	var slip_denom := maxf(absf(vel.dot(forward)), w.slip_floor)
	var slip_long := w.slip * signf(w.force_long)
	var budget_lat := w.lat_budget(gd)
	var curve := RayWheel.combined_slip_force(slip_long,
			-vel.dot(forward.cross(w.contact_normal)) / slip_denom, budget, budget_lat,
			gd.grip_curve, RayWheel.lateral_peak_slip(w.suspension_force * w.tyre_share,
				w.lateral_reference_load(), gd.load_sensitivity, gd.cornering_peak_load)).x
	var capped := curve - w.force_long if absf(curve) > w.long_cap else 0.0
	_loss["tick_cap"] += capped * delta
	_loss["under_peak" if w.slip < TcPedal.TARGET_SLIP else "past_peak"] += \
			(budget - w.force_long - capped) * delta


## "spin 1.20 s, limiter 0.31 s, ...; grip use 0.62 (under peak 0.05, past peak 0.30, tick cap
## 0.03); gears 1 2.10, 2 1.00 s": one LAUNCH_MARKS snapshot. Grip use is the driven tyres' force
## over their `RayWheel.long_budget`, time-weighted; the bracket is the rest of that budget
## (`_split_deficit`), so the four sum to 1.
static func _loss_label(l: Dictionary) -> String:
	var gears: Array[String] = []
	var bytes: Array = (l["gears"] as Dictionary).keys()
	bytes.sort()
	for g: int in bytes:
		gears.append("%d %.2f" % [g, l["gears"][g]])
	var d := _deficit_shares(l)
	return ("spin %.2f s, limiter %.2f s, shift %.2f s, tcs %.2f s, torque-bound %.2f s"
			+ " (%.2f s under stall);"
			+ " grip use %.2f (under peak %.2f, past peak %.2f, tick cap %.2f); gears %s s") % [
			l["spin"], l["limiter"], l["shift"], l["tcs"], l["torque"], l["stall"], _grip_use(l), d.x,
			d.y, d.z, ", ".join(gears)]


static func _grip_use(l: Dictionary) -> float:
	return float(l["force"]) / maxf(float(l["budget"]), 1.0)


## (under peak, past peak, tick cap), each a share of the time-weighted budget like `_grip_use`.
static func _deficit_shares(l: Dictionary) -> Vector3:
	return Vector3(l["under_peak"], l["past_peak"], l["tick_cap"]) / maxf(float(l["budget"]), 1.0)


func _print_launch() -> void:
	for kmh in LAUNCH_MARKS:
		if _launch.has(kmh):
			print("  %-13s : %s" % ["launch 0-%.0f" % kmh, _loss_label(_launch[kmh])])


## Count the ticks observed in each gear. The shift tick belongs to the incoming gear,
## including on the first shift out of the launch gear.
func _sample_handover() -> void:
	var dt: Drivetrain = _car.drivetrain
	var gear := dt.gear_byte
	if gear != int(_gate["gear"]):
		var from := int(_gate["gear"])
		var dwell := float(_trace_ticks - int(_gate["first_tick"])) / Engine.physics_ticks_per_second
		if dwell < float(_gate["dwell_min"]):
			_gate["dwell_min"] = dwell
			_gate["dwell_gear"] = from
		var rec := MeasureRig.shift_record(_car, _t, from, gear)
		rec["slip_ticks"] = 0
		rec["tc_peak"] = 0.0
		(_gate["shifts"] as Array).append(rec)
		_gate["slipping"] = rec
		_gate["gear"] = gear
		_gate["first_tick"] = _trace_ticks
	# The shift's handover: its ticks until the coupling locks (or the converter's law takes it), and
	# the peak torque it carried at the crank.
	var slipping: Dictionary = _gate.get("slipping", {})
	if not slipping.is_empty():
		slipping["tc_peak"] = maxf(float(slipping["tc_peak"]), absf(dt.coupling_torque))
		# The closing solve contributes torque, but its published state is already locked.
		if dt.coupling_state == Drivetrain.CouplingState.SLIPPING and not dt.converting:
			slipping["slip_ticks"] = int(slipping["slip_ticks"]) + 1
		else:
			slipping["slip_s"] = float(slipping["slip_ticks"]) / Engine.physics_ticks_per_second
			_gate["slipping"] = {}


## One tick of the launch trace (§ launch trace): its line on cadence (and on every gear change
## inside the launch), then the gates' running state until the launch window closes. Every field is
## the state the car's last tick left, read as `_sample_launch` reads it; the two cuts are the ones
## that shaped that tick (`_latch_cuts`), before fuel floors and rev matching.
func _sample_gates() -> void:
	var spec: VehicleSpec = _car.spec
	var dt: Drivetrain = _car.drivetrain
	var v: float = _car.telemetry.speed
	var gear := dt.gear_byte
	if _gate.is_empty():
		_gate = {"open": true, "end": "", "end_t": 0.0, "gear": gear, "first_tick": 1, "shifts": [],
				"dwell_min": INF, "dwell_gear": gear, "limiter": 0, "cut": false, "cuts": [],
				"gap": {"over": -INF}, "shift_gap": {"over": -INF}, "events": [], "a_peak": 0.0, "a_peak_t": 0.0, "lifted": 0, "pitch": [],
				"h_l": (_car.global_transform * _car.center_of_mass).y
						/ maxf(_transfer_wheelbase(), 0.01)}
	_trace_ticks += 1
	var wheel_rpm := _wheel_rpm(_driven_omega(), gear)
	# A CVT holds its crank through the launch: its spread once the first second is past.
	if Drivetrain.is_cvt(spec) and _gate["open"] and _t >= 1.0:
		_gate["crank_lo"] = minf(float(_gate.get("crank_lo", INF)), _car.telemetry.rpm)
		_gate["crank_hi"] = maxf(float(_gate.get("crank_hi", -INF)), _car.telemetry.rpm)
	var cut := _limiter_cut
	var share := _front_axle_load() / maxf(_parked_front, 1.0)
	var xfer := _transfer_share(_inst_a)
	var shifted := gear != int(_gate["gear"])
	if (_t <= _trace_s and (_trace_ticks - 1) % _trace_every == 0) or (shifted and _gate["open"]):
		print(_trace_line(wheel_rpm, share, xfer))
		if _trace_contact:
			_print_contacts()
	if not _gate["open"]:
		return
	var road_omega := v / dt.road_radius
	_sample_handover()
	if cut:
		_gate["limiter"] = int(_gate["limiter"]) + 1
		if not _gate["cut"]:
			(_gate["cuts"] as Array).append(_t)
	_gate["cut"] = cut
	if _front_lifted():
		_gate["lifted"] = int(_gate["lifted"]) + 1
	# Accelerating ticks only: on a slowing one (the brake's release) the gap is the body's lag. A gap
	# inside a shift's handover or cut belongs to the shift policy: kept apart, reported, not gated.
	var handover: Dictionary = _gate.get("slipping", {})
	var in_shift := not handover.is_empty() or _shift_cut
	var key := "shift_gap" if in_shift else "gap"
	# Judged on the overshoot (`_gap_split`'s `over`): what the body's pitching and heave leave of it.
	var kin := _body_kinematics()
	var split := _gap_split(kin, _gate.get("kin", {}), xfer - share)
	_gate["kin"] = kin
	var over := NAN
	if not split.is_empty():
		over = float(split["over"])
	if _inst_a > 0.0 and not is_nan(over) and over > float(_gate[key]["over"]):
		_gate[key] = {"over": over, "gap": xfer - share, "t": _t, "share": share,
				"a": _inst_a, "split": split,
				"shift": "%s>%s" % [MeasureRig.gear_label(handover["from"]),
						MeasureRig.gear_label(handover["to"])]
				if not handover.is_empty() else "a shift cut"}
	# Each event (the launch, then each shift's settle) is judged on its own swing: the largest step
	# the steady share has taken within it. The launch's runs from parked (1.0). A shift's is the
	# larger of the rise through its handover and cut (from the shift's tick to its highest) and the
	# fall since, the body still answering the first as the second comes. Its worst tick is kept.
	if shifted:
		_gate["shift_lo"] = xfer
		_gate["shift_hi"] = xfer
	elif in_shift:
		_gate["shift_hi"] = maxf(float(_gate.get("shift_hi", xfer)), xfer)
	if key == "gap" and _inst_a > 0.0 and not is_nan(over):
		var shifts: Array = _gate["shifts"]
		var event := "launch" if shifts.is_empty() else "%s>%s" % [
				MeasureRig.gear_label(shifts[-1]["from"]), MeasureRig.gear_label(shifts[-1]["to"])]
		var events: Array = _gate["events"]
		if events.is_empty() or events[-1]["event"] != event:
			var launch := shifts.is_empty()
			events.append({"event": event, "margin": -INF, "peak": {"over": -INF},
					"hi": 1.0 if launch else float(_gate.get("shift_hi", xfer)),
					"lo": 1.0 if launch else float(_gate.get("shift_lo", xfer))})
		var e: Dictionary = events[-1]
		var hi := float(e["hi"])
		var swing := maxf(hi - float(e["lo"]), hi - xfer)
		var allowance := maxf(GATE_XFER_GAP, _step_overshoot(GATE_XFER_ZETA) * swing)
		var tick := {"over": over, "allowance": allowance, "t": _t}
		if over - allowance > float(e["margin"]):
			e["margin"] = over - allowance
			e["worst"] = tick
		if over > float(e["peak"]["over"]):
			e["peak"] = tick
	# The launch gear's stretch, for the pitch-per-g reading: t, pitch over parked, predicted, a.
	if (_gate["shifts"] as Array).is_empty():
		(_gate["pitch"] as Array).append(Vector4(_t, _car.telemetry.pitch - _parked_pitch,
				_predicted_pitch(_inst_a), _inst_a))
	if _inst_a > float(_gate["a_peak"]):
		_gate["a_peak"] = _inst_a
		_gate["a_peak_t"] = _t
	if _held_gear > 0:
		var up := ShiftPolicy.upshift_rpm(spec, gear, 1.0)
		if Drivetrain.wheel_engine_rpm(spec, road_omega, gear) >= up:
			_close_gates("held in D%d to its %.0f rpm upshift point" % [gear, up])
	elif v * 3.6 >= LAUNCH_MARKS[-1]:
		_close_gates("to %.0f km/h" % LAUNCH_MARKS[-1])


func _close_gates(why: String) -> void:
	_gate["open"] = false
	_gate["end"] = why
	_gate["end_t"] = _t


## "  1.250   38.2   D1  4980    5010 S   -30  0.59  1.00    -     -    86% | FL +0.11* FR +0.10 ":
## t, km/h, gear, published rpm (the crank), the wheel-side rpm through the gear (the coupling's
## synchronous speed), the coupling's state (O open, S slipping, L locked) and slip (crank less
## wheel side, rpm), `clutch` (the commanded capacity over the rating), the delivered fuel
## (`applied_throttle`), the limiter and shift cuts, the front axle's load over parked and what
## steady transfer predicts at the body's acceleration (`_transfer_share`), that acceleration in g,
## then each driven wheel's slip (signed by its force; * = its TC held drive back).
func _trace_line(wheel_rpm: float, front_share: float, xfer: float) -> String:
	var dt: Drivetrain = _car.drivetrain
	var slips: Array[String] = []
	for w in _car.wheels:
		if w.driven:
			slips.append("%s %+.2f%s" % [MeasureRig.wheel_label(_car,w), w.slip * signf(w.force_long),
					"*" if w.tcs_active else " "])
	# `c`: O(pen), S(lipping), L(ocked), or H while the converter's (hydrodynamic) law carries it.
	var state := "H" if dt.converting else "OSL"[dt.coupling_state]
	if Drivetrain.is_cvt(_car.spec):
		slips.append("| i %.4f" % dt.cvt_i)
	return ("  %7.3f %6.1f %4s %5.0f %7.0f %s %5.0f %6.2f %6.0f %5.2f %4s %5s %5.0f%% %4.0f%% %+5.2f"
			+ " | %s") % [_t,
			_car.telemetry.speed * 3.6, MeasureRig.gear_label(dt.gear_byte), _car.telemetry.rpm, wheel_rpm,
			state, _car.telemetry.rpm - wheel_rpm, dt.clutch, dt.coupling_torque, dt.applied_throttle,
			"CUT" if _limiter_cut else "-", "CUT" if _shift_cut else "-", front_share * 100.0,
			xfer * 100.0, _inst_a / BrakeSizing.G, " ".join(slips)]


## `contact`: under a trace line, each wheel's load and where its contact query rests, as the car's
## last tick left them: "FL  18.76 kN  78.11 mm  at (-0.720, +0.000, 2743.004)  n (-0.0000,
## +1.0000, +0.0000)  Strip": suspension force, compression, the patch, the contact normal and the
## collider (`RayWheel.contact_collider`). A one-tick load spike with no drive step reads here.
func _print_contacts() -> void:
	for w in _car.wheels:
		if not w.in_contact:
			print("      %-4s off the ground" % MeasureRig.wheel_label(_car,w))
			continue
		var collider: Node = null
		if w.contact_collider != 0:
			collider = instance_from_id(w.contact_collider) as Node
		print("      %-4s %6.2f kN %6.2f mm  at (%+.3f, %+.3f, %.3f)  n (%+.4f, %+.4f, %+.4f)  %s" % [
				MeasureRig.wheel_label(_car,w), w.suspension_force / 1000.0, w.compression * 1000.0,
				w.contact_point.x, w.contact_point.y, w.contact_point.z, w.contact_normal.x,
				w.contact_normal.y, w.contact_normal.z,
				collider.name if collider != null else "no rest contact"])


func _print_trace_header() -> void:
	print("  %-13s : parked front axle %.1f kN; a line every %d tick(s) to %.1f s, and each gear change"
			% ["trace", _parked_front / 1000.0, _trace_every, _trace_s])
	var hitch_y := _hitch_y()
	if hitch_y >= 0.0:
		# The coupling's parked state, which `xfer` counts from: the pull the braked bodies hold.
		print("  %-13s : pull %+.1f kN at the hitch's %.2f m, %.1f kN resting on it" % ["  coupled",
				_parked_moment / maxf(hitch_y, 0.01) / 1000.0, hitch_y, _parked_kingpin / 1000.0])
	print("  %7s %6s %4s %5s %7s %s %5s %6s %6s %5s %4s %5s %6s %5s %5s | %s" % ["t s", "km/h",
			"gear", "rpm", "whl rpm", "c", "slip", "clutch", "Tc", "fuel", "lim", "shift", "front",
			"xfer", "a g", "driven slip (* = TC)"])


## The launch gates (§ launch trace), each PASS or FAIL with its figure.
func _print_gates() -> void:
	if _gate.is_empty():
		return
	if _gate["open"]:
		_close_gates("until the pass ended at %.1f km/h" % (_car.telemetry.speed * 3.6))
	var spec: VehicleSpec = _car.spec
	print("  %-13s : over the launch %s, %.2f s" % ["gates", _gate["end"], _gate["end_t"]])
	var shifts: Array = _gate["shifts"]
	var downs := 0
	var steps: Array[String] = []
	for s: Dictionary in shifts:
		if int(s["to"]) < int(s["from"]):
			downs += 1
		steps.append("%s>%s %.2f s" % [MeasureRig.gear_label(s["from"]),
				MeasureRig.gear_label(s["to"]), s["t"]])
	if Drivetrain.is_cvt(spec):
		_print_cvt_gates(spec, steps)
		return
	_gate_line("shifts", downs == 0, "%d%s%s" % [shifts.size(), ", %d down" % downs if downs > 0
			else "", ": " + ", ".join(steps) if not steps.is_empty() else ""])
	if not shifts.is_empty():
		print("  %-13s : %s" % ["  each shift", MeasureRig.shifts_label(shifts)])
	var dwell: float = _gate["dwell_min"]
	_gate_line("gear dwell", dwell >= GATE_MIN_GEAR_S, "no gear left" if is_inf(dwell)
			else "shortest %.2f s in %s, floor %.2f s" % [dwell, MeasureRig.gear_label(_gate["dwell_gear"]),
			GATE_MIN_GEAR_S])
	var cuts: Array = _gate["cuts"]
	var limiter := "%d ticks" % _gate["limiter"]
	if cuts.size() >= 2:
		var span: float = cuts[-1] - cuts[0]
		limiter += ", the cut cycles at %.1f Hz (%d cuts over %.2f s)" % [(cuts.size() - 1) / span,
				cuts.size(), span]
	elif cuts.size() == 1:
		limiter += ", one cut from %.2f s" % cuts[0]
	_gate_line("limiter", int(_gate["limiter"]) == 0, limiter)
	_gate_line.callv(["landing"] + _landing_gate(shifts, spec))
	_gate_line.callv(["hunting"] + _hunting_gate(shifts))
	_print_axle_gates()


## A CVT's launch: its range changes reported, not gated (synchronous, no shift: dwell, landing and
## hunting do not apply), the crank's spread after the first second against limit-load control's
## speed at the governor's demand (`Drivetrain.governor_demand`), the limiter reported, then the
## front axle as on any box.
func _print_cvt_gates(spec: VehicleSpec, steps: Array[String]) -> void:
	print("  %-13s : %d range change(s), synchronous, not gated%s" % ["ranges", steps.size(),
			": " + ", ".join(steps) if not steps.is_empty() else ""])
	var lo := float(_gate.get("crank_lo", NAN))
	var hi := float(_gate.get("crank_hi", NAN))
	var limit := Drivetrain.cvt_limit_rpm(spec, _car.drivetrain.governor_demand)
	print("  %-13s : %s; limit-load speed %.0f rpm, setting %.0f rpm" % ["crank",
			"held %.0f-%.0f rpm after 1 s" % [lo, hi] if not is_nan(lo) else "pass under 1 s",
			limit, PedalMap.setting_rpm(spec, _car.drivetrain.governor_demand)])
	# No gear to hold into it: a crank on the limiter here is the governor's high idle (the redline)
	# with the load off, the top setting's own end.
	print("  %-13s : %d ticks at the high idle, not gated (no gear to hold into it)"
			% ["  limiter", _gate["limiter"]])
	_print_axle_gates()


## The front-axle gate and its notes, the shift's and the CVT's alike.
func _print_axle_gates() -> void:
	var gap: Dictionary = _gate["gap"]
	var events: Array[String] = []
	var within := true
	for e: Dictionary in _gate["events"]:
		var over := float(e["margin"]) > 0.0
		within = within and not over
		var tick: Dictionary = e["worst"] if over else e["peak"]
		events.append("%s %.1f of %.1f at %.2f s%s" % [e["event"], float(tick["over"]) * 100.0,
				float(tick["allowance"]) * 100.0, tick["t"], " OVER" if over else ""])
	_gate_line("front axle", int(_gate["lifted"]) == 0 and within,
			"%s, lifted %d ticks; allowance %.0f %% of each event's swing, at least %.0f points" % [
			_gap_label(gap), _gate["lifted"], _step_overshoot(GATE_XFER_ZETA) * 100.0,
			GATE_XFER_GAP * 100.0])
	if gap.has("split"):
		print("  %-13s : %s (the peak tick's)" % ["  front split", _split_label(gap["split"])])
	if not events.is_empty():
		print("  %-13s : %s (points of overshoot against that tick's allowance: each event's peak, or its worst tick when OVER)"
				% ["  per event", ", ".join(events)])
	var shift_gap: Dictionary = _gate["shift_gap"]
	if not is_inf(float(shift_gap["over"])):
		# Not a gate: § The shift policy owns it.
		print("  %-13s : %s, in %s (§ The shift policy)" % ["  in shifts", _gap_label(shift_gap),
				shift_gap["shift"]])
	print("  %-13s : peak acceleration %.2f g at %.2f s" % ["  front why",
			float(_gate["a_peak"]) / BrakeSizing.G, _gate["a_peak_t"]])
	_print_pitch()


## The share of a step a second-order body damped at `zeta` (0..1) overshoots it by.
static func _step_overshoot(zeta: float) -> float:
	return exp(-zeta * PI / sqrt(1.0 - zeta * zeta))


## "8 points of overshoot at 2.25 s (that tick: 12 under steady transfer, 49 % of
## parked at +0.43 g)": a `_sample_gates` peak. `front split` is that tick's alone.
static func _gap_label(gap: Dictionary) -> String:
	if is_inf(float(gap["over"])):
		return "no accelerating tick"
	return ("%.0f points of overshoot at %.2f s (that tick: %.0f under steady "
			+ "transfer, %.0f %% of parked at %+.2f g)") % [
			float(gap["over"]) * 100.0, gap["t"], float(gap["gap"]) * 100.0,
			float(gap["share"]) * 100.0, float(gap["a"]) / BrakeSizing.G]


## Not a gate: body pitch over a/g on the launch gear's middle stretch (PITCH_TRIM), beside h/L and
## what the springs and links predict (`_predicted_pitch`), both averaged over the same ticks.
func _print_pitch() -> void:
	var samples: Array = _gate["pitch"]
	if samples.size() < 2:
		return
	var t0: float = samples[0].x
	var span: float = samples[-1].x - t0
	var sum := Vector3.ZERO  # pitch, predicted, a
	var n := 0
	for s: Vector4 in samples:
		if s.x >= t0 + span * PITCH_TRIM and s.x <= t0 + span * (1.0 - PITCH_TRIM):
			sum += Vector3(s.y, s.z, s.w)
			n += 1
	var g := sum.z / maxf(n, 1) / BrakeSizing.G
	if n == 0 or g <= 0.01:
		print("  %-13s : no steady stretch in the launch gear" % "  pitch")
		return
	print(("  %-13s : %.2f deg per g over %.2f-%.2f s of the launch gear at %.2f g, predicted %.2f"
			+ " (springs and links); h/L %.2f") % ["  pitch", sum.x / n / g,
			t0 + span * PITCH_TRIM, t0 + span * (1.0 - PITCH_TRIM), g, sum.y / n / g, _gate["h_l"]])


func _gate_line(gate: String, ok: bool, detail: String) -> void:
	print("  %-13s : %s  %s" % ["  " + gate, "PASS" if ok else "FAIL", detail])


## The engine-to-wheel ratio engaged in `byte` (signed, as `Drivetrain.ratio_for_byte`): a CVT's live
## one (`Drivetrain.cvt_i` through the final drive), 0 at its active standstill.
func _engaged_ratio(byte: int) -> float:
	var dt: Drivetrain = _car.drivetrain
	if Drivetrain.is_cvt(_car.spec):
		return _car.spec.final_drive / dt.cvt_i if dt.cvt_i != 0.0 else 0.0
	return Drivetrain.ratio_for_byte(_car.spec, byte)


## The crank speed (rpm) wheels at `omega` (rad/s) give in `byte` (`Drivetrain.wheel_engine_rpm`);
## on a CVT through its live ratio, idle at its standstill.
func _wheel_rpm(omega: float, byte: int) -> float:
	if not Drivetrain.is_cvt(_car.spec):
		return Drivetrain.wheel_engine_rpm(_car.spec, omega, byte)
	var g := _engaged_ratio(byte)
	return absf(omega * g) * Drivetrain.RADS_TO_RPM if g != 0.0 else _car.spec.idle_rpm


## Every upshift lands at GATE_LANDING_MARGIN x the downshift point at its pedal or more, or the box
## would hunt back down. [pass, detail]
static func _landing_gate(shifts: Array, spec: VehicleSpec) -> Array:
	var land_low := INF
	var label := "no upshift"
	for s: Dictionary in shifts:
		var down := ShiftPolicy.down_rpm(spec, float(s["pedal"]))
		var land := float(s["land"]) / maxf(down, 1.0)
		if int(s["to"]) > int(s["from"]) and land < land_low:
			land_low = land
			label = "lowest %.2fx (%s>%s lands %.0f rpm over %.0f)" % [land,
					MeasureRig.gear_label(s["from"]), MeasureRig.gear_label(s["to"]), s["land"], down]
	return [land_low >= GATE_LANDING_MARGIN, label + ", floor %.2fx the downshift point"
			% GATE_LANDING_MARGIN]


## No two consecutive shifts in opposite directions inside GATE_MIN_GEAR_S: the box hunting.
## Consecutive pairs suffice, since an opposite pair further apart has a closer one between.
## [pass, detail]
static func _hunting_gate(shifts: Array) -> Array:
	var gap := INF
	var label := "no opposite shifts"
	for i in range(1, shifts.size()):
		var a: Dictionary = shifts[i - 1]
		var b: Dictionary = shifts[i]
		var dt: float = float(b["t"]) - float(a["t"])
		if (int(a["to"]) > int(a["from"])) != (int(b["to"]) > int(b["from"])) and dt < gap:
			gap = dt
			label = "shortest %.2f s between opposite shifts (%s>%s, %s>%s at %.2f s)" % [dt,
					MeasureRig.gear_label(a["from"]), MeasureRig.gear_label(a["to"]),
					MeasureRig.gear_label(b["from"]), MeasureRig.gear_label(b["to"]), b["t"]]
	# Subtracting two accumulated tick times can put exactly one second just below the floor.
	return [gap >= GATE_MIN_GEAR_S - 1e-9, label + ", floor %.2f s" % GATE_MIN_GEAR_S]


## The driven wheels' mean spin (rad/s), as `WheelDrive.drive_omega` hands it to
## `Drivetrain.process`: through the gear, the wheel-side rpm the limiter judges.
func _driven_omega() -> float:
	var omega := 0.0
	var driven := 0
	for w in _car.wheels:
		if w.driven:
			omega += w.omega
			driven += 1
	return omega / maxf(1.0, driven)


## The front axle's share of its parked load that steady longitudinal transfer predicts at the
## body's acceleration `a` (m/s²): `(N_f - (M - M_0) / L) / N_f`, `M = m a h + F h_hitch`
## (`_transfer_moment`). `m` is the chassis' mass, `h` its COM's height over the strip, `L` from the
## front axle to the mean station of the others (a tandem shares the transfer), `N_f` the parked
## load (`_parked_front`). A coupled trailer's pull `F` at the hitch's height is what the chassis'
## tyres push less what its own mass takes (`sum force_long - m a`), so a trailer whose brakes still
## hold reads as the pull it is. It is counted since parked (`M_0`, `_parked_moment`): a braked rig
## settles with its two bodies pushing on the coupling, a load `N_f` already carries (the farm
## tipper's ~23 kN on the drawbar). The chassis' drag, and the change in what the trailer rests on
## the hitch as it pitches, are left out.
## What a measured share does beyond this is the sprung body pitching past steady state, or an
## acceleration the driveline spiked.
func _transfer_share(a: float) -> float:
	var wheelbase := _transfer_wheelbase()
	if wheelbase <= 0.0 or _parked_front <= 0.0:
		return 1.0
	return (_parked_front - (_transfer_moment(a) - _parked_moment) / wheelbase) / _parked_front


## `_transfer_share`'s `L`: the foremost axle to the mean station of the others (m), not
## `MeasureRig.wheelbase_of`'s rearmost, so a tandem shares the transfer.
func _transfer_wheelbase() -> float:
	var front_z := _front_z()
	var rear_z := 0.0
	var rears := 0
	for w in _car.wheels:
		if not is_equal_approx(w.anchor.z, front_z):
			rear_z += w.anchor.z
			rears += 1
	return rear_z / maxf(1.0, rears) - front_z


func _front_z() -> float:
	var front_z := INF
	for w in _car.wheels:
		front_z = minf(front_z, w.anchor.z)
	return front_z


## `_transfer_share`'s `m a h + F h_hitch` (N·m).
func _transfer_moment(a: float) -> float:
	var moment := _car.mass * a * (_car.global_transform * _car.center_of_mass).y
	var hitch_y := _hitch_y()
	if hitch_y >= 0.0:
		var pull := -_car.mass * a
		for w in _car.wheels:
			pull += w.force_long
		moment += pull * hitch_y
	return moment


## A coupled hitch's height over the strip (m), or -1 with nothing coupled.
func _hitch_y() -> float:
	var host := MeasureRig.coupled_host(_car)
	return (_car.global_transform * host.marker_local()).y if host != null else -1.0


## N a coupled trailer rests on the hitch, off the trailer's own vertical balance: its mass times
## `g` plus its COM's vertical acceleration `z_accel` (m/s²), less what its own wheels carry. 0 with
## nothing coupled.
func _kingpin_load(z_accel: float) -> float:
	var host := MeasureRig.coupled_host(_car)
	if host == null or host.trailer == null:
		return 0.0
	var rests := host.trailer.mass * (BrakeSizing.G + z_accel)
	for w in host.trailer.wheels:
		rests -= w.suspension_force
	return rests


## Body pitch (deg, + = nose up) that steady transfer at `a` sets on the springs: the transfer
## since parked `(_transfer_moment - _parked_moment) / L` comes off the front axle and onto the
## others, less what each axle's links carry (`RayWheel.link_slope * force_long`, the drive the
## tyres pass this tick); each axle's spring
## change over its summed rate is its deflection, and their difference over `L` the pitch. Dampers
## and bar read nothing at steady state; the springs' clamps and the tyres' own give are left out.
func _predicted_pitch(a: float) -> float:
	var wheelbase := _transfer_wheelbase()
	if wheelbase <= 0.0:
		return 0.0
	var transfer := (_transfer_moment(a) - _parked_moment) / wheelbase
	var front_z := _front_z()
	var spring := Vector2(-transfer, transfer)  # front, rear: the change each axle's springs carry
	var rate := Vector2.ZERO
	for w in _car.wheels:
		var i := 0 if is_equal_approx(w.anchor.z, front_z) else 1
		spring[i] -= w.link_slope * w.force_long
		rate[i] += w.spring_rate
	if rate.x <= 0.0 or rate.y <= 0.0:
		return 0.0
	return rad_to_deg(atan((spring.y / rate.y - spring.x / rate.x) / wheelbase))


## N on the foremost axle's springs (the axle `_front_lifted` judges).
func _front_axle_load() -> float:
	var front_z := _front_z()
	var total := 0.0
	for w in _car.wheels:
		if is_equal_approx(w.anchor.z, front_z):
			total += w.suspension_force
	return total


## The body's motion `_gap_split` differentiates: velocity of the COM (and its vertical part), pitch
## rate (+ = nose up), each wheel's tyre force (the next tick's link force reads it), the pose (the
## COM and the level heading), and a coupled trailer's vertical velocity.
func _body_kinematics() -> Dictionary:
	var body := _car.global_transform.basis
	var force_long := PackedFloat32Array()
	for w in _car.wheels:
		force_long.append(w.force_long)
	var host := MeasureRig.coupled_host(_car)
	return {"vel": _car.linear_velocity, "vy": _car.linear_velocity.y,
			"w": _car.angular_velocity.dot(body.x), "force_long": force_long, "com": _car.global_transform * _car.center_of_mass,
			"ahead": Vector3(-body.z.x, 0.0, -body.z.z).normalized(),
			"trailer_vy": host.trailer.linear_velocity.y if host != null and host.trailer != null
					else 0.0}


## The `front axle` gap taken apart, in shares of the parked load. This tool ticks before its child
## car, so the velocities read now are what the wheel forces read now made. On the sprung body,
## `N_f L = m (g + z'') b - F h + T (h - h_k) + I θ'' - Σ N d` (F the tyres' summed drive force, at
## the road; T a trailer's pull at the hitch's height h_k). Against `_transfer_share`'s
## `m a h + T h_k` (since parked: a pull held at rest is in `N_f` already), the gap is then:
## - `resistance`: `R (h - h_k) / L`, the drag (R = F - m a with no trailer; the wheels' rolling
##   moment is in the tyres' F, at the road);
## - `a lag`: `m (a - a_trace) (h - h_k) / L`, the trace's acceleration (off the telemetry) a tick
##   behind;
## - `heave`: `-z'' / g`, the body rising or settling;
## - `pitch`: `-I θ'' / L`, the body's pitch accelerating;
## - `lean`: `Σ N d / L`, each load's patch `d` ahead of where its station puts it. A patch stays
##   under its hub (`RayWheel.patch_offset`), so a pitched body moves it by the COM's height less
##   the radius times the angle: the pitched pose's steady geometry;
## - `kingpin` (coupled only): `-ΔV e / L`, the load a trailer rests on the hitch (`_kingpin_load`)
##   moved off its parked figure, at `e` ahead of the rear stations. Not taken out of `over`: it is
##   part steady (the trailer's own transfer) and part the trailer's pitch;
## - `residual`: the rest, ~0 when the terms above are the whole story.
## `over`: the overshoot, the gap less resistance, lag and lean.
## Also the front axle's own split (N): spring, damper (the remainder), bar, link.
func _gap_split(kin: Dictionary, prev: Dictionary, gap: float) -> Dictionary:
	if prev.is_empty() or _parked_front <= 0.0:
		return {}
	var delta := 1.0 / Engine.physics_ticks_per_second
	var wheelbase := _transfer_wheelbase()
	var h := (_car.global_transform * _car.center_of_mass).y
	var hitch_y := _hitch_y()
	var lever := h - maxf(hitch_y, 0.0)
	var per_moment := 1.0 / (wheelbase * _parked_front)
	# Along one level heading: the body's own forward axis turns with its pitch rate between samples.
	var ahead: Vector3 = prev["ahead"]
	var a := ((kin["vel"] as Vector3) - (prev["vel"] as Vector3)).dot(ahead) / delta
	var right := _car.global_transform.basis.x
	var i_pitch := VehicleMath.moment_about(_car, right)
	var tyres := 0.0
	# N·m: the loads' moment from their patches sitting off the stations, against the pose the
	# patches were found in (last sample's: the body has moved a tick on since).
	var lean := 0.0
	var com: Vector3 = prev["com"]
	var front := {"spring": 0.0, "damper": 0.0, "bar": 0.0, "link": 0.0}
	var front_z := _front_z()
	var prev_long: PackedFloat32Array = prev["force_long"]
	for i in _car.wheels.size():
		var w: RayWheel = _car.wheels[i]
		tyres += w.force_long
		if w.in_contact:
			var station := _car.center_of_mass.z - w.anchor.z  # ahead of the COM, body space
			lean += w.suspension_force * ((w.contact_point - com).dot(ahead) - station)
		if not is_equal_approx(w.anchor.z, front_z) or not w.in_contact:
			continue
		var spring := w.spring_rate * w.compression
		var bar := w.bar_force(w.bar_rate)
		var link := w.link_slope * prev_long[i]
		front["spring"] += spring
		front["bar"] += bar
		front["link"] += link
		front["damper"] += w.suspension_force - spring - bar - link
	var resistance := tyres - _car.mass * a
	var gd := _car.spec.ground_drive
	var aero := -VehicleMath.air_force(prev["vel"], _wind, _car.global_basis, gd.drag_area,
			gd.side_area, _car.mass, delta).dot(ahead)
	if hitch_y >= 0.0:
		resistance = aero
	# Drag acts at the aero centre (`WheelDrive.apply_at`), not the COM: its own lever.
	var aero_y := h if gd.aero_centre == Vector3.ZERO \
			else (_car.global_transform * gd.aero_centre).y
	var terms := {
		"resistance": ((resistance - aero) * lever
				+ aero * (aero_y - maxf(hitch_y, 0.0))) * per_moment,
		"a lag": _car.mass * (a - _inst_a) * lever * per_moment,
		"heave": -(float(kin["vy"]) - float(prev["vy"])) / delta / BrakeSizing.G,
		"pitch": -i_pitch * (float(kin["w"]) - float(prev["w"])) / delta * per_moment,
		"lean": lean * per_moment,
	}
	var host := MeasureRig.coupled_host(_car)
	if host != null:
		var z_accel := (float(kin["trailer_vy"]) - float(prev["trailer_vy"])) / delta
		var ahead_of_rears := front_z + wheelbase - host.marker_local().z
		terms["kingpin"] = -(_kingpin_load(z_accel) - _parked_kingpin) * ahead_of_rears * per_moment
	var residual := gap
	for term: String in terms:
		residual -= float(terms[term])
	terms["residual"] = residual
	return {"front": front, "terms": terms,
			"over": gap - float(terms["resistance"]) - float(terms["a lag"]) - float(terms["lean"])}


## "spring 9.1, damper -0.3, bar 0.0, link 0.0 kN; resistance +0.3, a lag +1.0, ... points".
static func _split_label(split: Dictionary) -> String:
	var front: Array[String] = []
	for part: String in split["front"]:
		front.append("%s %.1f" % [part, float(split["front"][part]) / 1000.0])
	var terms: Array[String] = []
	for term: String in split["terms"]:
		terms.append("%s %+.1f" % [term, float(split["terms"][term]) * 100.0])
	return "%s kN; %s points" % [", ".join(front), ", ".join(terms)]


## doc=accel: one launch is done. The body runs floored first, then slip-limited, then the next
## body; no top speed, tracking or other pass.
func _end_launch_run() -> void:
	var marks := {}
	for kmh in LAUNCH_MARKS:
		if _marks.has(kmh):
			marks[kmh] = _marks[kmh]
	print("=== %s, %s ===" % [_variant, "tc" if _tc_run else "floored"])
	for kmh in LAUNCH_MARKS:
		print("  %-13s : %s" % ["0-%.0f km/h" % kmh,
				("%.2f s" % marks[kmh]) if marks.has(kmh) else "not reached in %.0f s" % _seconds])
	_print_launch()
	_current["launch_tc" if _tc_run else "launch"] = {"tc": _tc_run, "marks": marks,
			"loss": _launch.duplicate(true)}
	_current["towed_kg"] = _combination_mass() - _car.spec.mass
	MeasureRig.drive(100.0, 0.0)
	if _tc_run:
		_tc_run = false
		_finish_vehicle()
		return
	_car.respawn()
	_tc_run = true
	_start_accel()


## doc=tyres: the `tc` launch is done (`reached`: at TYRES_LAUNCH_KMH, else out of time). On to the
## cornering pass, then the stop; no top speed or tracking.
func _end_tyre_launch(reached: bool) -> void:
	_current["launch_t"] = _t if reached else NAN
	print("  %-13s : %s" % ["0-%.0f km/h tc" % TYRES_LAUNCH_KMH,
			("%.2f s" % _t) if reached else "not reached in %.0f s" % _seconds])
	_tc_run = false
	MeasureRig.drive(100.0, 0.0)
	_start_cornering()


func _tick_tracking() -> void:
	var pos := _car.global_position
	if _front_lifted():
		_front_lift_ticks += 1
	if not _latched:
		# Latch this pose as the ideal line once the launch transient is over.
		if _car.telemetry.speed >= TRACK_START_SPEED:
			_latched = true
			_track_origin = pos
			_track_right = _car.global_transform.basis.x
			_track_forward = -_car.global_transform.basis.z
			_track_heading = _car.telemetry.heading
		elif _t >= _seconds:
			print("  %-13s : never reached %.0f km/h, skipped" % ["tracking", TRACK_START_SPEED * 3.6])
			_report_tracking(true)
		return
	var offset := pos - _track_origin
	_track_dist = offset.dot(_track_forward)
	_drift_final = offset.dot(_track_right)
	_drift_peak = maxf(_drift_peak, absf(_drift_final))
	# Wrapped difference: heading is [0,360), so a run across north must not read as 359 deg.
	var dh := absf(fposmod(_car.telemetry.heading - _track_heading + 180.0, 360.0) - 180.0)
	_heading_peak = maxf(_heading_peak, dh)
	if _track_dist >= TRACK_DISTANCE or _t >= _seconds:
		_report_tracking(false)


## Every wheel on the foremost axle (front = -Z) is out of contact while another one is down. Not
## "no front contact" alone: before the first wheel tick every wheel reads out of contact.
func _front_lifted() -> bool:
	var front_z := INF
	for w in _car.wheels:
		front_z = minf(front_z, w.anchor.z)
	var other_down := false
	for w in _car.wheels:
		if is_equal_approx(w.anchor.z, front_z):
			if w.in_contact:
				return false
		elif w.in_contact:
			other_down = true
	return other_down


## CORNER_SPEED, or just under a governor that would never let the body reach it (the tractor):
## where the fade starts, so the hold has throttle left.
static func _corner_target(spec: VehicleSpec) -> float:
	if spec.speed_limit_kmh > 0.0:
		return minf(CORNER_SPEED, spec.speed_limit_kmh / 3.6 - Drivetrain.GOVERNOR_BAND)
	return CORNER_SPEED


## Hold `_corner_speed` on the pad, then wind the lock on from zero over CORNER_RAMP_S and watch
## what the tyres will hold. Full pedal up to the speed, then a PI hold (SPEED_HOLD_KP / _KI)
## through the ramp; a governed or slow body simply sits on the pedal.
func _tick_cornering(delta: float) -> void:
	var vel: Vector3 = _car.linear_velocity
	var speed := Vector2(vel.x, vel.z).length()
	var err := _corner_speed - speed
	var pedal := MeasureRig.pi_pedal(_car, _corner_hold.step(err, delta), _corner_speed) \
			if _corner_ramping else 1.0
	if not _corner_ramping:
		MeasureRig.drive(pedal * 100.0, 0.0)
		# Wait for the speed, but never past the budget — a body that cannot reach 40 km/h says so
		# rather than silently reporting the transient.
		_rf_velocity = vel
		if speed >= _corner_speed:
			_corner_ramping = true
			_corner_hold.integral = SPEED_HOLD_SEED
			_corner_xfer0 = _axle_transfer()
			_tr_watch.begin()
			_rf_begin()
		elif _t >= _seconds:
			print("  %-13s : never reached %.0f km/h, skipped"
					% ["cornering", _corner_speed * 3.6])
			_report_cornering(true)
		return
	_corner_ramp_t += delta
	MeasureRig.drive(pedal * 100.0, 0.0, minf(_corner_ramp_t / _corner_ramp_s, 1.0) * 100.0)
	_tr_watch.tick(MeasureRig.towed(_car), _car.drive, delta)
	_sample_reference(delta)
	# Lateral acceleration of the motion that actually happened: `v * yaw_rate` is the centripetal
	# term of the body's own velocity and angular velocity, both read out of the sim (rule 3).
	var lat := speed * absf(_car.angular_velocity.y)
	_corner_lat += (lat - _corner_lat) * clampf(delta / CORNER_SMOOTH_S, 0.0, 1.0)
	var airborne := 0
	var unloaded := 0
	var light := Vector2i.ZERO  # corners per axle at no load, touching or not
	var across := 0.0  # the tyres' side force across the body (N, + = right)
	for w in _car.wheels:
		if w.in_contact:
			# A wheel's side is `forward x up`, its right; a left steer tilts its forward to the left.
			across += w.force_lat * cos(w.steer_angle) - w.force_long * sin(w.steer_angle)
		if not w.in_contact:
			airborne += 1
		elif w.suspension_force <= 0.0:
			unloaded += 1
		if not w.in_contact or w.suspension_force <= 0.0:
			light[1 if w.is_rear else 0] += 1
		_corner_swing = maxf(_corner_swing, absf(w.swing))
	_corner_lifted = maxi(_corner_lifted, airborne)
	_corner_unloaded = maxi(_corner_unloaded, unloaded)
	_corner_tyre += (absf(across) / _car.mass - _corner_tyre) \
			* clampf(delta / CORNER_SMOOTH_S, 0.0, 1.0)
	var body_basis := _car.global_transform.basis
	if _corner_tip.is_empty() and light.x > 0 and light.y > 0:
		_corner_tip = {"g_tick": lat / BrakeSizing.G, "g": _corner_lat / BrakeSizing.G,
				"path": absf(_car.telemetry.acc_lat) / BrakeSizing.G, "t": _corner_ramp_t,
				"roll": absf(VehicleMath.roll_deg(body_basis)),
				"roll_rate": rad_to_deg(absf(_car.angular_velocity.dot(body_basis.z)))}
	if _corner_lift.is_empty() and airborne > 0:
		_corner_lift = {"g": absf(_car.telemetry.acc_lat) / BrakeSizing.G, "t": _corner_ramp_t}
	_corner_rolled = _corner_rolled or VehicleMath.is_inverted(body_basis, STEP_ROLL_DEG)
	var slip_angle := absf(vel.dot(body_basis.x)) / maxf(speed, 1.0)
	_corner_path += (absf(_car.telemetry.acc_lat) - _corner_path) * clampf(delta / CORNER_SMOOTH_S,
			0.0, 1.0)
	if not _corner_rolled and slip_angle <= CORNER_MAX_SLIP_ANGLE:
		_corner_path_peak = maxf(_corner_path_peak, _corner_path)
	var accel := (speed - _corner_prev_speed) / delta if not is_nan(_corner_prev_speed) else 0.0
	_corner_prev_speed = speed
	if _corner_first.is_empty() and _corner_ramp_t >= CORNER_FIRST_AFTER_S:
		var shares := Vector2(_axle_saturation(false), _axle_saturation(true))
		var drive := Vector2.ZERO  # front, rear
		var grounded := Vector2i.ZERO  # contacts per axle: a lifted axle reads a share of 0
		var loaded := Vector2i.ZERO  # contacts per axle carrying load
		for w in _car.wheels:
			if w.in_contact:
				drive[1 if w.is_rear else 0] += w.force_long
				grounded[1 if w.is_rear else 0] += 1
				if w.suspension_force > 0.0:
					loaded[1 if w.is_rear else 0] += 1
		if maxf(shares.x, shares.y) >= CORNER_SATURATED and grounded.x > 0 and grounded.y > 0 \
				and _corner_tip.is_empty():
			# The pass turns right: + x is the inside, so + slip is the velocity inside the nose.
			# `g` is the smoothed reading the peak takes, `g_tick` this tick's `v r`, which the
			# shares, steer and slip beside it are: the smoothing lags the ramp by CORNER_SMOOTH_S.
			_corner_first = {"axle": "front" if shares.x >= shares.y else "rear", "front": shares.x,
					"rear": shares.y, "g": _corner_lat / BrakeSizing.G, "g_tick": lat / BrakeSizing.G,
					"steer": absf(_car.drive.mean_steer_angle()),
					"beta": asin(clampf(vel.dot(body_basis.x) / maxf(speed, 1.0), -1.0,
							1.0)), "drive_front": drive.x, "drive_rear": drive.y,
					"speed": speed, "accel": accel, "path": absf(_car.telemetry.acc_lat) / BrakeSizing.G,
					"loaded": loaded, "grounded": grounded, "t": _corner_ramp_t}
	if _corner_rolled:
		pass
	elif slip_angle > CORNER_MAX_SLIP_ANGLE:
		_corner_slid = true
	elif _corner_lat > _corner_peak:
		_corner_peak = _corner_lat
		_corner_front = _axle_saturation(false)
		_corner_rear = _axle_saturation(true)
		_corner_roll = absf(VehicleMath.roll_deg(_car.global_transform.basis))
		_corner_peak_tyre = _corner_tyre
		_corner_drive = 0.0
		for w in _car.wheels:
			if w.in_contact:
				_corner_drive += w.force_long
		_corner_lltd = _lltd(_axle_transfer() - _corner_xfer0)
	if _corner_ramp_t >= _corner_ramp_s or _t >= _seconds:
		_report_cornering(false)


## Share of the friction ellipse one axle's contacts use, each tyre's
## `|(force_long / long budget, force_lat / lat budget)|` weighted by its side budget, 1.0 being a
## saturated axle: a driven wheel's drive spends the budget its side grip would use
## (`RayWheel.combined_slip_force`). The weight keeps an inner wheel unloaded to ~0 N from halving
## the reading while its partner carries the axle. The budgets are the wheel's own
## (`RayWheel.long_budget` / `lat_budget`), the ones its tyre solve draws.
func _axle_saturation(rear: bool) -> float:
	var gd: GroundDriveSpec = _car.spec.ground_drive
	var total := 0.0
	var weight := 0.0
	for w in _car.wheels:
		if w.is_rear != rear or not w.in_contact:
			continue
		var budget_long := w.long_budget(gd)
		var budget_lat := w.lat_budget(gd)
		total += Vector2(w.force_long / maxf(budget_long, 1.0),
				w.force_lat / maxf(budget_lat, 1.0)).length() * budget_lat
		weight += budget_lat
	return total / maxf(weight, 1.0)


func _report_cornering(skipped: bool) -> void:
	# Release the lock before anything else: a held steer input would ride into the next vehicle's
	# passes and read there as a chassis that pulls.
	MeasureRig.drive(100.0, 0.0)
	if skipped:
		_current["cornering"] = {"skipped": true, "speed_kmh": _corner_speed * 3.6}
		_after_lateral_passes()
		return
	# The axle that saturated first as the lock wound on, both axles on the ground; "none" with the
	# peak's shares if none reached CORNER_SATURATED. Past an axle's saturation the peak can be a yaw
	# swing (`delivery`'s reads its rear at 1.00 there), so it is no reading of which axle let go first.
	# A body that starts to tip (both axles an inner corner at no load) before either saturates reads
	# "tip": what saturates after rides on the outer wheels alone.
	var first := _corner_first
	if first.is_empty() and not _corner_tip.is_empty():
		first = {"axle": "tip", "front": _corner_front, "rear": _corner_rear, "g": _corner_tip["g"]}
	elif first.is_empty():
		first = {"axle": "none", "front": _corner_front, "rear": _corner_rear, "g": _corner_peak / BrakeSizing.G}
	var axle: String = first["axle"]
	var note := "  <-- SLID: peak is the last reading before the body let go" if _corner_slid else ""
	if _corner_rolled:
		note += "  <-- ROLLED: the peaks end at the roll"
	# BalanceModel's corner pass beside the reading (`corner_limit`: steered and driven, as the pass
	# runs), and its free-rolling `limit` (`docs/handling.md` § Balance). Both model the unit alone:
	# a coupled rig reads "-".
	var coupled := MeasureRig.coupled_host(_car) != null
	var model := {} if coupled else BalanceModel.axles(_car.spec, _corner_speed)
	var turn := BalanceModel.corner_limit(model, _corner_speed)
	var lim := BalanceModel.limit(model)
	var pred := "-" if turn.is_empty() else _corner_call(turn)
	var free := "-" if lim.is_empty() else "%s first, %+.1f %%" % [
			"front" if float(lim["margin"]) >= 0.0 else "rear", float(lim["margin"]) * 100.0]
	var reading := ""
	if axle == "tip":
		reading = ("tips first (both axles an inner corner at no load) at %.2f g smoothed, %.2f that"
				+ " tick") % [_corner_tip["g"], _corner_tip["g_tick"]]
	elif axle == "none":
		reading = "none saturated (front %.2f, rear %.2f at the %.2f g peak)" % [first["front"],
				first["rear"], first["g"]]
	else:
		reading = "%s saturates first (front %.2f, rear %.2f at %.2f g smoothed, %.2f that tick)" % [
				axle, first["front"], first["rear"], first["g"], first["g_tick"]]
	print("  %-13s : peak %.2f m/s^2 (%.2f g) at %.0f km/h; %s; pred %s; free-rolling %s%s"
			% ["cornering", _corner_peak, _corner_peak / BrakeSizing.G, _corner_speed * 3.6, reading, pred, free,
			note])
	if not turn.is_empty() and not _corner_first.is_empty():
		# Term by term where the first axle saturated: the model's turn at that tick's g and speed (the
		# hold lags the ramp: the kinematic steer at one g goes as 1 / v^2) beside the sim's, or its
		# peak where that g is past it. The hold is shedding speed then, so the drive a steady turn
		# spends is the tyres' less the body's `m dv/dt`.
		var g := float(first["g_tick"])
		var v := float(first["speed"])
		var model_v := BalanceModel.axles(_car.spec, v)
		var at := BalanceModel.corner_at(model_v, v, g)
		var where := "at %.2f g, %.2f m/s" % [g, v]
		if at.is_empty():
			at = BalanceModel.corner_limit(model_v, v)
			where = "past its peak (%.2f g at %.2f m/s)" % [_num(at, "lat_g"), v]
		var hold := _car.mass * float(first["accel"])
		print(("  %-13s : model %s: front %.2f, rear %.2f; steer %.1f deg (pred %.1f), slip %+.1f"
				+ " deg (pred %+.1f), drive front %.0f / rear %.0f N, m dv/dt %+.0f N (pred %.0f / %.0f)")
				% ["", where, _num(at, "front"), _num(at, "rear"), rad_to_deg(first["steer"]),
				_deg(at, "steer"), rad_to_deg(first["beta"]), _deg(at, "beta"), first["drive_front"],
				first["drive_rear"], hold, _num(at, "drive_front"), _num(at, "drive_rear")])
		var loaded: Vector2i = first["loaded"]
		var grounded: Vector2i = first["grounded"]
		print(("  %-13s : the hold then: %.0f %% of the ramp, %.2f m/s (target %.2f), dv/dt %+.2f m/s^2,"
				+ " path %.2f g; %d+%d contacts loaded of %d+%d touching")
				% ["", 100.0 * float(first["t"]) / _corner_ramp_s, v, _corner_speed, float(first["accel"]),
				float(first["path"]), loaded.x, loaded.y, grounded.x, grounded.y])
	if not _corner_tip.is_empty():
		print(("  %-13s : tip onset (both axles an inner corner at no load) at %.0f %% of the ramp:"
				+ " %.2f g smoothed, %.2f that tick, path %.2f g; roll %.1f deg at %.1f deg/s; up to %d"
				+ " wheel(s) touching at no load; model tips at %s")
				% ["", 100.0 * float(_corner_tip["t"]) / _corner_ramp_s, float(_corner_tip["g"]),
				float(_corner_tip["g_tick"]), float(_corner_tip["path"]), float(_corner_tip["roll"]),
				float(_corner_tip["roll_rate"]), _corner_unloaded,
				"-" if model.is_empty() else "%.2f g" % BalanceModel.tip_g(model)])
	# The drive the speed hold spends at the peak: a driven axle saturates before its side force
	# alone says, which `limit` does not see and `corner` does.
	print("  %-13s : path %.2f g at most (`acc_lat`); drive %.0f N at the peak"
			% ["", _corner_path_peak / BrakeSizing.G, _corner_drive])
	# The roll answers the tyres' side force, not `v r`.
	var roll_pred := "-" if model.is_empty() else "%.1f" % BalanceModel.roll_deg(model,
			_corner_peak_tyre / BrakeSizing.G)
	print(("  %-13s : roll %.1f deg at the peak (pred %s at the tyres' %.2f g), front %s (pred %s)"
			+ " of the load transfer, up to %d wheel(s) off the ground, %d touching at no load")
			% ["", _corner_roll, roll_pred, _corner_peak_tyre / BrakeSizing.G, _pct(_corner_lltd),
			_pct(BalanceModel.lltd(model)), _corner_lifted, _corner_unloaded]
			+ (", front beam up to %.1f deg (stop %.0f)" % [rad_to_deg(_corner_swing),
			_car.spec.ground_drive.front_axle_swing_deg]
			if _car.spec.ground_drive.has_swing_axle() else "")
			+ ("  <-- OVERTURNED" if _car.is_overturned() else ""))
	print("  %-13s : first wheel lift %s" % ["", "never" if _corner_lift.is_empty()
			else "at %.3f g on the body's sensor (`acc_lat`), %.0f %% of the ramp"
			% [float(_corner_lift["g"]), 100.0 * float(_corner_lift["t"]) / _corner_ramp_s]])
	_current["cornering"] = {"skipped": false, "peak": _corner_peak, "speed_kmh": _corner_speed * 3.6,
			"peak_g": _corner_peak / BrakeSizing.G, "path_g": _corner_path_peak / BrakeSizing.G, "front": first["front"],
			"rear": first["rear"], "first_g": first["g"], "first_found": not _corner_first.is_empty(),
			"axle": axle, "slid": _corner_slid, "roll_deg": _corner_roll, "lltd": _corner_lltd,
			"wheels_lifted": _corner_lifted, "overturned": _car.is_overturned(), "pred": pred,
			"trailer": _trailer_summary()}
	_report_reference(NAN, 0)
	_after_lateral_passes()


## `corner_limit`'s call as the pass prints it: the axle whose share leads at the model's peak, the
## margin, and "at lock" when the peak sits on the lock; with both shares under CORNER_UNSATURATED
## the shares and where the sweep ended, a call no tyre makes; or the g the body tips at, under it.
static func _corner_call(turn: Dictionary) -> String:
	if bool(turn["tips"]):
		return "tips at %.2f g" % float(turn["tip_g"])
	var margin := float(turn["margin"])
	var lead := "%s first, %+.1f %%" % ["front" if margin >= 0.0 else "rear", margin * 100.0]
	if maxf(float(turn["front"]), float(turn["rear"])) < CORNER_UNSATURATED:
		return lead + ", unsaturated (%.2f / %.2f, ends on %s)" % [float(turn["front"]),
				float(turn["rear"]), turn["end"]]
	return lead + (" at lock" if bool(turn["at_lock"]) else "")


static func _deg(d: Dictionary, key: String) -> float:
	return rad_to_deg(float(d[key])) if d.has(key) else NAN


static func _num(d: Dictionary, key: String) -> float:
	return float(d[key]) if d.has(key) else NAN


## Mass of everything this run accelerates (chassis + coupled trailer, `MeasureRig.rig_bodies`), in
## kg. Not `spec.mass`: a semi couples its trailer as a sibling, never a child (TowHost.couple).
func _combination_mass() -> float:
	return _car.mass + MeasureRig.towed_mass(_car)


## `capped`: the time cap ended the pass, not the settle test, so the top figure is a floor.
func _report_accel(capped: bool) -> void:
	var spec: VehicleSpec = _car.spec
	var all_up := _combination_mass()
	# Chassis and all-up mass reported separately where they differ (see _combination_mass).
	var mass_label := "%.0f kg" % spec.mass
	if not is_equal_approx(all_up, spec.mass):
		mass_label = "%.0f kg chassis, %.0f kg all up" % [spec.mass, all_up]
	if _current.has("trailer"):
		mass_label += ", trailer=%s" % _current["trailer"]
	print("=== %s (%s), %s, %s ===" % [_variant, Catalog.VARIANTS[_variant]["family"],
			mass_label, _drive_label(spec)])
	_current["mass_label"] = mass_label
	_current["towed_kg"] = all_up - spec.mass
	_current["drive_label"] = _drive_label(spec)
	_current["marks"] = _marks.duplicate(true)
	for kmh in [50.0, 96.56, 100.0, 150.0, 200.0]:
		var label := "0-60 mph" if kmh == 96.56 else "0-%.0f km/h" % kmh
		print("  %-13s : %s" % [label,
				("%.2f s" % _marks[kmh]) if _marks.has(kmh) else "not reached"])
	if _marks.has("quarter"):
		var q: Vector2 = _marks["quarter"]
		print("  %-13s : %.2f s @ %.1f km/h" % ["quarter mile", q.x, q.y])
	if _tc_run:
		print("  %-13s : slip-limited at %.2f on the worst driven wheel (tc)"
				% ["pedal", TcPedal.TARGET_SLIP])
	var run: Array[String] = []
	if _notc:
		run.append("traction control off (notc)")
	if MeasureRig.esc_off:
		run.append("stability control off (noesc)")
	if MeasureRig.abs_off:
		run.append("anti-lock off, with ESC, TC and hill hold (noabs)"
				if bool(MeasureRig.lab_on(_car)[&"abs_off"]) else "noabs ignored (no ABS fitted)")
	if MeasureRig.surge_off:
		run.append("tanker surge pinned at 0 (nosurge)")
	if _held_gear > 0:
		run.append("manual, held in D%d (gear=%d)" % [_held_gear, _held_gear])
	if _pedal < 1.0:
		run.append("pedal held at %.2f (pedal=)" % _pedal)
	if not is_nan(_engine_inertia):
		run.append("crank inertia %.3f kg·m² (j=, not the spec's)" % _engine_inertia)
	if not run.is_empty():
		_current["accel_setup"] = ", ".join(run)
		print("  %-13s : %s" % ["run", _current["accel_setup"]])
	_print_launch()
	_current["launch"] = {"tc": _tc_run, "loss": _launch.duplicate(true)}
	if _trace:
		_print_gates()
	# The passes after this one run floored, in D with the body's TC.
	_tc_run = false
	InputRouter.set_manual_gearbox(false)
	MeasureRig.drive(100.0, 0.0)
	# Settled, capped, or a peak the body then lost: three different claims, never one label.
	var v_now: float = _car.telemetry.speed
	var top_label := "top (settled)"
	var top_note := ""
	if capped:
		top_label = "top (time cap)"
		top_note = "  <-- still gaining %.2f km/h over the last %.1f s: a floor, not terminal" \
				% [(_peak - _prev_settle_v) * 3.6, _t - _prev_settle_t]
	elif v_now < _peak * 0.95:
		top_label = "top (lost)"
		top_note = "  <-- speed fell to %.1f km/h after the peak: not terminal" % (v_now * 3.6)
	print("  %-13s : %.1f km/h (%.1f mph), gear %d @ %.0f rpm%s" % [top_label,
			_peak * 3.6, _peak * 2.23694, _peak_gear, _peak_rpm, top_note])
	_current["top_label"] = top_label
	_current["top_kmh"] = _peak * 3.6
	_top_seen = _peak
	_current["top_gear"] = _peak_gear
	_current["top_rpm"] = _peak_rpm
	# Distance separates "settled at terminal speed" from "ran out of strip" (`_peak` is a running maximum).
	var v: float = _car.telemetry.speed
	var ran_out := _dist >= RUN_LENGTH - 50.0
	print("  %-13s : %.0f m used of %.0f m, %.0f m left; speed now %.1f km/h%s"
			% ["distance", _dist, RUN_LENGTH, RUN_LENGTH - _dist, v * 3.6,
			"  <-- STRIP RAN OUT, top speed is not terminal" if ran_out else ""])
	_current["dist"] = _dist
	_current["run_length"] = RUN_LENGTH
	_current["ran_out"] = ran_out
	# Force balance vs. the body's own acceleration: `resistance` matches the spec's declared
	# `0.5*rho*Cd*A*v^2 + crr*N`, `tyres` matches `axle_torque / r`, `rake` is the suspension
	# force along travel (~0 on flat ground). Summed over the whole combination so a
	# trailer's coupling force cancels.
	var normal_load := 0.0
	var tyre := 0.0
	var applied := 0.0
	var declared := 0.0
	var rake := 0.0
	for body in MeasureRig.rig_bodies(_car):
		var bs: GroundDriveSpec = body.spec.ground_drive
		var body_load := 0.0
		var vdir: Vector3 = body.linear_velocity.normalized()
		for w in body.wheels:
			body_load += w.suspension_force
			# The tyre's force carries the rolling moment: its drive part is the force less it.
			tyre += w.force_long - w.force_roll
			applied += absf(w.force_roll) + absf(w.force_soil)
			# Per wheel: the four contacts of a body straddling a crest do not share one normal.
			rake += w.suspension_force * w.contact_normal.dot(vdir)
		normal_load += body_load
		applied += VehicleMath.air_force(body.linear_velocity, _wind, body.global_basis, bs.drag_area,
				bs.side_area, body.mass, get_physics_process_delta_time()).length()
		declared += VehicleMath.aero_drag(body.linear_velocity.length(), bs.drag_area) \
				+ VehicleMath.rolling_drag(MeasureRig.crr(body), body.mass * BrakeSizing.G)
	var net := tyre - applied + rake
	var up_dot := rake / maxf(normal_load, 1.0)
	print("  %-13s : tyres %.0f N - resistance %.0f N (declared %.0f) + rake %.0f N = %.0f N"
			% ["balance", tyre, applied, declared, rake, net])
	print("  %-13s : contacts %.2f deg %s of perpendicular put %.1f%% of the %.0f N load into"
			% ["  rake", absf(rad_to_deg(asin(clampf(up_dot, -1.0, 1.0)))),
			"ahead" if rake > 0.0 else "behind", absf(up_dot) * 100.0, normal_load]
			+ " travel; a %.4f m/s^2 vs %.4f measured" % [net / all_up, _inst_a])
	_current["balance"] = {"tyre": tyre, "applied": applied, "declared": declared,
			"rake": rake, "net": net}
	if _peak_gear > 0 and _peak_gear < spec.gear_ratios.size():
		_current["gear_note"] = "peak recorded in gear %d of %d" % [_peak_gear, spec.gear_ratios.size()]
		print("  %-13s : %s" % ["note", _current["gear_note"]])
	if _doc == "top":
		_finish_vehicle()  # the accel pass alone
		return
	if _coast:
		print("  %-13s : %s" % ["hull contacts", _contact_label("accel")])
		_current["accel_contacts"] = _contact_label("accel")
		# The speed actually held, not `_peak`: a capped or lost run is not at its peak here.
		_begin_coast(v)
		MeasureRig.drive(0.0, 0.0)
		return
	_car.respawn()
	_reset_pass(Phase.TRACKING)


## BaseVehicle publishes velocity before the forces it just solved have been integrated.
## Count the solve at the starting speed and exclude the solve at the final speed.
func _begin_coast(speed: float) -> void:
	_reset_pass(Phase.COAST)
	_coast_v0 = speed
	_sample_coast()


func _sample_coast() -> void:
	for body in MeasureRig.rig_bodies(_car):
		var bs: GroundDriveSpec = body.spec.ground_drive
		_coast_declared += VehicleMath.aero_drag(body.linear_velocity.length(), bs.drag_area) \
				+ VehicleMath.rolling_drag(MeasureRig.crr(body), body.mass * BrakeSizing.G)
		for w in body.wheels:
			# As in the acceleration balance, rolling is already in declared resistance.
			_coast_tyres -= w.force_long - w.force_roll
	_coast_ticks += 1
	# The CVT byte selects a range. The stepped-gear estimate cannot model its ratio sweep.
	if Drivetrain.is_cvt(_car.spec):
		return
	var dt: Drivetrain = _car.drivetrain
	_coast_overrun += absf(Drivetrain.overrun_torque(_car.spec, dt.rpm, 0.0, dt.gear_byte)) \
			/ _car.spec.ground_drive.drive_radius()
	if dt.coupling_state == Drivetrain.CouplingState.LOCKED:
		_coast_locked += 1
		var g := _engaged_ratio(dt.gear_byte)
		_coast_crank_kg += Drivetrain.crank_inertia(_car.spec) * g * g \
				/ (maxf(_car.spec.efficiency, 0.05) * pow(_car.spec.ground_drive.drive_radius(), 2.0))


static func _coast_model(c: Dictionary) -> String:
	if not c.has("overrun_n"):
		return "fixed-ratio overrun estimate unavailable for CVT"
	var total: float = c["declared_n"] + c["overrun_n"]
	return ("declared %.0f N + zero-fuel overrun %.0f N = %.0f N, coupling locked %.1f%% of ticks,"
			+ " mean reflected crank mass %.0f kg, estimated %.3f m/s^2") % [c["declared_n"],
			c["overrun_n"], total, 100.0 * c["locked_fraction"], c["crank_kg"], total / (c["mass"] + c["crank_kg"])]


static func _coast_road(c: Dictionary) -> String:
	return "declared %.0f N + tyre retardation excluding rolling %.0f N = %.0f N" % [
			c["declared_n"], c["tyres_n"], c["declared_n"] + c["tyres_n"]]


func _tick_coast() -> void:
	if _t < COAST_SECONDS:
		_sample_coast()
		return
	var v: float = _car.telemetry.speed
	var decel := (_coast_v0 - v) / _t          # m/s^2, averaged over the window
	var all_up := _combination_mass()
	var declared := _coast_declared / _coast_ticks
	var tyres := _coast_tyres / _coast_ticks
	print("  %-13s : %.1f -> %.1f km/h in %.1f s = %.3f m/s^2 (%.3f g), %.0f N on %.0f kg"
			% ["coast-down", _coast_v0 * 3.6, v * 3.6, _t, decel, decel / BrakeSizing.G,
			decel * all_up, all_up])
	var coast := {"v0_kmh": _coast_v0 * 3.6, "v1_kmh": v * 3.6, "t": _t,
			"decel": decel, "decel_g": decel / BrakeSizing.G, "force_n": decel * all_up, "mass": all_up,
			"declared_n": declared, "tyres_n": tyres}
	if not Drivetrain.is_cvt(_car.spec):
		coast["overrun_n"] = _coast_overrun / _coast_ticks
		coast["crank_kg"] = _coast_crank_kg / _coast_ticks
		coast["locked_fraction"] = float(_coast_locked) / _coast_ticks
	print("  %-13s : %s" % ["  model", _coast_model(coast)])
	print("  %-13s : %s" % ["  road", _coast_road(coast)])
	print("  %-13s : %s" % ["hull contacts", _contact_label("coast")])
	_current["coast"] = coast
	_current["coast_contacts"] = _contact_label("coast")
	MeasureRig.drive(100.0, 0.0)
	_car.respawn()
	_reset_pass(Phase.TRACKING)


func _report_tracking(skipped: bool) -> void:
	# In track-only mode nothing else prints the variant name (the `===` header belongs to the
	# accel report), so a FAIL in an `all` sweep would be anonymous.
	if _track_only:
		print("=== %s ===" % _variant)
	if skipped:
		_current["tracking"] = {"skipped": true}
	else:
		var ok := _drift_peak <= MAX_LATERAL_DRIFT and _heading_peak <= MAX_HEADING_DRIFT \
				and _front_lift_ticks <= MAX_FRONT_LIFT_TICKS
		var known := KNOWN_TRACKING_FAILS.has(_variant)
		if not ok:
			if known:
				_known_failures += 1
			else:
				_tracking_failures += 1
		elif known:
			_stale_allowances.append(_variant)
		var verdict := "PASS" if ok else ("FAIL (known)" if known else "FAIL")
		print("  %-13s : %s  drift %.3f m peak / %.3f m final over %.0f m, heading %.3f deg,"
				% ["tracking", verdict, _drift_peak, _drift_final,
				_track_dist, _heading_peak]
				+ " front axle off the ground %d ticks" % _front_lift_ticks)
		if _front_lift_ticks > MAX_FRONT_LIFT_TICKS:
			print("                 wheelie — suspect a raised com_y or softer pitch damping")
		elif not ok:
			print("                 straight-line pull — suspect asymmetric wheel_positions,")
			print("                 a one-sided drive split, or uneven brake torque")
		_current["tracking"] = {"skipped": false, "pass": ok, "drift_peak": _drift_peak,
				"drift_final": _drift_final, "track_dist": _track_dist, "heading_peak": _heading_peak,
				"front_lift_ticks": _front_lift_ticks}
	if _corner:
		_start_cornering()
		return
	_after_lateral_passes()


## Back at the spawn: spawn_transform is what respawn() re-lays the body (and any trailer) on.
func _start_cornering() -> void:
	_car.spawn_transform = Transform3D(Basis.IDENTITY,
			Vector3(0.0, _car.rest_ride_height(), START_Z))
	_car.respawn()
	_reset_pass(Phase.CORNERING)


## Tracking and the optional cornering pass are done: the braking pass if asked for, else the next
## vehicle.
func _after_lateral_passes() -> void:
	if _brake:
		_start_brake_run()
		return
	_finish_vehicle()


## Re-lay the rig at the spawn and run up to this stop's entry speed.
func _start_brake_run() -> void:
	_car.spawn_transform = Transform3D(Basis.IDENTITY,
			Vector3(0.0, _car.rest_ride_height(), START_Z))
	_car.respawn()
	_reset_pass(Phase.BRAKING)
	_brake_target = _brake_from if _top_seen <= 0.0 else minf(_brake_from, 0.9 * _top_seen)
	MeasureRig.drive(100.0, 0.0)


func _tick_braking(delta: float) -> void:
	var v: float = _car.telemetry.speed
	if not _brake_on:
		# Up to speed, or out of budget (a body that never gets there brakes from where it is).
		if v >= _brake_target or _t >= _seconds:
			_brake_on = true
			_brake_v0 = v
			_brake_x0 = _car.global_position
			MeasureRig.drive(0.0, _brake_pedals[_brake_i] * 100.0)
		return
	_brake_t += delta
	var skidding := false
	var anti_lock := false
	for body in MeasureRig.rig_bodies(_car):
		for w in body.wheels:
			if w.in_contact and w.slip > BRAKE_LOCK_SLIP:
				skidding = true
			if w.abs_active:
				anti_lock = true
	if skidding:
		_brake_lock_t += delta
	if anti_lock:
		_brake_abs_t += delta
	if absf(v) > BRAKE_STOP_SPEED and _brake_t < _seconds:
		return
	var dist := (_car.global_position - _brake_x0).length()
	var row := {"pedal": _brake_pedals[_brake_i], "v0_kmh": _brake_v0 * 3.6, "t": _brake_t,
			"dist": dist, "g": _brake_v0 / maxf(_brake_t, 1e-6) / BrakeSizing.G, "skid_t": _brake_lock_t,
			"abs_t": _brake_abs_t,
			"rolling_kmh": absf(v) * 3.6 if absf(v) > BRAKE_STOP_SPEED else 0.0}
	_brake_rows.append(row)
	print("  %-13s : %3.0f%% from %.0f km/h: %.2f s, %.1f m, %s; skidding %.2f s, ABS %.2f s"
			% ["braking", row["pedal"] * 100.0, row["v0_kmh"], row["t"], row["dist"],
			_brake_decel(row, " mean"), row["skid_t"], row["abs_t"]])
	_brake_i += 1
	if _brake_i < _brake_pedals.size():
		_start_brake_run()
		return
	_current["braking"] = _brake_rows.duplicate(true)
	MeasureRig.drive(100.0, 0.0)
	_finish_vehicle()


## A stop's mean deceleration, `suffix` after it; or, where the cap ended a stop that never
## finished, the speed it still rolls at (a mean g there would be only the cap's).
static func _brake_decel(row: Dictionary, suffix: String) -> String:
	if float(row.get("rolling_kmh", 0.0)) > 0.0:
		return "still rolling at %.1f km/h after %.0f s" % [row["rolling_kmh"], row["t"]]
	return "%.2f g%s" % [row["g"], suffix]


## The step-steer runs (§ step steer) on this body: its family's STEP_SETS row less the speeds its
## governor would cap, each lock held then lifted.
func _start_step() -> void:
	var family := String(Catalog.VARIANTS[_variant]["family"])
	var limit: float = _car.spec.speed_limit_kmh
	_st_runs = []
	var speeds: Array = _step_speeds if not _step_speeds.is_empty() \
			else STEP_SETS.get(family, STEP_SETS["car"])
	for kmh: float in speeds:
		if limit > 0.0 and kmh >= limit - Drivetrain.GOVERNOR_BAND * 3.6:
			continue
		for lock in STEP_LOCKS:
			for lifted in [false, true]:
				_st_runs.append({"kmh": kmh, "lock": lock, "lifted": lifted})
	_current["step"] = []
	var probe := "" if is_nan(_rear_lat_grip) \
			else ", rear_lat_grip %.2f (not the spec's)" % _rear_lat_grip
	if not is_nan(_bar_rear):
		probe += ", bar_rear %.0f N/m (not the spec's)" % _bar_rear
	if not is_nan(_bar_front):
		probe += ", bar_front %.0f N/m (not the spec's)" % _bar_front
	if not is_nan(_cornering_peak):
		probe += ", cornering_peak %.2f (not the spec's)" % _cornering_peak
	if not is_nan(_roll_steer.x):
		probe += ", roll steer %.2f / %.2f deg/deg (not the spec's)" % [_roll_steer.x,
				_roll_steer.y]
	if not is_nan(_compliance):
		probe += ", compliance steer %.4f deg/kN (not the spec's)" % _compliance
	if not is_nan(_angdamp):
		probe += ", angular damping %.2f /s (not the body's)" % _angdamp
	print("=== %s (%s), step steer%s ===" % [_variant, _drive_label(_car.spec), probe])
	_next_step_run()


func _next_step_run() -> void:
	if _st_runs.is_empty():
		# Release the lock first: a held steer would ride into the next vehicle's run-up.
		MeasureRig.drive(100.0, 0.0)
		_finish_vehicle()
		return
	_st_run = _st_runs.pop_front()
	_car.spawn_transform = Transform3D(Basis.IDENTITY,
			Vector3(0.0, _car.rest_ride_height(), START_Z))
	_car.respawn()
	_reset_pass(Phase.STEP)
	_st_stage = Step.RUN_UP
	_st_t = 0.0
	_st_target = float(_st_run["kmh"]) / 3.6
	_st_hold.integral = SPEED_HOLD_SEED
	_st_yaw = PackedFloat32Array()
	_st_v = PackedFloat32Array()
	_st_delta = PackedFloat32Array()
	_st_speed = PackedFloat32Array()
	_st_beta = PackedFloat32Array()
	_st_slip_peak = 0.0
	_st_spin_t = -1.0
	_st_roll_peak = 0.0
	_st_lifted = 0
	_st_roll_t = -1.0
	_st_xfer = PackedVector2Array()
	_st_rs = PackedVector2Array()
	_st_cs = PackedVector2Array()
	_st_esc = PackedFloat64Array()
	_st_roll = PackedFloat64Array()
	MeasureRig.drive(100.0, 0.0)


func _tick_step(delta: float) -> void:
	var b := _car.global_transform.basis
	var vel := _car.linear_velocity
	var v_long := vel.dot(-b.z)
	_st_t += delta
	if _st_stage == Step.RUN_UP:
		if v_long >= _st_target:
			_st_stage = Step.SETTLE
			_st_t = 0.0
		elif _t >= _seconds:
			# Every run left at this speed would spend the same cap reaching nothing.
			print("  %-13s : %3.0f km/h never reached, its steps skipped" % ["step", _st_run["kmh"]])
			for r: Dictionary in [_st_run] + _st_runs.filter(func(x: Dictionary) -> bool:
					return x["kmh"] == _st_run["kmh"]):
				r["skipped"] = true
				_current["step"].append(r)
			_st_runs = _st_runs.filter(func(x: Dictionary) -> bool: return x["kmh"] != _st_run["kmh"])
			_next_step_run()
		return
	var lifted := bool(_st_run["lifted"]) and _st_stage == Step.STEPPED
	var err := _st_target - v_long
	var u := _st_hold.step(err, delta)
	var pedal := 0.0 if lifted else MeasureRig.pi_pedal(_car, u, _st_target)
	if _st_stage == Step.SETTLE:
		MeasureRig.drive(pedal * 100.0, 0.0)
		_rf_velocity = vel
		if _st_t >= STEP_SETTLE_S:
			_st_stage = Step.STEPPED
			_st_t = 0.0
			_rf_begin()
			_st_run["v0_kmh"] = v_long * 3.6
			_tr_watch.begin()
			_st_xfer0 = _axle_transfer()
			if not _current.has("yaw_index"):
				_current["yaw_index"] = _yaw_index()
				var yi: Dictionary = _current["yaw_index"]
				print("  %-13s : %.2f (Iyy %.0f kg m², m a b %.0f kg m²)"
						% ["yaw index", yi["index"], yi["iyy"], yi["mab"]])
		return
	MeasureRig.drive(pedal * 100.0, 0.0, float(_st_run["lock"]))
	_tr_watch.tick(MeasureRig.towed(_car), _car.drive, delta)
	_sample_reference(delta)
	# Yaw rate in the steered direction about the road normal (the flat strip's world up; the rolled
	# body's up reads it `cos(roll)` low): + steer is right, a clockwise turn seen from above.
	_st_yaw.append(-_car.angular_velocity.y)
	var beta := atan2(vel.dot(b.x), maxf(v_long, 0.1))
	var slip := absf(rad_to_deg(beta))
	_st_slip_peak = maxf(_st_slip_peak, slip)
	if slip > STEP_SPIN_DEG and _st_spin_t < 0.0:
		_st_spin_t = _st_t
	_st_roll_peak = maxf(_st_roll_peak, absf(VehicleMath.roll_deg(b)))
	if VehicleMath.is_inverted(b, STEP_ROLL_DEG) and _st_roll_t < 0.0:
		_st_roll_t = _st_t
	var airborne := 0
	for w in _car.wheels:
		if not w.in_contact:
			airborne += 1
	_st_lifted = maxi(_st_lifted, airborne)
	_st_rs.append(_axle_roll_steer(float(_st_run["lock"]) < 0.0))
	_st_cs.append(_rear_compliance(float(_st_run["lock"]) < 0.0))
	_st_esc.append(_esc_share())
	_st_roll.append(_car.drive.roll_application())
	_st_v.append(v_long)
	# The bicycle angle: with Ackermann the steered wheels' own angles do not average to it.
	_st_delta.append(absf(_car.drive.mean_steer_angle()))
	_st_speed.append(vel.length())
	_st_beta.append(beta)
	_st_xfer.append(_axle_transfer())
	if _st_t < STEP_HOLD_S:
		return
	# A held run that neither spun nor rolled holds on until its tail settles, up to the cap; a
	# lifted run is its transient, read at STEP_HOLD_S.
	var held := not bool(_st_run["lifted"]) and _st_spin_t < 0.0 and _st_roll_t < 0.0
	var gates := unsettled_gates(tail_drift(_st_speed, _st_yaw, _st_beta, _tail_ticks(delta), delta))
	if not held or gates == "" or _st_t >= STEP_HOLD_MAX_S:
		_st_run["hold_s"] = _st_t
		_st_run["unsettled"] = gates if held else ""
		_report_step_run(delta)
		_next_step_run()


## The sine-with-dwell series (§ sine with dwell) on this body, skipped over SINE_MAX_KG: the first
## run finds A (`Sine.RAMP`), whose result queues the series (`sine_series`).
func _start_sine() -> void:
	print("=== %s (%s), sine with dwell%s ===" % [_variant, _drive_label(_car.spec),
			", stability control off (noesc)" if MeasureRig.esc_off else ""])
	_current["sine"] = {"runs": [], "a": NAN, "mass": _car.spec.mass}
	if _car.spec.mass > SINE_MAX_KG:
		print("  %-13s : %.0f kg, over FMVSS 126's %.0f: skipped" % ["sine", _car.spec.mass,
				SINE_MAX_KG])
		_current["sine"]["skipped"] = true
		_finish_vehicle()
		return
	_sn_runs = [{"find_a": true}]
	_next_sine_run()


func _next_sine_run() -> void:
	if _sn_runs.is_empty():
		_report_sine()
		# Release the steer first: a held input would ride into the next vehicle's run-up.
		MeasureRig.drive(100.0, 0.0)
		_finish_vehicle()
		return
	_sn_run = _sn_runs.pop_front()
	_car.spawn_transform = Transform3D(Basis.IDENTITY,
			Vector3(0.0, _car.rest_ride_height(), START_Z))
	_car.respawn()
	_reset_pass(Phase.SINE)
	_sn_stage = Sine.RUN_UP
	_sn_t = 0.0
	_sn_hold.integral = SPEED_HOLD_SEED
	_sn_yaw = PackedFloat32Array()
	_sn_disp = NAN
	_sn_rolled = false
	MeasureRig.drive(100.0, 0.0)


func _tick_sine(delta: float) -> void:
	var b := _car.global_transform.basis
	var v_long := _car.linear_velocity.dot(-b.z)
	var target := SINE_KMH / 3.6
	_sn_t += delta
	if _sn_stage == Sine.RUN_UP:
		if v_long >= target:
			_sn_stage = Sine.SETTLE
			_sn_t = 0.0
		elif _t >= _seconds:
			print("  %-13s : %.0f km/h never reached, the series skipped" % ["sine", SINE_KMH])
			_current["sine"]["unreached"] = true
			_sn_runs = []
			_next_sine_run()
		return
	var err := target - v_long
	var pedal := MeasureRig.pi_pedal(_car, _sn_hold.step(err, delta), target)
	if _sn_stage == Sine.SETTLE:
		MeasureRig.drive(pedal * 100.0, 0.0)
		if _sn_t >= SINE_SETTLE_S:
			_sn_stage = Sine.RAMP if _sn_run.has("find_a") else Sine.STEER
			_sn_t = 0.0
			_sn_origin = _car.global_position
			_sn_left = Vector3(-b.x.x, 0.0, -b.x.z).normalized()
		return
	if _sn_stage == Sine.RAMP:
		var lock := minf(_sn_t * SINE_RAMP_RATE, 1.0)
		MeasureRig.drive(pedal * 100.0, 0.0, lock * 100.0)
		if absf(_car.telemetry.acc_lat) / BrakeSizing.G >= SINE_A_G:
			_current["sine"]["a"] = lock
			_sn_runs = sine_series(lock)
			print("  %-13s : %.3f of full lock for %.2f g at %.0f km/h, %d runs"
					% ["A", lock, SINE_A_G, SINE_KMH, _sn_runs.size()])
			_next_sine_run()
		elif lock >= 1.0:
			print("  %-13s : %.2f g never reached at full lock, the series skipped"
					% ["A", SINE_A_G])
			_sn_runs = []
			_next_sine_run()
		return
	# A run of the series: coasting, the pedal lifted on the steer.
	MeasureRig.drive(0.0, 0.0, float(_sn_run["dir"]) * sine_dwell_steer(_sn_t, _sn_run["amp"]) * 100.0)
	# Yaw rate about the flat pad's up, + = right like the bridge steer.
	_sn_yaw.append(-_car.angular_velocity.y)
	if is_nan(_sn_disp) and _sn_t >= SINE_DISP_S:
		_sn_disp = absf((_car.global_position - _sn_origin).dot(_sn_left))
	_sn_rolled = _sn_rolled or VehicleMath.is_inverted(b, STEP_ROLL_DEG)
	if _sn_rolled or _sn_t >= sine_steer_end() + SINE_YAW_2_S + delta:
		_report_sine_run(delta)
		_next_sine_run()


## One run's figures (`sine_verdict`), printed and kept in `_current`.
func _report_sine_run(delta: float) -> void:
	var r := _sn_run
	var v := sine_verdict(_sn_yaw, delta, r["dir"], r["k"], _sn_disp, _car.spec.mass)
	v["k"] = r["k"]
	v["dir"] = r["dir"]
	v["rolled"] = _sn_rolled
	v["ok"] = v["ok"] and not _sn_rolled
	(_current["sine"]["runs"] as Array).append(v)
	var disp := "%.2f m%s" % [v["disp"], "" if v["disp_judged"] else " (not judged)"]
	print("  %-13s : steer %.3f, first peak %.1f deg/s, %.2f s %+.0f %%, %.2f s %+.0f %%, %.2f s %s%s, %s"
			% ["%.1fA %s" % [r["k"], "left" if r["dir"] < 0.0 else "right"], r["amp"],
			rad_to_deg(v["peak"]), SINE_YAW_1_S, v["r1"] * 100.0, SINE_YAW_2_S, v["r2"] * 100.0,
			SINE_DISP_S, disp, ", ROLLED" if _sn_rolled else "", "pass" if v["ok"] else "FAIL"])


## The series' summary: the worst yaw shares, the least judged displacement, the verdict.
func _report_sine() -> void:
	var s: Dictionary = _current["sine"]
	var runs: Array = s["runs"]
	var worst := Vector2.ZERO
	var least := INF
	var failed := 0
	for v: Dictionary in runs:
		worst = Vector2(maxf(worst.x, v["r1"]), maxf(worst.y, v["r2"]))
		if v["disp_judged"]:
			least = minf(least, v["disp"])
		if not v["ok"]:
			failed += 1
	s["worst"] = worst
	s["least_disp"] = least
	s["failed"] = failed
	s["ok"] = not runs.is_empty() and failed == 0
	if runs.is_empty():
		return
	print("  %-13s : %s, %d of %d runs failed; worst %.2f s %.0f %%, %.2f s %.0f %%; least %.2f s"
			% ["sine", "PASS" if s["ok"] else "FAIL", failed, runs.size(), SINE_YAW_1_S,
			worst.x * 100.0, SINE_YAW_2_S, worst.y * 100.0, SINE_DISP_S]
			+ (" %.2f m" % least if is_finite(least) else " -"))


## Pure: the sine-with-dwell steer `t` s into it, as a share of full lock, + = the first lobe's
## side: a SINE_HZ sine of `amp` to its second peak, held SINE_DWELL_S, then its last quarter back to
## 0; 0 before and after.
static func sine_dwell_steer(t: float, amp: float) -> float:
	var quarter := 0.25 / SINE_HZ
	if t <= 0.0:
		return 0.0
	if t < 3.0 * quarter:
		return amp * sin(TAU * SINE_HZ * t)
	if t < 3.0 * quarter + SINE_DWELL_S:
		return -amp
	if t < 4.0 * quarter + SINE_DWELL_S:
		return amp * sin(TAU * SINE_HZ * (t - SINE_DWELL_S))
	return 0.0


## Pure: when the steer completes, in s after it begins.
static func sine_steer_end() -> float:
	return 1.0 / SINE_HZ + SINE_DWELL_S


## Pure: the series on A (share of full lock): `{"k", "amp", "dir"}` per run, k from SINE_FIRST_A
## by SINE_STEP_A to SINE_LAST_A, on while k·A is under SINE_MIN_LOCK, the amplitude capped at full
## lock and the series ending at the first that reaches it; each left (`dir` -1: the bridge steer is
## + right) then right. Empty for no A.
static func sine_series(a: float) -> Array:
	var out: Array = []
	if not (a > 0.0):
		return out
	var k := SINE_FIRST_A
	while true:
		var amp := minf(k * a, 1.0)
		out.append({"k": k, "amp": amp, "dir": -1.0})
		out.append({"k": k, "amp": amp, "dir": 1.0})
		if amp >= 1.0 or (k >= SINE_LAST_A - 1e-6 and k * a >= SINE_MIN_LOCK - 1e-6):
			break
		k += SINE_STEP_A
	return out


## Pure: one run's figures off its per-tick `yaw` (rad/s, + = right, the first sample one tick of
## `delta` into the steer) for a first lobe to `dir`'s side: `peak`, the most yaw to the second
## lobe's side once the steer changes sign until it completes; `r1` / `r2`, the yaw rate to that side
## SINE_YAW_1_S / SINE_YAW_2_S after the steer completes over the peak; the displacement `disp`
## judged on runs of SINE_DISP_FROM_A·A or more (`k`) against the gate for a body of `mass`; `ok`.
static func sine_verdict(yaw: PackedFloat32Array, delta: float, dir: float, k: float, disp: float,
		mass: float) -> Dictionary:
	var end := sine_steer_end()
	var peak := 0.0
	for i in yaw.size():
		var t := (i + 1) * delta
		if t >= 0.5 / SINE_HZ and t <= end:
			peak = maxf(peak, -dir * yaw[i])
	var share := func(after: float) -> float:
		var i := roundi((end + after) / delta) - 1
		if peak <= 0.0 or i < 0 or i >= yaw.size():
			return INF
		return -dir * yaw[i] / peak
	var r1: float = share.call(SINE_YAW_1_S)
	var r2: float = share.call(SINE_YAW_2_S)
	var disp_min := SINE_DISP_M if mass <= SINE_LIGHT_KG else SINE_DISP_HEAVY_M
	var judged := k >= SINE_DISP_FROM_A - 1e-6
	var disp_ok := not judged or (is_finite(disp) and disp >= disp_min)
	return {"peak": peak, "r1": r1, "r2": r2, "disp": disp, "disp_judged": judged,
			"disp_min": disp_min, "ok": r1 <= SINE_YAW_1 and r2 <= SINE_YAW_2 and disp_ok}


## Every wheel-driven variant with ESC inside FMVSS 126's mass range: doc=esc's bodies.
func _sine_variants() -> Array[String]:
	var out: Array[String] = []
	for id in MeasureRig.wheel_driven_variants():
		var spec := Catalog.spec_of(id)
		if spec.ground_drive.esc_equipped and spec.mass <= SINE_MAX_KG:
			out.append(id)
	return out


## The steady tail's length in ticks: the last STEP_STEADY_S, or the whole step if shorter.
func _tail_ticks(delta: float) -> int:
	return mini(roundi(STEP_STEADY_S / delta), _st_yaw.size())


## Pure: whether a held step's last `ticks` samples (one per tick of `delta` s) are steady: every
## gate of `tail_drift` reads under its limit.
static func tail_settled(speed: PackedFloat32Array, yaw: PackedFloat32Array,
		beta: PackedFloat32Array, ticks: int, delta: float) -> bool:
	return unsettled_gates(tail_drift(speed, yaw, beta, ticks, delta)) == ""


## Pure: a held step's tail drift over its last `ticks` samples (one per tick of `delta` s):
## `accel`, the COM's `speed` change (m/s^2, against STEP_SETTLE_ACCEL); `slip`, the body slip
## `beta`'s drift as a share of the turn's side force; `yaw`, the `yaw` rate's drift as a share of
## it (both against STEP_SETTLE_SHARE). A slip drifting at `beta'` adds `v beta'` to the side force
## `v r`, so `beta' / r` is the share the axles carry over the steady turn's. Each end is the mean
## of its STEP_SETTLE_ENDS ticks. Empty on a tail shorter than two ends or with no yaw.
static func tail_drift(speed: PackedFloat32Array, yaw: PackedFloat32Array,
		beta: PackedFloat32Array, ticks: int, delta: float) -> Dictionary:
	var n := speed.size()
	if ticks < 2 * STEP_SETTLE_ENDS or n < ticks or yaw.size() < n or beta.size() < n:
		return {}
	var ends := func(series: PackedFloat32Array) -> Vector2:
		var first := 0.0
		var last := 0.0
		for i in STEP_SETTLE_ENDS:
			first += series[n - ticks + i]
			last += series[n - 1 - i]
		return Vector2(first, last) / STEP_SETTLE_ENDS
	var span := (ticks - STEP_SETTLE_ENDS) * delta
	var r := 0.0
	for i in range(n - ticks, n):
		r += yaw[i]
	r = absf(r / ticks)
	if r <= 0.0:
		return {}
	var s: Vector2 = ends.call(speed)
	var y: Vector2 = ends.call(yaw)
	var b: Vector2 = ends.call(beta)
	return {"accel": absf(s.y - s.x) / span, "slip": absf(b.y - b.x) / span / r,
			"yaw": absf(y.y - y.x) / r}


## Pure: the gates a `tail_drift` fails, each with its reading and limit ("" when all pass; "no
## tail" on an empty one).
static func unsettled_gates(drift: Dictionary) -> String:
	if drift.is_empty():
		return "no tail"
	var failed: Array[String] = []
	if drift["accel"] >= STEP_SETTLE_ACCEL:
		failed.append("speed %.3f m/s^2 (gate %.2f)" % [drift["accel"], STEP_SETTLE_ACCEL])
	if drift["slip"] >= STEP_SETTLE_SHARE:
		failed.append("slip %.2f %% (gate %.1f)" % [drift["slip"] * 100.0, STEP_SETTLE_SHARE * 100.0])
	if drift["yaw"] >= STEP_SETTLE_SHARE:
		failed.append("yaw %.2f %% (gate %.1f)" % [drift["yaw"] * 100.0, STEP_SETTLE_SHARE * 100.0])
	return ", ".join(failed)


## The step's figures off its per-tick yaw rate (§ step steer), printed and kept in `_current`.
func _report_step_run(delta: float) -> void:
	var r := _st_run
	var label := "%3.0f km/h %2.0f %% %s" % [r["kmh"], r["lock"], "lifted" if r["lifted"] else "held"]
	# The entry speed the PI settle actually left, beside the nominal one in the label.
	label += " (%.1f)" % float(r["v0_kmh"])
	r["slip_peak"] = _st_slip_peak
	r["spin_t"] = _st_spin_t
	r["roll_t"] = _st_roll_t
	r["lifted_n"] = _st_lifted
	r["trailer"] = _trailer_summary()
	var tilt := "roll peak %.1f deg, up to %d wheel(s) lifted" % [_st_roll_peak, _st_lifted]
	# A rolled body's yaw and slip are read off a body on its side: neither is a handling figure.
	if _st_roll_t >= 0.0:
		print("  %-26s : ROLLED %.2f s into the step (past %.0f deg); %s"
				% [label, _st_roll_t, STEP_ROLL_DEG, tilt])
		_report_axle_steer(r, {}, _tail_ticks(delta))
		_current["step"].append(r)
		return
	if _st_spin_t >= 0.0:
		print("  %-26s : SPUN %.2f s into the step (slip past %.0f deg); %s"
				% [label, _st_spin_t, STEP_SPIN_DEG, tilt])
		_report_axle_steer(r, {}, _tail_ticks(delta))
		_current["step"].append(r)
		return
	var ticks := _tail_ticks(delta)
	var tail_mean := func(series: PackedFloat32Array) -> float:
		var sum := 0.0
		for i in range(series.size() - ticks, series.size()):
			sum += series[i]
		return sum / maxf(ticks, 1)
	var steady: float = tail_mean.call(_st_yaw)
	var v_mean: float = tail_mean.call(_st_v)
	var delta_mean: float = tail_mean.call(_st_delta)
	var xfer := Vector2.ZERO
	for i in range(_st_xfer.size() - ticks, _st_xfer.size()):
		xfer += _st_xfer[i]
	var neutral := v_mean * delta_mean / MeasureRig.wheelbase_of(_car.spec)
	var rise := -1.0
	var peak := 0.0
	for i in _st_yaw.size():
		if rise < 0.0 and steady > 0.0 and _st_yaw[i] >= STEP_RISE * steady:
			rise = (i + 1) * delta
		peak = maxf(peak, _st_yaw[i])
	r["steady_dps"] = rad_to_deg(steady)
	r["lat_g"] = v_mean * steady / BrakeSizing.G
	r["of_neutral"] = steady / neutral if neutral > 0.0 else 0.0
	r["rise_s"] = rise
	r["overshoot"] = peak / steady - 1.0 if steady > 0.0 else 0.0
	r["lltd"] = _lltd(xfer / maxf(ticks, 1) - _st_xfer0)
	# Understeer gradient off the steady tail: the steer past the neutral `L r / v` per g of side
	# force. Held runs only: a lifted run slows through its tail, so it is never steady.
	r["k_dpg"] = NAN
	if not r["lifted"] and r["lat_g"] > 0.01:
		r["k_dpg"] = rad_to_deg((delta_mean - MeasureRig.wheelbase_of(_car.spec) * steady / v_mean)
				/ r["lat_g"])
	# BalanceModel's prediction beside each, off the live spec (a probe flag included) and the live
	# yaw tensor (Jolt's own where the spec declares none), its downforce at the run's speed.
	var model := BalanceModel.axles(_car.spec, v_mean)
	if not model.is_empty():
		model["yaw_inertia"] = (_current["yaw_index"] as Dictionary)["iyy"]
		if not is_nan(_angdamp):
			model["yaw_damp"] = _angdamp
	# A held run's pred is the corner model's steady turn at its speed and g (`corner_at`): every
	# wheel's force at its own angle, so the fore-aft forces across the track (the steered fronts'
	# side forces, the outer wheels' rolling drag) and the diffs' drive split are in it. Its K
	# beside the linear `understeer_gradient`, which omits them (docs/handling.md § Balance). The
	# angular damping's share is added to both. A lifted run slows, which no steady turn models.
	# What speed rate the settled tail keeps (under STEP_SETTLE_ACCEL; an unsettled one's, whatever
	# it is) goes into the turn, whose drive and load transfer then match the run's.
	r["accel"] = (_st_speed[_st_speed.size() - 1] - _st_speed[_st_speed.size() - ticks]) \
			/ (maxf(ticks - 1.0, 1.0) * delta)
	if not model.is_empty():
		model["accel"] = r["accel"]
	var turn := {} if model.is_empty() or r["lifted"] \
			else BalanceModel.corner_at(model, v_mean, r["lat_g"])
	r["turn"] = turn
	var k := ""
	if not is_nan(r["k_dpg"]):
		var by_turn := "-"
		if not turn.is_empty():
			var damped := BalanceModel.yaw_damping_gradient(model, r["lat_g"], v_mean)
			by_turn = "%.2f" % (rad_to_deg((float(turn["steer"]) - float(model["wheelbase"])
					* float(turn["yaw_rate"]) / v_mean) / float(turn["lat_g"])) + damped)
		k = "K %.2f deg/g (pred %s, linear %.2f), " % [r["k_dpg"], by_turn,
				BalanceModel.understeer_gradient(model, r["lat_g"], v_mean)]
	var hold := ""
	if not r["lifted"]:
		hold = "; held %.2f s%s" % [float(r["hold_s"]),
				", UNSETTLED: " + r["unsettled"] if r["unsettled"] else ""]
	print(("  %-26s : steady %.1f deg/s (%.2f g), %.2f of neutral; %sfront %s (pred %s) of the load"
			+ " transfer; rise %.2f s, overshoot %.0f %%, slip peak %.1f deg, %s%s") % [label,
			r["steady_dps"], r["lat_g"], r["of_neutral"], k, _pct(r["lltd"]),
			_pct(BalanceModel.lltd(model)), rise, r["overshoot"] * 100.0, _st_slip_peak, tilt, hold])
	_report_axle_steer(r, model, ticks)
	_current["step"].append(r)


## The per-axle steer prints a body with roll or compliance steer carries (`_report_roll_steer`,
## `_report_compliance`), and stability control's on a body fitted with it (`_report_esc`); nothing
## on a body with none. The reference ESC reads on a body with a K table (`_report_reference`).
func _report_axle_steer(r: Dictionary, model: Dictionary, ticks: int) -> void:
	if _car.spec.ground_drive.has_roll_steer():
		_report_roll_steer(r, model, ticks)
	if _car.spec.ground_drive.has_compliance_steer():
		_report_compliance(r, model, ticks)
	if _car.spec.ground_drive.esc_equipped:
		_report_esc(r)
	_report_reference(float(r.get("k_dpg", NAN)), ticks)


## Stability control over the whole step: the share of ticks it braked, its peak moment share
## (`_esc_share`) and the chatter count on that series (`chatter_runs`; a ring is fixed in the
## controller's law, never a filter), printed and kept in `r`; on a body with a roll table, roll
## stability's share of ticks, peak application and chatter likewise.
func _report_esc(r: Dictionary) -> void:
	var acting := 0
	var peak := 0.0
	for s in _st_esc:
		if s != 0.0:
			acting += 1
		peak = maxf(peak, absf(s))
	r["esc_chatter"] = MeasureRig.chatter_runs(_st_esc)
	print("  %-26s : ESC braking %.0f %% of the step, peak %.2f of a wheel's brake; chatter %d"
			% ["", 100.0 * acting / maxf(_st_esc.size(), 1.0), peak, r["esc_chatter"]])
	if _car.spec.ground_drive.esc_roll_lift_g.is_empty():
		return
	acting = 0
	peak = 0.0
	for s in _st_roll:
		if s > 0.0:
			acting += 1
		peak = maxf(peak, s)
	r["roll_chatter"] = MeasureRig.chatter_runs(_st_roll)
	print("  %-26s : roll braking %.0f %% of the step, peak %.2f of every brake; chatter %d"
			% ["", 100.0 * acting / maxf(_st_roll.size(), 1.0), peak, r["roll_chatter"]])


## Stability control's yaw moment this tick as a share of one wheel's declared brake, + = left:
## each corner's torque (`WheelDrive._esc_torque`) over its axle's brake, a left corner's adding.
func _esc_share() -> float:
	var gd := _car.spec.ground_drive
	if _car.drive == null or not gd.esc_equipped:
		return 0.0
	var t: Vector4 = _car.drive._esc_torque
	var brake := Vector2(gd.axle_brake_torque(false), gd.axle_brake_torque(true))
	return (t.x - t.y) / maxf(brake.x, 1e-6) + (t.z - t.w) / maxf(brake.y, 1e-6)


## The candidate K tables (`_rf_tables`) on spawn: `flat` the drive's (`_reset_pass` re-reads it
## after a `mass=` write). Prints the shipped table's points, end and the stock rebuild's time (and
## whether it matches the shipped).
func _build_reference() -> void:
	_rf_tables = {}
	var gd := _car.spec.ground_drive
	if gd == null or gd.esc_reference_k.is_empty() or _car.drive == null:
		return
	var shipped := gd.esc_reference_k
	_rf_tables = {"flat": _car.drive.esc_reference_k}
	var t0 := Time.get_ticks_usec()
	var stock := StabilityControl.reference_table(_car.spec)
	var stock_ms := (Time.get_ticks_usec() - t0) / 1000.0
	var line := "%d points to %.2f g; the stock rebuild %.1f ms%s" % [shipped.size(),
			shipped[shipped.size() - 1].x, stock_ms, "" if stock == shipped else " (DIFFERS)"]
	print("  %-13s : %s" % ["reference K", line])


## Which baked table ESC reads at the live mass (`WheelDrive.set_esc_mass`'s nearest level), and
## how far that level's mass is off the live one.
func _print_reference_pick() -> void:
	var gd := _car.spec.ground_drive
	var at := _car.spec.mass
	for i in gd.esc_laden_k.size():
		if gd.esc_laden_k[i] == _car.drive.esc_reference_k:
			at = gd.esc_laden_kg[i]
	print("  %-13s : ESC reads the table baked at %.0f kg (live %.0f kg, %+.0f kg)"
			% ["reference K", at, _car.mass, at - _car.mass])


## A fresh window of `_sample_reference` (the velocity kept: the last tick's carries on).
func _rf_begin() -> void:
	_rf_g = []
	_rf_err = {}
	_rf_band = {}
	for cand: String in _rf_tables:
		_rf_err[cand] = []
		_rf_band[cand] = []


## Candidate `cand`'s K (deg/g) at `lat_g` (`_rf_tables`).
func _reference_k(cand: String, lat_g: float) -> float:
	return StabilityControl.reference_k(_rf_tables[cand], lat_g)


## One tick of the reference ESC would read, off the sensors `WheelDrive.esc_step` reads (the
## lateral acceleration off the velocity change on the level left axis, the yaw rate about the body's
## up, the ground-plane speed, the steer applied last tick), per candidate table. Under
## `StabilityControl.MIN_SPEED` ESC is off: the error reads 0 against an infinite band.
func _sample_reference(delta: float) -> void:
	var velocity := _car.linear_velocity
	var accel := (velocity - _rf_velocity) / delta if is_finite(_rf_velocity.x) else Vector3.ZERO
	_rf_velocity = velocity
	if _rf_tables.is_empty() or _car.drive == null:
		return
	var body_basis := _car.global_basis
	var gravity := _car.get_gravity()
	var up := -gravity.normalized() if gravity != Vector3.ZERO else Vector3.UP
	var lat_acc := accel.dot(up.cross(-body_basis.z).normalized())
	var yaw := _car.angular_velocity.dot(body_basis.y)
	var speed := (velocity - up * velocity.dot(up)).length()
	var steer: float = _car.drive._applied_steer
	var g := absf(lat_acc) / StabilityControl.G
	_rf_g.append(g)
	for cand: String in _rf_tables:
		if speed < StabilityControl.MIN_SPEED:
			(_rf_err[cand] as Array).append(0.0)
			(_rf_band[cand] as Array).append(INF)
			continue
		var ref := StabilityControl.reference_yaw(speed, steer, _car.drive._wheelbase,
				_reference_k(cand, g), lat_acc)
		(_rf_err[cand] as Array).append((ref - yaw) * signf(steer))
		(_rf_band[cand] as Array).append(StabilityControl.deadband(ref))


## The window's reference figures: its peak g against the read table's end and the share of
## ticks past it; per candidate the share of ticks its error clears the dead-band (u: reads
## understeer, o: oversteer); on a coupled unit the sensed load over its mass. With a measured
## `k_measured` (a held step), each candidate's K and mean error over the last `tail` ticks beside
## its band.
func _report_reference(k_measured: float, tail: int) -> void:
	var n := _rf_g.size()
	if _rf_tables.is_empty() or n == 0:
		return
	var shipped: PackedVector2Array = _rf_tables["flat"]
	var end := shipped[shipped.size() - 1].x
	var peak := 0.0
	var past := 0
	for g in _rf_g:
		peak = maxf(peak, g)
		if g > end:
			past += 1
	var shares: Array[String] = []
	for cand: String in _rf_tables:
		var err: Array = _rf_err[cand]
		var band: Array = _rf_band[cand]
		var under := 0
		var over := 0
		for i in n:
			if absf(err[i]) > band[i]:
				if err[i] > 0.0:
					under += 1
				else:
					over += 1
		shares.append("%s u %.0f %% o %.0f %%" % [cand, 100.0 * under / n, 100.0 * over / n])
	var sensed := ""
	if _car.drive.brake_load_kg > 0.0:
		sensed = "; sensed load %.2f of the unit" % (_car.drive.brake_load_kg / _car.mass)
	print("  %-26s : reference: peak %.2f g, table to %.2f g, %.0f %% of ticks past it; past the band %s%s"
			% ["", peak, end, 100.0 * past / n, ", ".join(shares), sensed])
	if is_nan(k_measured) or tail <= 0 or tail > n:
		return
	var g_tail := 0.0
	for i in range(n - tail, n):
		g_tail += _rf_g[i]
	g_tail /= tail
	var steady: Array[String] = []
	for cand: String in _rf_tables:
		var e := 0.0
		var b := 0.0
		for i in range(n - tail, n):
			e += float(_rf_err[cand][i])
			b += float(_rf_band[cand][i])
		steady.append("%s K %.2f %+.3f / %.3f" % [cand, _reference_k(cand, g_tail), e / tail,
				b / tail])
	print("  %-26s : steady at %.2f g, K %.2f measured: %s rad/s (error / band)"
			% ["", g_tail, k_measured, ", ".join(steady)])


## The rear's compliance-steer angle over the steady tail beside two preds, the coefficient times
## the measured half-axle force (the mechanism: exact but the latch's one tick) and the model's: on
## a held run the corner model's rear angle at its turn (`r["turn"]`), on a lifted one the static
## share `load * a_y / g`, which the slowing run's forward load transfer offsets ("-" on an empty
## `model`, a spun or rolled run, or a held one past the model's peak), and the chatter count over
## the whole held step (`chatter_runs`), printed and kept in `r`.
func _report_compliance(r: Dictionary, model: Dictionary, ticks: int) -> void:
	var tail := Vector2.ZERO
	for i in range(maxi(_st_cs.size() - ticks, 0), _st_cs.size()):
		tail += _st_cs[i]
	tail = tail / maxf(ticks, 1)
	var coeff := _car.spec.ground_drive.compliance_steer_rear
	var angles := PackedFloat64Array()
	for v in _st_cs:
		angles.append(v.x)
	r["compliance"] = rad_to_deg(tail.x)
	r["compliance_chatter"] = MeasureRig.chatter_runs(angles)
	var by_model := "- off the model"
	var turn: Dictionary = r.get("turn", {})
	if not turn.is_empty():
		# The left turn's rear angle, + into it: toward understeer.
		var angle := 0.0
		for w: Dictionary in turn["wheels"]:
			if w["axle"] == "rear":
				angle += float(w["complied"]) / 2.0
		by_model = "%+.4f off the turn" % rad_to_deg(angle)
	elif not model.is_empty() and r["lifted"]:
		by_model = "%+.4f off the share" \
				% (coeff * float((model["rear"] as Dictionary)["load"]) * float(r["lat_g"]) / 1000.0)
	print(("  %-26s : compliance steer rear %+.4f deg (pred %+.4f off the force, %s),"
			+ " + = toward understeer; chatter %d") % ["", r["compliance"], coeff * tail.y / 1000.0,
			by_model, r["compliance_chatter"]])


## The rear's mean compliance-steer angle this tick (x, rad) and its wheels' mean live side force
## (y, N; on one pair, its total over two), both signed + toward understeer: the angle into the
## turn, the force toward its centre. `turn_left`: the step's direction.
func _rear_compliance(turn_left: bool) -> Vector2:
	var angle := 0.0
	var force := 0.0
	var count := 0
	for w in _car.wheels:
		if w.is_rear:
			angle += w.compliance_steer()
			force += w.force_lat
			count += 1
	# The mean of each pair's total over two, a tandem's two pairs included.
	angle /= maxf(count, 1.0)
	force /= maxf(count, 1.0)
	# A left turn: into it is left (+ angle), its centre left (- force_lat).
	return Vector2(angle, -force) if turn_left else Vector2(-angle, force)


## Each axle's mean roll-steer angle over the steady tail beside `BalanceModel`'s (its coefficient
## times the predicted roll; "-" on an empty `model`, a spun or rolled run), and the chatter count
## over the whole held step (`chatter_runs`), printed and kept in `r`.
func _report_roll_steer(r: Dictionary, model: Dictionary, ticks: int) -> void:
	var tail := Vector2.ZERO
	for i in range(maxi(_st_rs.size() - ticks, 0), _st_rs.size()):
		tail += _st_rs[i]
	tail = tail / maxf(ticks, 1)
	var roll := BalanceModel.roll_deg(model, r["lat_g"]) if not model.is_empty() else NAN
	var gd := _car.spec.ground_drive
	var fronts := PackedFloat64Array()
	var rears := PackedFloat64Array()
	for v in _st_rs:
		fronts.append(v.x)
		rears.append(v.y)
	r["roll_steer"] = Vector2(rad_to_deg(tail.x), rad_to_deg(tail.y))
	r["chatter"] = MeasureRig.chatter_runs(fronts) + MeasureRig.chatter_runs(rears)
	var pred := func(coeff: float) -> String: return "-" if is_nan(roll) else "%+.3f" % (coeff * roll)
	print(("  %-26s : roll steer front %+.3f deg (pred %s), rear %+.3f deg (pred %s),"
			+ " + = toward understeer; chatter %d") % ["", rad_to_deg(tail.x),
			pred.call(gd.roll_steer_front), rad_to_deg(tail.y), pred.call(gd.roll_steer_rear),
			r["chatter"]])


## Each axle's mean roll-steer angle this tick (rad; x front, y rear), signed + toward understeer:
## the front out of the turn, the rear into it. `turn_left`: the step's direction.
func _axle_roll_steer(turn_left: bool) -> Vector2:
	var sums := Vector4.ZERO  # front sum, front count, rear sum, rear count
	for w in _car.wheels:
		if w.is_rear:
			sums += Vector4(0.0, 0.0, w.roll_steer(), 1.0)
		else:
			sums += Vector4(w.roll_steer(), 1.0, 0.0, 0.0)
	var front := sums.x / maxf(sums.y, 1.0)
	var rear := sums.z / maxf(sums.w, 1.0)
	# A left turn: out of it is right (-), into it left (+).
	return Vector2(-front, rear) if turn_left else Vector2(front, -rear)


## The coupled trailer over the pass just run (`_tr_watch`), printed: its first wheel lift on its
## own sensor, when it passed `BaseVehicle.OVERTURNED_DEG`, the time it reported VDC active, and the
## chatter on its own application and the tractor's roll stability. {} with nothing coupled.
func _trailer_summary() -> Dictionary:
	if MeasureRig.towed(_car) == null:
		return {}
	var s := MeasureRig.trailer_summary(_tr_watch, get_physics_process_delta_time())
	print("  %-26s : %s" % ["trailer", MeasureRig.trailer_cell(s, false)])
	return s


## The full-lock circle (§ full-lock circle) on this body, from where `_next_vehicle` spawned it.
func _start_circle() -> void:
	_reset_pass(Phase.CIRCLE)
	_ci_hold.integral = 0.0
	_ci_sums = {"ticks": 0.0, "v": 0.0, "radius": 0.0, "mean": 0.0, "n_in": 0.0, "n_out": 0.0,
			"angle_in": 0.0, "angle_out": 0.0, "slip_in": 0.0, "slip_out": 0.0, "path_out": 0.0}
	var probe := "" if is_nan(_ackermann) else " (not the spec's)"
	print("=== %s (%s), full-lock circle, ackermann %.2f%s ===" % [_variant,
			_drive_label(_car.spec), _car.spec.ground_drive.ackermann, probe])
	MeasureRig.drive(0.0, 0.0, CIRCLE_LOCK)


func _tick_circle(delta: float) -> void:
	var b := _car.global_transform.basis
	var v_long := _car.linear_velocity.dot(-b.z)
	var err := CIRCLE_SPEED - v_long
	MeasureRig.drive(MeasureRig.pi_pedal(_car, _ci_hold.step(err, delta), CIRCLE_SPEED) * 100.0, 0.0,
			CIRCLE_LOCK)
	if _t < CIRCLE_SETTLE_S:
		return
	var s := _ci_sums
	var rear := _car.global_transform * Vector3(0.0, 0.0,
			float(BrakeSizing.axle_geometry(_car.spec)["rear_z"]))
	var v_rear := VehicleMath.point_velocity(_car, rear)
	v_rear -= b.y * v_rear.dot(b.y)
	var yaw := maxf(absf(_car.angular_velocity.dot(b.y)), 1e-4)
	s["ticks"] += 1.0
	s["v"] += v_long
	s["radius"] += v_rear.length() / yaw
	s["mean"] += absf(_car.drive.mean_steer_angle())
	for w in _car.wheels:
		if not w.steered or not w.in_contact:
			continue
		var side := "in" if w.anchor.x > 0.0 else "out"  # a right turn: the inner wheel is +x
		s["n_" + side] += 1.0
		s["angle_" + side] += rad_to_deg(absf(w.steer_angle))
		s["slip_" + side] += _slip_angle_deg(w)
		if side == "out":
			var v_patch := VehicleMath.point_velocity(_car, w.contact_point)
			v_patch -= b.y * v_patch.dot(b.y)
			s["path_out"] += v_patch.length() / yaw
	if _t < CIRCLE_SETTLE_S + CIRCLE_HOLD_S:
		return
	var n: float = s["ticks"]
	var mean: float = s["mean"] / n
	var r := {"kmh": s["v"] / n * 3.6, "radius": s["radius"] / n, "mean_deg": rad_to_deg(mean),
			"law_radius": MeasureRig.wheelbase_of(_car.spec) / tan(mean)}
	for side in ["in", "out"]:
		var k := maxf(s["n_" + side], 1.0)
		r["angle_" + side] = s["angle_" + side] / k
		r["slip_" + side] = s["slip_" + side] / k
	r["path_out"] = s["path_out"] / maxf(s["n_out"], 1.0)
	print(("  %-13s : %.1f km/h, R %.2f m at the rear axle (L / tan δ %.2f, δ %.1f deg); inner"
			+ " %.1f deg slip %+.2f deg, outer %.1f deg slip %+.2f deg, path R %.2f m") % ["circle",
			r["kmh"], r["radius"], r["law_radius"], r["mean_deg"], r["angle_in"], r["slip_in"],
			r["angle_out"], r["slip_out"], r["path_out"]])
	_current["circle"] = r
	MeasureRig.drive(0.0, 0.0)
	_finish_vehicle()


## A steered wheel's slip angle (deg) in the circle's right turn, off its contact patch's velocity
## as `_split_deficit` reads the wheel's forward: + = it points further right than it travels.
func _slip_angle_deg(w: RayWheel) -> float:
	var n := w.contact_normal
	var fwd := Basis(_car.global_transform.basis.y, w.steer_angle) * -_car.global_transform.basis.z
	fwd = (fwd - n * fwd.dot(n)).normalized()
	var vel := VehicleMath.point_velocity(_car, w.contact_point)
	return rad_to_deg(atan2(-vel.dot(fwd.cross(n)), vel.dot(fwd)))


## Each axle group's left-minus-right load (N; x the front, y the rear axles), off the springs'
## `suspension_force`: the whole load each corner carries, bar and links included.
func _axle_transfer() -> Vector2:
	var d := Vector2.ZERO
	for w in _car.wheels:
		var f: float = w.suspension_force * (1.0 if w.anchor.x < 0.0 else -1.0)
		if w.is_rear:
			d.y += f
		else:
			d.x += f
	return d


## The front axles' share of a lateral load transfer `change` (`_axle_transfer` now less before):
## the roll-stiffness split's reading (LLTD). NAN when the change is too small to share out.
static func _lltd(change: Vector2) -> float:
	var total := change.x + change.y
	return change.x / total if absf(total) > 1.0 else NAN


## "58 %", or "-" for NAN.
static func _pct(share: float) -> String:
	return "-" if is_nan(share) else "%.0f %%" % (share * 100.0)


## The yaw dynamic index k² / (a·b) the body runs with, off the live tensor: the moment about the
## body's up axis through the world-space inverse tensor (`VehicleMath.moment_about`;
## `inverse_inertia` is in the principal frame), over `m a b` from the axle stations and the COM.
func _yaw_index() -> Dictionary:
	var iyy := VehicleMath.moment_about(_car, _car.global_transform.basis.y)
	var ax := BrakeSizing.axle_geometry(_car.spec)
	var com_z := _car.spec.center_of_mass.z
	var mab := _car.mass * (com_z - float(ax["front_z"])) * (float(ax["rear_z"]) - com_z)
	return {"index": iyy / mab, "iyy": iyy, "mab": mab}


func _cruise_probe() -> bool:
	return _cruise or _kickdown or _pulse


## The part-pedal probes (§ part-pedal probes) on this body: its family's CRUISE_SETS row (a van
## rides the car row), less the speeds its governor would cap.
func _start_cruise() -> void:
	var family := String(Catalog.VARIANTS[_variant]["family"])
	var row: Dictionary = CRUISE_SETS.get(family, CRUISE_SETS["car"])
	var limit: float = _car.spec.speed_limit_kmh
	_cr_speeds = []
	_cr_airs = []
	for kmh: float in [XWIND_KMH.get(family, XWIND_KMH["car"])] if _xwind or _headtail else row["kmh"]:
		if limit <= 0.0 or kmh < limit - Drivetrain.GOVERNOR_BAND * 3.6:
			for air: Air in [Air.STILL, Air.HEAD, Air.TAIL] if _headtail else [Air.STILL]:
				_cr_speeds.append(kmh)
				_cr_airs.append(air)
	_cr_ramp = row["ramp"]
	_reset_pass(Phase.CRUISE)
	InputRouter.set_manual_gearbox(_held_gear > 0)
	_current["cruise"] = []
	var speeds := PackedStringArray()
	for kmh in _cr_speeds:
		speeds.append("%.0f" % kmh)
	var label := "=== %s, part pedal at %s km/h, setpoint ramped at %.1f m/s²" % [_variant,
			" / ".join(speeds), _cr_ramp]
	if _held_gear > 0:
		label += ", held in D%d" % _held_gear
	if _current.has("trailer"):
		label += ", trailer=%s" % _current["trailer"]
	print(label + " ===")
	_next_cruise_speed()


func _next_cruise_speed() -> void:
	if _cr_speeds.is_empty():
		MeasureRig.drive(100.0, 0.0)
		_finish_vehicle()
		return
	# Each speed from a fresh standstill: its line never depends on what the last speed left in
	# the box, and the strip holds every window.
	_car.respawn()
	_cr_hold.integral = 0.0
	_cr_target = _cr_speeds.pop_front() / 3.6
	_cr_air = _cr_airs.pop_front()
	_cr_settled = false
	_cr_actions = []
	if _cr_air != Air.STILL:
		_begin_cruise_window(Cruise.APPROACH)  # the settle in that air is the whole job
		return
	if _kickdown:
		_cr_actions.append(Cruise.KICK)
	if _pulse:
		if _kickdown:
			_cr_actions.append(Cruise.APPROACH)  # re-settle after the kick
		_cr_actions.append(Cruise.PULSE)
	if _xwind:
		if not _cr_actions.is_empty():
			_cr_actions.append(Cruise.APPROACH)
		_cr_actions.append(Cruise.XWIND)
	_wind = _wind_base
	_begin_cruise_window(Cruise.APPROACH)


func _begin_cruise_window(stage: Cruise) -> void:
	_cr_stage = stage
	_cr_t0 = _t
	_cr_shifts = []
	_cr_limiter = 0
	_cr_gear = _car.drivetrain.gear_byte
	_cr_g0 = _cr_gear
	_cr_v0 = _car.telemetry.speed
	# A pulse starts off a settle, so it holds the target; an approach ramps from where it is.
	_cr_set = _cr_target if stage == Cruise.PULSE else _cr_v0
	_cr_fuel_peak = 0.0
	_cr_duty_sum = 0.0
	_cr_periods = 0
	_cr_band = Vector2(INF, -INF)
	_reset_cruise_hold()
	var fwd_flat := -_car.global_basis.z
	fwd_flat = Vector3(fwd_flat.x, 0.0, fwd_flat.z).normalized()
	_wind = _wind_base
	if _cr_air == Air.HEAD:
		_wind = _wind_base - fwd_flat * WIND_HEADTAIL
	elif _cr_air == Air.TAIL:
		_wind = _wind_base + fwd_flat * WIND_HEADTAIL
	if stage == Cruise.KICK:
		_drive_probe(1.0)
	elif stage == Cruise.XWIND:
		_xw_origin = _car.global_position
		var fwd := -_car.global_basis.z
		_xw_right = Vector3(-fwd.z, 0.0, fwd.x).normalized()
		_xw_heading = atan2(fwd.x, -fwd.z)
		_xw_yaw_peak = 0.0
		_xw_pedal = _cr_pedal
		_xw_marks = XWIND_MARKS.duplicate()
		# From the right, so it blows toward the body's left, on top of the flag's wind.
		_wind = _wind_base - _xw_right * _xwind_speed
		_drive_probe(_xw_pedal)


func _reset_cruise_hold() -> void:
	_cr_hold_t = 0.0
	_cr_hold_v0 = NAN
	_cr_sums = Vector3.ZERO
	_cr_fuel_sum = 0.0
	_cr_burn_sum = 0.0
	_cr_ticks = 0


## The probes drive automatic D (or `gear=`'s byte), with `notc` riding the stash as the accel
## pass's does.
func _drive_probe(pedal: float) -> void:
	MeasureRig.drive(pedal * 100.0, 0.0, 0.0, false, maxi(_held_gear, 1), _notc)


func _tick_cruise(delta: float) -> void:
	var dt: Drivetrain = _car.drivetrain
	var v: float = _car.telemetry.speed
	var gear := dt.gear_byte
	var shifted := gear != _cr_gear
	if Drivetrain.is_shift(_cr_gear, gear):
		_cr_shifts.append(MeasureRig.shift_record(_car, _t, _cr_gear, gear))
	_cr_gear = gear
	if dt.on_limiter:
		_cr_limiter += 1
	var window := _t - _cr_t0
	# RUN_LENGTH used: the ground ends a margin past it (`MeasureRig.add_ground`).
	if _car.global_position.z <= START_Z - RUN_LENGTH + 50.0:
		print("  %-13s : strip ran out (target %.0f km/h), %.0f s into the window; the rest skipped"
				% [_cruise_label() if _cr_stage == Cruise.APPROACH else "strip",
					_cr_target * 3.6, window])
		if _cr_stage == Cruise.APPROACH:
			_record_unheld_cruise(v)
		_cruise_gates()
		_next_cruise_speed()
		return
	if _cr_stage == Cruise.APPROACH:
		_tick_cruise_hold(delta, v, shifted, window)
	elif _cr_stage == Cruise.KICK:
		if v >= _cr_v0 + KICK_GAIN_KMH / 3.6 or window >= _seconds:
			_report_kick(v, window)
	elif _cr_stage == Cruise.XWIND:
		_xw_yaw_peak = maxf(_xw_yaw_peak, absf(_car.angular_velocity.y))
		if not _xw_marks.is_empty() and _xwind_due(window, _xw_marks[0]):
			var mark: float = _xw_marks.pop_front()
			print("  %-13s : %s" % ["  at %.0f s" % mark, _xwind_state()])
			_current["xwind_%.0fs" % mark] = _xwind_figures()
		if _xwind_due(window, XWIND_S):
			_report_xwind(v)
	else:
		var pi := _cruise_pi(delta, v)
		_drive_probe(_pulse_pedal(window, pi))
		_cr_band = Vector2(minf(_cr_band.x, v), maxf(_cr_band.y, v))
		if window >= PULSE_S:
			_report_pulse()


## Keep the command cadence through the final observation. A period first latched at
## or past the endpoint contributes nothing to the window's mean requested duty.
func _pulse_pedal(window: float, pi: float) -> float:
	var period := floori(window / _pulse_period)
	if period != _cr_periods - 1:
		_cr_duty = pi if is_nan(_pulse_duty) else _pulse_duty
		if window < PULSE_S:
			_cr_duty_sum += _cr_duty
			_cr_periods += 1
	return 1.0 if fmod(window, _pulse_period) < _pulse_period * _cr_duty else 0.0


func _cruise_label() -> String:
	if _cr_air == Air.HEAD:
		return "into %.0f m/s" % WIND_HEADTAIL
	if _cr_air == Air.TAIL:
		return "with %.0f m/s" % WIND_HEADTAIL
	return "  re-settled" if _cr_settled else "cruise"


func _record_unheld_cruise(v: float) -> void:
	# One base row per speed. An absent wind result already means "not held".
	if _cr_air == Air.STILL and not _cr_settled:
		(_current["cruise"] as Array).append({"kmh": _cr_target * 3.6, "held": false,
				"now_kmh": v * 3.6})


## The PI pedal on the ramped setpoint, and the settle test on the tick that just ran.
func _tick_cruise_hold(delta: float, v: float, shifted: bool, window: float) -> void:
	var dt: Drivetrain = _car.drivetrain
	if _cr_set == _cr_target and absf(v - _cr_target) <= CRUISE_TOL and not shifted:
		if is_nan(_cr_hold_v0):
			_cr_hold_v0 = v
		_cr_hold_t += delta
		_cr_sums += Vector3(_cr_pedal, dt.rpm, VehicleTelemetry.engine_load_pct(dt.rpm,
				dt.applied_throttle, _car.spec))
		_cr_fuel_sum += _cr_fuel
		_cr_burn_sum += _car.telemetry.fuel_rate
		_cr_ticks += 1
	else:
		_reset_cruise_hold()
	if _cr_hold_t >= CRUISE_SETTLE_S:
		if absf(v - _cr_hold_v0) <= CRUISE_DRIFT:
			_report_cruise_hold(window)
			return
		_reset_cruise_hold()  # still drifting: the band held a transient, not a cruise
	if window >= _seconds:
		print("  %-13s : %.0f km/h not held in %.0f s (%.1f km/h now, pedal %.2f, %s)" % [_cruise_label(),
				_cr_target * 3.6, _seconds, v * 3.6, _cr_pedal, MeasureRig.gear_label(dt.gear_byte)])
		_record_unheld_cruise(v)
		_cruise_gates()
		_next_cruise_speed()
		return
	_cr_set = move_toward(_cr_set, _cr_target, _cr_ramp * delta)
	_cr_fuel = _cruise_pi(delta, v)
	_cr_pedal = MeasureRig.pi_pedal(_car, _cr_fuel, _cr_set)
	_cr_fuel_peak = maxf(_cr_fuel_peak, _cr_fuel)
	_drive_probe(_cr_pedal)


## One tick of the PI's fuel command on the setpoint (SPEED_HOLD_KP / _KI); `MeasureRig.pi_pedal`
## turns it into the pedal, and the pulse takes it as its duty at full pedal (its mean fuel). The
## integral is held through a shift cut, as TcPedal holds it: the drive drops there, and it would
## wind up.
func _cruise_pi(delta: float, v: float) -> float:
	return _cr_hold.step(_cr_set - v, delta, _car.drivetrain.shift_cut_active())


func _report_cruise_hold(window: float) -> void:
	var m := _cr_sums / maxf(1.0, _cr_ticks)
	# Floored on the fuel command, not the pedal: on the petrol map full fuel sits at a pedal under
	# 1.00 (`MeasureRig.pi_pedal` takes the least pedal reaching it). A CVT's pedal is the speed
	# command the PI's fuel never reaches (`MeasureRig.pi_pedal`), so it is judged on the pedal.
	var floored := (m.x if Drivetrain.is_cvt(_car.spec)
			else _cr_fuel_sum / maxf(1.0, _cr_ticks)) >= LAUNCH_FLOORED
	var burn := _cr_burn_sum / maxf(1.0, _cr_ticks)
	print(("  %-13s : %.0f km/h in %s at %.0f rpm, pedal %.2f, engine_load %.0f %%, burn %.2f L/h;"
			+ " settled after %.1f s,") % [_cruise_label(), _cr_target * 3.6,
			MeasureRig.gear_label(_car.drivetrain.gear_byte), m.y, m.x, m.z, burn, window]
			+ " approach fuel peak %.2f, %d shift(s)" % [_cr_fuel_peak, _cr_shifts.size()])
	if floored:
		print("  %-13s : floored: the body's top, not a cruise" % "")
	if _cr_air != Air.STILL:
		_current["wind_head" if _cr_air == Air.HEAD else "wind_tail"] = {"pedal": m.x,
				"load": m.z}
	elif not _cr_settled:
		# Read here, not at the start: a spawn trailer couples after a countdown.
		_current["towed_kg"] = _combination_mass() - _car.spec.mass
		(_current["cruise"] as Array).append({"kmh": _cr_target * 3.6, "held": true,
				"gear": _car.drivetrain.gear_byte, "rpm": m.y, "pedal": m.x, "load": m.z,
				"burn": burn, "floored": floored})
	_cr_settled = true
	_cruise_gates()
	_next_cruise_window()


## Kickdown from the settle: the first downshift, the gears dropped below the cruise gear, the time
## to KICK_GAIN_KMH more.
func _report_kick(v: float, window: float) -> void:
	var first_down := -1.0
	var low: int = _cr_g0
	for sh: Dictionary in _cr_shifts:
		if int(sh["to"]) < int(sh["from"]) and first_down < 0.0:
			first_down = float(sh["t"]) - _cr_t0
		low = mini(low, int(sh["to"]))
	var tick := 1.0 / Engine.physics_ticks_per_second
	var down := "no downshift"
	if first_down >= 0.0:
		down = "first downshift after %d ticks (%.2f s)" % [roundi(first_down / tick), first_down]
	var gain := "+%.0f km/h in %.2f s" % [KICK_GAIN_KMH, window]
	if v < _cr_v0 + KICK_GAIN_KMH / 3.6:
		gain = "+%.0f km/h not reached in %.0f s (%.1f km/h)" % [KICK_GAIN_KMH, _seconds,
				v * 3.6]
	print("  %-13s : from %.1f km/h in %s, pedal stepped to 1: %s, %d gear(s) down to %s; %s" % [
			"kickdown", _cr_v0 * 3.6, MeasureRig.gear_label(_cr_g0), down, _cr_g0 - low,
			MeasureRig.gear_label(low), gain])
	_cruise_gates()
	_next_cruise_window()


func _report_pulse() -> void:
	var gears: Array[int] = [_cr_g0]
	for sh: Dictionary in _cr_shifts:
		gears.append(int(sh["to"]))
	print(("  %-13s : %.0f s on/off at %.2f s period, mean duty %.2f, from %.1f km/h (%.1f-%.1f):"
			+ " %d shift(s), %.1f a minute, %s to %s") % ["pulse", PULSE_S, _pulse_period,
			_cr_duty_sum / maxf(1.0, _cr_periods),
			_cr_v0 * 3.6, _cr_band.x * 3.6, _cr_band.y * 3.6, _cr_shifts.size(),
			_cr_shifts.size() * 60.0 / PULSE_S,
			MeasureRig.gear_label(int(gears.min())), MeasureRig.gear_label(int(gears.max()))])
	_cruise_gates()
	_next_cruise_window()


## Subtracting accumulated times can put the 60th tick just below one second.
static func _xwind_due(window: float, mark: float) -> bool:
	return window >= mark - 1e-9


## The crosswind window's line: where the body went with the wheel held straight.
func _report_xwind(v: float) -> void:
	print(("  %-13s : %.0f m/s from the right for %.0f s at %.0f km/h, pedal %.2f, steer 0: %s,"
			+ " %.1f km/h at the end") % ["crosswind", _xwind_speed, XWIND_S, _cr_target * 3.6,
			_xw_pedal, _xwind_state(), v * 3.6])
	_current["xwind_%.0fs" % XWIND_S] = _xwind_figures()
	_wind = _wind_base
	_cruise_gates()
	_next_cruise_window()


## Drift (m, + = toward the wind), heading turned (deg, + = into it), the yaw-rate peak so far, roll.
func _xwind_state() -> String:
	var f := _xwind_figures()
	return "drift %+.2f m, heading %+.2f deg, yaw rate peak %.2f deg/s, roll %+.2f deg" % [
			f["drift"], f["heading"], f["yaw_peak"], f["roll"]]


func _xwind_figures() -> Dictionary:
	var fwd := -_car.global_basis.z
	return {"drift": (_car.global_position - _xw_origin).dot(_xw_right),
			"heading": rad_to_deg(wrapf(atan2(fwd.x, -fwd.z) - _xw_heading, -PI, PI)),
			"yaw_peak": rad_to_deg(_xw_yaw_peak), "roll": VehicleMath.roll_deg(_car.global_basis)}


## This speed's next window, or the next speed once its windows are done.
func _next_cruise_window() -> void:
	if _cr_actions.is_empty():
		_next_cruise_speed()
	else:
		_begin_cruise_window(_cr_actions.pop_front())


## The window's shifts, then its gates on one line: hunting, landing, the limiter.
func _cruise_gates() -> void:
	if not _cr_shifts.is_empty():
		print("  %-13s : %s" % ["  each shift", MeasureRig.shifts_label(_cr_shifts)])
	if Drivetrain.is_cvt(_car.spec):
		# A CVT's range changes are synchronous and its limiter is the governor's high idle: no
		# gearbox's call to judge (`_print_cvt_gates`).
		print("  %-13s : ranges not gated (synchronous); limiter %d ticks at the high idle"
				% ["  gates", _cr_limiter])
		return
	var gates: Array[String] = []
	var judged: Array[Array] = []
	if _held_gear > 0:
		# No shift policy runs in a held byte: the one "shift" is the spawn's D1 meeting the byte.
		gates.append("hunting / landing n/a (held in D%d)" % _held_gear)
	else:
		judged.append(["hunting"] + _hunting_gate(_cr_shifts))
		judged.append(["landing"] + _landing_gate(_cr_shifts, _car.spec))
	judged.append(["limiter", _cr_limiter == 0, "%d ticks" % _cr_limiter])
	for g: Array in judged:
		gates.append("%s %s (%s)" % [g[0], "PASS" if g[1] else "FAIL", g[2]])
	print("  %-13s : %s" % ["  gates", "; ".join(gates)])


func _finish_vehicle() -> void:
	var overlaps := RayWheel.start_overlaps - _body_overlaps
	if overlaps > 0:
		# A wheel's cast started inside something: read as full bump. On the flat strip that is an
		# attachment (or its own trailer) under a hub, never the ground.
		print("  contact: %d cast start overlaps, a hub inside something" % overlaps)
	if RayWheel.contact_sweeps > _body_sweeps:
		# A wheel's cast did not stop on its tread (`RayWheel._carried_sweep`): on the flat strip that
		# is a wall in a wheel's side, never the ground.
		print("  contact: %d sweeps by contact" % (RayWheel.contact_sweeps - _body_sweeps))
	_current["start_overlaps"] = overlaps
	print("")
	_sweep.append(_current)
	_next_vehicle()


func _contact_label(pass_name: String) -> String:
	if _contact_peak == 0:
		return "none during %s (wheels are shape queries, so any contact is the chassis)" % pass_name
	return "x%d during %s, t=%.2f..%.2f s — a real problem, not a spawn drop" \
			% [_contact_peak, pass_name, _contact_t0, _contact_t1]


func _drive_label(spec: VehicleSpec) -> String:
	var gd := spec.ground_drive
	return MeasureRig.layout_label(gd) + MeasureRig.diff_label(gd) + MeasureRig.axle_label(_car)


## The `braking` region: one row per body, a cell per pedal (mean g, distance), noting where any
## wheel's ABS acted or any wheel skidded (slip past BRAKE_LOCK_SLIP).
func _braking_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=braking`; per body `-- <variant>"
			+ " %.0f brake`): stops from 100 km/h, or 90 %% of the top where that is lower (`from`);"
			+ " `still rolling`: the cap ended a stop the body never finished.")
			% [DocRegion.measured(), _seconds])
	lines.append_array(["", "| Body | 30 % pedal | 60 % | 100 % |", "| --- | --- | --- | --- |"])
	for e in _sweep:
		var rows: Array = e.get("braking", [])
		if rows.is_empty():
			continue
		var label := "`%s`" % e["variant"]
		if float(e.get("towed_kg", 0.0)) > 1.0:
			label += " + %.0f t towed" % (float(e["towed_kg"]) / 1000.0)
		if float(rows[0]["v0_kmh"]) < BRAKE_SPEED * 3.6 - 1.0:
			label += " (from %.0f)" % float(rows[0]["v0_kmh"])
		if not bool(e["abs"]):
			label += " (no ABS)"
		var cells: Array[String] = []
		for b: Dictionary in rows:
			var cell := "%s, %.1f m" % [_brake_decel(b, ""), b["dist"]]
			if float(b["abs_t"]) > 0.0:
				cell += ", ABS"
			if float(b["skid_t"]) >= 0.05:
				cell += ", skids %.2f s" % float(b["skid_t"])
			cells.append(cell)
		lines.append("| %s | %s |" % [label, " | ".join(cells)])
	return lines


## The `cornering` region: every wheel-driven variant on the skid pad.
func _cornering_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=cornering`; per body `-- <variant>"
			+ " %.0f track corner`): peak lateral g; the axle that saturates first as the lock winds on"
			+ " (its ellipse share past %.2f, both axles on the ground), with the shares and the smoothed"
			+ " g then, or the g it tips at first (both axles an inner corner unloaded);"
			+ " `BalanceModel.corner_limit`'s call (the axle leading at the model's peak, or its tip g; `-`"
			+ " on a coupled rig); roll at the peak, most wheels lifted at once.") % [DocRegion.measured(),
			_seconds, CORNER_SATURATED])
	lines.append_array(["", "| Body | Peak | Saturates first | Pred | Roll | Lifted |",
			"| --- | --- | --- | --- | --- | --- |"])
	for e in _sweep:
		var c: Dictionary = e.get("cornering", {})
		if c.is_empty():
			continue
		if c.get("skipped", false):
			lines.append("| `%s` | never reached %.0f km/h | | | | |" % [e["variant"], c["speed_kmh"]])
			continue
		var first := "%s, %.2f / %.2f at %.2f g" % [c["axle"], c["front"], c["rear"], c["first_g"]]
		if c["axle"] == "tip":
			first = "tips at %.2f g" % c["first_g"]
		elif not c["first_found"]:
			first = "none past %.2f" % CORNER_SATURATED
		lines.append("| `%s` | %.2f g%s | %s | %s | %.1f deg | %d%s |" % [e["variant"], c["peak_g"],
				" (slid)" if c["slid"] else "", first, c["pred"], c["roll_deg"], c["wheels_lifted"],
				", overturned" if c["overturned"] else ""])
	return lines


## The `cruise` region: DOC_CRUISE's bodies held on the flat by the PI pedal at each speed of their
## family's CRUISE_SETS row, from a standstill: the gear and rpm the shift policy settled in, the
## pedal and `engine_load` averaged over the hold.
func _cruise_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=cruise`; per body `-- <variant> %.0f"
			+ " cruise`): each speed held on the flat strip from a standstill, the setpoint ramped at"
			+ " %.1f m/s² (%.1f on the trucks and the tractor), settled after %.0f s within %.1f m/s with"
			+ " no shift and under %.2f m/s of drift; a speed within the governor's band is dropped. Each"
			+ " cell: the gear, the crank's rpm, the pedal, `engine_load` and `fuel_rate` (L/h, L/100 km)"
			+ " over the hold.") % [DocRegion.measured(), _seconds,
			CRUISE_SETS["car"]["ramp"], CRUISE_SETS["truck"]["ramp"], CRUISE_SETTLE_S, CRUISE_TOL,
			CRUISE_DRIFT])
	lines.append_array(["", "| Body | Held at (km/h: gear rpm, pedal, load, L/h, L/100 km) |",
			"| --- | --- |"])
	for e in _sweep:
		if not e.has("cruise"):
			continue
		var label := "`%s`" % e["variant"]
		if float(e.get("towed_kg", 0.0)) > 1.0:
			label += " + %.0f t towed" % (float(e["towed_kg"]) / 1000.0)
		var cells: Array[String] = []
		for c: Dictionary in e["cruise"]:
			if not bool(c["held"]):
				cells.append("%.0f: not held (%.1f)" % [c["kmh"], c["now_kmh"]])
			else:
				cells.append("%.0f: %s %.0f, %.2f, %.0f %%, %.1f, %.1f%s" % [c["kmh"],
						MeasureRig.gear_label(c["gear"]), c["rpm"], c["pedal"], c["load"], c["burn"],
						c["burn"] / c["kmh"] * 100.0, " (floored: its top)" if c["floored"] else ""])
		lines.append("| %s | %s |" % [label, "; ".join(cells)])
	return lines


## The `freerev` region: DOC_FREEREV's bodies parked in N, the settled rpm at each pedal step.
func _freerev_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=freerev`; per body `-- <variant> 40"
			+ " freerev`): parked in N on the manual box, foot brake held, each pedal held %.0f s; the"
			+ " mean rpm over its last %.0f s, `*` where the limiter cut. Line: the limiter's in N"
			+ " (`Drivetrain.limiter_line`).") % [DocRegion.measured(), ParkedPass.FREEREV_HOLD_S,
			ParkedPass.FREEREV_AVG_S])
	var head := "| Body (map) | Line |"
	var rule := "| --- | --- |"
	for p in ParkedPass.FREEREV_PEDALS:
		head += " %s |" % str(p)
		rule += " --- |"
	lines.append_array(["", head, rule])
	for e in _sweep:
		if not e.has("freerev"):
			continue
		var cells: Array[String] = []
		for r: Dictionary in e["freerev"]:
			cells.append("%.0f%s" % [r["rpm"], "*" if r["cut"] else ""])
		lines.append("| `%s` (%s) | %.0f | %s |" % [e["variant"], e["freerev_map"],
				e["freerev_line"], " | ".join(cells)])
	return lines


## The `wind` region: DOC_WIND's bodies at their XWIND_KMH speed, the cruise hold in still air,
## into and with WIND_HEADTAIL, then the crosswind window's figures at each mark.
func _wind_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=wind`; per body `-- <variant> %.0f"
			+ " cruise headtail xwind`): one speed held from a standstill as `doc=cruise` holds it, and"
			+ " again from a standstill into, then with, a steady %.0f m/s along the heading (STRONG's"
			+ " steady wind): the pedal and `engine_load` over each hold, against drag's"
			+ " `0.5 rho CdA ((v ± w)^2 - v^2)`."
			+ " Then, from the still-air settle, %.0f m/s (STRONG's steady wind plus its gust ceiling)"
			+ " from the right, the pedal held and the wheel straight: drift (+ toward the wind), the"
			+ " heading turned (+ into it), the yaw-rate peak and the roll.") % [DocRegion.measured(),
			_seconds, WIND_HEADTAIL, XWIND_SPEED])
	var marks: Array[String] = []
	for t: float in XWIND_MARKS + [XWIND_S]:
		marks.append("at %.0f s" % t)
	lines.append_array(["", "| Body | km/h | Still (pedal, load) | Into the wind | With it | Crosswind "
			+ " | ".join(marks) + " |", "| --- | --- | --- | --- | --- |" + " --- |".repeat(marks.size())])
	for e in _sweep:
		if not e.has("cruise") or (e["cruise"] as Array).is_empty():
			continue
		var label := "`%s`" % e["variant"]
		if float(e.get("towed_kg", 0.0)) > 1.0:
			label += " + %.0f t towed" % (float(e["towed_kg"]) / 1000.0)
		var c: Dictionary = e["cruise"][0]
		var cells: Array[String] = [label, "%.0f" % c["kmh"]]
		cells.append("%.2f, %.0f %%" % [c["pedal"], c["load"]] if bool(c["held"]) else "not held")
		for key: String in ["wind_head", "wind_tail"]:
			var h: Dictionary = e.get(key, {})
			cells.append("not held" if h.is_empty() else "%.2f, %.0f %%" % [h["pedal"], h["load"]])
		for t: float in XWIND_MARKS + [XWIND_S]:
			var x: Dictionary = e.get("xwind_%.0fs" % t, {})
			cells.append("-" if x.is_empty() else "%+.2f m, %+.1f deg, %.1f deg/s, roll %+.1f deg"
					% [x["drift"], x["heading"], x["yaw_peak"], x["roll"]])
		lines.append("| %s |" % " | ".join(cells))
	return lines


## The `steer` region: DOC_STEER's bodies, a row per entry speed, a cell per lock (held / lifted).
func _steer_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=steer`; per body `-- <variant> %.0f"
			+ " step`): from each speed settled on the PI pedal, the bridge steer stepped in one tick"
			+ " and held %.0f s, the pedal held (on until the tail settles, up to %.0f s, else"
			+ " `unsettled`) / lifted on the step. Each cell: the steady yaw rate"
			+ " (last %.1f s) over neutral steer `v * delta / L` (under 1 understeers), the rise to"
			+ " %.0f %% of it, the overshoot past it, `(n up)` with wheels lifted; `spun` past %.0f deg"
			+ " of body slip, `rolled` past %.0f deg off vertical. The body's yaw dynamic index"
			+ " k² / (a·b) beside its name. `K` is the understeer gradient off the smallest held step"
			+ " (`(delta - L r / v)` per g of side force; linear only at low g: read it with its g),"
			+ " beside the front axles' share of the lateral load transfer (LLTD).")
			% [DocRegion.measured(), _seconds, STEP_HOLD_S, STEP_HOLD_MAX_S, STEP_STEADY_S,
			STEP_RISE * 100.0,
			STEP_SPIN_DEG, STEP_ROLL_DEG])
	var head := "| Body | km/h | K at %.0f %% held, LLTD |" % STEP_LOCKS[0]
	var rule := "| --- | --- | --- |"
	for lock in STEP_LOCKS:
		head += " %.0f %% lock, held / lifted |" % lock
		rule += " --- |"
	lines.append_array(["", head, rule])
	for e in _sweep:
		if not e.has("step"):
			continue
		var label := "`%s` (%.2f)" % [e["variant"], (e.get("yaw_index", {}) as Dictionary).get("index", 0.0)]
		var rows := {}  # kmh -> {lock -> [held cell, lifted cell]}
		for r: Dictionary in e["step"]:
			var by_lock: Dictionary = rows.get_or_add(r["kmh"], {})
			var pair: Array = by_lock.get_or_add(r["lock"], ["-", "-"])
			pair[1 if r["lifted"] else 0] = _step_cell(r)
		for kmh in rows:
			var cells: Array[String] = [_k_cell(e["step"], kmh)]
			for lock in STEP_LOCKS:
				var pair: Array = (rows[kmh] as Dictionary).get(lock, ["-", "-"])
				cells.append("%s / %s" % pair)
			lines.append("| %s | %.0f | %s |" % [label, kmh, " | ".join(cells)])
			label = ""
	return lines


## The `trailer_roll` region: a row per `MeasureRig.TRAILER_ROLL_CONFIGS` entry, the corner pass and
## the step pass's cells summed.
func _trailer_roll_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=trailer_roll`; per run `-- semi %.0f"
			+ " track corner trailer=box` or `step`, `noesc` / `notrsp`): the laden box rig. Corner:"
			+ " peak `v r` g, the trailer's first wheel lift (its own sensor) and when it passes %.0f"
			+ " deg, or `holds`. Step, over its cells: trailer overturns (the slowest), trailer wheels"
			+ " up, tractor rolls. Each: VDC's time; chatter on the trailer's application / the"
			+ " tractor's roll stability.") % [DocRegion.measured(), _seconds,
			BaseVehicle.OVERTURNED_DEG])
	lines.append_array(["", "| Tractor ESC | Trailer's own | Corner | Step |",
			"| --- | --- | --- | --- |"])
	for cfg: Array in MeasureRig.TRAILER_ROLL_CONFIGS:
		var corner := ""
		var step := ""
		for e in _sweep:
			if e["noesc"] != cfg[0] or e["notrsp"] != cfg[1]:
				continue
			var c: Dictionary = e.get("cornering", {})
			if not c.is_empty() and not c.get("skipped", false) and not c["trailer"].is_empty():
				corner = "%.2f g, %s" % [c["peak_g"], MeasureRig.trailer_cell(c["trailer"],
						c["overturned"])]
			if e.has("step"):
				step = _trailer_step_cell(e["step"])
		lines.append("| %s | %s | %s | %s |" % ["off" if cfg[0] else "on", "off" if cfg[1] else "on",
				corner, step])
	return lines


## doc=trailer_roll's step cell over one configuration's runs: trailer overturns of the cells run,
## the slowest (then the least lock) of them, trailer lifts, tractor rolls, VDC's time and the chatter
## summed.
static func _trailer_step_cell(runs: Array) -> String:
	var n := 0
	var over := 0
	var lifts := 0
	var rolled := 0
	var vdc_s := 0.0
	var chatter := Vector2i.ZERO
	var slowest := {}
	for r: Dictionary in runs:
		if r.get("skipped", false) or r.get("trailer", {}).is_empty():
			continue
		n += 1
		var s: Dictionary = r["trailer"]
		if float(s["overturn_t"]) >= 0.0:
			over += 1
			if slowest.is_empty() or float(r["kmh"]) < float(slowest["kmh"]) \
					or (float(r["kmh"]) == float(slowest["kmh"])
					and float(r["lock"]) < float(slowest["lock"])):
				slowest = r
		if float(s["lift_g"]) >= 0.0:
			lifts += 1
		if float(r["roll_t"]) >= 0.0:
			rolled += 1
		vdc_s += float(s["vdc_s"])
		chatter += Vector2i(int(s["chatter"]), int(s["tractor_chatter"]))
	var first := "" if slowest.is_empty() else " (slowest %.0f km/h %.0f %% %s)" % [slowest["kmh"],
			slowest["lock"], "pedal lifted" if slowest["lifted"] else "held"]
	return ("trailer over in %d of %d%s, a trailer wheel up in %d, tractor rolls in %d; VDC %.2f s;"
			+ " chatter %d / %d") % [over, n, first, lifts, rolled, vdc_s, chatter.x, chatter.y]


## The `esc` region: per body in FMVSS 126's range with ESC, the sine-with-dwell series with ESC on
## and off: A, the worst yaw shares, the least judged displacement, the verdict.
func _esc_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=esc`; per body `-- <variant> %.0f"
			+ " sine`, `noesc` for ESC off): every ESC body within FMVSS 126's %.0f kg (on its spec"
			+ " mass) but a twin that reads alike (`DOC_ESC_SKIP`). A is the steer (share of full lock) for a steady %.2f g at %.0f km/h; each run"
			+ " coasts from %.0f km/h into a %.1f Hz sine with a %.1f s dwell, %.1fA to %.1fA (or %.0f %%"
			+ " of lock) in %.1fA steps, left then right. Each cell: the worst yaw rate %.2f s and %.2f s"
			+ " after the steer as a share of its first peak (pass at most %.0f %% and %.0f %%), the"
			+ " least lateral displacement %.2f s after the steer begins on runs of %.0fA or more"
			+ " (pass at least %.2f m, %.2f m over %.0f kg), and the verdict over every run.")
			% [DocRegion.measured(), _seconds, SINE_MAX_KG, SINE_A_G, SINE_KMH, SINE_KMH, SINE_HZ,
			SINE_DWELL_S, SINE_FIRST_A, SINE_LAST_A, SINE_MIN_LOCK * 100.0, SINE_STEP_A,
			SINE_YAW_1_S, SINE_YAW_2_S, SINE_YAW_1 * 100.0, SINE_YAW_2 * 100.0, SINE_DISP_S,
			SINE_DISP_FROM_A, SINE_DISP_M, SINE_DISP_HEAVY_M, SINE_LIGHT_KG])
	lines.append_array(["", "| Body | A | ESC on | ESC off |", "| --- | --- | --- | --- |"])
	var rows := {}  # variant -> [on entry, off entry]
	for e in _sweep:
		if e.has("sine"):
			var pair: Array = rows.get_or_add(e["variant"], [{}, {}])
			pair[1 if e["noesc"] else 0] = e["sine"]
	for variant: String in rows:
		var pair: Array = rows[variant]
		var a: float = (pair[0] as Dictionary).get("a", NAN)
		lines.append("| `%s` | %s | %s | %s |" % [variant, "%.3f" % a if is_finite(a) else "-",
				_sine_cell(pair[0]), _sine_cell(pair[1])])
	return lines


## "18 %, 4 %, 2.31 m, PASS": one series' worst yaw shares, least displacement and verdict.
static func _sine_cell(s: Dictionary) -> String:
	if s.is_empty() or (s.get("runs", []) as Array).is_empty():
		return "-"
	var worst: Vector2 = s["worst"]
	var least: float = s["least_disp"]
	return "%.0f %%, %.0f %%, %s, %s" % [worst.x * 100.0, worst.y * 100.0,
			"%.2f m" % least if is_finite(least) else "-",
			"PASS" if s["ok"] else "FAIL (%d of %d)" % [s["failed"], (s["runs"] as Array).size()]]


## The `tyres` region: per DOC_TYRES body, a row per class it fits, a cell per DOC_TYRE_SURFACES
## surface: the full-pedal stop, the cornering pass's peak, the `tc` launch.
func _tyres_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=tyres`; per run `-- <variant> %.0f"
			+ " track corner brake tc tyre=<id> surface=<name>`). Each cell: the full-pedal stop from"
			+ " %.0f km/h, the cornering pass's path g at %.0f km/h (`slid`: the body let go), the `tc`"
			+ " 0-%.0f km/h time; `-` where the body never reached that speed in the cap.")
			% [DocRegion.measured(), _seconds, TYRES_STOP_KMH, CORNER_SPEED * 3.6, TYRES_LAUNCH_KMH])
	var head := "| Body | Tyre |"
	var rule := "| --- | --- |"
	for s in DOC_TYRE_SURFACES:
		head += " %s |" % Surface.display_name(s)
		rule += " --- |"
	lines.append_array(["", head, rule])
	var rows := {}  # "variant tyre" -> {surface -> entry}, in run order
	for e in _sweep:
		if e.has("tyre"):
			var by_surface: Dictionary = rows.get_or_add("%s %s" % [e["variant"], e["tyre"]], {})
			by_surface[e["surface"]] = e
	var last := ""
	for key: String in rows:
		var by_surface: Dictionary = rows[key]
		var first: Dictionary = by_surface.values()[0]
		var cells: Array[String] = []
		for s in DOC_TYRE_SURFACES:
			cells.append(_tyre_cell(by_surface.get(s, {})))
		var body := "`%s`" % first["variant"] if first["variant"] != last else ""
		last = first["variant"]
		lines.append("| %s | %s%s | %s |" % [body, first["tyre"], " (stock)" if first["stock"] else "",
				" | ".join(cells)])
	return lines


## "14.2 m, 0.81 g, 1.95 s": one doc=tyres run.
static func _tyre_cell(e: Dictionary) -> String:
	if e.is_empty():
		return "-"
	var stops: Array = e.get("braking", [])
	var stop := "-"
	if not stops.is_empty():
		var b: Dictionary = stops[0]
		stop = "%.1f m" % float(b["dist"])
		if float(b["v0_kmh"]) < TYRES_STOP_KMH - 1.0:
			stop = "from %.0f km/h: %s" % [float(b["v0_kmh"]), stop]
	var c: Dictionary = e.get("cornering", {})
	var corner := "-" if c.is_empty() or c.get("skipped", false) \
			else "%.2f g%s" % [c["path_g"], " slid" if c["slid"] else ""]
	var t: float = e.get("launch_t", NAN)
	return "%s, %s, %s" % [stop, corner, "-" if is_nan(t) else "%.2f s" % t]


## "1.42 deg/g at 0.21 g, 58 %": K and LLTD off the smallest held step at `kmh`.
static func _k_cell(runs: Array, kmh: float) -> String:
	for r: Dictionary in runs:
		if r["kmh"] == kmh and r["lock"] == STEP_LOCKS[0] and not r["lifted"]:
			if is_nan(float(r.get("k_dpg", NAN))):
				return "-"
			return "%.2f deg/g at %.2f g, %s%s" % [r["k_dpg"], r["lat_g"], _pct(r["lltd"]),
					", unsettled" if r.get("unsettled", "") != "" else ""]
	return "-"


## "0.86, 0.42 s, +6 %": one step run's table cell.
static func _step_cell(r: Dictionary) -> String:
	if r.get("skipped", false):
		return "not reached"
	if float(r["roll_t"]) >= 0.0:
		return "rolled"
	var lifted := " (%d up)" % int(r["lifted_n"]) if int(r["lifted_n"]) > 0 else ""
	if float(r["spin_t"]) >= 0.0:
		return "spun" + lifted
	return "%.2f, %.2f s, %+.0f %%%s%s" % [r["of_neutral"], r["rise_s"],
			float(r["overshoot"]) * 100.0, lifted, " unsettled" if r.get("unsettled", "") != "" else ""]


## The `accel` region: every wheel-driven variant's standing start, floored and `tc`, beside the
## real-world reference, with the floored run's 0-50 breakdown.
func _accel_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=accel`; per body `-- <variant> %.0f`,"
			+ " plus `tc` for the slip-limited run): standing starts on the strip, pedal floored (with the"
			+ " body's own traction control where fitted), then"
			+ " slip-limited at the %.2f grip peak (`tc`; `=` within %.2f s of floored), beside the"
			+ " real-world reference (`tools/vehicle_reference_specs.json`). The breakdown is the floored run's 0-50"
			+ " seconds: a driven wheel past %.2f slip, the limiter's fuel cut, a shift cut, the body's"
			+ " traction control holding a driven wheel back, and"
			+ " torque-bound (pedal floored, no cut or hold, every driven tyre under its peak), the part of"
			+ " that under converter stall in brackets; then grip use, the driven tyres' force over"
			+ " their load-scaled `mu_long` budget, floored / tc, with the rest of that budget in"
			+ " brackets: the grip curve short of its peak with the slip under / past %.2f, and"
			+ " what the one-tick force cap took off.")
			% [DocRegion.measured(), _seconds, TcPedal.TARGET_SLIP, DOC_TC_SAME_S, SPIN_SLIP,
			TcPedal.TARGET_SLIP])
	lines.append_array(["", "| Body | 0-50 floored / tc / ref | 0-100 floored / tc / ref"
			+ " | 0-50 spin / limiter / shift / tcs / torque-bound (stall) | 0-50 grip use (under peak /"
			+ " past peak / tick cap) |",
			"| --- | --- | --- | --- | --- |"])
	for e in _sweep:
		if not e.has("launch"):
			continue
		var label := "`%s`" % e["variant"]
		if float(e.get("towed_kg", 0.0)) > 1.0:
			label += " + %.0f t towed" % (float(e["towed_kg"]) / 1000.0)
		var ref: Dictionary = (_reference.get(e["variant"], {}) as Dictionary).get("marks_s", {})
		var cells: Array[String] = []
		for kmh in LAUNCH_MARKS:
			var floored: Dictionary = e["launch"]["marks"]
			var tc: Dictionary = e.get("launch_tc", {}).get("marks", {})
			var ref_v: Variant = ref.get("%.0f" % kmh)
			var tc_cell := _secs(tc.get(kmh))
			if floored.get(kmh) != null and tc.get(kmh) != null \
					and absf(float(tc[kmh]) - float(floored[kmh])) < DOC_TC_SAME_S:
				tc_cell = "="
			cells.append("%s / %s / %s" % [_secs(floored.get(kmh)), tc_cell, _secs(ref_v, "%.1f")])
		var loss: Dictionary = e["launch"]["loss"].get(LAUNCH_MARKS[0], {})
		cells.append("-" if loss.is_empty() else "%.2f / %.2f / %.2f / %.2f / %.2f (%.2f)"
				% [loss["spin"], loss["limiter"], loss["shift"], loss["tcs"], loss["torque"],
				loss["stall"]])
		var tc_loss: Dictionary = e.get("launch_tc", {}).get("loss", {}).get(LAUNCH_MARKS[0], {})
		cells.append("%s / %s" % [_grip_cell(loss), _grip_cell(tc_loss)])
		lines.append("| %s | %s |" % [label, " | ".join(cells)])
	return lines


## A source may give elapsed time without trap speed or vice versa.
static func _quarter_reference(ref: Dictionary, separator: String) -> String:
	var figures: Array[String] = []
	if ref.has("quarter_mile_s"):
		figures.append("%.1f s" % ref["quarter_mile_s"])
	if ref.has("quarter_mile_kmh"):
		figures.append("%.0f km/h" % ref["quarter_mile_kmh"])
	return separator.join(figures)


## The `top` region: every wheel-driven variant's floored top speed beside the real-world
## reference's, and the quarter mile.
func _top_table() -> Array[String]:
	var lines := DocRegion.wrap(("%s (`measure_vehicles -- doc=top`; per body `-- <variant> %.0f`):"
			+ " floored from a standstill on the strip until the speed gains under %.1f %% in %.0f s"
			+ " (`settled`), or the cap (`time cap`: a floor, not the top) or the strip (`strip ran"
			+ " out`: the peak before it) ends the run; `lost`: the"
			+ " body fell back from its peak. Beside it the gear and"
			+ " rpm there, the real-world reference (`tools/vehicle_reference_specs.json`), the"
			+ " measured top over it, and the quarter mile against the reference's.")
			% [DocRegion.measured(), _seconds, SETTLE_REL * 100.0, SETTLE_WINDOW])
	lines.append_array(["", "| Body | Top | Gear, rpm | Ref | Of ref | Quarter mile / ref |",
			"| --- | --- | --- | --- | --- | --- |"])
	for e in _sweep:
		if not e.has("top_kmh"):
			continue
		var label := "`%s`" % e["variant"]
		if float(e.get("towed_kg", 0.0)) > 1.0:
			label += " + %.0f t towed" % (float(e["towed_kg"]) / 1000.0)
		var ref: Dictionary = _reference.get(e["variant"], {})
		var how := str(e["top_label"]).trim_prefix("top (").trim_suffix(")")
		if e["ran_out"]:
			how = "strip ran out"
		var quarter := "-"
		if (e["marks"] as Dictionary).has("quarter"):
			var q: Vector2 = e["marks"]["quarter"]
			quarter = "%.1f s at %.0f km/h" % [q.x, q.y]
		var ref_quarter := _quarter_reference(ref, " at ")
		if not ref_quarter.is_empty():
			quarter += " / " + ref_quarter
		var ref_top := "-"
		var of_ref := "-"
		if ref.has("top_speed_kmh"):
			ref_top = "%.0f km/h" % ref["top_speed_kmh"]
			of_ref = "%.2f" % (float(e["top_kmh"]) / float(ref["top_speed_kmh"]))
		lines.append("| %s | %.0f km/h, %s | D%d, %.0f rpm | %s | %s | %s |" % [label, e["top_kmh"],
				how, e["top_gear"], e["top_rpm"], ref_top, of_ref, quarter])
	return lines


## "0.80 (0.02 / 0.15 / 0.03)": a grip-use table cell, `-` with no snapshot.
static func _grip_cell(l: Dictionary) -> String:
	if l.is_empty():
		return "-"
	var d := _deficit_shares(l)
	return "%.2f (%.2f / %.2f / %.2f)" % [_grip_use(l), d.x, d.y, d.z]


## Seconds for a table cell, `-` where the mark was not reached (or has no reference).
static func _secs(v: Variant, fmt := "%.2f") -> String:
	return "-" if v == null else fmt % float(v)


## One markdown file per sweep, measured figures beside REFERENCE_SPECS_PATH's real-world
## comparison figures. Named by timestamp so a re-run never overwrites the last one.
func _write_report() -> void:
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var lines: Array[String] = []
	lines.append("# Vehicle spec sweep — %s" % stamp)
	lines.append("")
	lines.append("Strip: %s." % _strip_text)
	lines.append("Reference figures are real-world comparison numbers, not measured — see "
			+ "`tools/vehicle_reference_specs.json`.")
	lines.append("For reference acceleration times, ‘not reached’ means the speed is unrealistic"
			+ " for the class or no time was sourced.")
	lines.append("")
	for entry in _sweep:
		lines.append_array(_report_lines(entry))
	MeasureRig.write_report(_sweep_path(REPORT_DIR, stamp), "\n".join(lines))


## godot_run serializes this checkout, but successive runs can share a timestamp.
static func _sweep_path(dir: String, stamp: String) -> String:
	var path := dir.path_join(stamp + ".md")
	var index := 2
	while FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path):
		path = dir.path_join("%s-%d.md" % [stamp, index])
		index += 1
	return path


func _report_lines(e: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var ref: Dictionary = _reference.get(e["variant"], {})
	var ref_label: String = ref.get("label", "no reference data for this variant")
	var run := ""
	if e.has("tyre"):
		run = ", tyre %s on %s" % [e["tyre"], _tyre_surface_label(e["surface"])]
	lines.append("## %s (%s)%s" % [e["variant"], e["family"], run])
	lines.append("")
	if e.has("mass_label"):
		lines.append("%s, %s" % [e["mass_label"], e["drive_label"]])
		lines.append("")
	lines.append("| Metric | Measured | Reference (%s) |" % ref_label)
	lines.append("|---|---|---|")
	if e.has("marks"):
		if e.has("accel_setup"):
			lines.append("| acceleration setup | %s | — |" % e["accel_setup"])
		var marks: Dictionary = e["marks"]
		var ref_marks: Dictionary = ref.get("marks_s", {})
		for kmh in [50.0, 96.56, 100.0, 150.0, 200.0]:
			var label := "0-60 mph" if kmh == 96.56 else "0-%.0f km/h" % kmh
			var measured := ("%.2f s" % marks[kmh]) if marks.has(kmh) else "not reached"
			var ref_key := "96.56" if kmh == 96.56 else "%.0f" % kmh
			var ref_v: Variant = ref_marks.get(ref_key)
			var reference := "not reached" if ref.has("marks_s") else "no figure"
			if ref_v != null:
				reference = "%.1f s" % ref_v
			lines.append("| %s | %s | %s |" % [label, measured, reference])
		var q_measured := "not reached"
		if marks.has("quarter"):
			var q: Vector2 = marks["quarter"]
			q_measured = "%.2f s @ %.1f km/h" % [q.x, q.y]
		var q_reference := _quarter_reference(ref, " @ ")
		lines.append("| quarter mile | %s | %s |" % [q_measured,
				q_reference if not q_reference.is_empty() else "no figure"])
		var top_reference := ("%.0f km/h" % ref["top_speed_kmh"]) if ref.has("top_speed_kmh") else "no figure"
		lines.append("| %s | %.1f km/h, gear %d @ %.0f rpm | %s |"
				% [e["top_label"], e["top_kmh"], e["top_gear"], e["top_rpm"], top_reference])
		lines.append("| distance used | %.0f m of %.0f m%s | — |"
				% [e["dist"], e["run_length"], "  (STRIP RAN OUT)" if e["ran_out"] else ""])
		var b: Dictionary = e["balance"]
		lines.append("| force balance | tyres %.0f N - resistance %.0f N (declared %.0f) + rake %.0f N = %.0f N | — |"
				% [b["tyre"], b["applied"], b["declared"], b["rake"], b["net"]])
		if e.has("gear_note"):
			lines.append("| note | %s | — |" % e["gear_note"])
	for key in ["launch", "launch_tc"]:
		if not e.has(key):
			continue
		var l: Dictionary = e[key]
		for kmh in LAUNCH_MARKS:
			if (l["loss"] as Dictionary).has(kmh):
				lines.append("| launch 0-%.0f%s | %s | — |" % [kmh, " (tc)" if l["tc"] else "",
						_loss_label(l["loss"][kmh])])
	if e.has("tracking"):
		var t: Dictionary = e["tracking"]
		if t.get("skipped", false):
			lines.append("| tracking | never reached %.0f km/h, skipped | — |" % (TRACK_START_SPEED * 3.6))
		else:
			lines.append("| tracking | %s, drift %.3f m peak / %.3f m final over %.0f m, heading %.3f deg | — |"
					% ["PASS" if t["pass"] else "FAIL", t["drift_peak"], t["drift_final"],
					t["track_dist"], t["heading_peak"]])
	if e.has("cornering"):
		var c: Dictionary = e["cornering"]
		if c.get("skipped", false):
			lines.append("| cornering | never reached %.0f km/h, skipped | — |" % c["speed_kmh"])
		else:
			var first := "tips first at %.2f g" % c["first_g"] if c["axle"] == "tip" \
					else "%s saturates first (front %.2f, rear %.2f)" % [c["axle"], c["front"], c["rear"]]
			lines.append("| cornering | peak %.2f m/s^2 (%.2f g) at %.0f km/h, %s%s | — |"
					% [c["peak"], c["peak_g"], c["speed_kmh"], first, "  (SLID)" if c["slid"] else ""])
	if e.has("braking"):
		for b: Dictionary in e["braking"]:
			lines.append("| braking %.0f%% | from %.0f km/h: %.2f s, %.1f m, %s; skidding %.2f s, ABS %.2f s | — |"
					% [b["pedal"] * 100.0, b["v0_kmh"], b["t"], b["dist"], _brake_decel(b, " mean"),
					b["skid_t"], b["abs_t"]])
	if e.has("coast"):
		var c: Dictionary = e["coast"]
		lines.append("| coast-down | %.1f -> %.1f km/h in %.1f s = %.3f m/s^2 (%.3f g), %.0f N on %.0f kg | — |"
				% [c["v0_kmh"], c["v1_kmh"], c["t"], c["decel"], c["decel_g"], c["force_n"], c["mass"]])
		lines.append("| coast model | %s | — |" % _coast_model(c))
		lines.append("| coast road forces | %s | — |" % _coast_road(c))
		lines.append("| hull contacts (accel) | %s | — |" % e.get("accel_contacts", "n/a"))
		lines.append("| hull contacts (coast) | %s | — |" % e["coast_contacts"])
	lines.append("")
	return lines
