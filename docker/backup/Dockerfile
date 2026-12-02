FROM postgres:16

# Makine dışı kopya için rclone (Cloudflare R2, S3 uyumlu). Ayarlar ortamdan gelir,
# yapılandırma dosyası yoktur — bkz. backup.sh "R2 yüklemesi".
RUN apt-get update \
    && apt-get install -y --no-install-recommends rclone ca-certificates tzdata \
    && rm -rf /var/lib/apt/lists/*

# Yedekleme betiğini imajın içine göm (Coolify bind-mount sorununu çözer)
COPY docker/backup/backup.sh /scripts/backup.sh
RUN chmod +x /scripts/backup.sh

ENTRYPOINT ["/bin/bash"]
CMD ["/scripts/backup.sh"]
