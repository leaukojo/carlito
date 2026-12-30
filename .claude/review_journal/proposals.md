# Proposals

Keep unresolved decisions here. Queue approved work in [the summary](summary.md) until
implemented. Record resolutions with evidence in the relevant session.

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

## Crosswind checkpoint timing

[Fixed-rate evidence](sessions/2026-12-30-wind-and-mounts.md). Allow 1 ns
of clock roundoff only at the crosswind mark and end comparisons. At 60 Hz
the sedan otherwise takes ticks 61 and 121. The proposed change moves
the final drift by 4 cm and shortens the wind exposure by one tick.
Approve changing those samples before applying it. Test just below and
at the boundary and compare the wind preset in isolation. Keep guide
updates separate.
