# Units 14 and 18, bake output diagnosis at 7d1a414

The [startup discrepancy](2026-12-29-review-startup.md) persists. No manifest,
baker or freshness check changed. Linux 4.7.1.stable.official.a13da4feb.

## Reproduction

In disposable copies only, save the exact normalize_text(text) before hashing
in LevelBaker.canonical_output_hash. Run tools/check_bakes.tscn on the warm
scenes, then tools/bake_levels.tscn in registry order via tools/godot_run.mjs
with GODOT_BIN=/workspace/.carlito/bin/godot and `--headless --path .`.
Compare the dumps, ignoring input hashes in the instrumented copies because
the baker itself is a hashed input. All seven dumps matched between runs.
Fresh imports and batch bakes from git archives at cf7a8d4 (island 1) and
821de14 (3 and 4), where those outputs were recorded, also reproduce today's
Linux text for each affected level. Later edits do not explain the failures.

| Island | Tracked prefix | Linux batch prefix | Evidence |
| --- | --- | --- | --- |
| 1 | ccbb127af598 | 1d578c951fd2 | Unresolved. The archived scene has different terrain, scatter and geometry. |
| 3 | 3fdbdea0f612 | 06a0ace73927 | Six collision transform bases differ by at most about 1e-7. Origins unchanged. |
| 4 | dd8e5b1fc624 | b859e93e5d33 | Four one-step changes in compressed render data. No collision differences needed. |

To verify 3 and 4, extract the version 11 binaries with git show from 06a6f65
at src/levels/island/level_N/level_N.baked.scn. Dump with the same current
reader. Keep today's collision layers and masks in the comparison. In memory
only, substitute the six differing Transform3D lines for 3, or the single
vertex_data line for 4. Each yields the **exact** full tracked output hash.
For 4 the 6,288-vertex surface has 75,456 bytes. Zero-based offsets 34942,
40174, 43390 and 48622 are 240 in the archive and 241 on Linux.
For 1, replaying four archived scatter bases at matching X/Z coordinates
and comparing same-bounds mesh data did not recover the expected output.

These are real numerical differences for 3 and 4, consistent with rounding.
This does not establish which OS, engine build or math operation caused them.
Obtain a registry-order canonical dump reproducing the stamps on the authoring
host, particularly level 1 at cf7a8d4. Compare the first differing resource,
scatter_base.gd stored_transform and pre-compression mesh arrays. Stop before
changing collision math, output stamps or validation. No tolerance proposed.

## Independent order dependence

Run the bake scene once per process with -- src/levels/island/level_N/level_N.tscn.
Compared with the batch, 1 is identical. For 2, 3 and 4 only 8, 430 and 26
generated CollisionShape3D names differ. The first numeric suffix is 2 alone
versus 123, 131 and 561 respectively. Neither run matches the tracked 3 or 4
hash. LevelBaker adds unnamed shapes to each static body, so sibling conflicts
consume Godot's process-wide node counter. This explains standalone 2 only
among the reported freshness failures.

Disposable trial assigning cs.name = "shape_%d" % body.get_child_count()
before body.add_child(cs) made standalone 2, 3 and 4 byte-identical to the
trial batch. Only collision names changed versus baseline in 1, 2, 3, 4 and 6.
The other two outputs were identical. See [proposal](../proposals.md).

On the unchanged project, bash tools/review_tests.sh tests/test_bake.gd
tests/test_export_filter.gd passed 62/62. The runner logged a debugger
connection error at 127.0.0.1:0. These suites do not certify freshness.
