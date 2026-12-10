#!/usr/bin/env node
// Rend chaque section entre repères d'un projet KH Music Pro (.khm) en boucle de jeu, sans écran,
// avec le même code que l'export V38 « chaque section entre repères » + « boucle pour jeu vidéo »
// (renderOffline sur la section, queue repliée sur le début) ; un WAV 16 bits par section :
// <projet>_<section>.wav. KH Music Pro 0.38 au moins (window.kh.v38).
// Différence voulue avec le bouton de l'appli : chaque section est rendue SEULE (les notes des
// autres sections retirées). En 0.38, le rendu d'une plage garde ce qui la précède (réverb, notes
// tenues de la section d'avant) : la boucle de nuit commençait par la fin du jour, et chaque tour
// de boucle claquait à la reprise (mesuré le 10 décembre : saut de 0,04 contre 0,002).
//
// Usage : node tools/audio/rendre_sections.cjs <dossier de kh-music-pro construit> <sortie> <a.khm>…
// Prérequis : `npm ci && npx vite build` dans kh-music-pro (dossier dist/).
'use strict';
const path = require('path'), fs = require('fs'), http = require('http');
const [khmp, outDir, ...files] = process.argv.slice(2);
if (!khmp || !outDir || !files.length) { console.error('Usage : rendre_sections.cjs <kh-music-pro> <sortie> <a.khm>…'); process.exit(2); }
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
    const parts = await page.evaluate(async () => {
      const p = window.kh.S.project, out = [];
      // Projet réduit à la section : notes et frappes hors de [from, to[ retirées (pas absolus).
      const only = (sec) => {
        const q = JSON.parse(JSON.stringify(p));
        for (const t of q.tracks) for (const c of t.clips || []) {
          const at = s => c.start + s - (c.offset || 0), inside = s => at(s) >= sec.from && at(s) < sec.to;
          if (c.notes) c.notes = c.notes.filter(n => inside(n.s));
          if (c.drums) c.drums = c.drums.map(row => row.map((v, s) => (inside(s) ? v : 0)));
        }
        return q;
      };
      for (const sec of window.kh.v38.markerSections(p)) {
        const b = await window.kh.renderOffline(only(sec), true, { tail: true, rate: p.exp?.rate ?? 44100, loop: true, from: sec.from, to: sec.to });
        const u8 = new Uint8Array(await window.kh.encodeWav(b, 16).arrayBuffer());
        let s = ''; for (let i = 0; i < u8.length; i += 0x8000) s += String.fromCharCode.apply(null, u8.subarray(i, i + 0x8000));
        out.push({ name: sec.name, b64: btoa(s) });
      }
      return out;
    });
    if (!parts.length) throw new Error(`${file} : aucun repère, aucune section`);
    for (const part of parts) {
      const out = path.join(outDir, `${name}_${part.name}.wav`);
      fs.writeFileSync(out, Buffer.from(part.b64, 'base64'));
      console.log(out);
    }
    console.log(`${name} : ${parts.length} sections (${((Date.now() - t0) / 1000).toFixed(1)} s de rendu)`);
  }
  await browser.close(); srv.close();
})().catch(e => { console.error(e); process.exit(1); });
