# Linux review setup and suite selection

Partial unit 18 at c6eafd9. Fresh local clones on Linux with the prepared
CI pin 4.7.1.stable.official.a13da4feb. No tool installation or manifest edits.

## Reproduce with bash tools/review_tests.sh

- Request tests/test_vehicle_math.gd with tests/test_nonexistent.gd, then
  with tests/router_fixtures.gd. Both commands exited 0 at baseline with
  50/50 cases in 1/1 suite. Only the missing file printed a diagnostic.
  The fixture alone produces "No test cases found" and gdUnit exits 0.
- In an imported clone without bakes, symlink .pin in the project root
  to the workspace executable and set GODOT_BIN=./.pin. The version check
  passed, then the wrapper could not find ./.pin from the scratch project.
  A relative alias outside the checkout also missed the workspace XDG
  defaults and hit unwritable home directories on this host.

## Verification

The runner resolves the executable before selecting workspace directories.
It rejects missing paths before setup and checks gdUnit discovery after
a successful exit. The three invalid selections above return 1. Explicit
4.7.2 still fails the pin. A mixed res:// and ./ selection of vehicle math
and export filter passed. A directory must contribute at least one suite.
This cannot establish that all intended tests under that directory exist.

The .pin run baked seven scenes and passed 50/50. The documented truck
and trailer command passed 141/141 from a cold clone. The input check
reported seven unbuilt, zero stale and five skipped. The batch baked seven,
skipped five and failed none. Islands 1, 3 and 4 still warn about
[different outputs](2026-12-29-bake-hashes.md). Keep the separate
authoring-host check open. No export, Windows or visual checks here.

Fix 646ecd7. The no-argument command before and after the suite check
passed 2,702/2,702 cases across 112 suites with no skips, script or
compile errors. Negative fixtures and headless diagnostics still print
errors. Renderer messages varied, including a dummy mesh RID leak
on the second run. No renderer or error filters changed. After the
executable resolution change a separate cold clone with a relative
carlito.godotbin alias imported, baked seven and passed 50/50.
The mixed path selection passed 58/58. Bash syntax, Node syntax,
node --test tests/godot_verdict.test.mjs (3/3), docs and pre-commit
checks passed. CI invokes gdUnit directly and remains outside this fix.
