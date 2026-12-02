FROM postgres:16

# Makine dışı kopya için rclone (Cloudflare R2, S3 uyumlu). Ayarlar ortamdan gelir,
# yapılandırma dosyası yoktur — bkz. backup.sh "R2 yüklemesi".
# Debian paketi (1.60) KULLANILMAZ: R2'de ilk yüklemede 501 NotImplemented alıp
# yeniden denemeyle geçiyordu (ölçüldü 2026-12-02). Resmî imajın statik ikilisi alınır.
COPY --from=rclone/rclone:1.68 /usr/local/bin/rclone /usr/local/bin/rclone
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates tzdata \
    && rm -rf /var/lib/apt/lists/*

# Yedekleme betiğini imajın içine göm (Coolify bind-mount sorununu çözer)
COPY docker/backup/backup.sh /scripts/backup.sh
RUN chmod +x /scripts/backup.sh

ENTRYPOINT ["/bin/bash"]
CMD ["/scripts/backup.sh"]
