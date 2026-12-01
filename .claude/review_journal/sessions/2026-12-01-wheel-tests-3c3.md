# 2026-12-01: unit 3c3, the wheel tests part 3

`tests/test_wheel_spin.gd` § "the differential passes in WheelDrive" to the end (lines 2372-3550
at 2826a81), read whole, against `wheel_drive.gd`'s `tick`, `_couple_differentials`,
`_couple_downstream`, `_settled_drive_spin`, `_report_to_controller`, `_couple_axle`,
`_coupling_torque`, `_outputs`, `shaft_frame`, `esc_step`, `service_torque`, `axle_diff_mode`,
`axle_bias`, `lab_axle_diff_fitted`, and `Differential.bias_capacity`.

## Findings

1. **Stale comment and fixture** in
   `test_the_shaft_frame_gears_spin_and_holds_by_n_and_compliance_by_n_squared`: "[spin,
   compliance, brake_spin, abs_floor, tcs_spin, tcs_ceiling]" over 6 arrays; `_outputs` builds 7
   (`roll_spin` last, `wheel_drive.gd:966`), and `shaft_frame` gears it by n like the other holds.
   The fixture takes the 7th, the comment names it. S.
2. **History wording** ("today's"): `test_open_differentials_leave_every_wheel_exactly_as_it_ticked`
   "All open is today's equal split" and § stability control's header "off it is today's step".
   Present-tense rewording. S.
3. **Duplicate test** `test_an_awd_body_holds_on_the_pawl_through_its_centre`: the same 1600 kg
   AWD Torsen-centre bench, rating and assertions (every wheel 0 and held) as
   `test_an_awd_body_rolling_back_holds_on_the_pawl`, on milder spins. The pawl fix session
   (`2026-11-26-pawl-rollback-fix.md`) records that it passed with the bug the second catches.
   Break runs (each undone at once, `-c` so the suite runs past its first failure):
   - the centre carrying nothing (`centre_cap := 0.0`): both fail (26 failures in the file);
   - `LOCK_STUCK_SPIN := 0.0`: both fail, so the kept test pins the tolerance too (the 3b
     session's "the removed test needs it" holds for both).
   Removed; its "the lock alone would leave the axles counter-rotating" clause moved into the kept
   test's comment. S.

Checked and kept: every figure in the diff, pawl, crank, converter, ESC and beam tests
(`bias_capacity(4000, 3) = 1000`; the rears' 2 x 200 N·m; the mfwd shaft's 0.35 =
(2.4 - 1.0) / 4; the pawl slip's -1.9; 72 km/h at 74.9 deg; the beam's `F drop / half` with F the
total side force; the settle angle `(c_r - c_l) / 2 half`; `TCS_SLIP` 0.12 under the 0.3 overrun
slip); every helper used (`_mud`, `_spun_wheel`'s `lift`, `_shaft_mean`). Noted, not a finding
(moved code): `test_a_side_slide_shows_in_slip_size_and_not_in_slip` sits under § "the fitted
tyre" though it reads no tyre class. No `COMPROMISE` in the range.

## Fixed

- 5feeec6: all three (`tests/test_wheel_spin.gd`). Unit: 159 cases pass.
- a11ccac: `.claude/CLAUDE.md`'s suite line names `-c` (gdUnit stops a suite at its first
  failing test, so a break run without it hides every later test's result). `check_docs` clean.

Full suite: 2576 cases, 0 failures, 0 errors. Nothing deferred. Unit 3 is now read whole (3a, 3b,
3c1 to 3c3).
