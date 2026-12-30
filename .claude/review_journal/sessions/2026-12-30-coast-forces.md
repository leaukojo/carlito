# Coast force accounting

16a partial. Started at 37c6583 on review/gear-only-arbitration.
9f6f076 changes only the measurement tool and focused tests.
Linux headless, pinned Godot 4.7.1, isolated project copy.

```sh
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan-sports,sedan,pickup,tractor-cvt,semi 5 coast
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan 12 coast gear=1
```

## What reaches the road

RayWheel.settle_spin reports the rolling moment reacted at the
wheel as force_roll. Its longitudinal patch force already carries
that load. The previous coast sum added declared aero and rolling
to the full retarding patch force. As in the acceleration balance,
subtract the signed force_roll from force_long before adding the
tyre contribution to declared resistance. Keep both signs since
drive can persist during the transition.

The parent reads the child's last solve. BaseVehicle publishes
speed after drive.tick but before physics integrates its forces.
A speed change from sample 0 to 301 therefore covers solves 0
through 300. The old coast accumulated 1 through 301. In a temporary
probe logged time, speed, rig mass, summed wheel and rolling forces,
aero, coupling state, delivered fuel, CVT ratio and axle torque.
Captured the starting solve as well as the usual ticks. All 1505
old samples matched the reference trace excluding the start.
All 1505 revised samples matched it excluding the end. The same
speed interval and release command are retained.

| Rig | Mass kg | Old sum N | Remove duplicate rolling only N | Aligned sum N | Measured N |
| --- | ---: | ---: | ---: | ---: | ---: |
| sedan-sports | 1050 | 590 | 466 | 453 | 451 |
| sedan | 1150 | 625 | 489 | 477 | 476 |
| pickup | 1550 | 617 | 435 | 418 | 417 |
| tractor-cvt | 7000 | 10823 | 9451 | 9383 | 9383 |
| semi | 32000 | 9618 | 7423 | 7263 | 7255 |

Intermediate column uses the original window and rounded means.
The semi includes the trailer wheels and mass. Measured force is
the powered body's speed loss times combined mass divided by time.
The road sum uses nominal rolling load and scalar drag, so exact
agreement is not expected. The settled D1 launch control gave
323 N both ways after release.

## Limits of the comparison

A zero-fuel motoring law through a stepped gear is a reference.
During the sedan coast the coupling was locked for 248 of 301
samples and delivered fuel was positive on three. The estimate
now names the assumption and reports locked time share alongside
the mean reflected crank mass. The tractor CVT varied from about
0.57 to 0.013. Its byte selects a range and the stepped lookup
returned zero while the old crank calculation averaged 63596 kg.
Omit that estimate for CVTs and retain road forces and measured
deceleration. No new CVT model. The guide's coast row describes
the stepped estimate without this qualification. Guide untouched.

Both clean commands exited 0. The fleet report matched the
instrumented output except for timestamp.
`bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_tool_scripts.gd`
passed all 18 cases with no skips or orphans. The usual localhost
port 0 debugger diagnostics appeared. Focused tests only, no
manual driving, doc presets or hardware. Flat bare strip only.
The seven pending decisions are unchanged. Next trace launch loss
and cut timing across gear changes and a capped run.
