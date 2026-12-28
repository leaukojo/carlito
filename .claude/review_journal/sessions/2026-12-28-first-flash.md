# Unit 12, first flash timing

At 402a612 a first rise 64 ticks after entry returned RUNNING even though
the 1 Hz limit plus 50 ms allows 63 ticks. The edge cleared the timer
before the timeout ran. Tick 63 correctly returned RUNNING.

1535c5e checks the timeout before clearing the timer. Later rises still
use the measured period and retain the frequency diagnostic. The shipped
hazards challenge uses LampFlashHoldGoal, which is unchanged. All 127
challenge tests passed. Docs, GDScript text and orphan checks passed.

Godot 4.7.1 passed all 2589 tests in 109 suites with zero orphans.
The recurring 16-object shutdown warning remains. A fresh pass could
identify the instances with --verbose and compare with a minimal runner
before attributing them to simulator code.
