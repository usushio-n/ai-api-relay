# AGENTS.md — 给维护这个仓库的 agent

接手先读本文件和 README.md，再动手。仓库主人：森森（GitHub: usushio-n）。

## 项目定位

AI API 中转站（分发站）的部署与运营仓库。底座是开源网关 New API，
本仓库只有配置、脚本、文档。目标是功能全面、能商业化、维护成本最低。

## 硬规则

1. **不改 New API 源码、不 fork**。需要新功能先查 New API 后台配置和官方文档，
   配置能解决的绝不写代码；确需改源码时先向主人说明 AGPLv3 义务并等批准。
2. **密钥永不进仓库**：`.env`、上游 API Key、管理员密码、CDK 明文清单
   都不提交、不贴进聊天和文档。只提交 `.env.example` 模板。
3. **运行时数据不进仓库**：`data/`、`pgdata/`、`redisdata/`、`logs/`、
   `backups/`、`caddydata/` 已在 `.gitignore`，不要用 `git add -f` 绕过。
4. **上游合规**：只接主人有权使用、条款允许分发的 API。
   不做订阅账号池化、账号轮换、绕过限流/风控、薅优惠漏洞的功能或配置。
5. **生产变更先备份**：更新镜像、改 compose、迁库之前先跑 `scripts/backup.sh`
   并确认备份文件非空；升级看官方 release notes，不盲目追 `latest` 的大版本。
6. **端口纪律**：new-api 的 3000 只绑 `127.0.0.1`，对外只开 Caddy 的 80/443。
   不要为了调试把 3000/5432/6379 暴露公网。
7. **改动留痕**：每次实质改动更新 README「状态」一节（日期 + 一句话），
   commit message 写清做了什么、为什么。

## 当前状态（2026-12-21）

- 部署包就绪：docker-compose.yml（new-api + postgres:15 + redis + caddy）、
  Caddyfile、.env.example、scripts/ 三件套、docs/operations.md。
- **尚未部署**：VPS 与域名未购买；Caddyfile 里还是占位域名 `api.example.com`；
  compose 里 `SESSION_COOKIE_SECURE` / `SESSION_COOKIE_TRUSTED_URL` 还是注释状态。
- 试用演示在 Muse 空间「反代网站」，与本仓库代码无关，不要试图同步两者代码。
- 上游渠道、模型倍率、CDK 面额、支付方式都未定，等主人拍板，不要自行编造价格对外。

## 常用操作

| 任务 | 做法 |
|---|---|
| 首次部署 | README「快速部署」五步 |
| 健康检查 | `./scripts/healthcheck.sh` |
| 备份 | `./scripts/backup.sh`，产物在 `backups/`，需异地同步 |
| 更新 | `./scripts/update.sh`（内含备份）；失败先看 `docker compose logs new-api` |
| 加上游渠道 | 后台「渠道」添加并测试；Key 只填后台，不进仓库 |
| 发 CDK | 后台批量生成，按批次在 docs/operations.md 的台账格式记账（不记明文全量） |
| 改定价 | 后台模型倍率/分组倍率；改前先算成本覆盖，见 operations.md |

## 故障速查

- 站点打不开：`docker compose ps` → Caddy 日志（证书/域名解析）→ new-api 日志。
- 登录态异常：检查 `SESSION_SECRET` 是否被改过（改了全员掉线）、
  `SESSION_COOKIE_TRUSTED_URL` 是否与实际域名一致。
- 渠道全挂：后台看渠道状态与上游余额；单个渠道失败会自动切换，
  全部失败多半是上游 Key 失效或 VPS 出口被墙，换渠道或换机房。
- 数据库连不上：确认 `.env` 里 `POSTGRES_PASSWORD` 与首次初始化时一致
  （改密码不会自动同步到已初始化的 pgdata）。

## 待办（等主人决定，不要自行推进花钱事项）

- [ ] 买 VPS（规格/机房/线路）与域名
- [ ] 定上游渠道与采购方式、模型清单与倍率定价
- [ ] 定 CDK 面额与下游分发规则；是否接在线支付
- [ ] 正式部署后：管理员 2FA、备份 cron + 异地同步、监控告警
