# Unit 5, immediate towing load release

Approved correction to the [manual drop trace](2026-12-29-towing-drop.md)
from 3cbb19e. Restoring the regression at b7cffb1 with
`bash tools/review_tests.sh tests/test_tow_host.gd` reproduces three first-tick
failures (exit 100). At 8 m/s and 30% pedal the semi still sees 22000 kg and
2319.35 N·m on its front wheel, the tractor 17000 kg.

8922248 clears the cached trailer mass and brake and roll load overrides on
a completed drop. WheelDrive then uses live chassis mass. Successful swaps
and teardown keep the mechanical detach path without clearing these loads.
Coupled sampling stays in the family ticks. No contract change.

The first two ticks after cycling to bare match the bare controls at 8000 kg
for the semi and 7000 kg for the tractor. The semi front wheel matches
1185.24 N·m within 0.01 N·m of its bare control. The tractor rear command
matches its bare control even when coupled. Replacing each trailer with a
fresh identical one preserves the coupled load and command on the next tick.
This measures commanded torque in synchronous headless ticks, not stopping
distance or physical hardware.

`bash tools/review_tests.sh tests/test_tow_host.gd tests/test_trailer.gd tests/test_drawbar_trailer.gd`
passes 177/177 including lifecycle and teardown (exit 0). Existing debugger,
invalid-scene fixture and shutdown diagnostics remain in this run, including
178 ObjectDB instances and 119 resources at exit.
Full `bash tools/review_tests.sh` passes 2618/2618 (exit 0).
