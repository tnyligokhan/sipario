// Prototipin kullandığı Lucide ikonlarını Flutter'a üretir.
// Kullanım (depo kökünden):  node scripts/lucide-ikonlari.mjs
// Girdi:  docs/tasarim/sipario-v2.html (ikon adları), https://unpkg.com/lucide-static@1.73.0 (SVG)
// Çıktı:  apps/mobile/lib/theme/lucide.dart — her ikon tek bir "d" metni; alt yollar `|` ile ayrılır
//         (SipIcon'un mevcut biçimi). Daire, elips, dikdörtgen, çizgi ve çoklu çizgi yola çevrilir.
// Sürüm prototipin yüklediği sürümle aynıdır (lucide@1.73.0); ikonlar o sürümde dondurulur.
import { readFileSync, writeFileSync } from 'node:fs';

const SURUM = '1.73.0';
const kaynak = readFileSync('docs/tasarim/sipario-v2.html', 'utf8');

const adlar = new Set();
const ekle = re => { for (const m of kaynak.matchAll(re)) for (const g of m.slice(1)) if (g) adlar.add(g); };
ekle(/\bn="([A-Z][A-Za-z0-9]+)"/g);
ekle(/["']([A-Z][a-z]+(?:[A-Z][a-z0-9]+)+)["']/g);
// Tek kelimelik adlar (Wallet, User, Bell…): Lucide'da olmayanlar (Türkçe sözcükler) 404 döner ve atlanır.
ekle(/["']([A-Z][a-z0-9]+)["']/g);
ekle(/\bicon="([A-Z][A-Za-z0-9]+)"/g);
ekle(/\b(?:icon|n)\s*:\s*\[?["']([A-Z][A-Za-z0-9]+)["']/g);
ekle(/\?\s*["']([A-Z][A-Za-z0-9]+)["']\s*:\s*["']([A-Z][A-Za-z0-9]+)["']/g);
for (const m of kaynak.matchAll(/n=\$\{\[([^\]]+)\]\}/g)) for (const x of m[1].matchAll(/["']([A-Z][A-Za-z0-9]+)["']/g)) adlar.add(x[1]);

const kebab = ad => ad.replace(/([a-z0-9])([A-Z])/g, '$1-$2').replace(/([A-Za-z])([0-9])/g, '$1-$2').toLowerCase();
const deve = ad => ad[0].toLowerCase() + ad.slice(1);
const sayi = v => Number(v);
const n = v => +sayi(v).toFixed(4);

function ogeyiYolaCevir(etiket, a) {
  switch (etiket) {
    case 'path': return a.d;
    case 'circle': {
      const cx = sayi(a.cx), cy = sayi(a.cy), r = sayi(a.r);
      return `M${n(cx - r)} ${n(cy)}a${n(r)} ${n(r)} 0 1 0 ${n(2 * r)} 0a${n(r)} ${n(r)} 0 1 0 ${n(-2 * r)} 0`;
    }
    case 'ellipse': {
      const cx = sayi(a.cx), cy = sayi(a.cy), rx = sayi(a.rx), ry = sayi(a.ry);
      return `M${n(cx - rx)} ${n(cy)}a${n(rx)} ${n(ry)} 0 1 0 ${n(2 * rx)} 0a${n(rx)} ${n(ry)} 0 1 0 ${n(-2 * rx)} 0`;
    }
    case 'rect': {
      const x = sayi(a.x ?? 0), y = sayi(a.y ?? 0), w = sayi(a.width), h = sayi(a.height);
      const r = Math.min(sayi(a.rx ?? a.ry ?? 0), w / 2, h / 2);
      if (!r) return `M${n(x)} ${n(y)}h${n(w)}v${n(h)}h${n(-w)}Z`;
      return `M${n(x + r)} ${n(y)}h${n(w - 2 * r)}a${n(r)} ${n(r)} 0 0 1 ${n(r)} ${n(r)}v${n(h - 2 * r)}` +
        `a${n(r)} ${n(r)} 0 0 1 ${n(-r)} ${n(r)}h${n(-(w - 2 * r))}a${n(r)} ${n(r)} 0 0 1 ${n(-r)} ${n(-r)}` +
        `v${n(-(h - 2 * r))}a${n(r)} ${n(r)} 0 0 1 ${n(r)} ${n(-r)}Z`;
    }
    case 'line': return `M${a.x1} ${a.y1}L${a.x2} ${a.y2}`;
    case 'polyline':
    case 'polygon': {
      const p = a.points.trim().split(/[\s,]+/);
      let d = `M${p[0]} ${p[1]}`;
      for (let i = 2; i < p.length; i += 2) d += `L${p[i]} ${p[i + 1]}`;
      return etiket === 'polygon' ? d + 'Z' : d;
    }
    default: return null;
  }
}

function svgCoz(svg) {
  const parcalar = [];
  for (const m of svg.matchAll(/<(path|circle|ellipse|rect|line|polyline|polygon)\b([^>]*?)\/?>/g)) {
    const a = {};
    for (const x of m[2].matchAll(/([a-zA-Z0-9-]+)="([^"]*)"/g)) a[x[1]] = x[2]; // x1, y1… rakamlı adlar dahil
    const d = ogeyiYolaCevir(m[1], a);
    if (d) parcalar.push(d);
  }
  return parcalar.join('|');
}

const bulunan = [], eksik = [];
for (const ad of [...adlar].sort()) {
  const url = `https://unpkg.com/lucide-static@${SURUM}/icons/${kebab(ad)}.svg`;
  const yanit = await fetch(url);
  if (!yanit.ok) { eksik.push(ad); continue; }
  const metin = await yanit.text();
  if (!metin.includes('<svg')) { eksik.push(ad); continue; }
  bulunan.push([ad, svgCoz(metin)]);
}

const satirlar = [
  '// ÜRETİLDİ — elle düzenlemeyin. Üretici: scripts/lucide-ikonlari.mjs',
  `// Kaynak: lucide-static ${SURUM} (ISC lisansı, lucide.dev) — prototipin yüklediği sürüm.`,
  '// Her değer SipIcon\'un beklediği biçimdedir: SVG "d" metni, alt yollar `|` ile ayrılır.',
  '// Daire, elips, dikdörtgen ve çizgi öğeleri yola çevrilmiştir. Çizgi kalınlığı 2 (Lucide varsayılanı).',
  '',
  '// ignore_for_file: constant_identifier_names',
  '',
  'abstract final class SipLucide {',
  ...bulunan.map(([ad, d]) => `  static const String ${deve(ad)} = '${d.replace(/'/g, "\\'")}';`),
  '',
  '  /// Prototipteki PascalCase adla erişim (ör. `SipLucide.hepsi[\'PhoneLog\']`).',
  '  static const Map<String, String> hepsi = {',
  ...bulunan.map(([ad]) => `    '${ad}': ${deve(ad)},`),
  '  };',
  '}',
  '',
];
writeFileSync('apps/mobile/lib/theme/lucide.dart', satirlar.join('\n'));
console.log(`${bulunan.length} ikon üretildi; Lucide'da bulunmayan ${eksik.length}: ${eksik.join(' ')}`);
