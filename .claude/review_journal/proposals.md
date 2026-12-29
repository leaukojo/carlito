# Proposals

Keep unresolved decisions here. Queue approved work in [the summary](summary.md) until
implemented. Record resolutions with evidence in the relevant session.

## Count a held Dump once across a body interlock

[Garbage truck trace](sessions/2026-12-29-truck-pto.md). A one-tick park
brake release adds another 625 kg after the next dwell with Dump held.
Keep the completed-cycle latch in RefuseBody._step_arm while Dump stays
selected, still cancel partial dwell and rearm on another command. This
small change affects mass and handling for repeated interlock toggles.
Approval needed. Check a continuous hold, interrupted dwell, completed
dump, deliberate reselection and reset. Stop if ordinary cycle timing,
payload increments or arm motion change.

## Clear towing loads on uncoupling

[Manual drop regression](sessions/2026-12-29-towing-drop.md). Both rigs weigh
the old trailer for one tick and the semi nearly doubles its front brake
command at 30% pedal. Recommend refreshing the chassis towing loads on a
completed drop before the next hold and wheel steps. Keep normal coupled
timing. Restore the regression, compare bare and coupled controls and check
replacement and teardown before accepting. Stop if steady braking changes.
Approval needed for the first tick's brake and drivetrain change.

## Stable collision names for standalone bakes

[Trial and evidence](sessions/2026-12-29-bake-hashes.md). Assign shape names
by index within each body in LevelBaker before adding children. Keep the full
name in validation. This changes generated node paths in five scenes and the
baker input stamp for all seven. Defer migration until the registry discrepancies
are explained and the path and manifest changes are approved. Compare standalone,
registry and reverse order. Require identical canonical text across orders,
unchanged data except names versus baseline and rejection of an edited shape.
Stop on any other difference.

## Position guide wording (deferred)

Keep the human-reviewed [position page](../../docs/guide/position.md) intact pending approval. The proposed free-fall
paragraph and restoration commit are in [Unit 4c2](sessions/2026-12-29-specs-4c2.md).
This is a prose-only decision, separate from the contract metadata below.

## Correct the free-fall example in the acc_vert description

The contract says “a craft in free fall reads 0 as well.” Describe the
existing kinematic signal instead. Hover reads zero. In free fall a level
craft reads −g along body up. A tilted body projects that acceleration
onto several axes, as measured in `sessions/2026-12-29-body-4c1.md`.

Only the description needs changing. Keep the calculation, units, range
and wire format. Even a text edit requires a contract version bump, paired
sloppyCAN regeneration and compatibility checks. Updating one side alone
risks a version mismatch.
