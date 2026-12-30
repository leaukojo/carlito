# Measurement report writes and tractor pass boundaries

Review branch, starting at 903a8fb. Developer tools only. Units 16a,
16c, 16d and 16f remain partial. No guide changes or doc presets.

## Report loss

Replayed the pinned 4.7.1 tool scenes with an isolated project copy
including the import cache. No existing checkout reports used as fixtures.

```sh
node tools/godot_run.mjs -- --headless --fixed-fps 60 --path "$scratch" res://tools/measure_vehicles.tscn -- sedan 5 rest
node tools/godot_run.mjs -- --headless --fixed-fps 60 --path "$scratch" res://tools/measure_semi_launch.tscn -- semi steady
```

- Prepopulate reports/specs_sweep with five-byte sentinel files for
  each of the next 60 timestamps, both plain and with -2. Baseline
  replaced the plain file. e20fab3 kept both, wrote -3 and produced
  the identical Markdown body after the timestamp heading. The normal
  filename still wins when free. No tracked timestamp parsers found.
  This relies on the runner's one-process-per-checkout lock. Two raw
  Godot processes racing for the same file are outside that guarantee.
- Use a regular file as specs_sweep. Baseline called store_string on
  null and exited 0. Now the exact report path and open error appear
  on stderr without a script error. Both tools keep their documented
  exit rules for measurement gates. A zero exit alone cannot certify
  that a report was saved.
- Checked the other caller of the former directory helper. The steady
  semi CSV matched all 647693 bytes. A directory at semi_launch/semi.csv
  produced the diagnostic without claiming CSV success. This tool still
  intentionally replaces its named output. The writer checks creation
  of the importer guard, open, storage and byte length after close.
  It detects short writes but cannot recover the previous CSV.
- Repeated semi steady under a scratch-only 256 KiB file limit. A
  standalone script lacked the project's autoloads, so used the real
  scene. With the default signal action the OS interrupted the write
  (wrapper exit 1). Ignoring SIGXFSZ in the Godot child immediately
  before exec let the writer handle the short write. It reported
  incomplete output at 262144 bytes with no success line, gate exit 0.

## Tractor stages

Using the same vehicles command with `tractor-kenney 60` and these flags:

- `plough governor gear=16 trailer=plough strict` drove the governor
  below the floor. The final three seconds averaged 293 rpm against
  504.7. One governor failure, no tracking claim, exit 1. This closes
  the real failure check from [selection](2026-12-30-measure-selection.md).
- `plough governor course strict` ran the six course stages, no droop
  gate, exit 0. Course wins dispatch but governor still adds the 540
  PTO preset and hand throttle. The 3, 5 and 7 km/h targets all took
  27.2 s. Compare 75.4 s at 3 km/h without governor. Recommend rejecting
  this combination explicitly. Leave independent runs and course with
  plain PTO alone.
- `hitch trailer=farm_tipper` printed only bare (2656/4344 kg) and
  exited 0. The host recognizes the trailer but HitchPass excludes
  drawbar bodies and always takes the bare reading. With
  `hitch trailer=mower` the three readings followed bare, front loads
  2327, 2101 and 2327 kg. Recommend rejecting invalid carried selections
  while preserving bare aliases and default all. No exit changes made.

Course resets the controller, shifts, gear and extrema per run, times
from after setup and reports timeout separately. Arm resets stage sums
but can label reaching an endpoint on the deadline as timeout. Normal
draft STOP resets its only timer while speed exceeds 0.05 m/s. No
independent deadline there. Neither boundary reproduced in shipped
runs. Resume with a bounded stop test before proposing timing changes.

## Verification

`bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_tool_scripts.gd`
passed 8 cases including Unicode content, collision retention, guard
creation and open failure. `bash tools/review_tests.sh` passed 2644 cases
in 111 suites with no failures, skips or orphans. Linux headless only.
