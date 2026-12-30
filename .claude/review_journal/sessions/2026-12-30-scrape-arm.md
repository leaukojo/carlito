# Scrape contact frames and refuse-arm completion

Started at 9301c7b on review/gear-only-arbitration. Units 16d and
16c partial. Linux headless with pinned Godot 4.7.1. Simulation only.

```sh
node tools/godot_run.mjs --timeout=120 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan,tractor-kenney,semi 5 scrape steer=60 trace
node tools/godot_run.mjs --timeout=120 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan,tractor-kenney,semi 5 scrape steer=60 trace onebody
```

## Wheel and wall

6166f09 aligns the probe's mount, axle and position with the solve
that supplied each wheel normal. The parent samples before its
child's tick, as in the [kerb check](2026-12-30-kerb-side.md).
The first trailer pose is the coupling pose off the previous
tractor transform. Subsequent samples use the trailer's own
previous transform. The report now names its full-bump assumption.

In an isolated copy, saved frame, ray origin, mount basis and
solved hub in RayWheel.tick at the contact calculation. In the
probe compared full-bump reach against the recorded origin plus
cylinder support minus wall x, then substituted the actual hub
to quantify the separate roll approximation. Compared the normal
projections along mount up and the steered axle and checked
RayWheel.carries at both poses. Each wall gave 2396 contact samples
per powered body plus 3528 trailer samples. Every one was one
frame old.

| Body | Largest frame error in reach | Largest full-bump vs hub difference |
| --- | ---: | ---: |
| Sedan | 11.12 mm | 11.38 mm |
| Kenney tractor | 7.33 mm | 4.53 mm |
| Semi | 7.70 mm | 2.12 mm |
| Trailer | 7.34 mm | 0.99 mm |

The largest absolute axle projection error was 0.004911. No
carry verdict flipped. After correction the frame errors in
reach and both projections were zero at logged precision. Full
bump remains the intended envelope. It cannot be read as actual
tyre penetration. All 3600 speed and tilt trace samples across
the two commands, final motion summaries and contact counters
matched the baseline. No changes to the wheel model or wall.

## Refuse arm

```sh
node tools/godot_run.mjs --timeout=45 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- garbage-truck,firetruck 5 arm
```

a36ef00 resolves the [deadline question](2026-12-30-report-writes.md).
In an isolated copy set ARM_TIMEOUT_S to 3.01. On the first tick
at the limit the measured position was 100% lifting and 0% lowering.
Both were labelled TIMEOUT at 3.02 s. The stage now checks the
observed endpoint before declaring timeout. Only those two suffixes
changed. A 1 s cap still timed out both strokes. With the shipped
15 s limit both strokes still took 3.02 s, mean and minimum 1300 rpm,
and firetruck was skipped. All other output matched after excluding
reference rebuild and runner times. The criterion remains rounded
body_pos, not an unrounded mechanical position.

## Checks

`bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_measure_ground.gd tests/test_tool_scripts.gd`
passed 22 cases without errors, failures, skips or orphans. Focused
tests only for developer tools. No manual driving, doc presets or
changes to the seven pending decisions. Resume 16a at the distinction
between missing reference data and a measured speed never reached.
