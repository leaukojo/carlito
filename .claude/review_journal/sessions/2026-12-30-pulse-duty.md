# Cruise pulse duty

Unit 16b partial. Started at 24481c3 on review/gear-only-arbitration.
9d693c5 corrects the developer tool's mean. Pinned Godot 4.7.1,
Linux headless, isolated project copy.

```sh
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan 90 pulse
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan 90 pulse=7 duty=0.15
```

## Window and endpoint

The pulse uses a requested duty latched per period. The prior
sum counted a new latch before checking whether the observation
ended the 30 s window. With one-second periods this included
period 30 starting at or beyond the deadline at all five speeds.
The extra duty can be nonzero. At 120 km/h it was 0.2576055.

Keep the existing arithmetic mean of requested duties, counting a
partial final period once. This is distinct from the proportion
of ticks the pedal was down. The first pulse command is issued
on the first tick after settling. For example at 50 km/h the
first request was 1 at 0.01667 s with latched duty 0.24218.
Published throttle still read 0.05285 and first read 1 at
0.05 s. No change to input timing, PI update, period boundaries
or terminal drive command. Only latches before the deadline
contribute to the sum and count.

## Checks

Temporarily logged target, elapsed time, requested pedal,
latched duty, speed, published throttle and gear at _drive_probe
during pulses and the count and mean at _report_pulse. All 9003
command rows matched before and after. Independently averaged
the first duty in each second from 0 through 29. Results agreed
within 1e-10 for each target. The speed bands and shift counts
matched. At 60 Hz accumulated time took either 1800 or 1801
observations to reach the deadline. Both yielded 30 duties.

| Target km/h | Before | After |
| --- | ---: | ---: |
| 50 | 0.140605 | 0.145292 |
| 60 | 0.178695 | 0.184652 |
| 90 | 0.253006 | 0.261440 |
| 100 | 0.289047 | 0.294659 |
| 120 | 0.363646 | 0.367181 |

Both uninstrumented commands exited 0. All five PI pulse lines
matched the instrumented run exactly. With seven-second periods
and fixed duty every target reported 0.15. Regression cases
cover the two-second tail of that fifth period, within-period
PI changes and a boundary at or one tick beyond the deadline.

`bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_measure_settle.gd tests/test_tool_scripts.gd`
passed 30 cases with zero skips or orphans. Focused tests only,
no guide generation, manual driving or hardware. Seven pending
decisions unchanged. Next check wind windows and unsuccessful
settles in the cruise tool.
