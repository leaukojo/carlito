# Proposals

Keep unresolved decisions here. Queue approved work in [the summary](summary.md) until
implemented. Record resolutions with evidence in the relevant session.

## Control and towing decisions pending the focused checks

[Three headless comparisons](sessions/2026-12-29-review-remainder.md).
No behavior change approved.

- Should a challenge's forced Park clear brake override like explicit Park?
  Running the same latch update is small, but would allow throttle at rest
  after a dropout with both pedals still pressed. With D held, the current cut needs
  a pedal release to restore throttle.
- On a completed drop, clear the tipper speed cap alongside the wheel loads
  if the garage trace confirms the stale limit. This advances available
  power by one tick. Check both gearboxes and leave replacements alone.
- If the shell can replay HAND, discard pending touch taps on lock. This
  could also discard a last valid tap. Preserve held-control release and
  the rule that locked ticks do not poll local sources.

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
