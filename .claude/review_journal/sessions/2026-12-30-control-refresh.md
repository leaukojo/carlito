# Deferred attachment displays and saved control values

Started at 0c257d4 on review/gear-only-arbitration. Partial coverage
of 6, 7, 8b, 10, 11 and companion tests in 19. Godot 4.7.1 headless.

## Approved delayed coupling refresh

e61bb82 has TowHost notify the shell once when attachment_spawn_ready
successfully supplies a new gameplay trailer. Boot's existing listener
refreshes both displays. No change to the countdown, input, refusal
handling, shared signal definition or display rigs.

The shell regression drives both bodies to tick 11 then 12 with L1 held.
It runs the Garage gearbox callback too. Without that step the tractor's
default spreader left SCV in the legend before the drawbar was coupled,
an artifact of the incomplete fixture. With the correct callbacks the
baseline missed all six checks after coupling (PTO, TIP and SCV on two
displays, exit 100). The host test counts announcements across two
countdown lengths and excludes preview, frozen and detached rigs.

- `bash tools/review_tests.sh tests/test_shell_menus.gd` on the baseline.
- `bash tools/review_tests.sh tests/test_tow_host.gd tests/test_shell_menus.gd`
  passed 145/145 after the fix, including ordinary cycling and fit refusal.
- Replayed the [five routes](2026-12-30-spawn-controls.md) with the temporary
  coupling probe, 5/5. Touch and the held legend showed PTO and TIP on
  all four semi paths and SCV plus lift on the farm tipper at sample.
  The probe was removed. No physical device or browser rendering check.

## Invalid control multipliers

43407a0 rejects non-finite float values in UserSettings._fits on load
and write. A bad entry falls back to its default on load. An invalid
write leaves the previous setting in place. Finite range policy stays
with InputRouter and UiScale. No change to valid settings or file layout.

A temporary scratch ConfigFile test ran before and after through the owner
setters. A UiScale subclass computed the theme scale without building
a theme from NaN. The input sample was a full key press from rest for
one 60 Hz tick. Saving a separate dashboard choice forced a second load.

- Before, NaN survived reload, gave NaN theme scale and steering, and
  sent acceleration straight to 1. Infinity and negative infinity survived
  in storage while the owners clamped them to their extreme values.
- After, all three used scale 1.0 and softening 0.15. Steering reached 0.1
  and throttle 0.27778. A reload retained the defaults.
- Both runs agreed for -4, 8, integer 1 and 0.85. The first two reached
  the existing scale limits 0.7 and 1.6 and softening limits 0 and 1.

`bash tools/review_tests.sh tests/test_user_settings.gd` failed 18 assertions
before the fix. The two scratch traces passed as measurement probes and
were removed. No player file used. Final focused run passed 177/177.

```sh
bash tools/review_tests.sh tests/test_user_settings.gd tests/test_key_shaper.gd tests/test_shell_menus.gd tests/test_tow_host.gd
```

## Additional shell reads

Read BootParams and its tests against Boot._boot. Debug challenge
overrides come first, then listed query challenges, explicit level and
family home. Mixed valid and invalid duplicate keys have inconsistent
precedence. An unknown vehicle clears a previous pick, while unknown
levels and challenges leave earlier valid picks. No requirement for
malformed duplicates established. Preserve existing link behavior.

Read LevelPacks and ShaderWarmup with their tests against the shell's
load and failure paths. The headless route skips actual web downloads
and shader compilation. No web, cache mount or renderer claim. No
shipped GPU particle nodes found in src text scenes. Leave speculative
changes to the GPU warmup path alone.

## Verification

`bash tools/review_tests.sh` on 43407a0 passed 2632/2632 across 110/110
suites, exit 0. No test errors, failures, flakes, skips or orphans.
Godot still logs its debugger diagnostics and invalid-fixture errors.
No hardware, live bridge, release or deployment. Documentation guard,
changed journal links and commit references checked.
