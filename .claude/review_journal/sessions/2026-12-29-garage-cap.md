# Check 2 · Raised tipper limit survives a garage drop

Confirmed at 2e7ad37. The first bare solve still uses the 5 km/h cap.
[Probe 3](2026-12-29-review-remainder.md) reaches the same fault through
the garage. A one-tick input error can leave longer-lived gear or ratio
differences. Keep the handling change pending approval.

## Reproduce

Use a headless Boot on flatland. Spawn each variant with Level.set_vehicle.
Step InputRouter then the vehicle synchronously at 60 Hz with synthetic
Bridge values, ignition and handbrake on, accelerator zero for the 12-tick
spawn countdown. Open Boot._open_vehicle_select, emit the enabled attachment
card's pressed signal (TrailerCatalog.TRAILERS[1] or ImplementCatalog.TOWED[0]),
then DRIVE. Repeat with NONE to drop. Check pause/resume, attachment id and
vehicle identity. VehicleSelect._on_drive emits vehicle_chosen first. Boot
keeps the same variant and _on_attachment_picked calls set_attachment.

Before dropping, take five parked ticks. Semi uses PTO and Lift, tractors
use 100% SCV. Release handbrake and PTO, retain tractor flow, select automatic
D with full accelerator and zero brake. Prescribe 2 m/s forward and rolling
wheel speeds for one tick before opening the garage. Restore rolling wheel
speeds before the drop. Compare the first two ticks after DRIVE.

| First bare tick | Raised drop | Same raised history, clear only cap | Bed down or already bare |
|---|---:|---:|---:|
| Semi applied throttle / engine load | 0.07144 / 5% | 1 / 74% | 1 / 85% |
| tractor-kenney applied throttle / engine load | 0.11290 / 9% | 1 / 81% | 1 / 84% |
| tractor-cvt speed command (km/h) / cvt_i | 5 / 0.334001 | 40 / 0.342573 | 40 / 0.336014 |

The middle column copies the now-zero host cap to the drivetrain in the
fixture before the solve. Compare against this column for identical history.
The CVT command is calculated with Drivetrain.cvt_speed_command from entry
inputs. The observed ratio changes while applied throttle stays 1. On tick
two the stepped boxes return to full fuel. Their D2 and D7 selections already
exist before the drop. In a separate run starting D only after DRIVE, the
stale limit itself selects D2 and D7 versus D1 with the cap cleared.

## Correction boundary

TowHost.uncouple clears wheel loads immediately. On the same completed
drop, also zero chassis.drivetrain.speed_cap_kmh before the next process.
SemiTractor and TractorVehicle are the only writers in src. Both forward
the host cap in _tick_extras after the solve. Leave their sampling intact.

Require zero cap before the first bare solve, 8000/7000 kg respectively,
and the matched-history results above. Keeping the raised tipper retains
5 km/h through both ticks. A semi tipper-to-box swap via _detach(true)
enters tick one with 5 km/h and 27000 kg, tick two with 0 and 32000 kg.
Stop if either control or teardown changes. Leave replacement policy separate.

Godot 4.7.1 via `bash tools/review_tests.sh <temporary-garage-suite> tests/test_tow_host.gd`
passes 64/64, exit 0, zero orphans. The fixture checks the path, loads and
post-tick cap and logs the discrepancy. Initial separate run passes 1/1.
Existing debugger and invalid trailer fixture diagnostics remain. Removed
the temporary suite. No runtime change, full suite or free-driving trial.
