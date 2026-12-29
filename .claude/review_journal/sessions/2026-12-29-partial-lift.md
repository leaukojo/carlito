# Unit 7, partial lift on the power harrow

At 75d4857 all 101 focused cases passed with a temporary fault in
TractorVehicle._apply_implement_mass. Substituting the drawn mount's
height above the lower stop for ball_lift() made animation lag change
the carried mass. The production code uses the commanded solve as
documented. The temporary substitution was restored after each run.

3137132 checks the two crossings of 10% stroke at ticks 81 and 99.
It measures the snapped mount and implement in free space, computes the
expected mass and first moment from the harrow's declarations, then
drives the linkage through _tick_extras at 60 Hz. It checks the hitch
reading, body mass, center of mass and four corner masses. The injected
fault failed six assertions on descent (8550 kg instead of 8017.057 kg,
2137.5 kg per corner instead of 2004.264 kg). The unmodified runtime
passed both ways. This checks mass inputs, not dynamic axle reactions.

`bash tools/review_tests.sh tests/test_tractor.gd tests/test_three_point_hitch.gd tests/test_hitch_linkage.gd tests/test_implement_catalog.gd`
on Godot 4.7.1 passed all 102 cases with zero orphans and exit 0.
The focused runner logged debugger connection errors at startup and
ObjectDB, resource and allocator diagnostics at shutdown as on baseline.
No runtime change or full suite rerun. Resume with the tractor drawbar
and farm tipper's hydraulic command and telemetry across attachment changes.
