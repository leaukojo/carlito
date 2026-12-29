# Unit 8, L1 release before Cross

Baseline 12cd010. Test 378154f uses the synthetic PadLayer fixture on a tractor
with a hydraulic remote. L1 + Cross emits one SCV press. Releasing L1 and
repeating Cross down emits nothing further. Cross up releases SCV once.
Only the next fresh Cross press and release operate the handbrake.

Run `bash tools/review_tests.sh tests/test_pad_layer.gd`. Temporarily releasing
the pad's held actions on L1 up passes the prior 12 cases but the new test
catches an early SCV release and handbrake press (exit 100). Restored PadLayer
passes 13/13 (exit 0). Stubbed input and action injection only. No runtime
changes. Stop here. Unit 8 remains partial beyond this release sequence.
