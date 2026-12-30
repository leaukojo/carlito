# Semi launch and recoupling checks

Unit 16f partial, baseline 0d873ff, fix a6e621a. Linux headless Godot
4.7.1. Used the same wrapper in an isolated project for both versions
so the CSVs and failure injections stayed out of the working tree.

```sh
node tools/godot_run.mjs --timeout=80 -- --headless --fixed-fps 60 --path . res://tools/measure_semi_launch.tscn -- semi <options> strict
```

P1 waits for the spawn countdown and any explicit swap. P4 asks for
the original trailer after a drop. The eight-tick TowHost fit check
can still refuse a fresh coupling. The tool announced recoupling
from the request and accepted the wheel loads even on a different
body. It now compares the fitted trailer scene path with the desired
id after each existing wait. A missing fifth wheel also invalidates
the setup. Explicit bobtail requires an empty hitch. P5 labels the
observed configuration.

Three separate scratch-only mutations reproduced false positives.

- Default. Replace the P4 set_attachment(again) argument with
  TrailerCatalog.BOBTAIL. P6 passed at 13283 N instead of the
  coupled 10007 N. P2 was unchanged at 9995 N.
- `trailer=tipper`. At the same call substitute TrailerCatalog.first().
  P2 and P6 both passed, at 9483 and 10007 N, on different trailers.
- `steady trailer=tipper`. Immediately after the P1 swap, call
  set_attachment(TrailerCatalog.BOBTAIL). The rest gate passed over
  180 ticks with 0.3 speed sign changes/s and 0.02 kg step.

All three previously exited 0. Each now exits 1 with the phase and
mismatch before any CSV or verdict. CI checks for completed verdict
lines. The abort therefore also prevents a pass there. This simulates
the resulting attachment state, not an actual contact refusal.

Restored the scratch source. Default, `trailer=bobtail` and
`steady trailer=tipper` exited 0 before and after with byte-identical
CSVs. Bobtail measured 13283 N on both launches. The valid tipper
had zero sign changes and 0.00 kg step to displayed precision.

`bash tools/review_tests.sh tests/test_measure_selection.gd tests/test_tool_scripts.gd`
passed all 13 tests. Focused checks only. No conventional tractor,
doc presets, manual driving or full suite this batch. No changes
to gameplay, probe timing or pending decisions. Resume at rough
ground. P3 stop and P7 spin-up timeout reporting remain unchecked.
