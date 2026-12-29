# Unit 8, auto hold across a rolling handoff

Baseline 2d4cfb6. The existing local-path test disables hold capability before
bridge takeover, clearing the latch. It cannot catch a stale latch on return.
The input pipeline in `docs/systems.md` specifies that local auto hold is off
with any live bridge, including fallback.

e3f4669 starts a synthetic D1 body stopped with auto hold engaged, then sets
speed to 2 m/s. The local brake stays held while rolling. One tick with either
a driving bridge at rest on both pedals or a quiet bridge releases the brake.
On the first disconnected tick D1 remains selected, brake is zero, the STOP
lamp is dark and the hold indicator is off.

Run `bash tools/review_tests.sh tests/test_input_arbitration.gd tests/test_key_shaper.gd`.
Temporarily omitting the latch clear in `_reset_key_shaping` passes all 128
prior cases. With the new test the same omission gives brake 1 instead of 0,
lamp and hold both true on handback (exit 100). Restoring the router passes
129/129 (exit 0). Synthetic router ticks only. No runtime changes or full run.

Resume Unit 8 at the pad layer. Check whether releasing a modifier with a
button held creates a second action edge. Full unit review remains open.
