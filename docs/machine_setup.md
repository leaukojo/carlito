# Setting up a new machine

Windows setup for a fresh clone. For a prepared Linux workspace see [Headless checks](#headless-checks).

## Install

| Tool | Why | Get it |
|---|---|---|
| Godot **4.7.1-stable**, the `_console.exe` build | every run; the plain exe prints nothing headless | godotengine.org download archive |
| Git for Windows, with Git Bash | runs the repository Git hooks | git-scm.com |
| Node.js 18+ | the doc/text checks, the Godot wrapper, the hooks | nodejs.org (LTS) |
| the `sloppycan` repo, cloned next to this one | contract sync gates (they skip without it) | `git clone` into `..\sloppycan` |
| poppler (`pdftoppm`), optional | renders scanned PDF pages | `winget install oschwartz10612.Poppler` |
| Python 3, optional | ad-hoc analysis (not the Microsoft Store stub) | python.org |

## Run once per clone

```powershell
powershell -ExecutionPolicy Bypass -File tools/setup_machine.ps1 -Godot "C:\<dir>\Godot_v4.7.1-stable_win64_console.exe"
```

`tools/setup_machine.ps1` is safe to re-run. In order, it:

1. checks the tools above;
2. records the Godot path (`git config carlito.godotbin`);
3. points git at the repo hooks (`git config core.hooksPath tools/git-hooks`);
4. on a clean tree, re-checks out files left with CRLF line endings by an older checkout;
5. builds the import cache and the level bakes;
6. records its version (`git config carlito.setupversion`).

## Headless checks

On Linux, run focused suites together or omit the paths for all tests.

```sh
bash tools/review_tests.sh tests/test_truck.gd tests/test_trailer.gd
```

The runner checks the CI version before setup. It tries `GODOT_BIN`, local Git configuration,
the prepared workspace binary, then PATH. It imports a cold checkout. If a baked scene is missing,
it runs the CI bake sequence in a temporary copy and copies back only missing scenes. Existing
scenes and tracked manifests stay untouched. Run the separate freshness gate for bake changes
or a manifest warning. See [the level checklist](../.claude/skills/level-edit/SKILL.md).

Check the summary, runtime errors and exit status. Headless runs cannot verify UI input or
appearance. Keep one Godot run per checkout and wait for it to finish before editing files it reads.

## Before committing

Git needs `core.hooksPath` set to `tools/git-hooks` and an executable hook. If either is missing,
run `sh tools/git-hooks/pre-commit` on the staged changes. The repository's assistant-specific
hooks in `.claude/settings.json` do not run automatically in Astra. Check bake and contract
freshness when those inputs change. See the [project rules](../.claude/CLAUDE.md) for the relevant checklists.

Git configuration, import caches, baked scenes and local assistant settings stay per clone.
Shared instructions live in the tracked Markdown files linked from the README. The docs guard
reserves the root for project files and rejects a root `AGENTS.md`. Both `.codex/` and `.agents/`
are ignored, so instructions there cannot serve as shared onboarding.
