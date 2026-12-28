# Unit 12, swept challenge zones

At c6e0674, a 45 cm tick past a 3 m waypoint missed a tangent and a shallow
crossing in both directions. All four assertions failed because the closest
approach fell between samples. The only shipped ring, car_blind_stadium,
uses RingLapGoal with ZoneShape.contains and bypasses this swept check.

43c5904 clips the path to the allowed height, then checks its minimum and
maximum distance from the centre point or stadium segment. This also covers
thin bands without sampling. Tests include near misses, travel inside the hole
and a crossing outside the height limits. All 126 challenge tests passed.
Documentation, GDScript text and orphan guards passed.

Godot 4.7.1 headless passed 2588 tests across 109 suites with no orphans.
The same 16 ObjectDB instances were reported at shutdown as on the previous run.
