# Carlito — return-to-PC validation

Last updated: 29 December 2026. Review branch: `review/gear-only-arbitration`.

The cloud runs headless regression tests; these checks cover visible behaviour, actual input devices, rendering and authoring-machine differences that headless tests cannot establish. They are not a repeat of the automated suite. Start with the high-priority checks, then go back to normal project work. Record pass/fail, vehicle, level, build and a short reproduction if something looks wrong.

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
