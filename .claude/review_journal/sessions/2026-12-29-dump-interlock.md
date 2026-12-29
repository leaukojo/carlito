# Unit 6, one payload per Dump selection

Approved correction to the [PTO trace](2026-12-29-truck-pto.md) in 2476e9a.
Baseline b5eabdd with the new truck regression fails
`bash tools/review_tests.sh tests/test_truck.gd` (exit 100). After 480 parked
ticks, one tick off the park brake and 90 restored, the held command takes
hopper telemetry from 13 to 25 percent and mass from 8625 to 9250 kg.

aa4d560 keeps the completed-cycle latch across inhibition. Changing away
from Dump rearms it even under inhibition. The same vehicle ticks keep the
arm at 100 percent through the interruption, fill at 13 percent rounded and
mass at 8625 kg. A separate body check interrupts a half dwell. On resumption
71 ticks give no payload, tick 72 gives 12.5 percent. Selecting Lower while
inhibited leaves the arm up and allows another full dwell to reach 25 percent.

`bash tools/review_tests.sh tests/test_truck.gd tests/test_respawn_reset.gd`
passes 73/73 (exit 0), including ordinary lift, lowering, repeated cycles,
continuous hold and reset. Existing shutdown diagnostics report 178 ObjectDB
instances and 119 resources. Synthetic headless checks only.
Full `bash tools/review_tests.sh` passes 2617/2617 (exit 0).
