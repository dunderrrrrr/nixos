#!/bin/sh
set -eu

BRYGGJAKT_ROOT="/home/emil/projects/bryggjakt"

RCLONE_BUCKET="bryggjakt-backups"
RETAIN_AGE="14d"

export RCLONE_CONFIG_S3_TYPE="s3"
export RCLONE_CONFIG_S3_PROVIDER="AWS"
export RCLONE_CONFIG_S3_REGION="eu-central-1"

TEMP_PATH=$(mktemp -d)
trap 'rm -rf "$TEMP_PATH"' EXIT

TIMESTAMP=$(date +%Y%m%d-%H%M%S)

echo "📥 Dumping database: bryggjakt"
docker compose --project-directory "$BRYGGJAKT_ROOT" exec -T db \
  pg_dump -U bryggjakt -d bryggjakt --format=custom \
  > "$TEMP_PATH/bryggjakt-db-$TIMESTAMP.dump"

echo "📥 Compressing: $BRYGGJAKT_ROOT"
tar czf "$TEMP_PATH/bryggjakt-root-$TIMESTAMP.tar.gz" \
  --exclude=.venv --exclude=__pycache__ "$BRYGGJAKT_ROOT"

echo "⏩ Uploading to s3://$RCLONE_BUCKET"
rclone copy "$TEMP_PATH" "s3:$RCLONE_BUCKET"

echo "🧹 Enforcing retention: deleting backups older than $RETAIN_AGE"
rclone delete --min-age "$RETAIN_AGE" "s3:$RCLONE_BUCKET"

echo "🏁 Backup completed!"
