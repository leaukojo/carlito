# Acceleration samples, missing references and braking outcomes

Unit 16a partial, starting at ee02f47 on review/gear-only-arbitration.
89d9ac5 fixes reporting only. Linux, pinned Godot 4.7.1, isolated
project copy with the same imports and fixtures.

## Reproduce

```sh
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan-sports,sedan,pickup,tractor-cvt 5 coast
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan 12 coast gear=1
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan-sports 16 coast
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan-sports 5 brake
```

## What the peak describes

The held sedan reached 52.32316 km/h at 7.01667 s in first gear
at 6763.76 rpm. It finished at 9.03333 s at 52.31471 km/h and
6800 rpm. The console and sweep took rpm and gear from the end
of the run even though the speed was the peak. Both now use the
first sample at peak speed, also used by the top table. The force
balance and coast entry still use the end of acceleration.

The 5 s sports sedan reached D3 and the console claimed the
taller ratios never engage. The 16 s run reached D5. A peak in
a lower gear only establishes which gear the peak used. The
sweep also keeps the console's acceleration overrides, including
the deliberate hold in D1.

For the first three commands, temporarily printed variant, time,
speed in km/h, gear_byte and rpm immediately after distance
accumulation in _tick_accel. All 2706 trace lines were identical
before and after. Independently took the first crossing of each
of five speeds, summed absolute speed / 3.6 / 60 to 402.34 m
and selected the first maximum. All six runs matched the revised
reports including missed marks and the 14.42 s quarter at
158.6 km/h. Repeated uninstrumented and compared the three
Markdown files excluding timestamps. All matched.

## Reference limits

The tractor-cvt record is absent and pickup lacks top speed and
quarter mile. Those gaps now read “no figure”. For missing keys
within marks_s the catalog explicitly combines unsourced and
unrealistic speeds under “not reached”. Kept that convention
and added its meaning to the report. A measured miss remains
“not reached” even when the reference supplies a time.

The catalog currently has complete quarter-mile pairs wherever
supplied. Synthetic partial records showed that a time alone
produced a fictitious zero trap speed. Both table formatters
now use only supplied figures. Tested in memory without running
a doc preset. No source data or guide edits.

## Braking and checks

The fourth run entered each stop at 79 km/h. At 30% the report
showed 41.9 km/h remaining after 5.02 s and withheld mean g.
At 60% and 100% the stops took 3.20 and 2.23 s, reporting
0.70 and 1.00 g. The host checks rolling_kmh in _brake_decel.
The separate grade decisions remain open.

All four uninstrumented commands exited 0.
`bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_tool_scripts.gd`
passed 16 cases, zero errors, failures, skips or orphans. The
runner emitted the localhost port 0 debugger diagnostics. Focused
tests only. No hardware, manual driving or guide regeneration.
Seven proposals untouched. Next check the coast force accounting
against the solver, including unlocked operation and a towed body.
