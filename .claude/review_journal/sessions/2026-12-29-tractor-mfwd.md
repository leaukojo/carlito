# Unit 7, wheel speed through front axle engagement

At a79d658 all 52 tractor tests passed with a temporary change to
TractorVehicle._drive_axle_omega averaging all driven wheels. With the
new test in 9bcf470 the same change gave 17.993296 km/h and 40% slip
on both engaged samples. Each temporary change was restored after its run.

The fixture sets reverse travel at 3 m/s with 1 m/s lateral motion.
Rear tread speeds of 3 and 5 m/s match the front mean of 4 m/s.
The smaller front wheels spin faster. The local bridge dictionary reports
14.4 km/h wheel speed, 10.8 km/h ground speed and 25% slip through 2WD,
pedal engagement, release and manual engagement. Front drive reports
off, on, off, on. Synthetic samples isolate the readout from tyre forces.

Godot 4.7.1 via `bash tools/review_tests.sh tests/test_tractor.gd`
passed all 53 cases with zero orphans and exit 0. Existing debugger and
resource cleanup diagnostics remain. Test only, no full rerun. Remaining
integration check if warranted is the CVT tractor's governor response to
PTO engagement and release under a steady hand throttle.
