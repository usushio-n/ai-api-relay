# ai-api-relay

AI API 中转站的部署与运营仓库。底座是开源网关
[New API](https://github.com/QuantumNous/new-api)（AGPLv3），
本仓库只保存部署配置、运维脚本和运营文档，**不 fork、不改 New API 源码**，
这样后续维护 = 更新镜像 + 备份数据库，不用维护一套自研网关。

> 给接手的 agent：先读 [AGENTS.md](AGENTS.md)，里面有硬规则和当前状态。

## 这是什么

一个可商业化运营的 AI API 分发站：

- **上游**：管理员在后台添加渠道（官方 API 或有协议的渠道，OpenAI / Claude /
  Gemini 等格式），设优先级与权重做容灾，失败自动切换。
- **下游**：用户注册后创建令牌（API Key），按模型倍率计费扣额度；
  额度来源是兑换码（CDK）或在线充值（Stripe / 易支付，后台配置）。
- **分发模式**：站长批量生成 CDK 交给下游卖家销售，站内不直接收款也可以运营。
- **调用方式**：Base URL = `https://你的域名/v1`，Key = 站内令牌，
  兼容 OpenAI / Claude / Gemini 接口格式。

## 架构

```
用户/下游 ──HTTPS──> Caddy(自动证书) ──> New API(:3000, 仅本机)
                                              │
                                  ┌───────────┴───────────┐
                             PostgreSQL(主库)        Redis(缓存/限流)
                                              │
                                     上游渠道 API(多家)
```

| 组件 | 镜像 | 作用 |
|---|---|---|
| new-api | `calciumion/new-api:latest` | 网关本体：渠道、令牌、计费、兑换码、日志 |
| postgres | `postgres:15` | 主数据库（用户、额度、订单、日志） |
| redis | `redis:latest` | 缓存与限流 |
| caddy | `caddy:2` | 反向代理 + 自动 HTTPS |

## 快速部署（VPS）

前置：一台装了 Docker + Docker Compose 的 VPS（建议 2 核 4G 起）、
一个域名（A 记录解析到 VPS IP）、你自己有权使用的上游 API Key。

```bash
git clone https://github.com/usushio-n/ai-api-relay.git
cd ai-api-relay
cp .env.example .env        # 改掉三个值，生成：openssl rand -hex 32
chmod 600 .env
# 改 Caddyfile 里的域名；改 docker-compose.yml 里注释的
# SESSION_COOKIE_SECURE / SESSION_COOKIE_TRUSTED_URL 为同一域名
docker compose up -d
docker compose logs -f new-api
```

打开 `https://你的域名` 创建管理员账号（强密码 + 开 2FA），然后按顺序配置：

1. **渠道**：添加上游（类型、Base URL、Key、模型列表）→ 点测试 → 设优先级/权重。
2. **模型倍率**：按成本与售价设倍率；用户分组可设不同倍率（下游/零售分开）。
3. **兑换码**：批量生成面额码，按批次记账后分发给下游。
4. **支付（可选）**：后台接 Stripe 或易支付开启在线充值；不接就纯 CDK 运营。
5. **站点设置**：站点名、公告、注册赠送额度、是否开放注册。

## 日常维护

```bash
./scripts/healthcheck.sh    # 容器状态 + 本地端口探活
./scripts/backup.sh         # 数据库 dump + data 目录打包到 backups/
./scripts/update.sh         # 先备份，再拉新镜像重启（升级会跑 DB 迁移）
```

- 备份每天自动跑（cron 调 `scripts/backup.sh`），并同步到异地（对象存储/另一台机器）。
- 更新前先看 New API 官方 release notes；大版本先在测试机验证再上生产。
- 渠道连续失败会被自动禁用：后台日志页看失败率，及时换 Key 或下线渠道。

## 目录结构

```
.
├── docker-compose.yml   # 四服务编排（new-api/postgres/redis/caddy）
├── Caddyfile            # 域名与自动 HTTPS
├── .env.example         # 密码/密钥模板（真实 .env 不进仓库）
├── scripts/
│   ├── backup.sh        # 备份数据库与 data/
│   ├── update.sh        # 备份后更新镜像
│   └── healthcheck.sh   # 健康检查
├── docs/
│   ├── selection.md     # 选型记录：候选对比与在官方基础上的全部改动
│   └── operations.md    # 运营手册：定价、CDK 分发、故障处理、合规
├── AGENTS.md            # 给维护 agent 的规则与状态（接手先读）
└── README.md
```

运行时数据目录（`data/`、`pgdata/`、`redisdata/`、`logs/`、`backups/`）
都在 `.gitignore` 里，**永远不要提交**。

## 成本结构（估算，部署前按实际报价核）

- VPS：约 $5–15/月（线路与流量决定）
- 域名：约 $10–15/年
- 上游 API：按量付费，是主要成本；售价倍率需覆盖失败重试、退款与坏账损耗

## 合规与许可证

- New API 为 **AGPLv3**：修改源码并对外提供网络服务须履行开源与署名义务；
  本仓库不改源码、只做配置运营，仍须保留署名信息。闭源改造需向项目方谈商业授权。
- 上游只接合法取得、且条款允许分发的 API。本项目不做订阅账号池化、
  不绕过上游限流与风控。
- 面向公众收费提供生成式 AI 服务，所在地区的备案、内容安全、实名、
  日志留存与税务义务须自行落实后再开卖。

## 状态

- 2026-12-21：仓库建立，部署配置与文档就绪；尚未购买 VPS/域名，未正式部署。
- 2026-12-21：补选型记录 docs/selection.md（New API vs One API/LiteLLM/Portkey），
  compose 与官方对齐（healthcheck、NODE_NAME、默认中文）。
- 试用版（功能演示）在 Muse 的「反代网站」空间里，与本仓库相互独立。
