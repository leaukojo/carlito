# Parking, converter creep and grade commands

Started at 7ffcc07 on review/gear-only-arbitration. Unit 16e partial.
Pinned Godot 4.7.1 in Linux headless mode. Simulated vehicles only.
No doc presets, guide, attachment rules, timings or physics changed.

```sh
node tools/godot_run.mjs --timeout=120 -- --headless --fixed-fps 60 --path . res://tools/measure_grade.tscn -- <arguments>
```

## Parking request and gear

81799ec separates reaching 0.3 m/s downhill from commanding P and
observing the resulting gear. The baseline printed “P in” on the
threshold tick even though _park_hold had just sent N. In a scratch
project, logging Bridge._inbound.gear and drivetrain.gear_byte at
_park_step showed the first P command one tick later. A sedan reached P
at 0.05 s. A race car without a pawl stayed in N (Drivetrain.process
maps its P request to N). On `race park=5.7 rolled` it slid 166.702 m
in 20 s. It never had a parking lock. WheelDrive also enforces an
engagement speed, so a P byte alone cannot certify wheel lock.

The header now gives the actual rolled window, the threshold log
names the event, the trace prints measured gear and both pawl result
lines distinguish the request and final gear. A non-converter is
reported as skipped, without claiming measured creep or printing a
release header when nothing runs.

Compared the following command outputs before and after excluding
runner timing and those intentional message changes. All 14 comparable
motion logs matched, including wheel traces. The no-converter case
produced only a skip and still exited 0. One concurrent scratch run
coincided with a Jolt job-capacity warning on the Kenney rolled test.
That log matched apart from the warning, and a solo replay was clean.

- `park=5.7 rolled` and `park=5.7 pawl` on sedan, race and tractor-kenney.
- Sedan with `park=0 rolled` and `park=5.7 hand rolled`. Neither
  reached the threshold. Combining hand and rolled is ambiguous.
- `sedan park=11.309932 hand`, `semi park=10.203974 hand`,
  `semi park=16.7 cross`.
- `sedan,tractor-kenney creep verbose` and `tractor-cvt creep`.
- `sedan rollback grade=10` with and without `pedal=0`.

## Rig motion and converter sampling

In a scratch copy logged positions at the end of the 1.5 s settle
and on each hold tick. Rotated displacement into ramp axes, positive
uphill. At regulation grade the sedan (1150 kg, 20%) moved +0.061 mm
along the ramp. The semi (8000 kg) and box (24000 kg) together matched
the 32000 kg used for 18%. Both stayed coupled. Their along readings
were +0.491 and +0.781 mm. Hill hold was disabled. The stock table
reports the powered body's displacement, not the trailer's.

To investigate the cross-slope movement noted in vehicle_measurements,
also log linear speed, tilt to ramp normal and all wheels' in_contact,
_spin_held and omega during the 60 s hold. Repeated on the semi at
5.7 and 16.7 degrees and the sedan at 16.7. All wheels stayed in
contact and held with zero spin in these runs.

| Body and angle | Along at 2 s, mm | Along at 60 s, mm | Largest planar change from 30 s position thereafter, mm |
|---|---:|---:|---:|
| Semi 16.7 | +15.32 | +13.09 | 0.250 |
| Box 16.7 | +45.55 | +36.60 | 0.235 |
| Semi 5.7 | +6.22 | +2.80 | 0.001 |
| Box 5.7 | +13.37 | +6.49 | 0.001 |
| Sedan 16.7 | −0.35 | −0.35 | 0.069 |

The semi at 16.7 degrees was still settling when the clock started.
The tractor unit's speed was 0.122 m/s then and about 0.0003 m/s
30 s later. Its tilt from ramp normal went from 2.79 to 1.45 degrees.
The movement is mostly early oscillation with net uphill displacement.
The body origin and centre of mass are distinct points. The tractor
unit's centre of mass ended 39.46 mm uphill. A locked wheel does not
exclude sideways slip. No claim of zero long-term drift. Standalone
tractor unit planar displacement was 13.86 mm, close to but not
identical to the published 15.1 mm. No preset or figure regeneration.

For the sedan's flat creep window the 121 observed samples all used
gear 1 with hill hold off. Independent means gave 6.330 km/h and
897.47 rpm. The seven slope trials ended with 3.28125 degrees held
and 3.515625 rolled. “Holds” means under 0.25 m of rollback within
10 s, not a static equilibrium. The 3.28 degree run rolled 0.03 m.
No change to the bisection or thresholds.

## Input boundary probes

These use the same entry point. No change to commands or their effects.

- `sedan rollback grade=10 pedal=0` matched omission exactly (100%,
  forward at 0.88 s), while `pedal=0.001` rolled back 4.016 m. Likewise
  `sedan climb grade=8 pedal=0` matched omission (370.1 m up in 16.82 s),
  versus 4.0 m back at 0.001. The shared _pedal value defaults to zero.
  The positive-only checks in _roll_step, _ascent_pedal and the ramp
  path conflate explicit zero with no override.
- `semi rollback grade=10 tipper verbose` coupled 10000 kg in place of
  the standard 24000 kg box. _spawn sends ImplementCatalog.TOWED[0] to
  any body exposing set_attachment. The semi passes the id through
  TrailerCatalog.is_coupled, which checks attachment presence, and
  TowHost.couple accepts a TowedBody. A farm drawbar scene therefore
  reached the fifth wheel. The sedan ignored tipper despite the header.
  `tractor-kenney rollback grade=10 tipper verbose` correctly towed
  10000 kg. Validate tool selection before spawning. Any change to
  shared coupling interfaces is outside this review.
- `sedan climb grade=-8` exited after 0.02 s and printed a fallback
  PASS without any shifts. Negative sine makes the computed run room
  negative. Level and positive grades ran normally. Do not infer
  successful hill climbing from the absence of undone shifts.
- `rolled` is accepted with hand or cross. The hold command then
  bypasses neutral release. The rolled path can discard the job at
  10 s without a row. The same flag is accepted with doc=park by
  inspection. Its table groups by row count, so a missing job risks
  shifting later cells. Do not test against a live guide.

## Climb readout and verification

a48855b corrects the climb header for manual requests. _ready sets
manual mode with gear= and _drive sends that byte. The header formerly
claimed automatic D for all runs. Compared `climb grade=8 gear=2` on
sedan and tractor-cvt, and the sedan again without gear=. Every line
except the manual headers and runner times matched. The CVT started
in D1 before showing D2, so the new label identifies a request.

- `bash tools/review_tests.sh tests/test_measure_descent.gd tests/test_tool_scripts.gd tests/test_drivetrain.gd`
  passed 176 cases before and after the final header change.
- `bash tools/review_tests.sh` at 81799ec passed 2651 cases in 111
  suites, no errors, failures, skips or orphans. At shutdown, Godot
  logged one leaked DummyMesh RID. Neither the focused rerun nor the
  three climb commands reproduced that warning. See the prior
  [renderer investigation](2026-12-28-renderer.md). Exact origin in
  this full run unknown. No second full run for the header change.
- Resume at ramp bisection and level sampling. Leave the three earlier
  grade decisions and new input decisions pending.
