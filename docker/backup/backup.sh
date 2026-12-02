#!/usr/bin/env bash
# ══════════════════════════════════════════════════════════════════════════════
#  Sipario — Günlük PostgreSQL yedekleme betiği
# ══════════════════════════════════════════════════════════════════════════════
#
#  Bu betik backup sidecar container'ında çalışır (postgres:16 imajı).
#  pg_dump ile günlük tam yedek alır ve eski yedekleri saklama politikasına
#  göre temizler.
#
#  SAKLAMA POLİTİKASI:
#    - Günlük:  Son 7 gün korunur
#    - Haftalık: Son 4 Pazar günü korunur
#    - Aylık:   Son 6 ayın 1'i korunur
#
#  ORTAM DEĞİŞKENLERİ (docker-compose.prod.yml'den gelir):
#    PGHOST, PGUSER, PGPASSWORD, PGDATABASE
#
#  YEDEK FORMATI: /backups/daily/sipario_YYYYMMDD_HHMMSS.sql.gz
#
#  MAKİNE DIŞI KOPYA (Cloudflare R2) — isteğe bağlı:
#    R2_ENDPOINT, R2_BUCKET, R2_PREFIX, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY
#    Hepsi doluysa her yedek r2:<bucket>/<prefix>/{daily,weekly,monthly}/ altına
#    KOPYALANIR (sync DEĞİL: yerel hacim boşalırsa uzak kopya silinmez).
#    Uzak saklama yaşa göredir: günlük 30, haftalık 120, aylık 400 gün.
#    Yükleme hatası döngüyü DURDURMAZ — yerel yedek her koşulda alınır.
# ══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

BACKUP_DIR="/backups"
DAILY_DIR="${BACKUP_DIR}/daily"
WEEKLY_DIR="${BACKUP_DIR}/weekly"
MONTHLY_DIR="${BACKUP_DIR}/monthly"

# Saklama süreleri
DAILY_KEEP=7
WEEKLY_KEEP=4
MONTHLY_KEEP=6

# Yedekleme aralığı (saniye) — 24 saat
INTERVAL=86400

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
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
    if [ "$(date '+%d')" -eq 1 ] || [ "$(date '+%d')" = "01" ]; then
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
    local kind age
    for pair in daily:30d weekly:120d monthly:400d; do
        kind="${pair%%:*}"; age="${pair##*:}"
        rclone delete --min-age "${age}" "r2:${R2_BUCKET}/${R2_PREFIX}/${kind}/" \
            || log "⚠️  R2 temizliği başarısız (${kind})"
    done
    return 0
}

cleanup() {
    log "Eski yedekler temizleniyor..."

    # Günlük: DAILY_KEEP'ten eski olanları sil
    local count
    count=$(find "${DAILY_DIR}" -name "*.sql.gz" -type f | wc -l)
    if [ "${count}" -gt "${DAILY_KEEP}" ]; then
        find "${DAILY_DIR}" -name "*.sql.gz" -type f | sort | head -n -${DAILY_KEEP} | xargs rm -f
        log "  Günlük: $(( count - DAILY_KEEP )) eski yedek silindi"
    fi

    # Haftalık
    count=$(find "${WEEKLY_DIR}" -name "*.sql.gz" -type f | wc -l)
    if [ "${count}" -gt "${WEEKLY_KEEP}" ]; then
        find "${WEEKLY_DIR}" -name "*.sql.gz" -type f | sort | head -n -${WEEKLY_KEEP} | xargs rm -f
        log "  Haftalık: $(( count - WEEKLY_KEEP )) eski yedek silindi"
    fi

    # Aylık
    count=$(find "${MONTHLY_DIR}" -name "*.sql.gz" -type f | wc -l)
    if [ "${count}" -gt "${MONTHLY_KEEP}" ]; then
        find "${MONTHLY_DIR}" -name "*.sql.gz" -type f | sort | head -n -${MONTHLY_KEEP} | xargs rm -f
        log "  Aylık: $(( count - MONTHLY_KEEP )) eski yedek silindi"
    fi
}

# ── Ana döngü ────────────────────────────────────────────────────────────────
log "Yedekleme servisi başladı (aralık: ${INTERVAL}s)"
log "Saklama: ${DAILY_KEEP} günlük, ${WEEKLY_KEEP} haftalık, ${MONTHLY_KEEP} aylık"
if r2_enabled; then
    log "Makine dışı kopya: R2 açık (${R2_BUCKET}/${R2_PREFIX})"
else
    log "⚠️  Makine dışı kopya KAPALI: R2_* değişkenleri eksik"
fi

# İlk başlangıçta hemen bir yedek al
do_backup
cleanup
r2_cleanup

# Sonrasında döngüye gir
while true; do
    sleep "${INTERVAL}"
    do_backup
    cleanup
    r2_cleanup
done
