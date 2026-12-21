#!/usr/bin/env bash
# 健康检查：容器状态 + 本地端口探活（不依赖公网域名）。
set -uo pipefail
cd "$(dirname "$0")/.."
docker compose ps
code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 http://127.0.0.1:3000/ || echo 000)"
echo "new-api local http: ${code}"
if [ "$code" = "000" ]; then
  echo "FAIL: new-api 未响应，看日志：docker compose logs --tail=100 new-api"
  exit 1
fi
echo "OK"
