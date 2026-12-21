#!/usr/bin/env bash
# 更新：先备份，再拉新镜像重启。升级会跑数据库迁移，备份失败就中止。
set -euo pipefail
cd "$(dirname "$0")/.."
./scripts/backup.sh
docker compose pull
docker compose up -d
docker compose ps
echo "更新完成。看日志：docker compose logs -f new-api"
