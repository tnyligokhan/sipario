# Ruflo — Claude Code Configuration

## Rules

- Do what has been asked; nothing more, nothing less
- NEVER create files unless absolutely necessary — prefer editing existing files
- NEVER create documentation files unless explicitly requested
- NEVER save working files or tests to root — use `/src`, `/tests`, `/docs`, `/config`, `/scripts`
- ALWAYS read a file before editing it
- NEVER commit secrets, credentials, or .env files
- NEVER add a `Co-Authored-By` trailer to user commits unless this project's `.claude/settings.json` has `attribution.commit` set (#2078). The Claude Code Bash tool may suggest one in its default commit-message template — ignore it. `Co-Authored-By` is semantic authorship attribution under git/GitHub convention; the tool is the facilitator, not a co-author.
- Keep files under 500 lines — **yalnız `lib/` (üretim kodu) için.** Test dosyalarına
  UYGULANMAZ (karar 2026-08-17): test dosyası baştan sona değil grup grup okunur, bölmenin
  kazancı kozmetik, riski test kaybıdır. Uzun test dosyası "kod borcu" listesine YAZILMAZ.
- **Yeni yazılan her şey OOP kurallarına uygun olur — test dosyaları dahil** (karar 2026-08-17).
  Durum ve onun üzerinde işleyen davranış aynı nesnede kapsüllenir; dışarıya dar bir yüzey
  açılır. Testte karşılığı FİKSTÜR SINIFIDIR (`test/support/*` deseni), her dosyaya kopyalanan
  yardımcı kapanışlar değil. ⚠️ **GERİYE DÖNÜK DEĞİLDİR:** mevcut kod olduğu gibi kalır, toplu
  dönüştürme YAPILMAZ. Mevcut bir dosyaya satır eklerken o dosyanın kendi kalıbı korunur —
  yarı dönüşmüş dosya iki kalıbı bir arada taşıdığı için ikisinden de kötüdür.
- Validate input at system boundaries

## Agent Comms (SendMessage-First Coordination)

Named agents coordinate via `SendMessage`, not polling or shared state.

```
Lead (you) ←→ architect ←→ developer ←→ tester ←→ reviewer
              (named agents message each other directly)
```

### Spawning a Coordinated Team

```javascript
// ALL agents in ONE message, each knows WHO to message next
Agent({ prompt: "Research the codebase. SendMessage findings to 'architect'.",
  subagent_type: "researcher", name: "researcher", run_in_background: true })
Agent({ prompt: "Wait for 'researcher'. Design solution. SendMessage to 'coder'.",
  subagent_type: "system-architect", name: "architect", run_in_background: true })
Agent({ prompt: "Wait for 'architect'. Implement it. SendMessage to 'tester'.",
  subagent_type: "coder", name: "coder", run_in_background: true })
Agent({ prompt: "Wait for 'coder'. Write tests. SendMessage results to 'reviewer'.",
  subagent_type: "tester", name: "tester", run_in_background: true })
Agent({ prompt: "Wait for 'tester'. Review code quality and security.",
  subagent_type: "reviewer", name: "reviewer", run_in_background: true })

// Kick off the pipeline
SendMessage({ to: "researcher", summary: "Start", message: "[task context]" })
```

### Patterns

| Pattern | Flow | Use When |
|---------|------|----------|
| **Pipeline** | A → B → C → D | Sequential dependencies (feature dev) |
| **Fan-out** | Lead → A, B, C → Lead | Independent parallel work (research) |
| **Supervisor** | Lead ↔ workers | Ongoing coordination (complex refactor) |

### Rules

- ALWAYS name agents — `name: "role"` makes them addressable
- ALWAYS include comms instructions in prompts — who to message, what to send
- Spawn ALL agents in ONE message with `run_in_background: true`
- After spawning: STOP, tell user what's running, wait for results
- NEVER poll status — agents message back or complete automatically

## Swarm & Routing

### Config
- **Topology**: hierarchical-mesh (anti-drift)
- **Max Agents**: 5
- **Memory**: hybrid
- **HNSW**: Enabled
- **Neural**: Enabled

```bash
npx @claude-flow/cli@latest swarm init --topology hierarchical --max-agents 8 --strategy specialized
```

### Agent Routing

| Task | Agents | Topology |
|------|--------|----------|
| Bug Fix | researcher, coder, tester | hierarchical |
| Feature | architect, coder, tester, reviewer | hierarchical |
| Refactor | architect, coder, reviewer | hierarchical |
| Performance | perf-engineer, coder | hierarchical |
| Security | security-architect, auditor | hierarchical |

### When to Swarm
- **YES**: 3+ files, new features, cross-module refactoring, API changes, security, performance
- **NO**: single file edits, 1-2 line fixes, docs updates, config changes, questions

### 3-Tier Model Routing

| Tier | Handler | Use Cases |
|------|---------|-----------|
| 1 | Agent Booster (WASM) | Simple transforms — skip LLM, use Edit directly |
| 2 | Haiku | Simple tasks, low complexity |
| 3 | Sonnet/Opus | Architecture, security, complex reasoning |

## Memory & Learning

### Before Any Task
```bash
npx @claude-flow/cli@latest memory search --query "[task keywords]" --namespace patterns
npx @claude-flow/cli@latest hooks route --task "[task description]"
```

### After Success
```bash
npx @claude-flow/cli@latest memory store --namespace patterns --key "[name]" --value "[what worked]"
npx @claude-flow/cli@latest hooks post-task --task-id "[id]" --success true --store-results true
```

### MCP Tools (use `ToolSearch("keyword")` to discover)

| Category | Key Tools |
|----------|-----------|
| **Memory** | `memory_store`, `memory_search`, `memory_search_unified` |
| **Bridge** | `memory_import_claude`, `memory_bridge_status` |
| **Swarm** | `swarm_init`, `swarm_status`, `swarm_health` |
| **Agents** | `agent_spawn`, `agent_list`, `agent_status` |
| **Hooks** | `hooks_route`, `hooks_post-task`, `hooks_worker-dispatch` |
| **Security** | `aidefence_scan`, `aidefence_is_safe`, `aidefence_has_pii` |
| **Hive-Mind** | `hive-mind_init`, `hive-mind_consensus`, `hive-mind_spawn` |

### Background Workers

| Worker | When |
|--------|------|
| `audit` | After security changes |
| `optimize` | After performance work |
| `testgaps` | After adding features |
| `map` | Every 5+ file changes |
| `document` | After API changes |

```bash
npx @claude-flow/cli@latest hooks worker dispatch --trigger audit
```

## Agents

**Core**: `coder`, `reviewer`, `tester`, `planner`, `researcher`
**Architecture**: `system-architect`, `backend-dev`, `mobile-dev`
**Security**: `security-architect`, `security-auditor`
**Performance**: `performance-engineer`, `perf-analyzer`
**Coordination**: `hierarchical-coordinator`, `mesh-coordinator`, `adaptive-coordinator`
**GitHub**: `pr-manager`, `code-review-swarm`, `issue-tracker`, `release-manager`

Any string works as a custom agent type.

## Build & Test

- ALWAYS run tests after code changes
- ALWAYS verify build succeeds before committing

```bash
npm run build && npm test
```

## CLI Quick Reference

```bash
npx @claude-flow/cli@latest init --wizard           # Setup
npx @claude-flow/cli@latest swarm init --v3-mode     # Start swarm
npx @claude-flow/cli@latest memory search --query "" # Vector search
npx @claude-flow/cli@latest hooks route --task ""    # Route to agent
npx @claude-flow/cli@latest doctor --fix             # Diagnostics
npx @claude-flow/cli@latest security scan            # Security scan
npx @claude-flow/cli@latest performance benchmark    # Benchmarks
```

26 commands, 140+ subcommands. Use `--help` on any command for details.

## Setup

```bash
claude mcp add claude-flow -- npx -y ruflo@latest mcp start
npx ruflo@latest doctor --fix
```

> The background `daemon` is optional. It runs interval workers that each spawn
> a headless `claude` session, so it consumes tokens continuously. Start it only
> if you want those sweeps: `npx ruflo@latest daemon start` (self-stops after 12h
> by default; `--ttl 0` to disable, `daemon status --all` to audit running daemons).

**Agent tool** handles execution (agents, files, code, git). **MCP tools** handle coordination (swarm, memory, hooks). **CLI** is the same via Bash.

## Proje
BRIEF.md bu projenin tek kaynağıdır — önce onu oku.
Sonra DECISIONS.md'yi (verilmiş kararlar ve gerekçeleri — bunları yeniden tartışma)
ve PLAN.md'yi (yol haritası + güncel durum + sıradaki işler) oku.
Kullanıcı "vardiyaya başlıyorum" (ya da benzeri bir açılış) dediğinde:
PLAN.md'deki "🔻 VARDİYA DEVİR NOTU" ve "SIRADAKİ İŞLER" bölümlerini oku ve
ÖZETİNİ İLK MESAJINDA sun — ne yapıldı, ne yapılmadı, sıradaki en kritik işler.
Eski devir notları `docs/arsiv/PLAN-2026-07-11.md`, 2026-11 öncesi kararlar
`docs/arsiv/DECISIONS-2026-07-10.md` dosyasındadır. Arşivdeki kararlar geçerlidir: bir konuda
karar vermeden önce orada da `grep` ile ara. Yeni devir notu ve karar her zaman kökteki dosyalara yazılır.
Mimar sensin: şemayı, stack'i, planı sen kur.
Sadece ilk planı onaya sun; onaydan sonra karar sorma.
Önemli kararları DECISIONS.md'nin SONUNA tek satır yaz (otomatik commit mesajı son satırı alır).
Vardiya/oturum sonunda PLAN.md'nin "Güncel durum" bölümünü güncelle.
Bu projede iki geliştirici nöbetleşe çalışır; sohbet geçmişi paylaşılmaz —
depodaki bu üç dosya ortak hafızadır, güncel tutulmaları pazarlıksızdır.
Benimle Türkçe konuş.

## Sürümleme — SemVer, İKİ AYRI HAT (kural, 2026-08-09)

**İki bağımsız sürüm vardır ve birbirine bağlanmaz:**

| Hat | Kaynak (tek doğru yer) | Neyi anlatır |
|-----|------------------------|--------------|
| **Uygulama** | `apps/mobile/pubspec.yaml` → `version:` | Bayinin telefonundaki sürüm |
| **API** | `apps/api/config/app.php` → `'version'` | Sunucudaki sözleşmenin sürümü |

Aynı anda değişebilirler, ama **aynı numarayı taşımak zorunda değiller** — birini diğerine
eşitlemek, ikisinden birinin sürüm numarasını anlamsız kılar.

### Artırma kuralı (MAJOR.MINOR.PATCH)

Bu projede sürümün anlamı **istemci–sunucu sözleşmesidir**, kod büyüklüğü değil:

- **MAJOR** — eski istemci yeni sunucuyla ÇALIŞAMAZ (alan/uç nokta kaldırıldı, anlamı değişti,
  zorunlu alan eklendi). ⚠️ Bu projede MAJOR bir olaydır: uygulama offline-first çalışır ve
  telefonlar günlerce eski sürümde kalabilir (ölçüldü: `main` bir ara `dev`'in 41 commit
  gerisindeydi). MAJOR atmadan önce eski istemcinin ne yapacağı YAZILI olarak kararlaştırılır.
- **MINOR** — geriye dönük uyumlu yeni davranış/alan/ekran. Eski istemci çalışmaya devam eder.
- **PATCH** — davranış değiştirmeyen düzeltme.

**Sürüm numarası iş başına DEĞİL, yayın günü BİR KEZ artar** (kural, 2026-12-11 — aşağıdaki
bölüm). Arada "neyin ne zaman yapıldığı" sürüm numarasıyla değil yayınlanmamış notlarla izlenir.

### Derleme numarası (`+N`) SÜRÜM DEĞİLDİR — silme

`+N` ve Android `versionCode` insana bir şey anlatmaz; **makinenin karşılaştırma anahtarıdır**
ve üçü birden buna dayanır: (1) Play daha küçük `versionCode`lu yüklemeyi reddeder, (2) uygulama
içi güncelleme "uzaktaki benden yeni mi?" sorusunu tam sayı karşılaştırmasıyla çözer, (3) ABI
sapması yüzünden `versionCode` güvenilmezdir, bu yüzden gerçek anahtar
`--dart-define=SIPARIO_YAPIM=<git commit sayısı>` ile geçilir.

Yani: **SemVer insan içindir, derleme numarası makine içindir.** İkisi bir arada yaşar;
SemVer'e geçmek derleme numarasını kaldırmak DEĞİLDİR. `pubspec.yaml`'daki `+1` CI tarafından
ezilir, elle güncellenmez.

### 🔴 SÜRÜM YAYIN GÜNÜ ARTAR — arada NOT BİRİKİR (kural, 2026-12-11; 2026-08-13 ve 2026-09-30 kurallarının yerini alır)

**Neden değişti:** eski kural ("her iş bitince sürüm artar") `dev`de numara harcıyordu ve sahaya
SIÇRAMA olarak iniyordu. Ölçüldü (2026-12-11): saha 1.17.0 / API 1.31.2'deyken dev 1.33.0 / API
1.36.0'a varmıştı; bayi aradaki 15 sürümü hiç görmeden 1.17'den 1.33'e atlayacaktı. Yaygın
uygulama (release-please, Apple'ın sürüm/derleme ayrımı) da budur: bir yayının bütün deneme
derlemeleri aynı numarayı taşır, numara yayında artar. Kullanıcı kararıyla dev'in numaraları
canlıya geri çekildi (uygulama 1.17.0, API 1.31.2); aradaki her şey yayınlanmamış sayılır.

**Kullanıcıya görünen bir iş, yayınlanmamış notu yazılmadan BİTMİŞ SAYILMAZ** (eski kuralın
özü korunur — "neyin ne zaman yapıldığı" kaybolmaz, yalnız yeri değişti):

1. Mobil: `lib/guncelleme/surum_notlari.dart` → `kYayinlanmamis` listesinin SONUNA bayi dilinde
   madde(ler) ekle. `pubspec.yaml`'a DOKUNMA. (Dil ve mağaza taraması bu listeyi de tarar.)
2. API: sözleşme değiştiyse `apps/api/config/app.php` → "YAYINLANMAMIŞ" bölümünün sonuna paragraf
   ekle. `'version'`a DOKUNMA. İki hat bağımsızdır.
3. Yalnız iç düzenleme (kullanıcı farkı görmüyor) not almaz.

**Yayın günü (dev → main, YALNIZ kullanıcı "yayına al" dediğinde) — sırasıyla:**

1. Artış türünü seç: yayınlanmamışlarda yeni ekran/akış/davranış/yetki değişikliği varsa
   **MINOR**, yalnız görünen hata/metin/yerleşim onarımı varsa **PATCH**, eski istemci yeni
   sunucuyla çalışamıyorsa **MAJOR** — önce yazılı karar (offline-first: telefonlar günlerce
   eski sürümde kalır).
2. Mobil: `kYayinlanmamis` maddelerini `kSurumNotlari`nın EN ÜSTÜNE yeni bir `SurumNotu`
   olarak taşı (yayın tarihiyle; tekrar eden/üstü yazılmış maddeleri birleştir), listeyi boşalt,
   `pubspec.yaml` → `version:`ı o numaraya çek. (`surum_notlari_test.dart` en üstteki kaydın
   pubspec ile aynı olmasını zorlar.)
3. API: YAYINLANMAMIŞ bölümünü tek bir sürüm başlığına çevir, `'version'`ı artır.
4. dev → main birleştir. Canlı derlenir, saha APK'sı derlenir.
5. Etiket koy: `mobil-v1.18.0`, `api-v1.32.0` biçiminde.

**Deneme (test) kanalı:** dev'deki ardışık APK'lar aynı sürüm adını taşır; ayırt etmek için
`mobil-apk.yml` deneme kanalında `surum.json`daki adı "1.17.0 (812)" biçiminde yapımla yazar
(bant ve Hakkında ekranı aynı biçimi gösterir). Saha kanalında ad yalnız sürümdür.

Otomatik commit kancası (`scripts/quality-gate-commit.ps1`) `apps/mobile/lib/**` dokunulan her
commit'in gövdesine `SURUM:` satırını yazar ve yayınlanmamış madde sayısını ekler. Kanca
**bloklamaz** — yalnız izi `git log`'da GÖRÜNÜR kılar.

## Hız ve veritabanı denetimi — PAZARLIKSIZ (kural, 2026-12-10)

**Ölçü hacmi küçük test veritabanı değil, sahadaki büyük bayidir:** 10.000 müşteri,
2.000 sipariş, 4.000 defter kaydı, 3.000 çağrı. 3-5 satırlık testte her sorgu hızlıdır; bu
yüzden hız ancak bu hacimde ölçülür.

Bu kural bir kez çiğnendi ve bedeli ölçüldü (2026-12-10, Galaxy S24 FE, 1.32.0): Müşteriler
sekmesi **6,8 sn**, Siparişler 1-1,6 sn'de açılıyordu ve her sekme dönüşü sıfırdan yükleniyordu.
Sebepler: birleştirme kolonlarında dizin yoktu (müşteri başına sipariş/adres tablosunun tamamı
taranıyordu), 500 kartlık liste tek seferde kuruluyordu, 10 bin müşteri tek sorguda okunuyordu.
1942 yeşil testin hiçbiri görmedi.

### Kurallar

1. **Dizinsiz birleştirme/süzgeç yok.** Bir sorgu bir kolonla JOIN, WHERE ya da alt sorgu
   ilişkisi kuruyorsa o kolonun dizini AYNI işte eklenir: ilgili tablo sınıfına `@TableIndex`
   + `dart run build_runner build --force-jit`. Kurulum her açılışta `IF NOT EXISTS` ile yapılır
   (`lib/data/sorgu_dizinleri.dart`) — göç merdivenine adım yazılmaz.
2. **Yasak planlar:** geçici dizin (`AUTOMATIC`), korelasyonlu alt sorguda tablo taraması,
   birleştirmenin iç döngüsünde tablo taraması. `test/veri/sorgu_plani_test.dart` bunları kırmızıyla
   durdurur.
3. **Her ekran sorgusu denetim listesindedir.** `lib/` altına yazılan her üst düzey `watch*`
   fonksiyonu `test/veri/sorgu_plani_test.dart` içindeki `_ekranSorgulari`na eklenir; eklenmezse
   KAPSAM testi kırmızı verir. Listeye eklemek = sorguyu yük hacminde plan + süre (PC'de
   400 ms) denetiminden geçirmek.
4. **Büyük liste tembel kurulur:** sınırsız uzayan liste `ListView(children:)`, `Column` ya da
   `for` ile tek seferde kurulmaz — `ListView.builder` / `SliverList` kullanılır.
5. **Büyük tablo sayfalı okunur:** müşteri/sipariş/defter gibi binlerce satırlık tablo ekrana
   tek sorguda gelmez; `limit` ile sayfa sayfa okunur, sayı gerekiyorsa ayrı `COUNT` sorgusu.
6. **Akış ekranda bir kez kurulur:** `build` içinde yeni `watch*` akışı yaratılmaz (her kare
   yeniden abonelik = sorgu yeniden koşar); akış durumda tutulur, yalnız girdisi değişince
   yenilenir. Kabuk sekmeleri canlı kalır (`home_shell_govde.dart`) — sekmeyi her dönüşte
   sıfırdan kuran bir yapıya geri dönülmez.
7. **Hissedilir değişiklik telefonda ölçülür.** Liste, sekme ya da ana sorguya dokunan işte
   ölçüm cihazda yapılır ve sayı raporda yazılır (yöntem: dokun → `adb screencap` döngüsünde
   ekranın dolduğu anı yakala). "Testler yeşil" hız kanıtı değildir.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- When graphify-out/graph.json exists, run `graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.
