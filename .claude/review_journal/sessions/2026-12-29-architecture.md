# What a student can change and prove

**1 January qualification.** The [paired Demo run](2027-01-01-bridge-baseline.md)
shows a single pedal frame renewed across RETRY and a pre-tick packet
with an unmeasured position. Bridge now waits for the first completed
sample after spawn or reset. Subsequent paused publications may repeat
a sample. The proposed step clock and per-stream authority decisions
remain open. A fresh envelope still cannot prove fresh demand.

Carlito `3492b62` on `review/gear-only-arbitration`. Read-only comparison
with sloppyCAN `review/astra` at `079d1a8` via `git show` and `git grep`.
The v69 JSON matches the generated JS object and its declared hash.
Source and prior traces only. No browser timing measurements or new drives.
These are choices for return, outside the closed land review.

**Keep the coupled physics. Make one cause and its consequences observable
at a time.** I would judge modularity by how few unrelated assumptions a
student has to change, and whether they can explain the result. A menu
that accepts every combination can hide more assumptions than it removes.

## 1. Start with the car already in the garage

`hatchback-sports` in MANUAL already gets surprisingly close.
`gen_kenney_vehicles.gd` sets stall torque ratio 1.0. The [converter
notes](../../../docs/drivetrain.md) explain the fluid coupling as a
stand-in for wet dual-clutch creep. It transmits torque while slipping
without multiplying it. Lock-up is eligible from first gear. Manual
selection bypasses automatic gear choice in `Drivetrain.process`.
`_process_crank` still manages lock-up and shift handover.

**Which lesson does “manual” mean?** Choosing ratios is available now.
Operating a clutch and synchronizing shafts is a different model. Even at
a stop, the fluid path can load the gearbox. A credible driver-operated
version needs a way to unload it (perhaps a separate disconnect clutch),
input shaft speed, engagement rules and somewhere for slip energy to go.
Decide what happens on a bad shift before building that version.

First compare 1.0 and 2.0 on the *same* six-speed hatch with identical
pedal and gear sequences on one surface. Trace crank and turbine speeds, shaft torque, wheel
slip and lock-up through launch, a commanded upshift and lift. Expect
more torque at stall, no multiplier once locked and potentially no extra
acceleration at the grip limit. Then vary shift policy alone.

Use a private configuration per spawn with validated ranges and a stock
reset. Reject incompatible combinations with reasons. `Drivetrain._init`
caches converter capacity and road radius. The generator derives ESC's
reference curve from the finished chassis. Live edits can silently mix
two cars. Rebuild affected values or explicitly label a frozen calibration
experiment. Split out a reusable part when a second build needs it. A
general parts graph would also have to preserve the same-tick crank and
wheel solve in `WheelDrive.tick → Drivetrain.couple`.

## 2. The network already drives the car, up to a point

In sloppyCAN, `js/ramn.js:ramnIngestFrame` decodes 0x039 into accelerator
demand. Demo ECU D even listens to brake commands and generates lamp
status. In `js/carlito.js`, `buildUplink` resolves claims and `pump`
posts named values. Carlito's `BridgeSource` and `InputRouter` turn
them into driver input.
Sending a brake pedal to simulate ESC would take over the driving group
in free play and lose the choice of wheel. v69 offers `esc_off`, no
corner brake or fuel-limit request. Inbound arrays are unsupported.

The outbound map looks deceptively complete. Compare 0x520, 0x522 and 0x523 with
`BaseVehicle._update_telemetry` and `WheelDrive.esc_step`.

| Dashboard signal | Native yaw controller needs |
|---|---|
| Longitudinal speed | Signed horizontal speed magnitude, especially in a spin |
| Steer percent | Previous applied mean angle in radians, left positive |
| Body-right lateral acceleration | Level-left acceleration, different again in roll |

Yaw rate is useful. The slip estimator has memory. The reference curve,
geometry, live yaw inertia and brake ratings also matter. For an ESC
lesson, distinguish sensor estimates from simulator truth and give the
ECU explicit calibration. Copying `StabilityControl.intervention` alone
would teach the wrong lesson.

## 3. Prove one loop before porting ESC

I would choose **a speed limiter** on that hatch first. It exercises real
actuation with one new scalar and leaves native yaw control intact.
If selective braking is the lesson, start instead with hatch yaw only,
budget for the sensor differences above and keep truck roll and trailers
out. Either path needs separately approved, paired interface work.

- **Authority.** In an opt-in virtual session, a speed publisher sends
  0x520. A periodic editable JS ECU in sloppyCAN reads the encoded frame
  and emits a distinct limit frame. An actuator receiver decodes it into
  a bounded fuel ceiling. Keep arbitration in `src/input` through
  `VehicleInput`, independent of pedal ownership. Combine ceilings by
  minimum at `_fuel_step`, preserving idle protection. For yaw, select
  one native or JS writer before drivetrain processing. Keep hardware
  limits, fade and ABS in Carlito. Leave standalone and challenges native.
- **Clock.** Bridge publishes at 20 Hz before the vehicle advances, even
  under menus. The return pump uses animation frames gated at 28 ms.
  A 10 ms timer would reuse samples. For repeatability, let Carlito
  pace a separate simulation step exchange. Every third 60 Hz tick (50 ms),
  sample after tick N, give due ECUs a frozen inbox in stable frame
  order and commit outputs together for N+1 through N+3. Defer echoes.
  Wait asynchronously at that boundary with a watchdog. This costs
  wall time. This period suits a limiter trial. Measure yaw sensitivity
  to delay against the native tick before choosing its rate. A live
  alternative needs actual arrival ticks for replay.
- **Failure.** `ramnSeen` latches. A fresh 300 ms bridge window can keep
  repeating an old value. Track producer tick, sequence and session per
  stream. Distinguish valid zero, absent, unavailable and expired. On
  missing speed or missed renewal, remove only the experimental limit
  and show the fault. For external yaw, show ESC unavailable and clear
  its requests. Reject late, malformed and old-session commands.
  Freeze on pause, flush on swap or retry, rearm explicitly.
- **Isolation.** Demo timers and `script-link.js`'s untimestamped relay
  provide no execution budget. Run trusted lessons in disposable workers
  with bounded queues and one authorized sender per ID on a private
  virtual bus. Start with ordered delivery, leaving bus contention for later.
  Keep it disconnected from `canForward`, which can transmit externally.
  On throw or hang, discard partial output, terminate that worker and
  record the watchdog fault for replay. Untrusted scripts require stronger
  isolation before sharing.

**Pass condition.** With identical pedal input, changing the JS threshold
moves the intervention in the frame log, delivered fuel and speed trace.
Drop just the output stream and the limit expires while other nodes
continue. Replay the same inputs and faults for identical command ticks
and motion within tolerance. Compare standalone against stock. For yaw,
also mirror a turn and verify the braking corner and measured yaw response.

## What to simplify regardless

The [land evidence](2026-12-29-review-remainder.md) points to two questions
worth asking on changes. **Who invalidates this state, and which stage
does the reading describe?** The [tipper](2026-12-29-garage-cap.md)
leaves a copied limit until after its first consumer. [HAND](2026-12-29-hand-lock.md)
leaves an edge outside the reset latch. Yet [silence](2026-12-29-challenge-brake.md)
correctly preserves a brake cut. A universal reset would break that case.

Prefer one owner for each retained value and paired transition tests
at handoff, first consumption and next tick. Distinguish requested,
limited and actually applied values in traces. [Retarder feedback](2026-12-29-truck-retarder.md)
reads 60% after ABS on a sample where demand says 100%.
[Start up](2026-12-29-start-up.md) already
shows that rebinding can work. Keep those targeted checks and the
[pending decisions](../proposals.md). I see no case for reordering the
whole tick or adding a global event bus.
