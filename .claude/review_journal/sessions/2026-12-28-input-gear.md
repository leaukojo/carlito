# Unit 8, gear-only bridge input

Scope is the queued arbitration question on dev at 6dc3491. The rest of unit 8 remains unread.
The guide asked whether "gear alone also transfers control". BridgeSource.drive_sourced
checks the raw keys before defaults. InputRouter._physics_process sends a fresh gear-only
packet through blend_local_driving, which replaces the bridge gear and steer with local values.
The existing quiet and live doubles hard-code drive_sourced, so they miss a classification error.

29f5a57 adds the regression and resolves the question in the controls guide and systems notes.
No runtime or contract changes. With MANUAL selected and pad steer held at 0.5, the test saw

- Fresh R alone kept steer 0.5, automatic selection and neutral at rest.
- Adding 50% accelerator gave the bridge control, steer 0, R and throttle −0.5.
- Marking the same payload inactive restored steer 0.5, manual neutral and zero throttle.

This exercises the autoload freshness flag through the router, without testing the browser clock.
In a disposable copy, counting gear as a driving key failed the new test. Restoring the original
predicate passed all 105 arbitration cases on Godot 4.7.1. Documentation, GDScript text,
guide signals and orphan checks passed.

The first full run lacked baked scenes. After building the seven levels in a disposable
copy and copying only ignored scenes back, CI's headless gdUnit4 command passed all
2,577 cases across 109 suites. Godot warned of 16 leaked ObjectDB instances at shutdown.
The clean pre-bake check passed. Generated scenes for island levels 1, 3 and 4 differed
from the tracked hashes on this base. No generated files or manifests committed.
