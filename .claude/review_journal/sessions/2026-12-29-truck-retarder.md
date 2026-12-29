# Unit 6, retarder torque during ABS

At 898c4cf WheelDrive totals the retarder command after speed fade and
the slip cap, before RayWheel settles the combined brake. ABS can still
release some of it. The contract calls for actual torque. The lining
heat calculation already assigns friction its commanded fraction of
the reacted torque. eca099a reads the complementary fraction after
the differentials settle. No change to braking, heat, pedal mapping,
trailer demand, the lifted-wheel compromise or the contract.

Use the coupled semi on flat ground in test_tow_host, synthetic display
input and a prescribed 20 m/s. Reset wheel speeds to rolling before each
tick, hold full retarder and press then release the foot brake. The test
derives the retarder share independently from total commanded torque and
cold rear hardware. Baseline measurements at 60 Hz, torque in axle Nm:

| Pedal | Reported Nm | Reacted retarder Nm | Reported % | Correct % | Trailer demand % |
| --- | ---: | ---: | ---: | ---: | ---: |
| Released | 4241.25 | 2532.60 | 100 | 60 | 0 |
| Full | 2001.50 | 898.86 | 47 | 21 | 100 |
| Released | 4241.25 | 4241.25 | 100 | 100 | 0 |

Both driven wheels limit braking on the first two ticks. The figures
describe this sequence, not a steady stop. The regression fails four
assertions at baseline (exit 100) and checks the same-tick bridge
dictionary and torque after correction.

Godot 4.7.1 via `bash tools/review_tests.sh` with tests/test_tow_host.gd,
tests/test_truck.gd, tests/test_brake_fade_wiring.gd,
tests/test_respawn_reset.gd and tests/test_contract.gd passes 220/220
(exit 0). Existing focused shutdown diagnostics include 178 ObjectDB
instances and 119 resources.

Full run via `bash tools/review_tests.sh` passes 2606/2606 in 110 suites
(exit 0, no skipped, flaky or orphaned cases). Local headless simulation
only. No external bus, dashboard rendering or free-running road stop.
Resume Unit 6 with the garbage truck PTO governor, pump load and body
interlock together through the vehicle tick.
