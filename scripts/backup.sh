#!/usr/bin/env bash
# 备份：PostgreSQL dump + new-api data 目录。产物在 backups/，请异地同步。
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p backups
stamp="$(date +%Y%m%d-%H%M%S)"
docker exec new-api-postgres pg_dump -U root new-api > "backups/db-${stamp}.sql"
tar -czf "backups/data-${stamp}.tar.gz" data 2>/dev/null || echo "warn: data/ 不存在，跳过"
# 只保留最近 14 份数据库备份
ls -1t backups/db-*.sql 2>/dev/null | tail -n +15 | xargs -r rm -f
echo "backup done: backups/db-${stamp}.sql"
ls -lh "backups/db-${stamp}.sql"
