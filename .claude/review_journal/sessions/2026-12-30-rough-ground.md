# Rough-ground selection and reports

Unit 16f partial at 5e16947, review/gear-only-arbitration. Linux
headless, pinned Godot 4.7.1. No guide presets, game changes or
changes to pending proposals.

```sh
node tools/godot_run.mjs --timeout=90 -- --headless --fixed-fps 60 --path . res://tools/measure_rough.tscn -- <arguments>
```

## Patch names and crossing order

4933e07 fixes the console summary. It used all seven column names
for any filter and merged consecutive rows with the same label.
The summary now follows the selected patch order per lane and
configuration. The following runs matched before and after up to
the summary, including detailed wheel output.

- `suv lane=mud patch=bumps_20 verbose` used to place 15.6 s under
  flat. Now it appears under bumps_20. Removing the lane filter
  gives asphalt 12.8 s and mud 15.6 s. Removing the patch filter
  instead produced the complete seven-column mud row. The mud
  crossing averaged 1.65 m/s in all three runs. Time short of
  target was 60% in isolation and 59% in both sweeps. The source
  of that small difference was not isolated.
- `suv,suv lane=asphalt patch=ditch_20` repeated the same 2.9 s
  crossing. The two values used to appear under flat and bumps_5.
  They now occupy two rows under ditch_20.
- `suv lane=mud patch=bumps_200` still exits 1 before a trial.

The last wheel anchor clearing the end plane takes precedence on
the same tick over lane offset, stalled progress and timeout. In an
isolated copy with the SUV on asphalt ditch_20, separately forcing
offset to LANE_WIDTH or time to TRIAL_S + delta solely on the first
cleared tick still gave CROSSED. The probe checks body centre offset,
not individual wheels against lane edges. This only establishes the
tie order. No natural simultaneous event observed. Preserved it.
The scratch mutations were removed.

## Requested and measured vehicles

ac6f67b preflights the complete list against the level's own family
allowlist and checks the resulting variant before configuring a run.
With `lane=asphalt patch=ditch_20`, both `boat-speed-a` and
`suv,boat-speed-a` used to exit 0 with a 2.9 s crossing attributed
to a rejected selection. Level retained the 1050 kg default car
or the 1500 kg SUV. No boat was driven. Both commands now exit 1
before any trial. The valid `suv,sedan` control matched line for
line apart from runner time.

## First-zone clock

be0af79 reports the first zone with the actual time limit. All four
`course=tractor_auto_steer` configurations reached W1 in 2.0–2.1 s
and used to print “par 0: missed”. ChallengeDef defines zero as
untimed. `course=car_manual_gearbox` used to display 12 s for an
11.5 s limit. The report now uses the ChallengeAttempt tolerance
at the boundary. Both replays exited 0 and matched apart from clock
labels, the first-zone header and runner time. This straight drive
does not test the whole challenge or enforce its input constraints.

## Checks and follow-up

`bash tools/review_tests.sh tests/test_rough_ground_layout.gd tests/test_tool_scripts.gd`
passed 10, 11 and finally 12 cases. No full suite for these isolated
tool changes. No manual driving or hardware. The generated rough
matrix has a separate fixed-column formatter. Do not infer from
the console fix that filtered doc presets are safe. That path was
not run. Resume at kerb contact and step completion in 16d.
