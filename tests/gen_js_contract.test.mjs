import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';

// The generator finds its sibling relative to its own file. Copy it before any invocation.
function fixture(t) {
  const root = mkdtempSync(join(tmpdir(), 'carlito-contract-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const repo = join(root, 'carlito');
  const script = join(repo, 'tools', 'gen_js_contract.mjs');
  mkdirSync(join(repo, 'tools'), { recursive: true });
  copyFileSync(new URL('../tools/gen_js_contract.mjs', import.meta.url), script);
  mkdirSync(join(repo, 'contract'));
  writeFileSync(join(repo, 'contract', 'carlito_contract.json'), '{"version":1,"signals":[]}\n');
  const dir = join(root, 'sloppycan', 'js');
  const copy = join(dir, 'carlito_contract.js');
  function run(...args) {
    const result = spawnSync(process.execPath, [script, ...args], { cwd: repo, encoding: 'utf8' });
    if (result.error) throw result.error;
    return result;
  }
  return { dir, copy, run };
}

test('stale local edits survive repeated checks', t => {
  const { dir, copy, run } = fixture(t);
  mkdirSync(dir, { recursive: true });
  writeFileSync(copy, 'local edits\r\n');
  for (const flag of ['--check', '--check', '--check-required']) {
    const result = run(flag);
    assert.equal(result.status, 1);
    assert.equal(readFileSync(copy, 'utf8'), 'local edits\r\n');
    assert.match(result.stderr, /stale/i);
  }
});

test('missing copy fails without creating it', t => {
  const { dir, copy, run } = fixture(t);
  mkdirSync(dir, { recursive: true });
  for (const flag of ['--check', '--check-required']) {
    const result = run(flag);
    assert.equal(result.status, 1);
    assert.equal(existsSync(copy), false);
    assert.match(result.stderr, /missing/i);
  }
});

test('only the optional local check can skip an absent sibling', t => {
  const { dir, run } = fixture(t);
  const local = run('--check');
  assert.equal(local.status, 0);
  assert.match(local.stdout, /skipped/i);
  assert.equal(run('--check-required').status, 1);
  assert.equal(run().status, 1);
  assert.equal(existsSync(dir), false);
});

test('explicit generation repairs a stale copy and both checks accept LF and CRLF', t => {
  const { dir, copy, run } = fixture(t);
  mkdirSync(dir, { recursive: true });
  writeFileSync(copy, 'stale');
  assert.equal(run().status, 0);
  const generated = readFileSync(copy, 'utf8');
  assert.match(generated, /window\.CARLITO_CONTRACT = {"version":1,"signals":\[\]};/);
  for (const text of [generated, generated.replaceAll('\n', '\r\n')]) {
    writeFileSync(copy, text);
    for (const flag of ['--check', '--check-required']) {
      const result = run(flag);
      assert.equal(result.status, 0, result.stderr);
      assert.match(result.stdout, /up to date/i);
      assert.equal(readFileSync(copy, 'utf8'), text);
    }
  }
});

test('a misspelled check cannot fall through to generation', t => {
  const { dir, copy, run } = fixture(t);
  mkdirSync(dir, { recursive: true });
  for (const args of [['--chek'], ['--check', '--extra'], ['']]) {
    assert.equal(run(...args).status, 2);
    assert.equal(existsSync(copy), false);
  }
});
