# 2026-12-01: unit 3c2, the wheel tests part 2

`tests/test_wheel_spin.gd` § "corner_mass sizes the one-tick contact clamps" to § "spin
compliance" (lines 1238-2393 at 65acf01), read whole.

## Findings

1. **Wrong section headers.** § "corner_mass sizes the one-tick contact clamps" holds only the
   two bare-body helpers (`_drive_for`, `_bench_spec`); the corner_mass tests sit under the next
   header, § "anti-roll bar: the pairing, not the force". The first header now names its
   helpers; the corner_mass header moves above its tests. S.
2. **Wrong comment** in `test_the_one_tick_caps_scale_with_a_rewritten_mass`: "All three
   RayWheel caps are `corner_mass * |v| / delta`". Only the damper's is (`wheel.gd:533`); the
   patch's two are `minf(corner_mass, long_cap_mass)` / `minf(corner_mass, lateral_cap_mass)`
   (`wheel.gd:557, 563`), the cap masses sized each tick off `body.mass`
   (`size_cap_masses`, `wheel.gd:1108`), which `set_live_mass` also writes. The test reads the
   damper's cap only. Reworded. S.
3. **Duplicate test** `test_corner_mass_starts_as_the_specs_share_per_wheel` (bench 2000 kg:
   500 per wheel): `test_a_full_refuse_hopper_moves_the_shipped_trucks_caps` asserts the same
   law first (`empty == spec.mass / wheel_positions.size()`), and any break of
   `WheelDrive._init`'s `spec.mass / maxf(1.0, n)` fails both. Removed. S.
4. **Hollow assertion** in `test_link_slopes_are_signed_per_axle`: `front.link_slope * -1000.0 ==
   120.0` is the line above it (`front.link_slope * 1000.0 == -120.0`) negated; no code can
   make one pass and the other fail. Removed; the braking case stays in the doc comment. S.
5. **Dead guard and its test**: `contact_masses`' `if body_mass <= 0.0: return masses`. Its
   callers pass a `RigidBody3D.mass` (`size_cap_masses`, `Tractor`), which Godot never lets
   reach 0 (`RigidBody3D::set_mass` refuses `p_mass <= 0`). Even at 0 the guard changes
   nothing: `1.0 / 0.0` is INF in GDScript floats, the row INF, `1.0 / row` 0.0, the guard's
   own 0.0. Guard, its doc clause ("0 for a massless body") and
   `test_a_massless_body_moves_nothing` removed. S.
6. **Duplicate test** `test_rest_ride_height_is_radius_plus_rest_length_above_the_lowest_anchor`
   (four anchors at one height): the degenerate case of
   `test_rest_ride_height_is_set_by_the_lowest_anchor_when_they_differ`. Every break of
   `rest_ride_height` it catches (dropping `rest_length`, the radius, flipping `p.y`, max for
   min) the second catches too. Removed. S.
7. **Wrong comment** in `test_the_settled_drop_backs_the_touching_stop_out_of_its_overlap`:
   "A face leaning 60 degrees: the same overlap is twice as far" over a 0.5 mm overlap, where
   the line above's is 0.6 mm. Reworded ("an overlap"). S.

Checked and kept: every figure in the contact and carries tests (the step's hub
`sqrt((r+c)^2 - (x+c)^2)`, the 1.25 mm stop, the 27.5 m and 2^-19 m of the raked strip, the
cliff's 71.6 degrees, each fixture's compression); the rear damper scaling (12000 *
sqrt(1.5) = 14696.9); the brake bias split; the anti-roll tests (each a separate case:
fallback, unequal rates, rear only, hang, no step). No `COMPROMISE` in the range.

## Fixed

All seven in b7793cc (`tests/test_wheel_spin.gd`, `src/vehicles/base/wheel.gd`). Unit: 160
cases pass; full suite: 2577 cases, 0 failures, 0 errors. Nothing deferred.
