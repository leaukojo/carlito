# Unit 5, contact detection at coupling

At 8dab266 test_trailer checked a positive MAX_CONTACTS_REPORTED and looked
up body_is_colliding by name. Both checks would pass with contact monitoring
disabled in _ready. The host refusal cases supplied a stub collision answer.
collision_probes describes authored geometry. Live fit uses Jolt contacts.

90a2036 replaces that reflection test with cycle_implement on the semi with
box and tractor with farm tipper. Each gets separate flat ground and a 40 cm
cube on the scenery layer 3 m behind the hitch. Both initially couple.
After the eight-tick watch a nominal 5–6 cm overlap leaves the unit bare with
one no-room notice and one attachment change. A 9–10 cm gap keeps the requested
body attached with neither event. No runtime fault reproduced.

Godot 4.7.1 via bash tools/review_tests.sh tests/test_trailer.gd
tests/test_drawbar_trailer.gd tests/test_tow_host.gd passed 174/174 with
zero test orphans. Existing debugger, invalid-scene and shutdown diagnostics
(178 ObjectDB instances and 119 resources). No terrain penetration or moving
obstacle trial. Resume Unit 5 with remaining trailer-specific tests, including
live load redistribution. Leave the manual drop proposal pending.
