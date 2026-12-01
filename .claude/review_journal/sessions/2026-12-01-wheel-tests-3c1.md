# 2026-12-01: unit 3c1, the wheel tests part 1

Unit 3c (`tests/test_wheel_spin.gd`, 3601 lines at 0b77104) is too large for one read: split in
the map into 3c1 (lines 1-1266: rolling resistance, combined slip, the load laws, the patch
spring, the spin step, ABS / TC, brake heat), 3c2 (§ "corner_mass sizes the one-tick contact
clamps" to § "spin compliance", lines 1267-2422) and 3c3 (§ "the differential passes in
WheelDrive" to the end). This session read 3c1 whole. No commit: the user commits by hand.

## Findings

1. **Useless test** `test_tcs_off_is_todays_step_bit_for_bit`: its two calls are the same call.
   `_integrate_spin(..., abs_slip := 0.0, tcs_slip := 0.0, ...)`: `a` passes 7 arguments, `b`
   adds `0.0` for `tcs_slip`, its default. No change to the code can make them differ. The
   `tcs_active` false it also asserts is asserted by `test_tcs_holds_a_floored_drive_at_its_slip`
   (`light`) and `test_tcs_only_removes_drive_and_never_brakes` (`slow`). Removed. S.
2. **Useless assertion** in `test_the_lateral_peak_slip_is_the_curves_at_the_reference_and_when_off`:
   the loop "Off, the force is exactly the old one" compares `combined_slip_force(..., 1.0)` with
   the same call on its default `lat_peak := 1.0`: one call twice. The test's real "off" check
   is the line above it (`lateral_peak_slip(..., 0.0) == 1.0`). Loop removed (and its history
   wording with it). S.
3. **Duplicate test** `test_airborne_spin_is_pure_drive_and_brake`: `_integrate_spin(400.0, 0.0,
   0.0, TICK, 0.0)` on `_wheel()`, asserted equal to `400 / I * TICK` within 1e-9: exactly the
   `free` half of `test_a_wheel_at_zero_slip_steps_on_the_curve_s_first_slope` (same call, same
   expected value, same tolerance). Its name also claims a brake it never applies. Removed. S.
4. **Duplicate test** `test_a_wheel_carries_the_specs_rolling_resistance` (`apply_suspension`
   copies `rolling_resistance` into `rolling_crr`): proven below by the break.
5. **History wording** in test comments ("today's exactly-linear law", "Under the old linear
   law", "the old law puts 4.0 %"): reworded to present tense, the law with sensitivity 0 or
   `peak_load` 0. S.
6. **Wrong file header** (line 2): "RayWheel spin: 60 Hz guardrail in _integrate_spin. Clamped
   road reaction breaks it." The file holds 26 sections, from rolling resistance and the
   contact cast to the differentials, ESC and the swing axle; the spin step is one. Rewritten
   to name what the file tests. S.

Finding 4's proof: with `apply_suspension`'s `rolling_crr = 0.0 * gd.rolling_resistance`
(undone at once), `test_a_free_wheel_crawling_uphill_pays_its_whole_rolling_resistance` fails at
line 60 (`force_roll` -0.0, expected -296 to -327 N). Removed. S.

## Fixed

All six in `tests/test_wheel_spin.gd` (8 lines in, 37 out), left uncommitted for the user.
Full suite: 2580 cases, 0 failures, 0 errors. `check_docs` clean. Nothing deferred.

Checked and kept: the `_wheel()` doc (`corner_mass` appears nowhere in `_integrate_spin`,
`wheel.gd:1311`); the figures in `test_a_light_corner_keeps_the_low_speed_floor` (3000 / 0.12 /
1.5 = 16.7k < 400 / TICK = 24k), `test_on_its_slip_floor_...` (250 * 0.18 * 60 = 2700 N) and
`test_load_scaled_mu_is_clamped_at_both_ends` (1 + 0.12 * 2 = 1.24); `FREE_SPIN_DECAY`'s
"exponential" (`move_toward` by `|w| k dt` each tick: geometric). The counterfactuals in the
comments ("pushed with the start slip's force it took ...") name the fault each test catches:
not history.
