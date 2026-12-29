# Unit 6, hopper mass, axle readings and trailer bus

At 2476e9a feeding rounded hopper_load back into hopper_mass_kg still
passed all 70 truck and respawn tests. With e13b360 the mutation gives
8650 kg instead of 8625 after one bin and fails the four corner masses
too (exit 100). The 13% display represents 12.5% of 5000 kg.

Use the level floor in test_respawn_reset, garbage truck at rest ride
height in manual neutral, ignition, handbrake and PTO on. After 200
physics ticks, run eight separate Dump (270 ticks) and Lower (200 ticks)
cycles, then Idle, respawn and settle 200 ticks. Godot 4.7.1 at 60 Hz.
Rear readings in kg rounded to nearest kg from the exploratory run:

| Bins | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | Reset |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Mass | 8000 | 8625 | 9250 | 9875 | 10500 | 11125 | 11750 | 12375 | 13000 | 8000 |
| Rear | 4287 | 4623 | 4958 | 5294 | 5630 | 5966 | 6301 | 6637 | 6973 | 4287 |

Total spring support stayed within 0.25 kg of mass. The permanent test
uses one fractional bin, compares axle_load to the rear springs, checks
the immediate zero on respawn and verifies the settled empty load again.

At e13b360 bypassing trailer_bus_equipped in SemiTractor still passed
60/60 truck cases. 3d75ed1 ticks the actual conventional with a fresh
flatbed. It draws air without the pedal and applies its chambers on a
pedal step while all six trailer signals stay zero and the keys remain
present. Bypassing the gate now fails on connected, 100% demand and 5%
applied (exit 100). Both temporary source mutations restored after each run.

`bash tools/review_tests.sh tests/test_respawn_reset.gd tests/test_truck.gd tests/test_esc_laden_table.gd tests/test_body_inertia.gd tests/test_trailer.gd`
passed 167/167 (exit 0). Existing focused shutdown diagnostics include
178 ObjectDB instances and 119 resources. No runtime edits, full suite,
physical bus, road braking or manual drive. No new simulator fault.
Held Dump and tipper command decisions stay open. Further static truck
checks offer little. Unit 6 remains a partial review. Next candidate
is Unit 7 tractor implement draft and PTO load through the vehicle tick.
