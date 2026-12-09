#!/usr/bin/env node
// Rend des projets KH Music Pro (.khm) en WAV sans écran, avec le même code que le bouton Exporter
// de l'appli (renderOffline : queue de 2,5 s, crêtes ramenées sous -0,3 dB, 16 bits).
// Le projet est ouvert par le champ « Ouvrir » de l'appli, comme le ferait Kevin.
//
// Usage : node tools/audio/rendre_khm.cjs <dossier de kh-music-pro construit> <sortie> <a.khm>…
// Prérequis : `npm ci && npx vite build` dans kh-music-pro (dossier dist/).
'use strict';
const path = require('path'), fs = require('fs'), http = require('http');
const [khmp, outDir, ...files] = process.argv.slice(2);
if (!khmp || !outDir || !files.length) { console.error('Usage : rendre_khm.cjs <kh-music-pro> <sortie> <a.khm>…'); process.exit(2); }
const { chromium } = require(require.resolve('playwright', { paths: [khmp, __dirname] }));
const DIST = path.join(khmp, 'dist');
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.mp3': 'audio/mpeg', '.svg': 'image/svg+xml', '.png': 'image/png', '.webmanifest': 'application/manifest+json', '.wasm': 'application/wasm' };

function serve() {
  const srv = http.createServer((req, res) => {
    let p = decodeURIComponent(req.url.split('?')[0]);
    if (p.startsWith('/kh-music-pro/')) p = p.slice('/kh-music-pro'.length);
    let f = path.join(DIST, p === '/' ? 'index.html' : p);
    if (!f.startsWith(DIST) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) f = path.join(DIST, 'index.html');
    res.writeHead(200, { 'Content-Type': TYPES[path.extname(f)] || 'application/octet-stream' });
    fs.createReadStream(f).pipe(res);
  });
  return new Promise(r => srv.listen(0, '127.0.0.1', () => r(srv)));
}

(async () => {
  fs.mkdirSync(outDir, { recursive: true });
  const srv = await serve(), port = srv.address().port;
  const exe = process.env.PW_CHROMIUM || undefined;
  const browser = await chromium.launch({ executablePath: exe, args: ['--autoplay-policy=no-user-gesture-required'] });
  const page = await browser.newPage();
  page.on('pageerror', e => console.error('page :', e.message));
  await page.goto(`http://127.0.0.1:${port}/`);
  await page.waitForFunction(() => window.kh && window.kh.S, null, { timeout: 60000 });
  await page.waitForSelector('#fProj', { state: 'attached', timeout: 60000 });
  for (const file of files) {
    const name = path.basename(file, '.khm'), want = JSON.parse(fs.readFileSync(file, 'utf8')).project.name;
    await page.setInputFiles('#fProj', path.resolve(file));
    await page.waitForFunction(n => window.kh.S.project.name === n, want, { timeout: 30000 });
    const t0 = Date.now();
    const b64 = await page.evaluate(async () => {
      const p = window.kh.S.project, b = await window.kh.renderOffline(p, true, { rate: p.exp?.rate ?? 44100 });
      const blob = window.kh.encodeWav(b, 16), u8 = new Uint8Array(await blob.arrayBuffer());
      let s = ''; for (let i = 0; i < u8.length; i += 0x8000) s += String.fromCharCode.apply(null, u8.subarray(i, i + 0x8000));
      return btoa(s);
    });
    const out = path.join(outDir, `${name}.wav`);
    fs.writeFileSync(out, Buffer.from(b64, 'base64'));
    console.log(`${out} (${((Date.now() - t0) / 1000).toFixed(1)} s de rendu)`);
  }
  await browser.close(); srv.close();
})().catch(e => { console.error(e); process.exit(1); });
