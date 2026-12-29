# Proposals

Keep unresolved decisions here. Queue approved work in [the summary](summary.md) until
implemented. Record resolutions with evidence in the relevant session.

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

## Respond immediately when reversing camera pitch at a limit

Clamp the stored orbit pitch against the current view's authored elevation
before accumulating input and again afterward. Keep the existing 3–85°
limits, yaw, smoothing and recenter behavior. [Headless replay](sessions/2026-12-29-camera-4e2.md)
found 52 ignored reverse inputs in TOP and 43 in CHASE at 60 Hz.

Cost is a shared elevation calculation and a regression for both limits in
CHASE, ISO and TOP. Check zoom and target changes because either can change
the base angle. This changes how quickly a player can reverse a long drag.
