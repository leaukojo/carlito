# Review journal: summary

For “continue reviewing”, follow the [procedure](../skills/review-continue/SKILL.md).
See [pending decisions](proposals.md) before changing behavior and [ideas](suggestions.md) for feature requests.

[Architecture critique](sessions/2026-12-29-architecture.md) covers the tunable hatchback
and programmable ECU options for discussion on return.
[Sensor fidelity](sessions/2026-12-29-sensor-fidelity.md) follows the signals into
sloppyCAN and records separate decisions for an IMU, road speed and navigation.
These are partial reads. Defer sensor implementation until before programmable ECU work.
For future design, prioritize road vehicles, assemble components on spawn or
respawn, keep simulation truth separate from realistic CAN readings and
allow simple failures. No new systems, contract changes or drone expansion
in this pass.

`COMPROMISE` mentions at 0369bd0: 34 in `src kit tools tests`, 19 in `docs` (count with
`grep -rI COMPROMISE <dirs> | wc -l`). Goal: only real ones keep the label.

[Session evidence](sessions/) is indexed by unit. For older deleted notes, use
`git log --diff-filter=D -- <path>` then `git show <deletion>^:<path>`.
For units 1–3b, Reviewed at points to the surviving commit recording the review.
Original IDs in unit order were c6686e0, ab672ce, 1f85257, dd8dd5e, 8294fee and 4dc88e9.

## Current checkpoint

[Hatchback converter pilot](sessions/2027-01-01-hatch-pilot.md) moves the
fluid torque calculation and its traction-control allowance into one converter
per drivetrain. The coupled solve stays in place. Stock and private replays
match the baseline. The Web check uses the hatch on Flatland with a local
test parent. Pause here before generalising build ownership or calibration.

[Start up through sloppyCAN Demo](sessions/2027-01-01-bridge-baseline.md)
covers the local Web export, first-sample guard, input handoffs, hatch
configuration and fresh baseline. The dependency pass is partial.
The independent assessment below led to the [hatch replay](sessions/hatch-converter.md).
The 2.0 trial fails brake hold. Build policy remains open. Keep the paired decision
on held commands across attempts open before ECU implementation.
The measurement failures and authoring-host gates below remain open.

## Existing-code quality

[Coupling results at the rev limit](sessions/2027-01-01-coupling.md) covers
the private solver layout, a two-tick regression and four matching road
reports. The tractor-kenney front axle gate fails on both revisions.
[Shaft speed in road measurements](sessions/2027-01-01-shaft-speed.md)
records full-suite evidence at 4a6c1c8, the mixed-radius measurement
correction and the open stop energy discrepancy.
The first-pass inventory below stays open.

## Review priorities for new development (1 January 2027)

The owner clarified that the journal is a continuous-improvement record,
not a compulsory completion checklist. Finding more bugs on a new pass is
expected; the aim is a trustworthy foundation for the next work, not an
assertion that the repository is bug-free. Keep the unit map and partial
coverage evidence, but an unreviewed row is not by itself a blocker.

**Before new modular vehicle or programmable ECU work**, prioritise the
implementation and tests on the dependency paths it will use:

- **Bridge and shared contract (unit 9)** — the Carlito/sloppyCAN boundary,
  explicitly high priority. Review ownership, command arbitration,
  lifecycle/reset and telemetry validity across the paired repos.
- **Input/control routing (8b, relevant parts of 10–12)** — trace local and
  network inputs, authority handoffs, pause/retry/respawn, and application
  at the simulation boundary. A known-good standalone path is a reference.
- **Vehicle components, sensor/telemetry and calibration (4–7 and relevant
  measurement helpers)** — inspect the code actually used by the selected
  next experiment. Resolve ownership/configuration and sensor semantics
  ahead of programmable ECU implementation. Use the architecture and
  sensor-fidelity studies above, not a new whole-repo redesign.
- **Level editor, unrelated authoring tools, remaining BETA vehicle
  families and other unrelated units** — lower priority for the intended
  road-vehicle/ECU work. The owner specifically identified the level
  editor as not important for this prerequisite review. Revisit if work
  touches them, a meaningful defect is reproduced, or a dependency changes.

These are relative priorities, not a prescribed sequence or a demand for
another broad pass. Review directly relevant uncovered paths and stop at
a useful evidence-backed checkpoint; let the next technical proposal
identify additional dependencies. Do not convert these priorities into
new implementation approval. The historical inventory remains open and
still records which units have and have not had complete reads.

**Next queued sequence.** Obtain an independent Astra assessment of whether
the holiday work provides a sound foundation for new development and
which concrete fixes, if any, should precede it. Do not measure success
by exhaustive closure of unit rows. The illustration migration is outside
the implementation review; obtain a separate critique of its disappointing
results and workflow as part of the assessment, without redrawing or
reopening the gallery. Keep new feature implementation pending the
relevant design decisions. The sequence is queued for later, not an
instruction to start a new session immediately.

**Approved prerequisite evidence.** Prioritise an end-to-end simulator-only
bridge test: sloppyCAN command, actual Carlito response and returned
telemetry, including retry/respawn and control-source switching with no
stale state. Establish a fresh full regression and relevant measurement
baseline before refactoring; retain expected differences and known
failing gates explicitly. Use the existing Start up challenge and
fixtures where appropriate, and document any browser/host dependency.
No physical/live CAN testing or new implementation is implied.

## Queue

### First pass open

[Inventory, companion tests and tanker evidence](sessions/2026-12-29-first-pass.md).
Units 5–22 still have open work. See 8a for the completed local input read. Leave 23–26 open after land.
Skip covered paths and obsolete code. Keep existing approval and host dependencies.

[Approved reset fixes](sessions/2026-12-30-approved-resets.md) cover
semi brake load on respawn and queued manual shifts on entering a challenge.

[Approved implement guard and tyre checks](sessions/2026-12-30-implement-guard.md)
cover local presses and first-tick tyre configuration on two road variants.

[Display refresh and saved settings](sessions/2026-12-30-control-refresh.md)
close the delayed coupling and invalid control multiplier checks.

[Approved challenge fixes and tractor linkage](sessions/2026-12-30-restart-and-linkage.md)
cover the result panel, saved ties and stale motion on detach or respawn.

[Measurement selection and tracking verdicts](sessions/2026-12-30-measure-selection.md)
cover invalid draft filters, skipped gates and the field and course labels.

[Report writes and tractor stages](sessions/2026-12-30-report-writes.md)
cover sweep collisions, failed saves and a real governor failure.

[Approved tractor selections and stopping checks](sessions/2026-12-30-tractor-modes.md)
cover the mode conflict, hitch filters and STOP dwell on both tractors.

[Seven grade corrections](sessions/2026-12-30-grade-approvals.md)
resolve stop timeouts, cold comparisons, coupled heat and four
command boundaries. No change to ramp pedal precedence or TC.

[Wind failures and tractor mounts](sessions/2026-12-30-wind-and-mounts.md)
cover unheld approaches and pending drawbar selection. Pause broad measurement passes.

[Level transitions](sessions/2026-12-30-level-transitions.md) cover home
redirects, the shell fixture and pending vehicle scenes. The fixes are recorded below.

[Road placement](sessions/2026-12-30-road-placement.md) checked on
Level 2 and Car Arena. The pad regression now covers height.

[Approved transitions, wind timing and tyre pads](sessions/2026-12-30-approved-transitions.md)
close the gearbox, outgoing trailer and crosswind decisions. First
wheel contacts matched all three pads on stock, summer and winter tyres.

[Terrain saves](sessions/2026-12-30-terrain-paint.md) cover paired paint undo,
first-save references and failed write retries. Converted heightmaps need
a graphical check. [Scatter edits](sessions/2026-12-30-scatter.md) cover
interrupted selection, partial erase and redo, disabled spacing and recovery.
[Terrain selection](sessions/2026-12-30-terrain-selection.md) covers
paint and sculpt across target and tab changes.

[Approved authoring guards and road editing](sessions/2026-12-31-authoring-guards.md)
close both decisions. Save pending brush work before Auto-splat. Re-snap
stale scatter before adding. Road checks covered arc history, edited
starter points and changing the active snap target.

[Road and tile writes](sessions/2026-12-31-road-tile-writes.md) confirmed
loss of pending upper paint. The [approved save guard](sessions/2026-12-31-save-and-bridge.md)
checks each pending paint layer before either command commits.
Converted heights remain a separate graphical check.

[Vehicle regeneration and remaining scope](sessions/2026-12-31-vehicle-regen.md)
cover nested authored children and the finite first-pass boundary. All
shipped body outputs reproduced twice. Unit 17 is still partial.

[Simulated outgoing bridge and held legend](sessions/2026-12-31-save-and-bridge.md)
checked current-body ownership, failed start and teardown. The [held L1 fix](sessions/2026-12-31-legend-and-replay.md)
now follows bridge handoffs.

[Road heights and dashboard bindings](sessions/2026-12-31-lane-dashboard.md)
checked seven driving strips and five body selections. No clipping
reproduction. The interlock lamp has a regression in both layouts.

[Generator failures and snapshots](sessions/2026-12-31-legend-and-replay.md)
close the blocked-write checks in four replayable levels.
[Railway reset and power gating](sessions/2027-01-01-rail-reset.md)
and [approved fixes](sessions/2027-01-01-rail-approvals.md) cover
explicit train neutral and authored starts on replay. Preserve the
checked-in level. The broader first pass remains partial.

[Linux review runs](sessions/2027-01-01-review-tests.md) and
[CI discovery](sessions/2027-01-01-rail-approvals.md#ci) reject empty
runs. Pause repeated nominal checks. Leave the bake hash comparison
for the authoring host.

### Targeted land review complete

[Four-check plan and source analysis](sessions/2026-12-29-review-remainder.md).
All four checks are closed. The [approved fixes](sessions/2026-12-29-approved-handoffs.md) cover checks 2 and 3.
The unit map records coverage, including partial reads. Blank cells
do not extend this pass.

1. **Challenge brake override (8/9/12) closed.** [Shell trace and regression](sessions/2026-12-29-challenge-brake.md)
   confirm that silence preserves the cut. Explicit Park and either pedal
   release clear it. No runtime change.
2. **Tipping body speed cap (5–7) fixed.** The [garage drop](sessions/2026-12-29-garage-cap.md)
   releases the raised body's limit before the first bare solve. A trailer
   replacement retains its coupled timing.
3. **Pending touch tap (8/10/11) fixed.** Entering the challenge lock drops
   the [queued HAND tap](sessions/2026-12-29-hand-lock.md). Fresh taps and
   held-pad releases remain covered. Browser timing is unverified.
4. **Start up retry and exit (9–12) closed.** [Drive and regression](sessions/2026-12-29-start-up.md)
   confirm that the dashboard and bridge follow the new body, the clock
   restarts and the envelope clears on exit. Browser confirmation stays separate.

### Separate follow-ups and dependencies

Keep these outside the four checks. See the [return checklist](return-checklist.md)
for hands-on validation. Resume only when the relevant dependency or scope changes.

- **Bake hashes (units 14 and 18).** [Diagnosis](sessions/2026-12-29-bake-hashes.md)
  isolates numeric differences for 3 and 4. Resume with a matching authoring-host
  dump for 1 at cf7a8d4. Preserve stamps and strict freshness. Independent standalone
  naming fix awaits [approval](proposals.md). [diagnose]

- **Headless renderer follow-up (unit 13).** Empty-project reproduction in
  `sessions/2026-12-28-renderer.md`. Check a future engine build against the threaded
  and sequential controls before rerunning rapid swaps. Keep player preloading and
  teardown coverage intact. No evidence yet for a player renderer change. [auto]

- **Rigid crank cleanup (deferred).** [Audit](sessions/2026-12-29-rigid-crank-audit.md)
  records the decision to defer removal. Wheel tests inject
  known torque through the same input. Preserve those tests and telemetry. [plan]

- **Phone performance baseline (needs a phone and the deployed dev build).** Follow
  `docs/deploying.md` § Checking the phone frame-rate target. Record the slowest reproducible
  view against the 60 fps goal and report first-swap and first-night pauses separately. [auto]
- **First CAN challenge (units 9 and 12, host).** [Local browser evidence](sessions/2027-01-01-bridge-baseline.md)
  reaches the script-link hooks. Verify receipt by the external solver with
  the operator's relay and usual browser in Demo. [auto]
- **Tipper command (unit 6).** Trace the tipper's use of the refuse body's `body_cmd` through
  Carlito and sloppyCAN. Use the truck tipper entry in `docs/TODO.md` to assess a dedicated
  command and how existing exercises would behave across the change. [plan]
- **RAMN manual gear range (unit 9).** Check which exercises require an explicitly selected
  gear above D6. Document the hardware limit where it matters and use the RAMN entry in
  `docs/TODO.md` for the firmware follow-up and older-Carlito compatibility check. [auto]
- **Sedan braking in the Forces widget (unit 21).** Compare the rear axle load at full pedal
  with the recorded simulator stop. Check the widget's front tyre load sensitivity, then replay
  its examples and verify the force sums as described in `docs/TODO.md`. [plan]

## Please verify (editor)

- [Road and tile undo](sessions/2026-12-31-save-and-bridge.md) [diagnose].
  Start with saved paint, paint under a road or tile and undo. Compare
  existing source PNGs and visible layers after reimport and reload.
  Check a newly created upper layer separately. Headless undo retained
  painted pixels on existing textures even on the original scripts.

- [Converted height source](sessions/2026-12-30-terrain-paint.md) [diagnose].
  Check a black RGBA heightmap against L8 on a graphical editor before
  changing cache lifetime. Save between two separate strokes. Both peaks
  should survive the second save.

## Please verify (user, by driving)

- In CHASE, ISO and TOP, hold orbit at either pitch limit and reverse. Check that
  the camera starts returning smoothly without an unresponsive stretch.

- Firetruck after roll intervention, watch the purple chassis marks clear as pressure vents.
  With a laden box semi, unwind a turn during a test pulse and check for an unexpected brake
  grab. The coincident wheel slowdown was reproduced with scripted sensors in
  `sessions/2026-12-29-esc-approvals.md`.

- An AWD car (`suv`) on a steep grade: let it roll back, then select P. It stops within a few cm
  and stays (before: it crept on at ~0.1 m/s). `sessions/2026-11-26-pawl-rollback-fix.md`
  and the wheel test's fixture in `sessions/2026-11-26-pawl-rollback-diagnose.md`.

Verified: the trucks' roll stability, their retarder, Summer on snow (user, 2026-11-20).

Known, visible: a tractor spawned or respawned in N reads `wheel_slip` up to 98 % for about 0.4 s while it settles
onto its springs (`sessions/2026-11-19-slip-floor.md`); in D or on the handbrake it reads 0.

## Unit map

Sizes are GDScript lines at 716bf06, rounded (8a–b at d21d27d). A unit's tests and `docs/` pages go with it.

| # | Unit | Paths | Size | Reviewed at | Result |
|---|------|-------|------|-------------|--------|
| 1 | COMPROMISE triage | every `COMPROMISE` in `src/`, `kit/`, `tools/`, `tests/`, `docs/` | 72 mentions | 313c116 | 18 mentions relabelled (design choices, an estimate, an engine limit, a code debt); 54 real ones stay; 1 fix queued |
| 2a | Drivetrain: the class | `src/vehicles/base/drivetrain.gd` | 1.6k | 7d98c6f | 4 wrong comments on the rigid crank fixed; no dead symbol; both `COMPROMISE` labels real; 1 fix queued (the rigid branch's dead outputs) |
| 2b | Drivetrain: its tests and doc | `tests/test_drivetrain.gd`, `docs/drivetrain.md` | 2.8k tests + 0.4k doc | 7d98c6f | 1 hollow test case and 1 duplicate test removed, 3 wrong test comments and 5 wrong doc figures fixed (heavy vans' inertia, reserve and motoring; the tractor's governed upshift; anti-stall); the doc's measured figures not re-run |
| 2c | Drivetrain: the small files | `differential.gd`, `torque_converter.gd`, `shift_policy.gd`, `pedal_map.gd` in `src/vehicles/base/`; `tests/test_differential.gd`, `test_shift_policy.gd`, `test_torque_converter.gd` | 1.0k + 1.2k tests | 7d98c6f | `start_gear` put on the one engine law (it read the drive without the motoring share; the semis' part-pedal start gear moves); 1 duplicate test and 3 dead fixture lines removed, 3 history-worded test comments fixed; no dead symbol, no wrong comment, the one `COMPROMISE` real |
| 3a | Wheels: the wheel | `src/vehicles/base/wheel.gd` | 1.1k | e36d048 | 6 wrong or misplaced comments fixed, 1 misnamed parameter renamed (`surface_drag_force`'s `mass`); no dead symbol; the 3 `COMPROMISE` labels real; notes for its next read: `sessions/2026-11-15-wheel-leftovers.md` and `sessions/2026-11-16-contact-reading-steps.md`, § For unit 3a's next read |
| 3b | Wheels: the owner | `src/vehicles/base/wheel_drive.gd` | 1.1k | 4db47d1 | 3 wrong comments fixed, 2 duplicates (ESC clear, dust half track) and 1 dead clamp removed; `LOCK_STUCK_SPIN` is the one pass's tolerance, not a cover; the 3 `COMPROMISE` labels real; the pawl's second steady state diagnosed and fixed (`sessions/2026-11-26-pawl-rollback-fix.md`) |
| 3c1 | Wheels: the tests, the wheel | `tests/test_wheel_spin.gd` from the top to § "corner_mass sizes the one-tick contact clamps" | 1.2k tests | 0b77104 | 2 duplicate tests and 2 hollow ones (same call twice) removed, a wrong file header and 3 history-worded comments fixed; no `COMPROMISE` (uncommitted at the session's end: the user commits) |
| 3c2 | Wheels: the tests, the drive's setup and the contact | `tests/test_wheel_spin.gd` § "corner_mass sizes ..." to § "spin compliance" | 1.2k tests | b7793cc | 2 duplicate tests, 1 hollow assertion and `contact_masses`' dead zero-mass guard (with its test) removed; 2 wrong comments and a misplaced section header fixed; no `COMPROMISE` |
| 3c3 | Wheels: the tests, the driveline | `tests/test_wheel_spin.gd` § "the differential passes in WheelDrive" to the end | 1.2k tests | a11ccac | 1 duplicate test removed (the milder AWD pawl case), the shaft-frame fixture given `roll_spin`, 2 history-worded comments fixed; no `COMPROMISE` |
| 4a | Vehicle base: the balance model | `balance_model.gd`, `tests/test_balance_model.gd` | 0.9k + 1.0k tests | 83165b6 | 15 dead missing-key defaults removed with the 1.5 tests that took them; 1 hollow assertion (limit's settling) made real, 1 hollow comparison removed; 4 wrong or misleading comments fixed; no `COMPROMISE` (`sessions/2026-12-01-balance-model-4a.md`) |
| 4b | Vehicle base: stability control | `stability_control.gd`; `tests/test_stability_control.gd`, `test_esc_laden_table.gd`; `docs/handling.md` | 0.35k + 0.55k tests + 0.3k doc | 0d57d07 | Slip-only braking regression, small-slip and force balance corrections, approved trailer release and chassis highlight fixes applied (`sessions/2026-12-29-esc-approvals.md`, `sessions/2026-12-29-stability-control-4b.md`). Prior checks in `sessions/2026-12-28-esc-sideways.md`, `sessions/2026-12-28-roll-release.md` and `sessions/2026-11-15-unit4-derivations.md`. |
| 4c1 | Vehicle base, body and telemetry | `base_vehicle.gd`, `vehicle_telemetry.gd`, `chassis_reading.gd`; `tests/test_telemetry.gd`, `test_chassis_reading.gd`, `test_respawn_reset.gd`, `test_overturned.gd` | 1.1k + 1.1k tests | 81194c9 | Isolated preview resets, tested free fall and bridge coverage, proposed acc_vert wording (`sessions/2026-12-29-body-4c1.md`). Wheel reset in `sessions/2026-12-28-respawn.md`. |
| 4c2 | Vehicle base, specs and geometry | `vehicle_spec.gd`, `ground_drive_spec.gd`; `tests/test_body_inertia.gd`, `test_steering_geometry.gd`; `docs/vehicles.md` | 0.5k + 0.6k tests + 0.4k doc | 7f527e9 | Independent yaw check, full-lock wheel tick and fractional steering checks, tractor and shaft corrections. Position guide restored pending approval (`sessions/2026-12-29-specs-4c2.md`). |
| 4d | Vehicle base: brakes, hold, lamps, horn | `brake_sizing.gd`, `brake_thermal.gd`, `hill_hold.gd`, `lamp_set.gd`, `horn.gd`; `tests/test_brake_thermal.gd`, `test_brake_fade_wiring.gd`, `test_hill_hold.gd`, `test_lamps.gd` | 0.8k + 0.75k tests | 0fcab88 | Fixed false hill-assist readings with the pedal down and tested sedan beam aim across switches (`sessions/2026-12-29-brakes-4d.md`). |
| 4e1 | Vehicle base: the tyres | `tyre_class.gd`, `attachment_catalog.gd`, `src/vehicles/tyres/`; `tests/test_tyre_class.gd` | 0.1k + 0.2k tests | 024ff71 | 1 duplicate test removed; no `COMPROMISE`; the full suite not run after (`sessions/2026-12-01-tyres-4e1.md`) |
| 4e2 | Vehicle base: the small rest | `vehicle_math.gd`, `chase_camera.gd`, `static_mesh_merge.gd`; `tests/test_vehicle_math.gd`, `test_chase_camera.gd`, `test_static_mesh_merge.gd` | 0.6k + 0.7k tests | f208873 | Banked trailer sensor through brake commands covered (`sessions/2026-12-29-lateral-4e2.md`). Orbit reversal fixed (`sessions/2026-12-29-camera-4e2.md`). Banked yaw impulse and tilted mesh normals checked (`sessions/2026-12-29-math-merge-4e2.md`). |
| 5 | Towing | `tow_host`, `towed_body`, `articulation`, `coupling_profile` in `src/vehicles/base/`; `tests/test_trailer.gd`, `test_tow_host.gd`, `test_drawbar_trailer.gd` | 3.2k tests | | [Outgoing trailers](sessions/2026-12-30-approved-transitions.md) detached before placement. [Brake load on respawn](sessions/2026-12-30-approved-resets.md) fixed. Tipper reset fixed (`sessions/2026-12-28-tipper-reset.md`). Same-tick [ABS](sessions/2026-12-29-towing-abs.md) and VDC covered (`sessions/2026-12-29-towing-vdc.md`). [First-tick load and braking after manual drop](sessions/2026-12-29-uncoupling.md) fixed. [Joint yaw stops](sessions/2026-12-29-towing-yaw.md) checked. [Contact fit checks](sessions/2026-12-29-towing-fit.md) covered. [Live tipper loads](sessions/2026-12-29-towing-loads.md) verified. [Tanker tick order](sessions/2026-12-29-first-pass.md) covered. [Pending drawbar replacement](sessions/2026-12-30-wind-and-mounts.md) covered. Remaining review notes in `sessions/2026-11-19-towing-one-tick-caps.md` § Unit 5 findings |
| 6 | Truck | `src/vehicles/truck/`, `tests/test_truck.gd`, `docs/truck.md` | 1.0k | | [Air supply and spring brakes](sessions/2026-12-29-truck-air.md) covered. [Retarder readback under ABS](sessions/2026-12-29-truck-retarder.md) fixed. [PTO and pump](sessions/2026-12-29-truck-pto.md) covered. [Held Dump double count](sessions/2026-12-29-dump-interlock.md) fixed. [Hopper mass through reset and conventional trailer signals](sessions/2026-12-29-truck-payload.md) checked. Partial review. |
| 7 | Tractor | `src/vehicles/tractor/`, `tests/test_tractor.gd`, `docs/tractor.md` | 1.7k | | [Linkage motion](sessions/2026-12-30-restart-and-linkage.md) checked. Mounted implement reset fixed (`sessions/2026-12-28-tractor-reset.md`). [Harrow load and raw draft reset](sessions/2026-12-29-harrow-load.md) checked. [Partial lift](sessions/2026-12-29-partial-lift.md) tested in both directions. [Drawbar flow and attachment telemetry](sessions/2026-12-29-drawbar-flow.md) checked. [Front drive and slip](sessions/2026-12-29-tractor-mfwd.md) checked. [CVT mower engagement and release](sessions/2026-12-29-cvt-mower.md) verified. Targeted checks complete. Full read pending. |
| 8a | Local sources and shaping | `pad_layer.gd`, `sources/{local,pad}_source.gd`, `key_shaper.gd`, `cycles.gd`, `subsystem_counts.gd` in `src/input/`, `tests/test_pad_layer.gd`, `test_key_shaper.gd`, `test_input_map.gd`, `router_fixtures.gd` | 0.5k | d21d27d | [Focus loss, per-device release and steering rate](sessions/2026-12-30-local-input.md). |
| 8b | Arbitration and control availability | `input_router.gd`, `vehicle_input.gd`, `action_registry.gd`, `sources/bridge_source.gd` in `src/input/`, `tests/test_input_arbitration.gd`, `test_action_registry.gd` | 1.8k | | [Local implement presses](sessions/2026-12-30-implement-guard.md) fixed. [Manual shift lock](sessions/2026-12-30-approved-resets.md) fixed. Gear-only fallback tested through BridgeSource (sessions/2026-12-28-input-gear.md). [Rolling auto-hold handoff](sessions/2026-12-29-input-hold.md) covered. [L1 release before Cross](sessions/2026-12-29-pad-release.md) covered. Full review pending. [Train neutral](sessions/2027-01-01-rail-approvals.md) fixed. |
| 9 | Bridge and contract | `src/bridge/`, `contract/`, `tests/test_contract.gd`, `tools/gen_js_contract.mjs` | 0.5k + 1.2k tests | | [Paired Demo and first-sample guard](sessions/2027-01-01-bridge-baseline.md). [Outgoing source and contract parser](sessions/2026-12-31-save-and-bridge.md) checked. Read-only contract checks and paired verification (sessions/2026-12-28-contract-check.md). Full review pending. |
| 10 | UI | `src/ui/`, `tests/test_dashboard.gd` | 5.8k | | [Road bindings and INHIB](sessions/2026-12-31-lane-dashboard.md). [Held L1 handoff](sessions/2026-12-31-legend-and-replay.md) fixed. [Spawn controls](sessions/2026-12-30-control-refresh.md) fixed. [Touch lock](sessions/2026-12-29-hand-lock.md) and [retry](sessions/2026-12-29-start-up.md) partial. [Garage prompt focus](sessions/2027-01-01-garage-focus.md) fixed. |
| 11 | Shell | `src/shell/`, `tests/test_boot_params.gd` | 1.9k | | [Bridge handoffs](sessions/2026-12-31-save-and-bridge.md) checked. [Gearbox on load](sessions/2026-12-30-approved-transitions.md) fixed. [Level transitions and fixture](sessions/2026-12-30-level-transitions.md) checked. [Challenge results](sessions/2026-12-30-restart-and-linkage.md) fixed. [Saved control values](sessions/2026-12-30-control-refresh.md) fixed. [Fitted controls and first-tick tyres](sessions/2026-12-30-implement-guard.md) checked. Failed threaded level loads released before fallback (`sessions/2026-12-28-failed-load.md`). Full review pending. |
| 12 | Challenges | `src/challenges/`, `tests/test_challenge_*.gd` | 1.7k | | [Failed start and bridge exit](sessions/2026-12-31-save-and-bridge.md) checked. [Result panel and tie reload](sessions/2026-12-30-restart-and-linkage.md) fixed. Ring crossings fixed (`sessions/2026-12-28-ring-crossings.md`). First flash timeout fixed (`sessions/2026-12-28-first-flash.md`). Other challenge logic open. |
| 13 | Levels | `src/levels/`, `src/physics/`, `src/water/` | 2.2k | | [Paint-only pending state](sessions/2026-12-31-save-and-bridge.md) checked. [Obsolete pending scenes](sessions/2026-12-30-level-transitions.md) released on collection. Pending variant loads collected on exit (`sessions/2026-12-28-level-warm.md`). Headless RID errors isolated (see Queue). [Road placement](sessions/2026-12-30-road-placement.md) checked. Remaining level review open. [Terrain pre-save](sessions/2026-12-30-terrain-paint.md) checked. [Terrain selection](sessions/2026-12-30-terrain-selection.md) checked. [Auto-splat](sessions/2026-12-31-authoring-guards.md) checked. |
| 14 | Kit runtime | `kit/bake/`, `kit/helpers/`, `kit/terrain/`, `tests/test_bake.gd`, `test_road.gd`, `docs/level_kit.md` | 4.3k | | [Lane heights](sessions/2026-12-31-lane-dashboard.md). [Road paint preflight](sessions/2026-12-31-save-and-bridge.md) checked. [Tyre pad channels](sessions/2026-12-30-approved-transitions.md) checked. [Baked road placement](sessions/2026-12-30-road-placement.md) checked. [Splat channels](sessions/2026-12-30-terrain-paint.md) checked. [Scatter edits](sessions/2026-12-30-scatter.md) checked. [Road points](sessions/2026-12-31-authoring-guards.md) checked. |
| 15 | Kit editor addon | `addons/carlito_kit/`, `docs/guide/making-a-level.md` | 5.1k | | [Tile paint preflight](sessions/2026-12-31-save-and-bridge.md) checked. [Brush undo and save](sessions/2026-12-30-terrain-paint.md) checked. [Scatter edits](sessions/2026-12-30-scatter.md) checked. [Terrain selection](sessions/2026-12-30-terrain-selection.md) checked. [Scatter and road controls](sessions/2026-12-31-authoring-guards.md) checked. |
| 16a | Measure tools: `measure_vehicles` host | `measure_vehicles.gd`'s args, queue, spawn, accel / launch trace and gates, tracking, coast, braking, report and doc tables; `docs/vehicle_measurements.md` | 2.8k + 0.7k doc | | split from 16 in 4b9a9f3; the rule and the pass contract: `sessions/2026-11-26-measure-split.md` [Selection, verdicts and strip labels](sessions/2026-12-30-measure-selection.md) partial. [Report writes](sessions/2026-12-30-report-writes.md) checked. [Peak, references and brake outcomes](sessions/2026-12-30-report-metrics.md) checked. [Coast accounting](sessions/2026-12-30-coast-forces.md) checked. [Launch dwell, handover and cuts](sessions/2026-12-30-launch-timing.md) checked. Front axle transfer gates and doc table review remain partial. |
| 16b | Measure tools: lateral and cruise | `measure_vehicles.gd`'s cornering, step, sine, ESC reference, circle, cruise probes; `tests/test_measure_sine.gd`, `test_measure_settle.gd` | 1.8k + 0.2k tests | | [Shared hunting gate](sessions/2026-12-30-launch-timing.md) and sedan cruise control run. [Pulse duty](sessions/2026-12-30-pulse-duty.md) checked. [Wind failures](sessions/2026-12-30-wind-and-mounts.md) fixed. [Crosswind timing](sessions/2026-12-30-approved-transitions.md) fixed. |
| 16c | Measure tools: tractor passes | `measure_vehicles_{hitch,plough,arm}.gd` | 0.9k | | [Selection and governor](sessions/2026-12-30-restart-and-linkage.md) and [course cross-check](sessions/2026-12-30-measure-selection.md) partial. [Stage checks](sessions/2026-12-30-report-writes.md) partial. [Selections and STOP](sessions/2026-12-30-tractor-modes.md) checked. [Arm deadline](sessions/2026-12-30-scrape-arm.md) checked. |
| 16d | Measure tools: shared and the moved passes | `measure_vehicles_{kerb,side,scrape,parked}.gd` (parked: stall, freerev, rest, handbrake, moved in 4b9a9f3), `measure_rig.gd`, `tc_pedal.gd`, `doc_region.gd`; `tests/test_measure_chatter.gd`, `test_measure_ground.gd` | 1.9k + 0.2k tests | | [Flag and parked pass checks](sessions/2026-12-30-measure-selection.md) partial. [Report directory handling](sessions/2026-12-30-report-writes.md) checked. [Kerb and side](sessions/2026-12-30-kerb-side.md) checked. [Scrape frames](sessions/2026-12-30-scrape-arm.md) checked. Shared helpers partial. |
| 16e | Measure tools: grade | `measure_grade.gd`, `tests/test_measure_descent.gd` | 2.3k + 0.1k tests | | [Hold and stop boundaries](sessions/2026-12-30-tractor-modes.md) partial. [Grade reporting](sessions/2026-12-30-grade-reports.md) checked. [Parking and creep](sessions/2026-12-30-park-creep.md) checked. [Ramp and level](sessions/2026-12-30-ramp-level.md) reviewed. [Seven approvals](sessions/2026-12-30-grade-approvals.md) implemented and failed-series writers guarded. Successful doc paths remain for isolated review. |
| 16f | Measure tools: the rest | `measure_rough.gd`, `measure_semi_launch.gd`, `measure_air_loss.gd` | 1.9k | | [Semi CSV writes](sessions/2026-12-30-report-writes.md) and [air-loss gate](sessions/2026-12-30-ramp-level.md) checked. [Semi launch rig checks](sessions/2026-12-30-semi-launch.md) covered. [Rough-ground selection and results](sessions/2026-12-30-rough-ground.md) checked. P3 and P7 timeout reporting open. |
| 17 | Generators | `tools/gen_*`, `tests/test_kit_gen.gd`, `test_kenney_variants.gd`, `test_vehicle_catalog.gd` | over 6k | | [Failed writes and snapshots](sessions/2026-12-31-legend-and-replay.md) fixed. [Nested authored nodes](sessions/2026-12-31-vehicle-regen.md) fixed. [Railway starts](sessions/2027-01-01-rail-approvals.md) fixed. |
| 18 | Build and CI tools | rest of `tools/`, `tools/git-hooks/`, `.github/`, `docs/deploying.md`, `docs/machine_setup.md` | | | [PowerShell replay](sessions/2026-12-31-legend-and-replay.md) checked. Linux review startup verified (`sessions/2026-12-29-review-startup.md`). [Frame-rate target check](sessions/2026-12-29-fps-target.md) fixed. [Linux suite selection and relative pins](sessions/2027-01-01-review-tests.md) fixed. Remaining tooling review open. [CI empty runs](sessions/2027-01-01-rail-approvals.md) fixed. |
| 19 | Unowned tests | tests no other unit lists, `tests/fixtures/`, `*_fixtures.gd` | | | |
| 20 | System docs | `docs/overview.md`, `systems.md`, `sources.md`, `TODO.md`, `README.md` | 1.3k | | |
| 21 | Player guide | `docs/guide/` | | | |
| 22 | Agent instructions | every `CLAUDE.md`, `.claude/skills/` | | | |
| 23 | BETA: boat | `src/vehicles/boat/`, `watercraft/`, `tests/test_boat*.gd`, `docs/boat.md` | 0.6k | | |
| 24 | BETA: drone | `src/vehicles/drone/`, `tests/test_drone*.gd`, `tools/measure_drone.gd` | 2.3k | | |
| 25 | BETA: plane | `src/vehicles/plane/`, `docs/flight.md` | 0.3k | | |
| 26 | BETA: train | `src/vehicles/train/`, `docs/rail.md` | 0.5k | | [Partial reset and reverser](sessions/2027-01-01-rail-reset.md) [Explicit neutral](sessions/2027-01-01-rail-approvals.md) fixed. |


## Independent holiday assessment (1 January 2027)

Fresh Astra assessment of simulator `1f26140`, guide `3a14e8e` and peer sloppyCAN `92c12e2`; read-only. It checked actual changes against preholiday baselines, selected studies and regression code, and separately inspected representative stored phone-size illustration renders. Independent v69 contract comparison (163 signals, `bb226818481f`) and head-include check passed. Full 2,709-case suite and Chromium evidence are from the [targeted bridge baseline](sessions/2027-01-01-bridge-baseline.md), not independently rerun; the available local unit log was older. All remote refs were unchanged after the assessment.

**Verdict:** ready for a bounded road-vehicle development experiment, not ready for merge/release. Preserve the useful bridge, measurement, state/lifecycle and regression work. The complete bridge should have been tested much earlier; peripheral reviews and repeated coverage work gave diminishing returns. The journal records ongoing improvement, not a prerequisite checklist.

- Start with two private builds of one hatchback: change one parameter, replay identical inputs, compare shaft speeds, torque, slip and lock-up, verify stock reset, declare frozen/rebuilt calibration dependencies. Preserve the coupled wheel/crank solve unless evidence supports a better boundary.
- Before programmable ECU authority, decide the command lifetime protocol on both sides (attempt identity, true producer freshness, expiry, pause/rearm/fallback). A repeatedly transmitted latched accelerator can appear fresh across RETRY. The current behaviour is intentionally unchanged pending user decision.
- Before claiming realistic sensors, separate truth, instrument outputs, routed demands and actual actuation; specify frames, units, timestamps and validity. The v69 agreement does not prove correctness: the free-fall wording remains misleading. Use stationary, tilted, free-fall and wheel-slip checks and update affected peer contract/studies.
- The pre-existing tractor front-axle overshoot and stop-energy ratio 1.097 constrain confidence in those measurements, not unrelated hatch work. Host bake, deployment/browser performance, external solver, real controls and hardware remain return checks. No live CAN or release.

**Guide critique:** pause bulk illustration migration, not useful accepted work. Parking pawl is a convincing improvement; damper oil paths clearer but motion references missing; governor stops at sleeve instead of tracing fuel control; idle screw shared shaft and friction ellipse require too much inference. The workflow conflated technically polished, responsive SVGs with explanations a novice can understand. User's standards were reasonable; travel reduced feedback opportunities but does not excuse scaling before pedagogical validation. Use three difficult representative examples, one concrete learning question per figure, real references, two viewpoints, and a separate reviewer who sees the phone-size image before the intended explanation and predicts what moves and happens next. Reject mechanically incomplete/ambiguous answers. Use novice feedback where feasible; do not equate simulated review with actual learner evidence. Preserve approved prose, original SVG/verified photos; automate layout checks, get user input only on proven alternatives or genuine teaching decisions, and scale in small batches. Galleries and final guide review remain separate; no squash, PR or merge yet.
