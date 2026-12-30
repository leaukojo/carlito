# Proposals

Keep unresolved decisions here. Queue approved work in [the summary](summary.md) until
implemented. Record resolutions with evidence in the relevant session.

## Incomplete flat stop series

[Measured timeouts](sessions/2026-12-30-tractor-modes.md). At the
120 s limit a semi still doing 35 km/h contributed a 1938.1 m
“stop” and accelerated into the next trial. End the series when it
misses its speed target, report the timeout and retain only earlier
completed stops. Do not replace dependent doc tables with incomplete
measurements. This skips subsequent trials after a timeout. Preserve
valid partial-speed tests, exit rules and physical controls.

## Cold references for short descents

[Boundary runs](sessions/2026-12-30-grade-reports.md). A healthy
cold comparison at 60 km/h was dropped just before its fixed 30 s
hold ended because the hot run requested 160 m. Give the cold hold
its own time budget and ramp allowance. Retain genuine stall and
off-ramp detection. This adds a cold stop and comparison where
previously absent and can increase ramp size for custom runs.

## Expected front brake heat on coupled rigs

[Work split](sessions/2026-12-30-grade-reports.md). The existing
check attributes half of the entire semi rig's brake energy to its
front axle even though the trailer dissipates a large fraction.
For coupled runs, show a clearly identified estimate based on the
powered unit's residual after subtracting measured trailer brake
work. Keep the independent whole-rig energy check. This changes the
meaning of a diagnostic and introduces dependence on the trailer
measurement. A nominal torque split alone misses full-pedal behavior.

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
