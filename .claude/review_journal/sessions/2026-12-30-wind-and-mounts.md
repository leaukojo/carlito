# Wind failures and pending tractor attachments

Baseline `c89813b`, review/gear-only-arbitration, pinned Godot 4.7.1 on Linux.
Partial reads of 16b and 5/7. No simulator, contract or guide edits.

## Which approach failed (9b15bce)

Run both 5 and 80 for SECONDS in the command below.

```sh
node tools/godot_run.mjs --timeout=150 -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- sedan SECONDS cruise headtail xwind
```

At 5 s, three indistinguishable cruise timeouts put three 90 km/h
failures in the base array. The wind formatter only reads the first
base row, so this alone did not corrupt the published comparison.
Exhausting the strip during the approach instead left no base row
and the formatter skipped the vehicle. In a scratch copy, substitute
`window >= 1.0` for the strip limit in `_tick_cruise` to force that
exit for all three approaches. Before, the array was empty. After,
one unheld base row remained (2.25 km/h attained). The unmodified
5 s command now names cruise, into 9 m/s and with 9 m/s separately.
Missing wind keys still format as unheld. Failed re-settles preserve
the initial measurement.

Both final commands exited 0. In separate instrumented runs, print
air, stage, elapsed window, wind, linear velocity, position, throttle
and gear at entry to `_tick_cruise`, and `_current` at entry to
`_finish_vehicle`. Before and after traces matched byte for byte
(901 and 6,881 samples). The entire 80 s result matched as well.
The table regression runs in memory. No guide generation or fleet sweep.

## Limits of the wind comparison

The wind switches from the base to 13 m/s from the right, then the
fresh approaches see +9 and -9 m/s along world Z. Drift uses the right
axis fixed at the start of the crosswind. On the first two reported
ticks after respawn, throttle still read 0.09416 and 0.15537 respectively
for the head and tail approaches. Trying `_drive_probe(0.0)` just after
popping each non-base air in a scratch copy changed the final sedan
load by less than 0.0001 percentage point and no printed hold figure.
Leave the commands alone. This does not establish isolation for all bodies.

**Decision requested** in [proposals](../proposals.md). At 60 Hz the
elapsed window on crosswind ticks 60 and 120 was 0.99999999999994
and 1.99999999999989 s. The comparisons fired on ticks 61 and 121.
A scratch trial subtracting 1e-9 s from just the two crosswind thresholds
took ticks 60 and 120. At 1 s drift changed from -0.53 to -0.51 m and
heading from -3.20 to -3.15 degrees. At 2 s these changed from -2.43
to -2.39 m and -6.48 to -6.42 degrees. This shortens the applied wind
by a tick and shifts subsequent raw results slightly. No timing edits
committed.

## Last selection before coupling (6116f0c)

VehicleSelect checks a remembered selection against the preview's ids.
Boot passes the selected id to the chassis. TractorVehicle detaches
the hitch while waiting to tow and only replays a towed id at readiness.
Exercise the real setter with a pending farm tipper replaced by the
spreader on both powershift and CVT before ticking the host. The
mounted instance survives and no trailer or coupling announcement appears.
In an isolated copy, broadening the test in `attachment_spawn_ready`
from `is_towed` to `is_attached` silently recreated the implement.
Only the new test failed, once per tractor at the identity assertion.
Restored the scratch source and compared it with the checkout.

```sh
bash tools/review_tests.sh tests/test_tow_host.gd tests/test_shell_menus.gd tests/test_measure_selection.gd tests/test_measure_settle.gd tests/test_tool_scripts.gd
```

179 passed, exit 0, zero test orphans. The runner still reports port
zero, deliberate wrong-body diagnostics and the [known towing shutdown
warnings](2026-12-29-towing-yaw.md) (178 ObjectDB instances, 119 resources
and allocator warnings). No full rerun for tool and test edits. No live
UI, threaded browser load or hardware exercised.

Next trace actual home-level redirects through Level's initial variant
fallback and Boot's pending attachment. Verify registry reachability
before treating any manually mismatched pair as a defect. Leave broad
measurement reruns until a specific change requires them.
