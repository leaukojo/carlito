# Unit 7, hydraulic remote across attachment changes

At b9574d1 all 149 focused cases passed with a temporary fault passing
input.scv_flow directly to the drawbar instead of the engine-gated spool.
With the same fault, the new test in 248b207 failed twice. At KEY_ON with
the handbrake set, the trailer received 0.6 flow and the bed advanced
0.003333 of its stroke in one tick instead of both staying zero. Both
temporary edits were restored immediately after testing.

The unchanged tractor runtime passes. Hold 60% SCV from spreader to
farm tipper and back. With ignition running and PTO off the trailer
receives 0.6 and starts lifting. The local bridge dictionary reports
connected and class 5, then disconnected and 0 for the unaddressed
trailer, then connected and 5 with flow back at the spreader.

Godot 4.7.1 via `bash tools/review_tests.sh tests/test_tractor.gd tests/test_drawbar_trailer.gd tests/test_tow_host.gd`
passed 150 cases with zero orphans and exit 0. Existing debugger,
invalid trailer fixture and resource cleanup diagnostics repeated.
Synthetic ticks only. No live bus or full rerun for this test-only change.
Resume at rear wheel speed and slip readings through front axle engagement.
