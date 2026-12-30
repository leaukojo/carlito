# Attachment controls after spawn

Baseline ed9a801. Partial diagnosis for units 6, 7, 8b, 10 and 11.
The existing home-level shell test checks the remembered trailer id.
The tow tests check the countdown and joint, but neither checks what the
shell offers once the vehicle can use the attachment.

## Reproduction

Temporary suite removed after `bash tools/review_tests.sh tests/test_coupling_probe.gd`.
Five of five fixtures reached the expected coupled state (exit 0). These
assertions verified the fixtures. The observed UI mismatch remains open.

Use the live Boot fixture from test_shell_menus on flatland. For home load,
set _next_variant and _next_attachment before _finish_load. For Garage,
start with sedan, call _on_vehicle_picked("semi"), _on_attachment_picked
with TrailerCatalog.TRAILERS[1], then _on_gearbox_picked(false) as in
VehicleSelect._emit_fit for the truck. Simulate held L1 via PadLayer._set_l1.
Run TouchControls._process and read the gated nodes' visible flags and
PadLegend grid labels before and after 25 physics frames. Compare with
attachment_controls, then release and press L1 again.

| Route | Fitted at sample | Touch | Held legend |
| --- | --- | --- | --- |
| Home load, semi tipper | PTO and lift | Both hidden | Both missing |
| Garage, new semi tipper | PTO and lift | Both hidden | Both missing |
| Home load, tractor-kenney with ImplementCatalog.IMPLEMENTS[4] | SCV and lift | Lift only | Lift only |
| Garage, already spawned semi changing box to tipper | PTO and lift | Both shown | Both shown |
| E cycle from settled box via Boot._cycle_attachment | PTO and lift | Both shown | Both shown |

Reopening L1 corrected the legend alone. The touch flags stayed stale.
The existing-semi control needs the final gearbox callback, which refreshes
the legend. Omitting it gave a false positive. An early E at 0.402 m/s
correctly refused coupling. Waiting for speed within 0.15 m/s (observed
0.114) allowed it. No speed override. Headless callbacks only, no rendered
browser, physical pad, live bridge or actual threaded loading.

## Cause and proposed change

Boot binds the HUD before TowHost.tick_towing calls attachment_spawn_ready
on tick 12. Semi and TractorVehicle correctly report only fitted consumers.
TouchControls caches the initial caps. A new PadLayer context reads fresh
caps but a held legend waits for a refresh. E explicitly refreshes both.
The host emits GameState.attachment_changed on fit refusal only.

Pending approval, reuse that existing notification once after successful
deferred coupling in tick_towing. Restrict it to a newly coupled gameplay
body, exclude showroom and detached cases. Keep the refusal path, ordinary
E event counts, coupling timing, input behavior and bridge untouched.
Add shell regressions before and after coupling for both machines. Check
box, mounted implement, showroom and failed fit as controls. Stop if this
requires a new contract or refresh on every tick. No runtime edits here.
