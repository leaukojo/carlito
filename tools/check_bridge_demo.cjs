// Run from Carlito after exporting Web + Web car_arena to build/web (docs/deploying.md).
// Requires Playwright, Chromium and the matching ../sloppycan checkout. No attached
// browser, adapters or relay. Use a fresh context and two loopback origins.
const assert = require('node:assert/strict');
const { createServer } = require('node:http');
const { readFile, realpath } = require('node:fs/promises');
const { extname, join, sep } = require('node:path');
const { chromium } = require('playwright');

const servers = [];
async function serve(directory) {
  const root = await realpath(directory);
  const types = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css',
    '.wasm': 'application/wasm', '.png': 'image/png', '.svg': 'image/svg+xml' };
  const server = createServer(async (req, res) => {
    try {
      const path = new URL(req.url, 'http://localhost').pathname;
      const file = await realpath(join(root, path === '/' ? 'index.html' : path));
      if (!file.startsWith(root + sep) || file.includes(sep + '.')) throw Error();
      const data = await readFile(file);
      res.writeHead(200, { 'Content-Type': types[extname(file)] || 'application/octet-stream' });
      res.end(data);
    } catch {
      res.writeHead(404).end();
    }
  });
  servers.push(server);
  await new Promise((ok, fail) => server.on('error', fail).listen(0, '127.0.0.1', ok));
  return 'http://127.0.0.1:' + server.address().port;
}

async function drive(page, peer, game) {
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  await page.route('**/*', route => [peer, game].includes(new URL(route.request().url()).origin)
    ? route.continue() : route.abort());
  page.on('console', m => {
    if (/^Carlito level OK:|^Challenge '|^SCRIPT ERROR/.test(m.text())) console.log(m.text());
  });
  await page.goto(peer + '/?carlitoUrl=' + encodeURIComponent(game + '/index.html'));
  await page.locator('#demoBtn').click();
  await page.evaluate(origin => {
    if (!window.demoIsActive()) throw Error('Expected fresh Demo');
    // Observe the script hooks after decoding and packing. The parent message listener
    // runs first, so these fast frames must belong to this exact game packet.
    const info = window.scriptLinkInfo, frame = window.scriptLinkFrame;
    const frames = {};
    window.samples = [];
    window.edges = [];
    window.scriptLinkInfo = line => { edges.push(line); info(line); };
    window.scriptLinkFrame = f => {
      if (f.id === 0x520 || f.id === 0x521) frames[f.id] = f.data;
      frame(f);
    };
    addEventListener('message', ({origin: source, data}) => {
      if (source !== origin || data?.type !== 'carlitoOutput') return;
      if (data.version !== CARLITO_CONTRACT.version || data.hash !== CARLITO_CONTRACT_HASH)
        throw Error('Contract drift');
      samples.push({ c: data.challenge, v: data.values, motion: frames[0x520], engine: frames[0x521] });
      delete frames[0x520];
      delete frames[0x521];
    });
    if (!carlitoOpenChallenge('car_start_up')) throw Error('Cannot start challenge');
  }, game);

  const wait = predicate => page.waitForFunction(predicate, null, { timeout: 90000 });
  const up = () => page.locator('#carlitoUp').evaluate(b => b.click());
  const pedal = raw => page.evaluate(value => {
    if (!window.demoIsActive()) throw Error('Demo ended');
    window.ingestFrame({ id: 0x039, isExt: false, isRtr: false, dlc: 2, data: [value >> 8, value & 255] });
  }, raw);
  await wait(() => samples.length >= 3 && edges.includes('#challenge start car_start_up'));
  const frame = page.frames().find(f => f.url().startsWith(game + '/'));
  await frame.locator('#canvas').focus();
  console.log('Start up running in Demo');
  await pedal(3071); // 12-bit RAMN pedal, 74.994%
  await page.waitForFunction(() => samples.at(-1).c.state === 'passed', null, { timeout: 240000 });
  const finish = await page.evaluate(() => samples.find(s => s.c.state === 'passed'));
  const { v, motion, engine } = finish;
  assert.ok(v.posX >= 49.5 && v.odo >= 0.19 && v.speed > 20 && v.gear > 1);
  assert.ok(Math.abs(v.kmh - 3.6 * v.speed) < 1e-4);
  assert.equal(Buffer.from(motion).readInt16BE(), Math.round(v.speed * 100));
  assert.equal(Buffer.from(motion).readUInt16BE(2), Math.round(v.kmh * 10));
  assert.equal(Buffer.from(engine).readUInt16BE(), v.rpm);
  assert.deepEqual(engine.slice(2), [v.gear, v.throttle]);
  assert.ok(await page.evaluate(() => samples.some(s => s.v.throttle === 75 && s.v.accLong > 1)));
  console.log('Finish', finish.c.t, 's', v.kmh, 'km/h', motion, engine);

  // A single RAMN frame stays latched on the peer. Send an explicit zero before RETRY.
  await pedal(0);
  await wait(() => samples.at(-1).v.throttle === 0 && window.ramnGetState().accel === 0);
  await page.keyboard.press('Enter'); // RETRY has focus
  await wait(() => samples.at(-1).c.state === 'running');
  await pedal(1024);
  await wait(() => samples.at(-1).v.throttle === 25 && samples.at(-1).v.speed > 2);
  await up(); // stop renewals. Challenge lock must park even with a local key held.
  await page.keyboard.down('w');
  await wait(() => samples.at(-1).v.gear === 254 && (samples.at(-1).v.status & 33) === 32);
  await page.keyboard.press('Backspace'); // same-body respawn
  await wait(() => edges.filter(l => l === '#challenge start car_start_up').length === 3);
  await page.keyboard.up('w');
  const runs = await page.evaluate(() => samples.filter(({ c }, i) => !i || c.t < samples[i - 1].c.t));
  // A pre-tick respawn packet can still carry the *old* attempt time.
  // Checking only the first sample with a lower clock would miss it.
  assert.ok(await page.evaluate(() => samples.every(s => s.v.gear_top === 6)));
  assert.equal(runs.length, 3);
  for (const { c, v } of runs) {
    assert.ok(c.t > 0 && c.t < 0.1 && v.posX < -149 && v.gear_top === 6);
    assert.ok(v.kmh < 1 && v.odo < 0.001 && v.throttle === 0 && v.impact === 0);
  }
  assert.equal(runs[2].v.gear, 254);
  console.log('Starts', runs.map(({ c, v }) => [c.t, v.posX, v.gear, v.throttle]));

  await page.keyboard.press('4'); // LEVEL, initially focused on Garage
  await wait(() => samples.at(-1).c.t === samples.at(-5).c.t);
  for (let i = 0; i < 7; i++) await page.keyboard.press('Tab'); // Flatland
  await page.keyboard.press('Enter');
  await wait(() => samples.at(-1).c === false);
  await page.keyboard.down('w');
  await wait(() => samples.at(-1).v.throttle === 100 && samples.at(-1).v.speed > 2);
  await up(); // the Demo's released pedal takes ownership even while W remains held
  await wait(() => samples.at(-1).v.throttle === 0);
  await page.keyboard.up('w');
  const edges = await page.evaluate(() => window.edges);
  console.log('Demo → lock → local → Demo', edges);
  assert.ok(edges.some(l => l.startsWith('#challenge pass car_start_up ')));
  assert.equal(edges.at(-1), '#challenge exit car_start_up');
  assert.deepEqual(errors, []);
}

async function main() {
  const peer = await serve('../sloppycan'), game = await serve('build/web');
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM, args: ['--enable-unsafe-swiftshader'] });
  try {
    const page = await browser.newPage({ viewport: { width: 1100, height: 720 } });
    await drive(page, peer, game);
  } finally {
    await browser.close();
  }
}

main().catch(e => { console.error(e); process.exitCode = 1; })
  .finally(() => servers.forEach(s => s.close()));
