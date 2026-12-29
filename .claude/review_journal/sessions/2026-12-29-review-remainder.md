# Where the land review still pays off

**A recurring failure mechanism, with strong selection bias.** In
`git log -p 6dc3491..7f69c47 -- src`, 21 commits touch source. Five change only
comments. I count nine of the 16 executable changes in three narrow groups.

- **Five retain invalid state.** Wheel contact history, trailer hydraulics,
  mounted drives and raw draft survive resets (77f8159, 9180f19, 2f91fc5,
  f7188da). A drop leaves old mass for one wheel tick (8922248).
  `BaseVehicle._physics_process` consumes loads before family `_tick_extras`
  refreshes them. [Draft](2026-12-29-harrow-load.md) affects a tool,
  [towing](2026-12-29-uncoupling.md) affects braking.
- **Two clear valid state.** A preview resets the driver's router (ad22f60).
  Inhibition forgets [completed Dump](2026-12-29-dump-interlock.md) (aa4d560).
  In `RefuseBody._step_arm` interrupted dwell restarts. Completion survives
  until a different selection. A blanket reset breaks this distinction.
- **Two report the wrong stage.** Hill assist reads a stored pedal even
  while the driver brakes (0fcab88). [Retarder](2026-12-29-truck-retarder.md)
  reports demand before ABS (eca099a). `WheelDrive.tick` now uses the
  non-friction share of reacted torque. Some signals deliberately differ.
  Truck throttle reports pedal while engine load uses delivered fuel.

The seven others include ring geometry and threaded request cleanup. The
review deliberately follows related faults. [Auto hold](2026-12-29-input-hold.md)
and [pad release](2026-12-29-pad-release.md) catch injected faults only.
Commit counts cannot estimate defect prevalence or driving frequency.

## Three probes at 7f69c47

1. **Brake override across silence.** Use `RouterFixtures.idle_router`,
   challenge lock, dev keys off, D1 body, real BridgeSource with synthetic
   Bridge stash. At 2 m/s, ignition, D1 and both pedals at 100% latch the cut.
   At rest insert one inactive tick, then restore both pedals. Throttle stays
   **0**, like uninterrupted pedals. Substitute a fresh Lock/P, handbrake 1,
   pedals zero for the gap and throttle returns to **1**. Both middle ticks
   give the same gear and pedals. `InputRouter._physics_process` returns after
   assigning `locked_idle()`, bypassing the P/release rule in `brake_override`.
   A missing packet does not establish physical pedal release.
2. **Touch edge across lock.** Emit HAND down/up as in `test_touch_controls`,
   lock router and driving layer before polling, reset vehicle cycles, tick
   offline, unlock both and tick. Handbrake is **1**. With no tap or one
   hidden `TouchControls.poll` it is **0**. Only the local path polls touch.
   Hiding releases held pointers but the queued edge survives. This isolates
   ordering. A reachable shell sequence still needs demonstration.
3. **Raised tipper drop.** Use `test_tow_host`'s semi, `_rig`, `_spawn`, tipper
   and display input. Five parked ticks with ignition, handbrake, PTO and
   hitch request 0. Release handbrake and PTO, select D1, give full throttle,
   prescribe 2 m/s forward and `set_attachment` to bobtail. Before tick one the
   host cap is 0 and the drivetrain cap is **5 km/h**. Applied throttle is **0.07144**,
   engine load **5%**. Bed down or copying only the host cap into the
   drivetrain before the tick gives **1.0 / 74%**. Pedal stays 1 after drop.
   Applied throttle recovers on tick two. `TowHost.uncouple` clears wheel
   loads, while `SemiTractor._tick_extras` forwards the cap after the solve.

Godot 4.7.1, synchronous 60 Hz. `bash tools/review_tests.sh tests/test_input_arbitration.gd tests/test_touch_controls.gd <temporary-suite>`
passes 116/116, exit 0, including three disposable checks of the observed
differences. An isolated towing run logs 178 ObjectDB instances and 119
resources at exit. Probes removed. No full run, browser, hardware or road test.

## Review boundary

Prioritize a cut that can persist over a one-tick discrepancy, then check
touch reachability. Finish with one integration check. `ChallengeRunner.restart`
replaces the body, while `BaseVehicle._reseed_telemetry` resets in place.
`Boot._bind_hud` must reconnect both cached readers on replacement.
`test_challenge_runner` checks attempts and `test_contract` checks envelope
format separately. Neither alone verifies that handoff.

Use paired sequence tests now. Compare immediately at reset, first consumption
and the next tick against a fresh or uninterrupted control. Preserve driver
preferences and documented lag. Separately examine who owns invalidation
across router, touch and shell, and when the wheel solve, family updates and
bridge publish their values. Reordering the tick could change closed-loop
handling. Require measured baselines and a separate plan before redesign.
