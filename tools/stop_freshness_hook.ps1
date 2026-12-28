# Stop-hook freshness gate, mirroring the cheap pre-commit gates. Exits 0 silently when
# nothing relevant is dirty; exits 2 (blocks the stop, feeds stderr back to Claude) only
# when a bake / contract copy / head-include is actually stale. Not the full preflight
# (tests/import/smoke/export) — that is minutes long.
$ErrorActionPreference = 'Continue'
$repo  = Split-Path -Parent $PSScriptRoot
Set-Location $repo

# Loop guard: if Claude was already re-woken once by this hook, don't block again.
$raw = try { [Console]::In.ReadToEnd() } catch { '' }
try { $stdin = $raw | ConvertFrom-Json } catch { $stdin = $null }

# Allowing the stop: hand off to the user's optional notifier (it skips Stop events here,
# because hooks run in parallel and only this one knows whether Claude really stopped).
function Allow {
    $notify = Join-Path $env:USERPROFILE '.claude\claude-notify.ps1'
    if (Test-Path $notify) { $env:CLAUDE_NOTIFY_FROM_GATE = '1'; $raw | & $notify }
    exit 0
}
if ($stdin -and $stdin.stop_hook_active) { Allow }

# Cheap gate: only proceed if working-tree/staged files touch authoring surfaces.
$dirty = (git status --porcelain 2>$null) -split "`n" |
    ForEach-Object { ($_ -replace '^..\s+', '').Trim() } | Where-Object { $_ }
if (-not $dirty) { Allow }

$touchContract = $dirty | Where-Object { $_ -eq 'contract/carlito_contract.json' }
$touchHead     = $dirty | Where-Object { $_ -match '^(src/bridge/web/head_include\.html|export_presets\.cfg)$' }
# Bake-input prefixes: one list, shared with pre-commit gate 4.
$bakePaths     = Get-Content (Join-Path $PSScriptRoot 'git-hooks\bake_paths.txt') |
    Where-Object { $_ -and -not $_.StartsWith('#') }
$touchBake     = $dirty | Where-Object {
    $p = $_; -not $p.EndsWith('.md') -and ($bakePaths | Where-Object { $p.StartsWith($_) }) }

function Block($msg) { [Console]::Error.WriteLine($msg); exit 2 }
if (-not $bakePaths) { Block 'tools/git-hooks/bake_paths.txt is missing or empty, so no bake input can trigger the stale-bake check.' }

# 1. Contract edited -> synced sloppyCAN copy must be regenerated.
if ($touchContract) {
    node tools/gen_js_contract.mjs --check 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Block 'Contract check failed. Run node tools/gen_js_contract.mjs --check for details. Review local edits before regenerating.'
    }
}

# 2. Head include touched -> pasted preset copy must match the reviewable source.
if ($touchHead) {
    node tools/check_head_include.mjs | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Block 'Head-include drift (export_presets.cfg vs src/bridge/web/head_include.html) — re-paste the source into the preset.'
    }
}

# 3. Level/kit files touched -> stale-bake check (boots Godot; same gate CI runs).
if ($touchBake) {
    # Read the verdict, not $LASTEXITCODE: headless Godot intermittently segfaults during teardown after a clean run.
    $out = (node tools/godot_run.mjs -- --headless --path . res://tools/check_bakes.tscn 2>&1) | Out-String
    # A background run holds the checkout: a second Godot would collide with it. The next stop re-checks.
    if ($out -match '\[godot_run\] refused') { Allow }
    # `unbuilt` (manifest verifies, no local .baked.scn) is not a failure; only stale blocks.
    $why = ($out | node tools/godot_verdict.mjs --bakes) -join "`n"
    if ($LASTEXITCODE -ne 0) {
        Block $why
    }
}

Allow
