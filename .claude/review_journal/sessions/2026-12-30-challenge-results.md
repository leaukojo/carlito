# Challenge results across respawn and reload

Baseline 43407a0. Partial reads of shell, runner and attempt (11, 12, 19).
Both findings affect what a player sees. Await approval. No runtime edits.
Used a temporary three-case suite with
`bash tools/review_tests.sh tests/test_review_time_trace.gd` (removed).
Two runs passed all fixture and control assertions, exit 0. The following
observations are defects, outside those assertions.

## A running attempt behind a finished panel

Use the [Start up shell fixture](2026-12-29-start-up.md) with memory-only
progress. Put the car in Finish on tick three. Send a pressed and released
respawn InputEventAction through Viewport.push_input. On the next runner
tick the same PASSED panel was visible, touch challenge mode still off,
but the simulated envelope changed from passed at 0.05 to running at
0.02. Placing the car in Finish again replaced the panel and recorded
a faster best at 2/60 s, with no RETRY press. These times isolate state
transitions, not realistic driving times.

For failure, duplicate car_start_up in memory with par_s = 1.0.
After 61 ticks the envelope read failed at 1.02. Boot._on_pause_respawn
and one tick left FAILED visible over running at 0.02. Sixty more ticks
replaced it with another failure. No browser messaging or live peer.

ChallengeRunner.tick correctly restarts on any respawn (docs/systems.md
and test_a_ring_lap_fails_again_after_a_retry). Boot._on_result_retry
clears the panel and restores touch mode, but ordinary respawn bypasses
that handler. Preserve the restart rule. In Boot, close the stale panel
and restore touch challenge mode when the current attempt resumes after
respawn. Guard against missing courses and ended attempts. Test pass
and fail, ordinary and automatic respawn, RETRY's fresh body, CHALLENGES
exit and no duplicate recording. Stop if a runner or bridge contract
change is required.

## A tie announced as NEW BEST after reload

Read ChallengeProgress and its tests, ChallengeAttempt.step,
ChallengeRunner.tick, Boot._on_challenge_finished and ChallengeResult.
The store already rejects non-positive and non-finite times. Its existing
round-trip examples use exactly representable decimal times.

Create a one-goal ReachZoneGoal attempt with a unit box at the origin,
hold the frame at x = 20 until the final tick, then move to the origin.
Use 1/60 s per tick. Save the pass to a scratch ChallengeProgress file,
repeat before and after reopening, then try one tick slower and faster.
Tested 59, 60, 61, 120, 240, 300, 600, 601, 900, 1800, 3600 and 7200 ticks.
All in-memory ties and slower runs were rejected. All faster runs won.
Both probe runs reproduced false improvements at 59 and 7200 ticks
only after reopening. ConfigFile round-trip increased the stored value
by about 1.11e-16 and 1.42e-14 seconds respectively. The strict comparison
in record_pass therefore returned true, which drives the NEW BEST label.

Propose ignoring improvements of at most 1 ns against an existing best,
far below one physics tick. Keep original seconds, the existing file
format and first-pass handling. Avoid rounding to the display's tenths or
using a tolerance that grows with total duration. Test both examples and
adjacent ticks across reload. Stop if a one-tick improvement is lost.
