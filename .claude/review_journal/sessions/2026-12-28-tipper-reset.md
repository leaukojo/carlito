# Unit 5, trailer commands at respawn

Focused on both tipping bodies at 62f1cdb. The road test checked the reset pose only,
and the drawbar test called reset_body and set_load_offset directly instead of reset_at.
TowHost normally sends fresh commands before each trailer tick. Check the state available
between respawn and the next command, including the standalone tick_body API.

Both real rigs retained full valve flow after respawn. The road tipper also retained
PTO at 1500 rpm. One standalone 1/60 s step raised the road and farm beds to 0.002778
and 0.003333, shifted both loads and brought back the 5 km/h cap. This demonstrates
stale reset state, not unintended lifting in normal play.

9180f19 clears both inputs before reset_body. The drawbar test now exercises reset_at.
A new coupled test verifies neutral controls, no replay, and fresh lift on both rigs.
It failed before the fix and passed with all 170 towing tests afterwards. TowHost owns
the fit check and reads bed position for the interlock and cap, as the comments now say.

Godot 4.7.1 headless passed all 2584 tests across 109 suites with zero orphans.
The existing shutdown warning about 16 leaked ObjectDB instances repeated.
Documentation, GDScript text and orphan checks passed.
