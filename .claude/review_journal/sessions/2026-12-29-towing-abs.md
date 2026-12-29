# Unit 5, trailer ABS reporting

At c0dcd98 the local aggregation test supplied ABS flags and the truck
tests checked clearing. A missing or late positive trailer_abs publication
could pass both. No runtime defect reproduced.

a10f0a0 uses _standing_rig(SEMI) on flat ground and calls _physics_process
with synthetic display input. Both bodies travel at a prescribed 20 m/s.
At 10% pedal with cab ABS disabled, halve the last trailer wheel's speed for
one tick. Only that wheel releases its brake and the semi reports trailer_abs
on the same tick. Restore rolling speed and the flag clears. Repeat the slip
under parking hold and the brake acts without ABS. At 50% pedal, rising
chamber pressure also activates both rear wheels on recovery, hence 10%.

Godot 4.7.1 via bash tools/review_tests.sh tests/test_tow_host.gd
tests/test_trailer.gd passed 137/137 with no test orphans. Existing debugger,
invalid-scene and shutdown diagnostics (178 ObjectDB instances, 119 resources).
Checks telemetry in memory. No external bus or free-running road stop tested.
Resume Unit 5 with the remaining coupling profile and articulation checks.
