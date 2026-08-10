# 05 — 健康检查/熔断 + 验证脚本 + runbook

**What to build:** 验证 Phase 1 的可靠性与可运维性：健康检查/熔断/故障转移生效；提供一个一键验证脚本与一份运维 runbook，让后续部署与日常运维可重复、可查证。

**Blocked by:** 04 — region pools

**Status:** ready-for-agent

- [ ] 一键验证脚本（shell）：探测 pool 端点、各区域前缀、checksum 每次出口的 exit IP、报错/退出码
- [ ] 熔断验证：临时停用一个节点（如 SG2），脚本/WebUI 显示其被拉黑，流量故障转移到其余节点且整体可用
- [ ] `docs/RUNBOOK.md`：部署步骤（fill inventory → run ansible）、启动/停止 easy_proxies、加/删节点、拉黑放行、故障排查
- [ ] runbook 使用 CONTEXT.md 词汇（出口节点/区域池/熔断/failover）
