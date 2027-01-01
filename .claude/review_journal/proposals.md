# Proposals

Keep unresolved decisions here. Queue approved work in [the summary](summary.md) until
implemented. Record resolutions with evidence in the relevant session.

## Honor explicit train neutral under bridge acceleration

[Railway shell reproduction](sessions/2027-01-01-rail-reset.md).
Recommend distinguishing an explicit zero from missing gear for
bridge-driven trains in InputRouter before automatic selection.
Expect zero motor current and N with explicit zero. Keep absent gear
driving forward under accelerator, D/R direction, local fallback, road
behavior and existing wire format. Test through Boot with both selector
preferences. Stop if the sender fills unsourced gear with zero or if
a paired change is needed. Await approval before changing behavior.

## Keep authored Railway starts on replay

[Before and after the PowerShell chain](sessions/2026-12-31-legend-and-replay.md#railway-marker-drift).
Level 5 regeneration moves and turns both the road and plane starts.
Recommend encoding the checked-in transforms in the level generator
and verifying them with Level.pick_spawn in a disposable copy. This
changes future replay output and requires reconsidering fixed positions
if the terrain changes. Preserve the current level, water start, rail
placement, terrain and existing bake records. Stop if a marker is unsafe
or a change beyond those two transforms is needed. Await approval.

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
