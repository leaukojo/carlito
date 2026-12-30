# Launch dwell, handover and cuts

Units 16a and 16b partial. Started at d24323e on
review/gear-only-arbitration. 8472a19 corrects tool timing.
Linux headless, pinned Godot 4.7.1 in an isolated project copy.

```sh
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan-sports,sedan,pickup,semi,tractor-cvt 9 trace trace_s=12
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- race,race-future 5 trace trace_s=12
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan 90 cruise kickdown pulse
```

## Counting the observed state

The trace starts at tick 1. On race-future the first shift is
tick 119. D1 therefore owns 118 ticks (1.97 s), as the launch
breakdown already showed. Dwell started at zero and charged
tick 119 to D1 as well (1.98 s). Now take the difference between
first tick indices. The race D2 dwell still fails at 0.87 s.

Sedan-sports changed to D2 at 2.017 s and first showed lock at
2.250 s. Fourteen S rows mean 0.23 s. The previous count included
the L row too (0.25 s). Race D2 to D3 was locked immediately
but reported 0.02 s. Count S rows only, ending on lock or the
converter taking over. Keep the closing solve in peak coupling
torque since it carries the handover. An unfinished D3 to D4
at the sports sedan's 100 km/h gate still reads slip open.

The shared hunting gate subtracted accumulated timestamps.
At 60 Hz ticks 115 and 175 differ by 0.9999999999999964 s.
Allow 1 ns for roundoff at the one-second floor. A synthetic
59-tick reversal still fails. This boundary is a regression
fixture, not a claim of hunting on a shipped vehicle.

## Controls

All 3302 per-tick lines across seven vehicles matched before
and after, as did both Markdown reports excluding timestamps.
Grouped the rows up to each gate by gear and counted consecutive
S samples from each shift. All 12 finished handovers and the
one open handover agreed with the revised summaries. CVT range
changes remain outside these gates. Pickup ended at 97.5 km/h
without a 100 km/h mark. For each reached launch mark compared
gear and cut totals to trace rows through that observation.
The semi had three cuts of 24 ticks and each race variant three
of nine across the full traces. Race captured only its first
two by 100 km/h (0.30 s). No cut rules changed. CUT records
the command before fuel floors and rev matching. Race at
1.933 s shows delivered fuel 0.10 during a cut.

These are state counts through the crossing sample. They do
not establish a force integral over the preceding interval
(see [coast accounting](2026-12-30-coast-forces.md)).

All three commands exited 0. The shared gate ran through five
sedan cruise, kickdown and pulse sequences. The 90 km/h pulse
reported 18 shifts and a shortest opposite pair of 1.53 s.
`bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_measure_settle.gd tests/test_tool_scripts.gd`
passed 28 cases with zero skips or orphans. The runner emitted
the usual localhost port 0 debugger diagnostics. Focused tests
only. No manual driving, hardware or guide regeneration. Seven
pending decisions unchanged.

Next check 16b pulse duty. _tick_cruise latches a period before
checking the 30 s endpoint. Compare periods included in the mean
with those actually commanded, including a partial last period
and duty= controls. Keep drive inputs unchanged during diagnosis.
