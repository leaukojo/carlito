# Measurement selection and tracking verdicts

Started at 752e7e6 on review/gear-only-arbitration. Units 16a, 16c and
16d, partial. The [missing plough readings](2026-12-30-restart-and-linkage.md)
proposal was approved. Developer measurements only. No doc presets,
live connections, physics edits or changes to gate thresholds.

## Plough selection

7a75a9e resolves eligible draft scenes once before starting the run.
The list comes from ImplementCatalog in cycle order, excluding detached,
drawbar and non-draft entries. Both tractors currently return this same
catalog from attachment_ids. Each gets its own copy of the selected
queue. Revisit that assumption if the machines get distinct catalogs.

The last trailer= value wins, case-insensitive as before. Omitting it
keeps all draft implements or the course's plough default. An explicit
empty value is invalid. At baseline it ran the entire draft list.
Mower and harow exited 0 without a governor reading. All three now
exit 1 before the strip starts and list plough and harrow, even without
strict. A valid selection on a non-tractor still skips that vehicle.

## Reproduction

Pinned Godot 4.7.1 with the workspace XDG paths. Compare each argument
list before and after via the existing tool scene.

```sh
node tools/godot_run.mjs -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- <arguments>
```

- `tractor-kenney 60 plough governor trailer=<name> strict` for harrow,
  mower and harow. Also `tractor-kenney 60 plough trailer=`.
- `tractor-cvt 60 plough governor trailer=plough`.
- `tractor-kenney 60 plough` and `tractor-kenney 60 plough course`.
- `sedan 20 plough`, `sedan 5 rest`, `sedan 45 track strict`,
  `tractor-kenney 5 track strict` and `sedan,tractor-kenney 5 track strict`.
  A sedan alone can reach the latch even with 1 second requested,
  since the host enforces a five-second minimum. The tractor gives
  a real skip.

## Tracking verdicts

cfdc199 removes the unconditional straight-tracking claim from parked,
draft and other runs without tracking rows. A skipped latch is not a
measurement. The CI job greps for the success prefix and the tracking
FAIL phrase. Both survive on completed gates, with explicit counts for
mixed runs. Governor droop now has its own failure count and diagnostic.
Strict still checks both. Synthetic verdicts cover known and unexpected
tracking failures. I did not force a real governor failure.

Nine valid before/after logs matched line for line after removing runner
and stock rebuild timings and the changed verdicts. This includes the
106-line default draft comparison and 44-line course comparison. In
one additional strict command, both tractors ran harrow in sequence
and passed at PTO speeds of 521 and 520 rpm. The CI command `all 45 track strict`
exited 0 with 19 measured passes and two skips below 60 km/h.

## Course cross-check

The scene's spawn at z=35 facing +z and 54 m row centred on z=69 give
7–61 m ahead. The generator's light bands map to 10–18 and 34–42 m
into the row. FieldStrip blends equal parts sand and field there.
The 3 km/h run gave 39% and 77% mean draft respectively on light
and full soil. Avoid interpreting boundary extrema as steady loads.
The script groups prior telemetry using the current soil position.

The 3 km/h run took 75.4 s under a header claiming a 60 s cap and
bare asphalt. The host's generic timer does not govern these stages.
f4196dd uses the active plough probe for field and tyre labels and
reports COURSE_TIMEOUT_S (120 s after setup) for the course.
No change to the strip, materials, timeouts or sampled quantities.
Course and strict harrow readings again matched after excluding the
strip header and timings. Checked console and saved sweep headings with
`tractor-kenney 5 plough course tyre=ag_lug` and `sedan 5 rest` stock,
with `tyre=summer` and with `tyre=summer surface=sand`. All exited 0.

## Verification and resume

- `bash tools/review_tests.sh` at cfdc199 passed 2641 cases in 111 suites.
- `bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_measure_settle.gd tests/test_measure_sine.gd tests/test_tool_scripts.gd`
  passed 18 cases before and 19 after the final reporting change.
- Next check the unchecked report file open and second-resolution
  timestamps in the host. Reproduce in scratch space before changing
  writes. Stop if success semantics or external report consumers need
  a coordinated change. The remaining tractor stage transitions and
  timeout handling still need review.
