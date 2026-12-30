# Proposals

Keep unresolved decisions here. Queue approved work in [the summary](summary.md) until
implemented. Record resolutions with evidence in the relevant session.

## Stale challenge result after ordinary respawn

[Pass and fail traces](sessions/2026-12-30-challenge-results.md).
Keep the existing restart on respawn. Dismiss the old result and
restore touch RETRY and INFO when the new attempt runs. Keep the
result button's fresh-body retry and broken-course handling intact.

## Tied best times after reload

[Scratch progress file](sessions/2026-12-30-challenge-results.md).
Ignore improvements of 1 nanosecond or less against an existing best
to prevent a saved tie from earning NEW BEST. Preserve one-tick
improvements, full stored seconds and the current file format.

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
