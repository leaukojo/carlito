# 2026-12-01: unit 4a, `balance_model.gd` and its tests

Started at 0f5f073. Unit 4 split in the map (4a to 4e) first: about 4.4k lines of code plus their
tests is more than one session reads. Read whole: `src/vehicles/base/balance_model.gd`,
`tests/test_balance_model.gd`. Started from `2026-11-15-unit4-derivations.md` § For unit 4's review.

## Findings

1. **Wrong comments (S, fixed ca6547a).** `_split_drive`'s doc ("as `_corner_state` builds them"),
   `_axle_drive` ("`_corner_state` builds each axle inner wheel first") and the test fixture
   `_front_pair` ("inner first as `_corner_state` builds it"): the wheel list is built in
   `_corner_wheels` (`for inner: bool in [true, false]`), which `_corner_state` calls.
2. **Misleading comment (S, fixed ca6547a).** `corner`'s doc said its `front` / `rear` are
   "`_axle_saturation`'s shares": that function is `tools/measure_vehicles.gd`'s; this file computes
   its own (`reach_sum / budget_sum`). Now names the file and what the share is.
3. **Unstated premise (S, fixed ca6547a).** The header: "Below the grip curve's peak a wheel's side
   force is exactly its cornering stiffness times its slip". Exact only on a curve that rises straight
   to its peak (`wheel_stiffness` = budget / peak slip). The catalog guard
   (`test_every_grip_curve_peaks_at_the_abs_and_tcs_slip`) checks where the peak is, not a knee before
   it; every shipped curve is `(0, 0), (0.12, 1), ...` (Fable's grep, 2026-11-15). Said in the header.
4. **Dead defaults (S, fixed 9c424e8).** 15 `.get(key, default)` reads of `aero`, `swing`,
   `pivot_h`, `roll_steer`, `compliance_steer`, `side_area`, `aero_h`, `aero_arm`. `axles` sets every
   one of them; no model is built anywhere else (grep `"front" *:` over `src tests tools`: none) and
   no caller erases a key (grep `.erase(`: only the two tests below). The default was taken only by
   `test_zero_roll_steer_reproduces_the_model_exactly` (deleted: its one other assert,
   `roll_steer_gradient == 0` at coefficient 0, is in `test_a_tipping_body_reads_infinite_roll_steer_and_none_without_it`;
   the limit's in `test_roll_steer_never_moves_the_limit`) and the bare-model half of
   `test_zero_compliance_steer_reproduces_the_model_exactly` (now
   `test_zero_compliance_steer_adds_no_term_and_no_loop`, its two zero asserts kept: nowhere else).
   `accel` keeps its `.get`: only `measure_vehicles` sets it. Same result to the bit for every model
   `axles` builds.
5. **Hollow assertion (S, fixed 83165b6).** `test_the_limit_settles_on_the_first_axle_to_saturate`
   asserted `g == min(front, rear)`, which `limit`'s last line makes true on any pass count. Break:
   `for _pass in 1` → the test PASSED. Now asserts the fixed point (`axle_capacity_g` at the limit's
   g gives the limit back, 1e-4); with one pass it FAILS (0.8912 against the settled g), with 8 it
   passes. Break undone.
6. **Hollow comparison (S, fixed 83165b6).** `test_roll_steer_in_the_turn_adds_its_angle_to_the_steer`
   ended comparing `bare` and `zeroed`, both `_driven(0.6, 0.1, "rear")` with `roll_steer` 0
   (`GroundDriveSpec.roll_steer_front/rear` default 0.0), `zeroed` set to 0.0 again: one call twice.

## Checked, no finding

- Fable's notes: `yaw_damping_gradient` / `yaw_damp` / `yaw_inertia` stay: `measure_vehicles`' `angdamp`
  probe flag sets `model["yaw_damp"]` (`:3188`) and prints the term (`:3207`), a live what-if.
  `axles`' `h` / `pivot_h` premise (both axles touch at one origin height unloaded): Fable measured
  the two tractors (the only unequal radii) agree; no guard looked for further, not a fix item.
  `pivot_m`'s static share, downforce's `D sin(phi)`, the swinging front's lifted form and patch
  shift: sized and left by Fable; nothing new.
- Guards that look like covers and are not: `_roll_state`'s `cap + 1e-3` (float slack on a cap
  re-check after one axle lifts), `_solve3`'s singular test (the nothing-driven case, tested),
  `_sag` / `_axle_rolled`'s `maxf(spring, 1.0)` and `_axle_stiffness`'s `maxf(..., 1e-6)` (a
  what-if's zero spring or an unloaded axle; no shipped body reaches them, nothing hidden behind).
- No `COMPROMISE` in either file. No dead public symbol (each has a reader outside the file or is
  used inside it).

## Verify

`test_balance_model`: 54 cases, 0 failures after the fixes. Full suite at 83165b6: 2575 cases, 0 errors, 0 failures.

## Deferred

Nothing.
