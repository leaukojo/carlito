# Unit 4b, firetruck roll release

At fe22e0e, repeat 2026-12-28-esc-sideways.md's positive-yaw free slide for 601 ticks
on a 1,000 m square slab so the truck stays on the road. Read telemetry.status after
each physics tick, roll_retardation from the chamber torques less yaw, and the wheel
flags through ChassisReading.read. Godot 4.7.1, 60 Hz.

| Tick | Roll demand | Chamber | Commanded m/s² | Bits set among 7, 8, 10, 11 |
|---|---:|---:|---:|---|
| 6 | 0.4 | 0.0603 | 0.865 | 7, 8, 10, 11 |
| 12 | 2.8e−17 | 0.0798 | 1.146 | 7, 8, 11 |
| 13 | 0 | 0.0728 | 1.045 | 8 |
| 20 | 0 | 0.0381 | 0.546 | 8 |
| 21 | 0 | 0.0347 | 0.498 | none |

The earlier trace rounded tick 12 to zero. Roll demand actually reached zero on tick 13.
Bits 7 and 11 report intervention. Bit 8 independently uses commanded retardation with
0.7 on and 0.5 off. The overlap agrees with the two different predicates. Do not change
the dashboard or the wire. The earlier comments saying only “braking” obscured this.

By tick 420 the sum of brake_reacted was zero and no ABS or TC held any wheel, yet all
four wheel readings still flagged ESC. At tick 600 the front-left command was 4.18e−21
N·m. The chamber vents exponentially and esc_brakes tests strictly positive torque.
ChassisView._draw_marks uses that flag for its purple bars. No visual inspection.

bf0fb55 clarifies the comments and tests the packed transition from intervention
and stop-lamp request to lamp alone to neither. All 120 tests passed across the ESC
laden table, stability control, telemetry, chassis reading and chassis view suites.
Docs and GDScript text checks passed.

In a disposable copy only, ignoring approximately zero torque in esc_brakes kept all
four flags at ticks 13, 21 and 120 and cleared all four by tick 240. All 23 sampled
rows matched at printed precision for demand, pressure, front-left brake torque, summed
brake reaction, requested retardation and status bits. See proposals.md for the UI decision.
