# Proposals

Keep unresolved decisions here. Queue approved work in [the summary](summary.md) until
implemented. Record resolutions with evidence in the relevant session.

## Manual shift taps across a challenge

[Shell replay](sessions/2026-12-30-pending-shift.md) shows an outgoing
gear tap selecting R or D1 on the next free-play car. Clear just the two
shift edges alongside HAND when entering the driving lock. Small touch
change and regression. A tap just before entry would be discarded.
Keep other driver toggles. Browser reachability unverified. Await approval.

## Semi brake load immediately after respawn

[Matched controls](sessions/2026-12-30-towing-respawn.md) show a 1696 versus
2800 N·m first front brake command at 30% pedal and imposed 8 m/s after
resetting a raised tipper. Refresh the active brake load from the re-laid
body before the first solve. Small host change plus paired regressions.
This affects first-tick braking. Guard against giving the tractor a
load override or changing ordinary trailer swaps. Await approval.

## Stable collision names for standalone bakes

[Trial and evidence](sessions/2026-12-29-bake-hashes.md). Assign shape names
by index within each body in LevelBaker before adding children. Keep the full
name in validation. This changes generated node paths in five scenes and the
baker input stamp for all seven. Defer migration until the registry discrepancies
are explained and the path and manifest changes are approved. Compare standalone,
registry and reverse order. Require identical canonical text across orders,
unchanged data except names versus baseline and rejection of an edited shape.
Stop on any other difference.

## Free-fall example in the acc_vert description (on hold)

The [position page](../../docs/guide/position.md) clarification is approved
and applied at `ec0969d` ([Unit 4c2](sessions/2026-12-29-specs-4c2.md)).
The v69 contract still says “a craft in free fall reads 0 as well.”
Hover reads zero. A level free fall reads −g along body up, with
[projections under tilt](sessions/2026-12-29-body-4c1.md).

Hold the standalone description correction. [Sensor fidelity](sessions/2026-12-29-sensor-fidelity.md)
recommends preserving the kinematic readings and planning a distinct
specific-force measurement. Decide the consumers and migration before
editing either copy. Even a text edit requires a contract version bump,
paired sloppyCAN regeneration and compatibility checks.
