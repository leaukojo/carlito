# Carlito — return-to-PC validation

Last updated: 1 January 2027. Review branch: `review/gear-only-arbitration`.

The cloud runs headless regression tests; these checks cover visible behaviour, actual input devices, rendering and authoring-machine differences that headless tests cannot establish. They are not a repeat of the automated suite. Start with the high-priority checks, then go back to normal project work. Record pass/fail, vehicle, level, build and a short reproduction if something looks wrong.

The [local Chromium regression](sessions/2027-01-01-bridge-baseline.md)
covers Start up through the Demo script hooks, RETRY, Backspace, pause,
Flatland and keyboard handoff. Keep the host and external solver checks
below. Send a zero pedal before retry for a stationary command. A lone
nonzero RAMN frame can be renewed across attempts.

At `4799535` the [full Linux suite](sessions/2027-01-01-bridge-baseline.md)
passes 2,709/2,709 in 112 suites. The local Web build covers the main
game and Car Arena only. The earlier campaign counts below are historical.

## Quick hands-on smoke test

- [ ] **Camera:** In CHASE, ISO and TOP, hold the orbit control at either pitch limit and reverse. The camera should immediately start moving back, without an unresponsive stretch. Try the controller and mouse if normally used. [Review evidence](sessions/2026-12-29-camera-4e2.md)
- [ ] **Stability control indication:** In the firetruck after roll intervention, verify that the purple chassis marks clear as brake pressure vents. In a laden box semi, unwind a turn during a test pulse and watch for an unexpected brake grab. [Review evidence](sessions/2026-12-29-esc-approvals.md)
- [ ] **Parking pawl:** With the AWD SUV on a steep grade, let it roll back, then select P. It should stop within a few centimetres and stay stopped. [Review evidence](sessions/2026-11-26-pawl-rollback-fix.md)
- [ ] **Normal controls and handoff:** Drive, switch control source between local and sloppyCAN demo, change vehicle, respawn and verify that brake/gear/steering/implement commands do not carry over incorrectly. This is a simulator-only smoke check, not a physical CAN test. [Review journal](summary.md)
- [ ] **First CAN challenge:** In a fresh sloppyCAN Demo browser session, drive Start up through the finish and verify the solver receives the pass. Press RETRY and check that returned telemetry follows the new car and the clock restarts. Leave for Flatland and verify the challenge field returns to false. [Headless evidence](sessions/2026-12-29-start-up.md) covers the simulator side.

## Rendering, levels and performance

- [ ] **Actual GPU:** Switch vehicles and levels, enter and leave night mode, and inspect camera, dashboard, shadows, meshes and first-load pauses; run the ordinary game rather than a headless test. Note persistent visible defects, not the isolated headless-engine warning. [Review evidence](sessions/2026-12-28-renderer.md)
- [ ] **Mobile performance:** On the deployed dev build and actual phone, check the slowest reproducible view against the 60 fps target. Record the first-swap and first-night pauses separately. [Procedure](../../docs/deploying.md)
- [ ] **Authoring machine:** Reproduce the level 1 bake with the matching authoring-host setup at the documented checkpoint. Compare the output to the registry before deciding on the deferred naming change; do not weaken freshness checks or blindly accept new hashes. [Diagnosis](sessions/2026-12-29-bake-hashes.md)

## Only if useful

The held Dump duplicate payload, stale draft/retarder readback, towing reset, and similar edge cases have explicit automated regressions. Do not manually reproduce each unless normal play exposes an issue. Before merging, skim the review journal and proposals, compare the branch, and rerun the relevant local suite.

Separate tasks: approved guide wording corrections, the static-illustration gallery decisions, and paused animation/widget work are editorial decisions for the PC, not simulator regression tests. RAMN-Doom physical hardware and sloppyCAN real-device validation remain in their respective project handoffs.

Keep this checklist current as new *hands-on* verification needs emerge. Mark completed checks with a result; do not add tests just because a code change was made.


## Holiday campaign closeout (1 January 2027)

The final reviewed checkpoints before this documentation-only update were
simulator `95e9892` and guide `3a14e8e`. Git comparisons show 211 commits
and 235 changed files from simulator baseline `6dc3491` (dev), and 125
commits from guide backup `b33f007` (the connector's file list reached
its 300-file cap, so do not treat that as an exhaustive path count).
Of the simulator paths, 37 are under `src/`, 43 under `tests/` and 110
under `.claude/`. Commits, files and tests are not counts of distinct
issues or measures of productivity. The campaign ledger's 154 Carlito
turns remains provisional pending reconciliation of the older cloud
history; 34 dedicated chats and one joint sensor study were identified.

- **What improved:** evidence-backed fixes to state ownership and reset
  boundaries, control-source and trailer handoffs, measurement/reporting
  validity and authoring operations that could drop edits or misreport
  a successful write. The narrowly scoped coupling and shaft-speed
  refactors retained the earlier reference behaviours, not a new solver.
  The latest full suite passed 2,705/2,705 across 112 suites at
  `4a6c1c8`. At subsequent checkpoints the shaft-speed fix passed 292
  focused tests and garage focus passed 83. The final tip has not had a
  new full suite run or an export (the cloud export templates were absent).
- **Coverage limit:** of the 44 rows in the [unit map](summary.md#unit-map),
  17 have a reviewed-at revision (including earlier pre-holiday reviews)
  and 27 do not. Many of the latter have targeted evidence but are still
  partial. Neither the test count nor the number of sessions certifies
  full source coverage. Do not mechanically finish every blank cell just
  to complete the table: preserve the inventory and resume only where a
  concrete gap matters to intended work.
- **Critical assessment:** reproducible lifecycle and data-loss defects
  justified the effort. More repeated nominal measurement sweeps and
  blanket reviews now show diminishing returns. Prior measurements
  expose a tractor front-axle transfer gate and stop-energy ratio
  (1.097 against ±5%, unchanged before and after); these deserve bounded
  diagnosis, not automatic tuning. Minor road clipping was not
  reproduced in the bounded surface sampling. Do not reopen without a
  concrete visual reproduction.
- **Guide:** the [comparison gallery](https://github.com/leaukojo/carlito/blob/docs/guide-rework/docs/guide/illustration-gallery.md)
  and [inventory](https://github.com/leaukojo/carlito/blob/docs/guide-rework/docs/guide/illustration-review.md)
  agree on 130 comparison placements and 124 pending (254 total after
  the added ignition figure). A comparison is not human acceptance.
  [Factual review](https://github.com/leaukojo/carlito/blob/docs/guide-rework/docs/guide/factual-review.md)
  records text audits for all 11 pages with documented approval,
  with 42 proposed corrections in the page queue, plus preliminary
  notes for two unconfirmed Start pages. Twenty unmarked candidates
  lack documented approval. Do not interpret any proposal as an
  authorised prose change. The new field guide and five photo galleries
  are ready for human feedback, not sign-off. Stop further migration
  until the owner judges the comparison gallery; preserve original
  designs and the technical corrections independently of style choices.

### Additional high-priority checks before merging

- [ ] Run the full simulator suite at the final checked-out revision
  and confirm nonempty suite discovery; export and verify the ordinary
  browser/desktop entry point on the host with matching Godot/templates.
- [ ] Check the garage confirmation using pointer motion and keyboard
  Tab/Escape, and the held controller legend after a bridge handoff.
  [Garage focus](sessions/2027-01-01-garage-focus.md),
  [legend](sessions/2026-12-31-legend-and-replay.md).
- [ ] In the authoring editor, check save/reopen, undo/redo of road or tile
  paint and converted height sources on a graphical host. The relevant
  [terrain](sessions/2026-12-30-terrain-paint.md) and
  [save guard](sessions/2026-12-31-save-and-bridge.md) tests were headless.
- [ ] Review the two known measurement gates and decide whether a
  reproduction/diagnosis is warranted. [Shaft-speed evidence](sessions/2027-01-01-shaft-speed.md).
- [ ] Review the guide gallery, field guide and factual proposals before
  extending the migration or changing approved material.

**Readiness judgement (assistant closeout, not an independent expert
verdict):** the current branch is a substantially better development
reference for targeted architecture discussion and next staged work.
It is not an independently cleared merge/release candidate. Agree on
configuration ownership, recalibration and ECU authority, then sensor
semantics before implementing programmable ECUs. Reuse the existing
[architecture critique](sessions/2026-12-29-architecture.md) and
[sensor fidelity study](sessions/2026-12-29-sensor-fidelity.md) rather
than mechanically preserving unjustified behaviour or broadening scope.
Keep native controller behaviour and contracts explicit. No new systems,
implementation decisions, merge, release, or further review are approved
by this note.
