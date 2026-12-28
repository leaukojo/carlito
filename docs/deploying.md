# Deploying Carlito

Two channels, one repo, no manual uploads.

## The two channels

| | URL | Moves when |
|---|---|---|
| **dev** | <https://leaukojo.github.io/carlito/dev/> | every push to `dev` (CI publishes it) |
| **stable** | <https://leaukojo.github.io/carlito/> → `/carlito/stable/` | only on the manual promote workflow |

`dev` is the default branch. `main` records what is currently stable; never commit to it
directly — the promote workflow fast-forwards it. Dev opens with F3 shown (`DebugOverlay`).

Both channels live on `gh-pages` as sibling directories under a redirect-only root page:

```
gh-pages/
  index.html   <- redirect to ./stable/, registers no service worker
  .nojekyll
  stable/
  dev/
  guide/       <- docs/guide, with dev
```

Siblings because Godot's PWA worker scopes to its own directory — a stable build at
`/carlito/` would scope a worker over `/carlito/dev/` too. `.nojekyll` matters too — Jekyll
eats Godot's `_`-prefixed files.

## The web export

CI exports the main game and a patch pack for each island. To reproduce the playable build
locally, run both steps under [Level packs](#level-packs).

### export_presets.cfg

The editor rewrites this file on any UI export; CLI export reads it as-is.

- `variant/thread_support` stays `false` — sloppyCAN is plain GitHub Pages (no COOP/COEP),
  so a threaded build never qualifies for SharedArrayBuffer; test inside a non-isolated
  iframe, not standalone. Unthreaded, the stock HTML shell (`html/custom_html_shell` empty)
  never needs cross-origin isolation; a threaded build would need it to reload until the
  service worker controls the page (stock gives up with "Service worker already exists").
- PWA stays enabled — offline caching plus cross-origin-isolation headers standalone. Both
  pinned by `tests/test_export_filter.gd`.
- Never exclude a whole `kit/raw/<pack>/` folder — baked levels inline materials pointing at
  the pack's source textures. `kit/prefabs/*` is safe to exclude.
  `tests/test_export_filter.gd` walks every baked level's dependencies against the filter
  and fails naming the level and file.

### Level packs

- Every island (`src/levels/island/`, `LevelPacks.PACK_ROOT`) ships in its own
  `c2-<sha>.<id>.pck` — the boot default `flatland` has no bake, so the boot download
  carries none. Fetch, cache and eviction: `src/shell/level_packs.gd`'s header.
- Not in the service worker's cache list — an entry missing from it sends an offline
  navigation to the offline page.
- A local export's build name is always `index`, so `LevelPacks` never reuses a cached pack
  under that name (`may_reuse_cache`) — a local re-export must re-export every pack, not
  only the main one.
- CI exports one per `Web <id>` preset right after the main export: `--export-patch "Web
  <id>" c2-<sha>.<id>.pck --patches c2-<sha>.pck`. Pinned by `tests/test_export_filter.gd`
  unless noted:
  - A level preset exports everything the main one does (`all_resources`, the main filters,
    only the *other* islands excluded): a narrower preset's pack, once mounted, takes ~700
    files out of the running game.
  - `patch_delta_encoding=true`: ~30 scenes (vehicles, `boot`, `level`) get fresh node ids
    every export; delta encoding carries them at ~5 KB a pack instead of ~365 KB.
    `uid_cache.bin`/`global_script_class_cache.cfg` stay out of it
    (`patch_delta_exclude_filters`): delta-encoded, their read comes up short on mount.
  - A pack mounts only over the main pack of the same run (shared `c2-<sha>` stem, read from
    `GODOT_CONFIG.executable`).
  - `HTTPRequest.accept_gzip = false`: GitHub Pages gzips `.pck`, and HTTPRequest would gunzip
    an already-decompressed body (`RESULT_BODY_DECOMPRESS_FAILED`). No `download_file` either:
    on web it reports success and writes nothing.
  - An island's level-select size and families: `res://src/shell/level_weights.json`,
    `res://src/shell/level_vehicles.json` (`LevelRegistry.SHIPPED_*`).
  - 4.7.1 occasionally segfaults on exit after writing a patch, so CI judges by the `savepack`
    DONE line, not exit code.
- A new island needs a `Web <id>` preset: copy a sibling's two sections, let the test name
  the exclude list. Reproduce locally (stem is `index` there) and serve `build/web/`; a
  gzipping server is the faithful test.

```powershell
node tools/godot_run.mjs -- --headless --path . --export-release "Web" build/web/index.html
foreach ($id in 'level_1','level_2','level_3','level_4','level_5','level_6','car_arena') {
  node tools/godot_run.mjs -- --headless --path . --export-patch "Web $id" "build/web/index.$id.pck" --patches build/web/index.pck }
```

### Download size

Measure gzipped, on the deployed build — raw and transferred size can move opposite ways
(compressing baked-mesh attributes cut the pck 6.2 MB raw but grew it 0.24 MB gzipped, since
quantized attributes carry more entropy than gzip was exploiting).

The wasm is most of the first load; only a custom export template would move that.
The kit export plugin skips the Kenney body GLBs because the generated vehicle scenes embed
their meshes. The wheel scenes instance their GLBs directly, so those ship with the shared colormap.

### Checking the phone frame-rate target

To check the [phone target](../README.md#why), record the dev build SHA, phone, browser,
viewport and whether sloppyCAN embeds the game. In the slowest view you find, record the
level, vehicle, camera position, day or night setting, and F3 frame time and draw calls.
Repeat that view on the next build. Record pauses on the first vehicle swap or switch to
night separately so shader compilation stays visible in the results.

### Head Include

Installs the JS bridge shim, pasted into `export_presets.cfg`; source is
`src/bridge/web/head_include.html`. Edit the source and re-paste — they must match. `node
tools/check_head_include.mjs` guards this from preflight and the pre-commit hook.

### Debugging web-only breakage

Reproduce on the actual web build, read the devtools console. Usually shows as `SCRIPT
ERROR: Parse Error: Could not find type "…"` — an editor-only class used as a type
annotation in a runtime-loaded `@tool` script.

## Publishing to dev

Push to `dev`. `.github/workflows/ci.yml` runs `build` (head-include check → GDScript
text check, editor-type gate included → import → stale-bake check → bake → gdUnit4 → headless smoke → baked-level smoke →
web export + level packs) beside a parallel `tracking` job, then `publish-dev` copies
`build/web/` into `gh-pages:/dev/`. For gdUnit4, check the suite summary and honor the
runner's exit status. For the bake, smoke and tracking runs, check the Godot log verdict and
the tool's completion output (`[bake] complete: … 0 failed`, `Carlito level OK: <id> (<variant>, baked: <bool>)`,
the tracking summary, two `steer-wheel floor:` lines). CI tests the generator on fixtures. Hooks and
preflight check local sync.

`publish-dev` publishes only when its commit is still `dev`'s tip: of two overlapping pushes,
the older run skips, so dev never rolls back — and if the newer run fails, dev keeps whatever
it last published.

Pushes to `main` run the same gates but publish nothing.

Export basename embeds the commit SHA (`c2-<sha>.html`), so every deploy gets unique
`.pck`/`.wasm`/`.js`/service-worker filenames, level packs (`c2-<sha>.<id>.pck`) included.

## Promoting dev → stable

**Actions → *Promote dev → stable* → Run workflow.** That's it.

Does not rebuild: fast-forwards `main` to `dev`'s tip, then copies the already-published
`gh-pages:/dev/` bytes over `gh-pages:/stable/`. Refuses to copy unless `dev/c2-<sha8>.html`
for that tip exists.

Both workflows call `.github/scripts/publish-pages.sh`, rewriting `gh-pages` as a single
force-pushed orphan commit; source history stays on `dev`/`main`. Both share `concurrency:
gh-pages` so two racing force-pushes can't drop one channel's update.

First visit after a deploy may need one reload while the new worker takes over — self-heals.

## When a promote turns out to be bad

Stable is only a copy of dev: fix or revert on `dev`, let CI publish, confirm on
`…/carlito/dev/`, promote again. No separate stable rollback path exists.

A promote failing at *fast-forward main* means `main` has commits `dev` doesn't — it fails
there on purpose, before touching the live site.

## Contract changes are a paired deploy

Game and sloppyCAN agree by contract version number and content hash, so a contract edit lands
on `dev` in both [`carlito`](https://github.com/leaukojo/carlito) and
[`sloppycan`](https://github.com/leaukojo/sloppycan) and both promote together. Promoting
one alone puts a live stable pair on mismatched versions.

Local gates run `node tools/gen_js_contract.mjs --check` read-only. A missing
sibling skips. A missing or stale copy fails. Review local edits before running
`node tools/gen_js_contract.mjs` to regenerate. Before promotion, check out both exact
candidate commits in clean sibling directories (`../sloppycan`) and run
`node tools/gen_js_contract.mjs --check-required` from Carlito. Only a match passes.

sloppyCAN mirrors this (`main` + `dev`, `gh-pages`, a matching promote workflow) but ships
no service worker: stable is `https://leaukojo.github.io/sloppycan/`, dev is
`/sloppycan/dev/`.

## Before you push

`powershell -File tools/preflight.ps1` runs the CI gates locally except tracking, bake and
export (and adds the contract sync check, which needs the sibling sloppycan); the pre-commit hook
covers the cheap ones. Stale bakes are the most common failure.
