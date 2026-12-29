# Unit 18, Linux review startup only

At ee0165b the resolver had no environment or Git override and fell through
to PATH (4.7.2). CI pins 4.7.1. The Windows preflight imports, runs tests
then checks freshness. A fresh Linux checkout needs generated scenes before
the weight and export tests. The session hook checks for any one scene.

b0294a6 adds bash tools/review_tests.sh for Linux review. It uses the existing
locked runner, checks the CI version, reuses warm artifacts and runs the CI
bake sequence in a temporary copy only if a generated level is missing.
The normal baker also writes tracked manifests. The review helper only
copies missing scenes back and warns on differing manifests.

- With no overrides, the workspace binary reported 4.7.1.stable.official.a13da4feb.
  Explicit /usr/local/bin/godot (4.7.2) stopped before import or tests.
- Clean archive of ee0165b plus the script, no imports or bakes, with
  tests/test_shell_menus.gd and tests/test_export_filter.gd as arguments:
  7 unbuilt, 0 stale inputs, 7 baked, 5 skipped, 0 failed, 83/83 tests.
  No tracked changes. With only level_2 missing the export suite passed
  8/8 and the other six scene timestamps stayed identical.
- Warm checkout with no arguments: no import or bake, 2,599/2,599 passed
  in 110 suites. Bash syntax, docs and pre-commit checks passed.

## Open output hash discrepancies

Before setup, check_bakes on the warmed project returned 4 fresh, 3 stale,
5 skipped. On a disposable cold bake only the output_hash fields differed
for islands 1, 3 and 4. A second clean checkout gave the same three warnings.
Baking level_2 alone also gave a stale output, whereas the registry batch
matched its manifest. Preserve the batch order until the cause is understood.
A successful review run does not certify bake freshness. No manifests changed
on the review branch.
