#!/usr/bin/env bash
# ══════════════════════════════════════════════════════════════════════════════
#  Sipario — Günlük PostgreSQL yedekleme betiği
# ══════════════════════════════════════════════════════════════════════════════
#
#  Bu betik backup sidecar container'ında çalışır (postgres:16 imajı).
#  pg_dump ile günlük tam yedek alır ve eski yedekleri saklama politikasına
#  göre temizler.
#
#  ZAMANLAMA: her gün YEDEK_SAATI'nde (varsayılan 01:00, Europe/Istanbul).
#    Kap açılırken son 24 saatte yedek yoksa hemen bir yedek alınır; varsa
#    alınmaz — her deploy'da ek döküm alıp saklama penceresini kaydırmasın.
#
#  SAKLAMA (yaşa göre; her klasörün EN YENİ dosyası asla silinmez — döküm
#  durursa elde son yedek kalsın):
#    Yerel:  günlük 7, haftalık 35, aylık 186 gün
#    R2:     günlük 30, haftalık 120, aylık 400 gün
#    Haftalık kopya Pazar, aylık kopya ayın 1'i alınır (TR saatine göre).
#
#  ORTAM DEĞİŞKENLERİ (docker-compose.prod.yml'den gelir):
#    PGHOST, PGUSER, PGPASSWORD, PGDATABASE, TZ, YEDEK_SAATI
#
#  YEDEK FORMATI: /backups/daily/sipario_YYYYMMDD_HHMMSS.sql.gz
#
#  MAKİNE DIŞI KOPYA (Cloudflare R2) — isteğe bağlı:
#    R2_ENDPOINT, R2_BUCKET, R2_PREFIX, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY
#    Hepsi doluysa her yedek r2:<bucket>/<prefix>/{daily,weekly,monthly}/ altına
#    KOPYALANIR (sync DEĞİL: yerel hacim boşalırsa uzak kopya silinmez).
#    Yükleme hatası döngüyü DURDURMAZ — yerel yedek her koşulda alınır.
# ══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

export TZ="${TZ:-Europe/Istanbul}"
YEDEK_SAATI="${YEDEK_SAATI:-01:00}"

BACKUP_DIR="/backups"
DAILY_DIR="${BACKUP_DIR}/daily"
WEEKLY_DIR="${BACKUP_DIR}/weekly"
MONTHLY_DIR="${BACKUP_DIR}/monthly"

# Saklama süreleri (gün)
DAILY_KEEP_DAYS=7
WEEKLY_KEEP_DAYS=35
MONTHLY_KEEP_DAYS=186
R2_DAILY_KEEP_DAYS=30
R2_WEEKLY_KEEP_DAYS=120
R2_MONTHLY_KEEP_DAYS=400

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S %Z')] $1"
}

# Dizinleri oluştur
mkdir -p "${DAILY_DIR}" "${WEEKLY_DIR}" "${MONTHLY_DIR}"

do_backup() {
    local timestamp
    timestamp=$(date '+%Y%m%d_%H%M%S')
    local filename="sipario_${timestamp}.sql.gz"
    local filepath="${DAILY_DIR}/${filename}"

    log "Yedekleme başlıyor: ${filename}"

    # pg_dump ile sıkıştırılmış tam yedek (--no-owner/--no-privileges KULLANILMAZ:
    # kullanıldığında sipario_login_lookup fonksiyonunun sipario_auth sahipliği ve
    # sipario_app/sipario_panel GRANT/REVOKE izinleri yedekten düşer ve geri yükleme
    # sonrası migrate yeniden koşmadığı için giriş/panel kırılır).
    if pg_dump --clean --if-exists | gzip > "${filepath}"; then
        local size
        size=$(du -h "${filepath}" | cut -f1)
        log "✅ Yedekleme tamamlandı: ${filename} (${size})"
    else
        log "❌ Yedekleme BAŞARISIZ!"
        rm -f "${filepath}"
        return 1
    fi

    r2_upload "${filepath}" daily

    # Haftalık kopya (Pazar günü ise)
    if [ "$(date '+%u')" -eq 7 ]; then
        cp "${filepath}" "${WEEKLY_DIR}/${filename}"
        log "📅 Haftalık kopya oluşturuldu"
        r2_upload "${filepath}" weekly
    fi

    # Aylık kopya (ayın 1'i ise)
    if [ "$(date '+%d')" = "01" ]; then
        cp "${filepath}" "${MONTHLY_DIR}/${filename}"
        log "📅 Aylık kopya oluşturuldu"
        r2_upload "${filepath}" monthly
    fi
}

# ── R2 yüklemesi ─────────────────────────────────────────────────────────────
# rclone uzak tanımı tamamen ortamdan kurulur (RCLONE_CONFIG_R2_*); diskte
# yapılandırma dosyası, dolayısıyla sızabilecek bir sır dosyası yoktur.
r2_enabled() {
    [ -n "${R2_ENDPOINT:-}" ] && [ -n "${R2_BUCKET:-}" ] && [ -n "${R2_PREFIX:-}" ] \
        && [ -n "${R2_ACCESS_KEY_ID:-}" ] && [ -n "${R2_SECRET_ACCESS_KEY:-}" ]
}

if r2_enabled; then
    export RCLONE_CONFIG_R2_TYPE=s3
    export RCLONE_CONFIG_R2_PROVIDER=Cloudflare
    export RCLONE_CONFIG_R2_ENDPOINT="${R2_ENDPOINT}"
    export RCLONE_CONFIG_R2_ACCESS_KEY_ID="${R2_ACCESS_KEY_ID}"
    export RCLONE_CONFIG_R2_SECRET_ACCESS_KEY="${R2_SECRET_ACCESS_KEY}"
    export RCLONE_CONFIG_R2_REGION=auto
    # Nesne düzeyinde yetkili token kova oluşturamaz/listeleyemez; kova zaten var.
    export RCLONE_CONFIG_R2_NO_CHECK_BUCKET=true
fi

r2_upload() {
    local filepath="$1" kind="$2"
    r2_enabled || return 0
    local target="r2:${R2_BUCKET}/${R2_PREFIX}/${kind}/"
    if rclone copy --retries 3 "${filepath}" "${target}"; then
        log "☁️  R2'ye yüklendi: ${R2_PREFIX}/${kind}/$(basename "${filepath}")"
    else
        log "❌ R2 yüklemesi BAŞARISIZ (${kind}) — yerel yedek duruyor"
    fi
    return 0
}

r2_cleanup() {
    r2_enabled || return 0
    local kind days
    for pair in "daily:${R2_DAILY_KEEP_DAYS}" "weekly:${R2_WEEKLY_KEEP_DAYS}" "monthly:${R2_MONTHLY_KEEP_DAYS}"; do
        kind="${pair%%:*}"; days="${pair##*:}"
        rclone delete --min-age "${days}d" "r2:${R2_BUCKET}/${R2_PREFIX}/${kind}/" \
            || log "⚠️  R2 temizliği başarısız (${kind})"
    done
    return 0
}

# Bir klasörde N günden eski yedekleri siler; en yeni dosyaya dokunmaz.
prune_dir() {
    local dir="$1" days="$2" label="$3" newest deleted=0 f
    newest=$(find "${dir}" -name "*.sql.gz" -type f | sort | tail -n 1)
    while IFS= read -r f; do
        [ -z "${f}" ] && continue
        [ "${f}" = "${newest}" ] && continue
        rm -f "${f}"
        deleted=$(( deleted + 1 ))
    done < <(find "${dir}" -name "*.sql.gz" -type f -mtime +"${days}")
    [ "${deleted}" -gt 0 ] && log "  ${label}: ${deleted} eski yedek silindi (>${days} gün)"
    return 0
}

cleanup() {
    log "Eski yedekler temizleniyor..."
    prune_dir "${DAILY_DIR}" "${DAILY_KEEP_DAYS}" "Günlük"
    prune_dir "${WEEKLY_DIR}" "${WEEKLY_KEEP_DAYS}" "Haftalık"
    prune_dir "${MONTHLY_DIR}" "${MONTHLY_KEEP_DAYS}" "Aylık"
}

run_cycle() {
    do_backup || log "❌ Bu turun yedeği alınamadı; bir sonraki saatte yeniden denenecek"
    cleanup
    r2_cleanup
}

# Bir sonraki YEDEK_SAATI'ne kalan saniye (bugün geçtiyse yarın).
seconds_until_next() {
    local now target
    now=$(date +%s)
    target=$(date -d "today ${YEDEK_SAATI}" +%s)
    if [ "${target}" -le "${now}" ]; then
        target=$(date -d "tomorrow ${YEDEK_SAATI}" +%s)
    fi
    echo $(( target - now ))
}

# ── Ana döngü ────────────────────────────────────────────────────────────────
log "Yedekleme servisi başladı (her gün ${YEDEK_SAATI}, ${TZ})"
log "Saklama: yerel ${DAILY_KEEP_DAYS}/${WEEKLY_KEEP_DAYS}/${MONTHLY_KEEP_DAYS} gün, R2 ${R2_DAILY_KEEP_DAYS}/${R2_WEEKLY_KEEP_DAYS}/${R2_MONTHLY_KEEP_DAYS} gün (günlük/haftalık/aylık)"
if r2_enabled; then
    log "Makine dışı kopya: R2 açık (${R2_BUCKET}/${R2_PREFIX})"
else
    log "⚠️  Makine dışı kopya KAPALI: R2_* değişkenleri eksik"
fi

# Açılışta yalnız son 24 saatte yedek yoksa hemen al.
if [ -z "$(find "${DAILY_DIR}" -name "*.sql.gz" -type f -mmin -1440 | head -n 1)" ]; then
    log "Son 24 saatte yedek yok — açılış yedeği alınıyor"
    run_cycle
else
    log "Son 24 saatte yedek var — açılış yedeği atlandı"
fi

while true; do
    wait_s=$(seconds_until_next)
    log "Sonraki yedek: $(date -d "@$(( $(date +%s) + wait_s ))" '+%Y-%m-%d %H:%M %Z') (${wait_s} sn sonra)"
    sleep "${wait_s}"
    run_cycle
done
