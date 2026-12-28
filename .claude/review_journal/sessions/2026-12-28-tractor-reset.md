# Unit 7, mounted implement reset

At 1206b9e the tractor reset its internal hitch position but left the actual linkage
and implement unchanged until the next physics tick. With the spreader lowered and
powered, immediately after respawn the balls were at 0 m lift instead of 0.569794 m,
the PTO was still engaged at 211 rpm and hydraulic flow was 1.0. The four assertions
failed before the fix. This concerns the interval before fresh input reaches the hitch.

2f91fc5 reuses the linkage setters before interpolation resets and listeners run.
All 49 tractor tests passed, including reapplication of held controls on the next tick
and the existing plough mass timing test. Both standalone runs reported resources
in use at shutdown. Documentation, GDScript text and orphan guards passed.

Godot 4.7.1 headless passed all 2585 cases in 109 suites with zero orphans.
The existing warning about 16 leaked ObjectDB instances repeated on exit.
