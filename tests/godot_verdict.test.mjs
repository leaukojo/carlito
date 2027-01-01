import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import test from 'node:test';
import { fileURLToPath } from 'node:url';

const verdict = fileURLToPath(new URL('../tools/godot_verdict.mjs', import.meta.url));
const started = '\x1b[36mRun Test Suite: \x1b[0mres://tests/test_truck.gd\x1b[0m\n';
const finished = started + 'Executed test cases : (2/2)\n';

function check(input, ...paths) {
  return spawnSync(process.execPath, [verdict, '--tests', ...paths], { input, encoding: 'utf8' });
}

test('recognizes colored gdUnit output and project paths', () => {
  for (const target of ['tests/', './tests/test_truck.gd', 'res://tests/test_truck.gd'])
    assert.equal(check(finished, target).status, 0);
});

test('a passing suite cannot hide an omitted file or directory', () => {
  for (const target of ['tests/router_fixtures.gd', 'tests/fixtures', 'test']) {
    const result = check(finished, 'tests/test_truck.gd', target);
    assert.equal(result.status, 1);
    assert.ok(result.stdout.includes('  ' + target + '\n'));
  }
});

test('a started suite needs a summary with executed cases', () => {
  for (const log of [started, started + 'Executed test cases : (0/2), 2 skipped\n'])
    assert.equal(check(log, 'tests').status, 1);
});
