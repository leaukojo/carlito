# Check 1 closed · Challenge brake override

Keep the cut across silence. The [controls guide](../../../docs/guide/controls.md)
holds it until a pedal lifts. A timeout supplies no such evidence. In a
challenge, Boot sets bridge-only mode. With dev keys off, InputRouter returns
`locked_idle()` without updating the latch. Feeding that synthetic Park into
`brake_override` would restore throttle on reconnect with both pedals held
at rest. A live P request deliberately clears the latch under the existing
N/P exception. The contract lists 254 as a simulator choice outside RAMN.

## Evidence at eea6ef2

- `node tools/check_head_include.mjs` confirms the export preset matches.
  In Node's vm, run the head include's message listener and the JS expression
  from `Bridge._poll_inbound` with a controlled performance clock. A full
  input snapshot at 0 ms reads fresh at 299, expired at 300 and 316,
  then fresh on resend. Bridge clears the stash on expiry before the router
  polls. A short gap can therefore leave the same fresh input throughout.
- Disposable shell fixture using `test_shell_menus` helpers `_booted` and
  `_run_challenge` for car_start_up. Respawn the sports sedan per row.
  Supply synthetic Bridge active flag and values, then step the autoload
  router, vehicle and runner at 60 Hz. With ignition and D1, give full
  accelerator at 2 m/s forward, then both pedals at 100% as prescribed
  velocity goes to zero. The router reads the previous 2 m/s and cuts
  throttle. Insert one middle tick at rest, then resume D1 with both pedals.

| Middle sample | Engaged gear | Return throttle in to_bridge_dict |
|---|---|---|
| Uninterrupted | D1 | 0% |
| Expired | P with handbrake | 0% |
| Only gear changes to 254 | P | 100% |
| Either pedal explicitly zero | D1 | 100% |

All return in D1 with full foot brake. The Park control isolates gear,
unlike [probe 1](2026-12-29-review-remainder.md) which also released pedals
and locked ignition. A fresh snapshot carrying only gear 1 and accel 100
also returns 100%. The listener replaces the snapshot and BridgeSource
defaults omitted brake to zero. This says nothing about a physical release
or whether a peer sends partial values during a dropout.

Regression ffbfd92 covers the four rows via real BridgeSource. Existing
steady and locked-idle tests separately miss a latch clear in the gap.
Godot 4.7.1 via `bash tools/review_tests.sh tests/test_input_arbitration.gd`
with the temporary shell suite passes 108/108, then with
`tests/test_key_shaper.gd` passes 130/130. Both exit 0, zero orphans.
Existing debugger connection diagnostics persist. Separate JS and headless
checks only. No browser transport, hardware, road motion or full suite.
