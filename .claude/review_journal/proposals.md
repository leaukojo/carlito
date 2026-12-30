# Proposals

Keep unresolved decisions here. Queue approved work in [the summary](summary.md) until
implemented. Record resolutions with evidence in the relevant session.

## Paint and rectangle fill on a stale scatter canvas

[Editor reproduction](sessions/2026-12-30-scatter.md). Local additions
can clear the bake warning while old props remain buried. Recommend
declining Paint and Rect on a nonempty stale canvas with a prompt to
Re-snap first. This costs an extra step after ground changes. It keeps
the existing single ground hash and avoids silently moving or dropping
props. Check at stroke or fill start, leave erase available, preserve
history on refusal and verify new and re-snapped canvases still accept
both tools. No automatic Re-snap or new stored values.

## Auto-splat with unsaved brush edits

[Editor evidence](sessions/2026-12-30-terrain-paint.md). Painting a new
second layer then using Auto-splat before saving can leave two full
weights at one pixel. Recommend declining Auto-splat on a terrain with
pending brush edits and prompting the author to save first. This adds
a save step for that sequence and avoids silently committing edits or
discarding data needed for undo. Requires a per-terrain pending check.
Verify refusal leaves all pixels and history intact, save then retry
zeros the upper layer and undo restores both maps. Keep clean terrain
and other scenes unaffected. An integrated generator undo snapshot
would require coordinating all working images and previews.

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
