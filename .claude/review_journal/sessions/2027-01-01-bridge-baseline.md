# Start up through sloppyCAN Demo

From Carlito `7b7210d` on `review/gear-only-arbitration`, paired read-only
with [sloppyCAN review/astra at 92c12e2](https://github.com/leaukojo/sloppyCAN/tree/92c12e283aa6e2505c00ebd03dc66bcb51c60970).
Partial dependency review of the road path in units 4, 8b–12 and 16.
No hardware, deployment, handling, contract or peer changes.

## One packet the reader checks missed

The [earlier Start up run](2026-12-29-start-up.md) establishes that both
readers follow the active car. The Web export also has to decide when that
car has a reading. In two local Chromium runs on the original export, the
first showed the fault on RETRY, the second on entry and Backspace.
Each row below is an actual carlitoOutput from the game.

| Event | Clock s | x m | gear_top | Throttle % |
| --- | ---: | ---: | ---: | ---: |
| Run 1, first pass packet | 10.65 | 50.05 | 6 | 75 |
| RETRY | 0 | 0 | 0 | 0 |
| Next packet | 0.05 | −150 | 6 | 0 |
| Run 2, first entry | 0 | 0 | 0 | 0 |
| Same-body respawn | 1.73 | 0 | 0 | 0 |
| Next packet | 0.05 | −150 | 6 | 0 |

On the last respawn the peer even packed six zero bytes for position
and heading on 0x524. Clock rollback alone misses this mixed packet.
Bridge runs before the vehicle. The holder already exists, with defaults
from construction or in-place reseeding. On respawn the runner still owes
its next-tick reset. Checking the cached reference, finite numbers or the
right field count accepts all three bad packets.

Fix `4799535` marks the holder sampled after the body and family readings are filled.
Its regular reseed clears the private flag. Skip a due publication and its
envelope until there is a sample. The next normal 20 Hz slot carries both.
Incoming polls and physics are unchanged. A paused vehicle with a sample
still publishes it. A vehicle paused before its first tick waits for that
tick. This changes first-packet timing. There is no promise of a zero
clock packet, a new sequence number or delivery of a result before an
immediate retry.

In test_shell_menus, separate the existing value selection from the final
JS call to exercise exactly that slot. With the original selection all
three pre-tick assertions fail (exit 100). The regression checks the first
post-tick position, top gear and attempt clock too.

## Paired regression

Use Godot 4.7.1 stable with imported assets and baked scenes, a matching
sibling checkout at `../sloppycan`, Node with Playwright available and a
Chromium browser. Run from Carlito on a disposable local build. Linux run
uses Node 24, Playwright 1.62.1 and system Chromium 156. Omit CHROMIUM for
Playwright's installed Chromium.

```sh
node tools/gen_js_contract.mjs --check-required
node tools/check_head_include.mjs
mkdir -p build/web
node tools/godot_run.mjs -- --headless --path . --export-release Web build/web/index.html
node tools/godot_run.mjs -- --headless --path . --export-patch "Web car_arena" build/web/index.car_arena.pck --patches build/web/index.pck
CHROMIUM=/usr/bin/chromium node tools/check_bridge_demo.cjs
```

Both copies match v69, bb226818481f, 49 in and 114 out. The preset matches
the head include. Both exports reached savepack DONE and exit 0. The
[regression](../../../tools/check_bridge_demo.cjs) serves two loopback
origins, clicks Demo in index.html, opens car_start_up through the peer
and supplies a simulated RAMN 0x039 frame to ingestFrame. The actual
decoder, source claims, pump, postMessage, Web build, shell, physics,
challenge and peer packing run. Observe 0x520 and 0x521 at the script
hooks and compare with the matching game message. No teleport or injected
telemetry. Check the script-link pass line, focused RETRY, changed demand,
link loss, respawn, LEVEL to Flatland, local W and live Demo takeover.

The rebuilt Web run at `4799535` passed Start up at 10.78 simulation seconds.
The first pass packet reported 113.7645 km/h. At the peer, 0x520
`0C 58 04 72` decodes to +31.60 m/s and 113.8 km/h. 0x521
`0F 76 05 4B` gives 3,958 rpm, fifth gear and 75% routed throttle.
First samples on entry, RETRY and Backspace arrived at 0.02, 0.05
and 0.03 s respectively. All three read x = −150 m with six gears,
zero throttle and no impact. After the explicit zero, a new 25% command
accelerated the replacement. Stopping the uplink gave Park with
handbrake and ignition off under the challenge lock. Judge the state
and physical response. Frame scheduling affects the exact times.
The script hook emitted start, pass, start, start and exit in order.
The menu froze the clock with publications continuing. Flatland returned
challenge false. W reached 100% throttle with the link off. Re-enabling
Demo while still holding W returned the throttle to zero. Exit 0.

## Ownership and validity

- RAMN decodes 0B FF as 3071/4095. A sent zero counts as a driving
  source. A gear alone leaves free-play driving local. The challenge
  excludes local driving, even in fallback. An expired link gives the
  challenge Lock, P and handbrake. Pause stops the router and car while
  the bridge keeps polling and publishing. Repeated samples need not
  mean elapsed simulation time.
- In the first run a single pedal frame reappeared as 75% throttle at
  retry t = 0.15. The second run also reapplied 75%. The peer clears its
  Demo RAMN state on entry, but its challenge boolean stays true on
  retry. Its pump renews the latched value. The 300 ms check only ages
  messages. The paired regression sends an explicit zero before retry
  and separately stops renewals. That distinction matters even when
  every delivery is fresh.
- Keep the current driver contract pending a decision. Should Demo retain
  held demand across attempts or require a fresh producer command? A local
  stash clear cannot distinguish a resend from a new press. Requiring a
  neutral crossing could strand a script. Decide in the paired authority
  design before granting an ECU control. Specify per-stream validity,
  session, sample tick, expiry, pause and rearm together.
- Signed longitudinal speed and its absolute km/h projection are useful
  ideal inputs to a limiter. They miss lateral travel and wheel spin.
  0x521 throttle is signed routed pedal demand after key and brake gating.
  Delivered crank fuel can differ under TC, shifts or the governor.
  Kinematic body acceleration on 0x522 still includes gravity in free
  fall. Keep sensor, simulated truth and control stages distinct.

## Regression and measurement baseline

`bash tools/review_tests.sh` at 7b7210d passes 2,707/2,707 across 112
suites. Focused after the fix, 356/356 in seven suites via
`bash tools/review_tests.sh tests/test_{shell_menus,challenge_runner,contract,telemetry,respawn_reset,input_arbitration,measure_selection}.gd`.
Both exit 0. Port 0 debugger diagnostics and expected negative fixtures
remain. The focused run also prints a dummy mesh leak at shutdown.

Final `bash tools/review_tests.sh` passes 2,709/2,709 across 112
suites, exit 0, no skips, flaky cases, or script errors. As on baseline,
the missing-level fixture logs stack frame index errors. This run also
logs two null meshes and four update_end diagnostics at
test_chassis_reading.gd:213 plus two dummy mesh RIDs at shutdown.
`bash tools/review_tests.sh tests/test_chassis_reading.gd` alone
passes 13/13 without those diagnostics. Cause undetermined. Keep the
[renderer follow-up](2026-12-28-renderer.md) separate.

Run these from the baseline with the same pinned GODOT_BIN. Use printed
verdicts as well as process status. Each exits 0.

```sh
for v in sedan-sports hatchback-sports semi tractor-kenney tractor-cvt; do
  node tools/godot_run.mjs -- --headless --fixed-fps 60 --path . res://tools/measure_vehicles.tscn -- "$v" 20 trace
done
node tools/godot_run.mjs -- --headless --fixed-fps 60 --path . res://tools/measure_grade.tscn -- tractor-kenney descent mode=foot grade=7 km=0.1 kmh=25
```

| Variant | 0–100 s | Speed km/h | Front overshoot points | 200 m tracking |
| --- | ---: | --- | --- | --- |
| sedan-sports | 6.13 | 184.1 capped by time | 12 pass | pass |
| hatchback-sports | 6.82 | 182.8 capped by time | 3 pass | pass |
| semi | — | 57.6 capped by time | 7 pass | skipped |
| tractor-kenney | — | 38.3 settled | 20 **FAIL** | skipped |
| tractor-cvt | — | 39.9 settled | 2 pass | skipped |

The first three are still accelerating. Tracking skips below 60 km/h.
Both cars report 0.000 m peak drift at printed precision. The Kenney
tractor peaks at 1.62 s with zero lifted ticks. Its descent reports
1.000 hold energy ratios but both cold and foot stop ratios are **1.097
FAIL** against ±5%. The final table shows only the hold. Preserve both
[known findings](2027-01-01-shaft-speed.md). No tuning or gate changes.

The new test_measure_selection case (`4543f4d`) builds a stock and trial hatch
together through MeasureRig. It checks the private inertia and rear grip
overrides at the drivetrain and rear wheels, before and after respawn.
The normal measurement prep duplicates the spec and ground drive before
`_ready`. Stock vehicle resources can be shared. Respawn builds a new
drivetrain on the same spec and resets the existing wheels. It does not
rebuild the chassis. Converter capacity, road radius and per-wheel setup
are cached, and the ESC load lookup selects authored tables. This check
covers today's scalar overrides only. A future assembly experiment needs
private configuration before construction and explicit recalibration or
a declared frozen reference.

## Stop here for the independent assessment

The actual Web path caught a defect the old fixture could not see.
More nominal sweeps or closing unrelated inventory rows have low value.
Use the paired command-lifetime decision, private build ownership and
sensor definitions as the next design inputs. Revisit the tractor gates
before relying on those specific results. No independent assessment,
new implementation or release is implied.

Only the main Web export and Car Arena patch ran locally. The pass
reached sloppyCAN's script hook. No separate solver is present in the
inspected peer checkout. An external relay and solver, authoring-host
bake hashes, deployed browser, physical input devices, GPU performance
and hardware remain unverified. No live CAN. See the
[return checklist](../return-checklist.md).
