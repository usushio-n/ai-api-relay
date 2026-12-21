# 免费上游评估（awesome-free-llm-apis）

来源：https://github.com/mnfst/awesome-free-llm-apis
（2026-12-21 查：15,600 stars，CC0，清单维护活跃）
定位：永久免费层 LLM API 清单，多数提供 OpenAI 兼容端点。

## 结论先行

**不能靠它赚钱，只能当引流和测试层。** 三个原因：

1. **容量太小**：单账号免费额度普遍是每天几十到几千次请求、
   几十万 token 量级（见下表）。全部叠满粗估也就每天数百万 token，
   而且多为小模型/Flash 模型，按市价折算日收入个位数人民币，
   覆盖不了 VPS，更谈不上利润。
2. **条款不允许转售**：清单里多家明说非商用/仅原型，如 Cohere 免费
   Trial 明确 non-commercial、NVIDIA NIM 托管端点仅供 prototyping，
   生产使用需企业授权、Gemini 免费层对 API Client 有付费服务要求且
   提示词可能被用于改进产品。把免费层包装成付费服务卖，
   属于违规使用，封号即断供，还连带下游退款。
3. **卖点不存在**：付费中转站的客户买的是 Claude/GPT 级编码能力与
   稳定并发；免费层是开源小模型，客户自己注册就能免费拿，
   没有信息差可赚。并发限制（如智谱免费模型 1 并发）也撑不起付费 SLA。

## 正确用法

- **免费体验层**：站内开一个免费分组挂这些渠道做试用引流，
  限额限速，付费分组走正规采购上游。免费层挂了不影响付费用户。
- **开发测试**：联调 New API 渠道配置、计费、日志时零成本验证。
- **内容素材**：免费模型清单本身适合做小红书/引流内容，导流到站。
- 红线：不批量注册多账号薅额度、不绕过限流、不把免费层冒充付费模型卖。

## 主要候选（清单数据，接入前逐项核官方条款与限额）

| 提供商 | Base URL | 免费额度（清单口径） | 备注 |
|---|---|---|---|
| 智谱 Z AI | `https://open.bigmodel.cn/api/paas/v4` | GLM-4.7-Flash 等免费模型，1 并发 | 国内可用，适合做免费层主力 |
| ModelScope | `https://api-inference.modelscope.cn/v1` | 魔粒制：每日登录 200 + 绑阿里云 50，按模型档位扣 0.5–2/次，约 125–500 次/天（清单写的 2,000 RPD 已过时） | 需阿里云绑定+实名，非商业体验服务 |
| SiliconFlow | `https://api.siliconflow.cn/v1` | 个别模型永久免费 | 需实名，免费模型少 |
| Groq | `https://api.groq.com/openai/v1` | 10 RPM / 100 RPD / 200K TPD | 速度快，额度小 |
| OpenRouter | `https://openrouter.ai/api/v1` | `:free` 模型 20 RPM / 50 RPD | 充值过 $10 升 1,000 RPD |
| Cloudflare Workers AI | `https://api.cloudflare.com/client/v4/accounts/{account_id}/ai/v1` | 10,000 Neurons/天共享 | 模型多，额度共享 |
| Google Gemini | `https://generativelanguage.googleapis.com/v1beta/openai/` | Flash 系免费层 | 区域限制+数据条款，国内直连不可用 |
| Kilo Code | `https://api.kilo.ai/api/gateway` | 免费池 200 req/hr/IP，无需 Key | 池子变动频繁，可能记录提示词 |
| OVHcloud | `https://oai.endpoints.kepler.ai.cloud.ovh.net/v1` | 匿名 2 RPM/IP/模型 | EU 机房，适合兜底 |

## 注册拿 Key 清单（2026-12-21 拍板走免费体验层）

顺序按摩擦从小到大，全部本人注册、本人实名，Key 不进聊天不进仓库：

1. **智谱**（先做这个）：open.bigmodel.cn 手机号注册 →
   个人中心 API Keys → 新建，产品类型选「模型标准 API」
   （注意别选编程套餐 Key，互不通用）→ 模型 `glm-4.7-flash`
   （注意别写成收费的 `glm-4.7-flashx`）。实名非强制。
2. **SiliconFlow**：siliconflow.cn 注册 → 实名认证（支付宝扫脸，
   免费模型要实名后才全开）→ 控制台 API Keys 新建 →
   先在价格页确认目标模型标注「免费」再调用，带 `Pro/` 前缀的是收费版。
3. **ModelScope**（最麻烦，最后）：modelscope.cn 注册 →
   绑定已实名的阿里云账号 → modelscope.cn/my/myaccesstoken
   创建 `ms-` 开头令牌。额度是魔粒制且当日过期，
   且官方定位非商业体验，只作补充渠道。

拿到 Key 后：先填进 Muse 试用空间的管理员渠道里试聊验证，
正式部署后再填 New API 后台。验证只报成功/失败与模型名，不贴 Key。

## 接入方式（New API 后台）

每个提供商建一个渠道：类型选 OpenAI 兼容（或对应厂商类型），
填 Base URL 与自己的 Key，模型列表只填免费模型，
渠道分组设为 `free`，优先级低于付费渠道；
用户分组里免费组倍率设 0 或极低并限额，付费组不走 free 渠道。
Key 只填后台，永不进仓库（见 AGENTS.md 硬规则 2）。
