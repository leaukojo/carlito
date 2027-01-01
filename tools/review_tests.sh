#!/usr/bin/env bash
# Linux review entry point. Pass suite paths, or none for the full suite.
set -euo pipefail
cd "$(dirname "$0")/.."
workspace=/workspace/.carlito
export GODOT_BIN="${GODOT_BIN:-$(git config --get carlito.godotbin || true)}"
if [[ -z $GODOT_BIN && -x $workspace/bin/godot ]]; then
    GODOT_BIN=$workspace/bin/godot
fi
GODOT_BIN=$(command -v "${GODOT_BIN:-godot}") || { echo 'Set GODOT_BIN to the CI Godot executable.' >&2; exit 1; }
# The bake runs from a temporary project. Resolve relative overrides before changing directories.
GODOT_BIN=$(realpath -e -- "$GODOT_BIN")
if [[ $GODOT_BIN == "$workspace/bin/godot" ]]; then
    export XDG_DATA_HOME="${XDG_DATA_HOME:-$workspace/data}"
    export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$workspace/cache}"
    export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$workspace/config}"
fi
pin=$(awk '$1 == "GODOT_VERSION:" {print $2; exit}' .github/workflows/ci.yml)
version=$("$GODOT_BIN" --version)
echo "Review using $GODOT_BIN ($version)"
[[ -n $pin && $version == "$pin.stable."* ]] || { echo "Expected Godot $pin stable. Check GODOT_BIN." >&2; exit 1; }

(( $# )) || set -- tests
args=()
for suite in "$@"; do
    target=${suite#res://}
    if [[ ! -f $target && ! -d $target ]]; then
        echo "Missing test suite or directory: $suite" >&2
        exit 1
    fi
    args+=(-a "$suite")
done

node tools/godot_lock.mjs
run=(node tools/godot_run.mjs -- --headless --path .)
if [[ ! -d .godot/imported || ! -s .godot/global_script_class_cache.cfg ]]; then
    "${run[@]}" --import 2>&1 | tee >(cat >&2) | node tools/godot_verdict.mjs --script-errors
fi

# The baker rewrites tracked manifests. Check the inputs as CI does (no local
# artifacts), then bring back only missing scenes, leaving existing files alone.
shopt -s globstar nullglob
missing=()
for manifest in src/levels/**/*.bake.json; do
    base=${manifest%.bake.json}
    [[ -e $base.baked.scn ]] || missing+=("$base.tscn")
done
if (( ${#missing[@]} )); then
    (
        scratch=$(mktemp -d)
        trap 'rm -rf -- "$scratch"' EXIT
        tar --exclude='*.baked.scn' -cf - .godot project.godot addons contract kit src tools |
            tar -xf - -C "$scratch"
        cd "$scratch"
        "${run[@]}" res://tools/check_bakes.tscn 2>&1 | tee >(cat >&2) | node tools/godot_verdict.mjs --bakes
        # Match CI's registry order. Baking level_2 alone changes its output hash.
        log=$("${run[@]}" res://tools/bake_levels.tscn 2>&1 | tee >(cat >&2))
        grep -Eq '^\[bake\] complete: [0-9]+ baked, [0-9]+ skipped, 0 failed$' <<<"$log"
        node tools/godot_verdict.mjs --script-errors <<<"$log"
        cd - >/dev/null
        for scene in "${missing[@]}"; do
            base=${scene%.tscn}
            cmp -s "$base.bake.json" "$scratch/$base.bake.json" ||
                echo "Warning: generated $base.bake.json differs. Check freshness separately." >&2
            cp -n "$scratch/$base.baked.scn" "$base.baked.scn"
        done
    )
fi

# gdUnit can exit successfully after silently dropping a requested file.
# Preserve the original failure status and check discovery on successful runs.
test_log=$(mktemp)
trap 'rm -f -- "$test_log"' EXIT
node tools/godot_run.mjs --tests -- --headless --ignoreHeadlessMode --fixed-fps 60 "${args[@]}" 2>&1 | tee "$test_log"
node tools/godot_verdict.mjs --tests "$@" < "$test_log"
