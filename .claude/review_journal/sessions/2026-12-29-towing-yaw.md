# Unit 5, coupling profile and articulation stops

At fdfdeb2 tests inspect configured joint angles, static clearance, small
swings and ideal frame transforms. An incorrect joint frame on a banked
chassis could pass those checks. No shipped fault reproduced.

b6d6e96 exercises set_attachment on both real rigs. Freeze and tilt the
unit, remove gravity from the trailer, disable the unit's physics callback
and let Jolt solve the joint without ground contact or plate damping.
Start 3° inside either limit at 0.5 rad/s around the pin with matching COM
velocity. Keep the four rigs apart. In a first probe overlapping rigs moved
the coupling point by 26 cm and invalidated the second semi run.

Over 20 ticks at 60 Hz both signs peaked at 75.24° on the fifth wheel and
57.27° on the drawbar, versus 75° and 57°. ChassisReading.of reports the
profile stop and the signed final angle within 1° of the expected stop.
This measures isolated joint action and display data. Road loads, combined
pitch and roll stops, and rendered UI are outside the check.

Godot 4.7.1 via bash tools/review_tests.sh tests/test_trailer.gd
tests/test_drawbar_trailer.gd tests/test_tow_host.gd tests/test_chassis_reading.gd
passed 187/187, exit 0. Existing debugger, invalid-scene and shutdown diagnostics
(178 ObjectDB instances and 119 resources). No runtime edits. Resume Unit 5
with TowedBody collision probes and fit checks against real obstacles.
