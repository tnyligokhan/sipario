// Prototipin (docs/tasarim/sipario-v2.html) ekranlarını 430x900 çerçevesiz çeker.
// Kullanım:  node scripts/prototip-cek.mjs <çıktı-dizini> ad=#hash [ad=#hash ...]
//   örnek:   node scripts/prototip-cek.mjs out bugun=#tab=home musteri=#page=customer:k4
// Senaryo paneli, telefon çerçevesi ve çentik gizlenir; uygulama ekranı tam görünümü doldurur.
// Hash kancaları prototipte yalnız açılışta okunur, bu yüzden her çekim ?v=N ile yeniden yüklenir.
import { spawn } from 'node:child_process';
import { mkdirSync, writeFileSync, mkdtempSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { tmpdir } from 'node:os';
import { pathToFileURL } from 'node:url';

const [out, ...pairs] = process.argv.slice(2);
if (!out || !pairs.length) {
  console.error('kullanım: node scripts/prototip-cek.mjs <çıktı-dizini> ad=#hash ...');
  process.exit(2);
}
mkdirSync(out, { recursive: true });

const CHROME = process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const PORT = 9300 + Math.floor(Math.random() * 500);
const PAGE = pathToFileURL(resolve('docs/tasarim/sipario-v2.html')).href;
const W = 430, H = 900;
const CSS = `
.stage{padding:0!important;min-height:0!important}
.stage>div>aside{display:none!important}
.stage>div{max-width:none!important;gap:0!important;display:block!important}
.stage>div>div{display:block!important}
[class*="max-w-[408px]"]{max-width:none!important;padding:0!important;border-radius:0!important;box-shadow:none!important;background:transparent!important}
[class*="rounded-[52px]"]{border-radius:0!important;height:${H}px!important;min-height:0!important}
[class*="w-[118px]"][class*="h-[34px]"]{display:none!important}
[class*="w-[134px]"][class*="h-[5px]"]{display:none!important}
`;

const profile = mkdtempSync(join(tmpdir(), 'prototip-cek-'));
const chrome = spawn(CHROME, [
  '--headless=new', '--disable-gpu', '--hide-scrollbars', `--remote-debugging-port=${PORT}`,
  `--user-data-dir=${profile}`, `--window-size=${W},${H}`, 'about:blank',
], { stdio: 'ignore' });

const sleep = ms => new Promise(r => setTimeout(r, ms));
async function target() {
  for (let i = 0; i < 50; i++) {
    try {
      const list = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json();
      const p = list.find(t => t.type === 'page');
      if (p) return p.webSocketDebuggerUrl;
    } catch (_) { /* tarayıcı henüz açılmadı */ }
    await sleep(200);
  }
  throw new Error('Chrome hata ayıklama ucu açılmadı');
}

class Cdp {
  constructor(url) { this.ws = new WebSocket(url); this.id = 0; this.wait = new Map(); this.events = []; }
  open() {
    return new Promise((ok, no) => {
      this.ws.onopen = ok; this.ws.onerror = no;
      this.ws.onmessage = m => {
        const d = JSON.parse(m.data);
        if (d.id && this.wait.has(d.id)) { this.wait.get(d.id)(d); this.wait.delete(d.id); } else if (d.method) this.events.push(d.method);
      };
    });
  }
  send(method, params = {}) {
    const id = ++this.id;
    this.ws.send(JSON.stringify({ id, method, params }));
    return new Promise(r => this.wait.set(id, d => r(d.result || d)));
  }
}

try {
  const cdp = new Cdp(await target());
  await cdp.open();
  await cdp.send('Page.enable');
  await cdp.send('Emulation.setDeviceMetricsOverride', { width: W, height: H, deviceScaleFactor: 1, mobile: true });
  let v = Date.now();
  for (const pair of pairs) {
    const at = pair.indexOf('=');
    const name = pair.slice(0, at), hash = pair.slice(at + 1);
    cdp.events = [];
    await cdp.send('Page.navigate', { url: `${PAGE}?v=${++v}${hash.startsWith('#') ? hash : '#' + hash}` });
    for (let i = 0; i < 100 && !cdp.events.includes('Page.loadEventFired'); i++) await sleep(100);
    await sleep(2500); // CDN betikleri, yazı tipi ve #scroll gecikmesi (400 ms)
    await cdp.send('Runtime.evaluate', { expression: `(()=>{const s=document.createElement('style');s.textContent=${JSON.stringify(CSS)};document.head.appendChild(s)})()` });
    await sleep(700);
    const shot = await cdp.send('Page.captureScreenshot', { format: 'png', clip: { x: 0, y: 0, width: W, height: H, scale: 1 } });
    writeFileSync(join(out, `${name}.png`), Buffer.from(shot.data, 'base64'));
    // Hata ayıklama: DEGERLENDIR ortam değişkenindeki ifade sayfada koşulur, sonucu basılır.
    if (process.env.DEGERLENDIR) {
      const r = await cdp.send('Runtime.evaluate', { expression: process.env.DEGERLENDIR, returnByValue: true });
      console.log(JSON.stringify(r.result && r.result.value));
    }
    console.log(`${name}.png  ${hash}`);
  }
  cdp.ws.close();
} finally {
  chrome.kill();
}
