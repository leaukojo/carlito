# Proposals

Keep unresolved decisions here. Queue approved work in [the summary](summary.md) until
implemented. Record resolutions with evidence in the relevant session.

## Preserve unsaved brush paint under roads and tiles

[Reproduction and controls](sessions/2026-12-31-road-tile-writes.md).
Require saving pending **paint** before RoadPath._paint_splat or
TileConform.paint_all writes either splat layer on that terrain.
Warn before writing and preflight affected terrains to avoid partial
multi-terrain edits. Leave disjoint terrains and height-only edits alone.
This adds a save step, plus an overlap check for tile batches. Verify
unchanged pixels, files and history on refusal, then compare saved-first
results and undo to the existing clean operation. Stop if any unpainted
terrain is blocked or if correct overlap requires a wider redesign.
Keep Conform and converted heights separate.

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
