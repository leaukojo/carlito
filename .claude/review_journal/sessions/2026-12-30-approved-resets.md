# Approved brake and manual shift resets

Baseline b601e1e. Both proposals approved. Production changes confined to
the reset and lock transitions. No steering, gear selection, brake law,
sensor, message or attachment change.

## Units 5–7

0db7575 refreshes a positive brake load override in TowHost.respawn_relay
after TowedBody.reset_at restores the payload. Zero selects the chassis'
own mass on the tractor, so assigning a towing load unconditionally would
change its brake command. Ordinary coupling, replacement and drop keep
their own timing.

The [matched reset cases](2026-12-30-towing-respawn.md) failed before the
fix on manual and trailer-only fall paths. At 30% pedal and imposed 8 m/s
the first semi front command was 1696.39 versus 2799.86 N·m. The raised
bed's load (9834.23 kg) was still present at the respawned signal instead
of 13122.69 kg. The tanker surge test separately caught 13944.61 versus
13661.92 kg after reset. Both baseline runs exited 100.

The regression now checks listener load against the parked share and
compares the first command to both the next tick and the bed-down control
within 0.01 N·m. Both routes pass for semi and tractor, including the
tractor's zero override, independent roll load and unchanged attachment.
The live tanker returns to parked load too. Existing drop, swap, bare
and speed cap checks pass. No road stopping distance inferred.

## Units 8b, 10 and 11

6a1b83b clears both manual shift edges alongside HAND on entering the
driving lock. The pending edge test failed twice at baseline (exit 100).
It retains the LIGHTS edge and checks GAS release and the next HAND tap.

Re-ran the [temporary shell fixture](2026-12-30-pending-shift.md) with
`bash tools/review_tests.sh tests/test_pending_gear_probe.gd`. All eight
rows now give request and actual N (0) after return and fresh R (255)
or D1 (1) as requested, exit 0. Removed the fixture. The synchronous
headless path skips browser frame timing and real touch delivery.

## Verification

Godot 4.7.1. `bash tools/review_tests.sh tests/test_touch_controls.gd tests/test_input_arbitration.gd tests/test_tow_host.gd tests/test_trailer.gd tests/test_drawbar_trailer.gd tests/test_truck.gd tests/test_tractor.gd tests/test_respawn_reset.gd`
passed 423/423, exit 0.

Full `bash tools/review_tests.sh` passed 2627/2627 across 110 suites.
Exit 0, zero failures, errors, skips, flaky tests or test orphans. The
runner still logs debugger and negative fixture diagnostics.
