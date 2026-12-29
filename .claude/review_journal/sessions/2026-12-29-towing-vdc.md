# Unit 5, trailer VDC publication only

At 173c3fc the box replay checked local intervention and the truck tests
seeded trailer_vdc to check clearing. Neither required a positive report
from the coupled semi. Publishing before tick_towing would lag both edges
by a tick while satisfying those checks.

9e1bae4 exercises SemiTractor._tick_extras through TowHost and the real box
trailer. At 25 m/s, one tick of 3 m/s² lateral acceleration then constant
velocity gives false, true, false on the truck's trailer_vdc with the cab ESC
switch off. The data pair stays connected. Common service demand and applied
level remain zero on intervention, distinct from the trailer's own side
braking (contract trailer_brake_applied). This checks the telemetry object
with prescribed velocities, without a road run or external bus.

Godot 4.7.1 via bash tools/review_tests.sh tests/test_tow_host.gd
tests/test_trailer.gd tests/test_brake_fade_wiring.gd passed 148/148,
zero test orphans, exit 0. Existing debugger and invalid-scene diagnostics,
178 ObjectDB instances and 119 resources at shutdown, plus allocator warnings.
No runtime defect reproduced or runtime changes. Resume with coupling changes
and the first wheel tick after a drop or fit refusal. Check whether cached
towed mass or brake load still represents the departing trailer before
proposing a change to update order.
