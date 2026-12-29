# Unit 5, live tipper loads

At d5be248 the standalone tipper tests moved the load model and checked
the calculated coupling share. A missing physical COM update could leave
that share correct while the springs and axle readings stayed unchanged.

653963c runs both coupled rigs on level ground under the handbrake at 60 Hz
with synthetic ignition and hydraulic controls. The semi also engages PTO.
Read the settled rear axle and bogie loads (kg) with the bed down, fully
raised and lowered again. Probe values rounded to kg:

| Rig | Rear down / up / down | Bogie down / up / down |
| --- | --- | --- |
| Semi | 8111 / 6351 / 8113 | 13938 / 16756 / 13937 |
| Tractor | 5825 / 4769 / 5826 | 8895 / 9720 / 8895 |

The regression checks the rear readings against live suspension forces and
the semi's trailer reading against the bogie. All springs together support
the rig within 0.5%, and both axle groups recover within 1%. The semi's
brake load follows the moving coupling estimate (13123 to 9834 kg), while
roll stability retains 13123 kg. The estimate uses body-space lever arms.
Do not equate its change to the exact bogie gain on a pitched suspension.

Godot 4.7.1 via bash tools/review_tests.sh tests/test_tow_host.gd
tests/test_trailer.gd tests/test_drawbar_trailer.gd passed 175/175, exit 0.
Existing debugger, invalid-scene and shutdown diagnostics (178 ObjectDB
instances and 119 resources). No runtime defect reproduced. No road stop,
physical bus or hardware measurement. The manual drop decision stays pending.
Further static tipper checks offer little. Next useful candidate is Unit 6
truck air supply and brake gating through the vehicle tick.
