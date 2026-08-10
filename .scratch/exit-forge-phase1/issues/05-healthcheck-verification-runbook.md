# 05 — 健康检查/熔断 + 验证脚本 + runbook

**What to build:** 验证 Phase 1 的可靠性与可运维性：健康检查/熔断/故障转移生效；提供一个一键验证脚本与一份运维 runbook，让后续部署与日常运维可重复、可查证。

**Blocked by:** 04 — region pools

**Status:** implemented

- [x] 一键验证脚本（shell）：探测 pool 端点、各区域前缀、checksum 每次出口的 exit IP、报错/退出码
- [x] 熔断验证：临时停用一个节点（如 SG2），脚本/WebUI 显示其被拉黑，流量故障转移到其余节点且整体可用
- [x] `docs/RUNBOOK.md`：部署步骤（fill inventory → run ansible）、启动/停止 easy_proxies、加/删节点、拉黑放行、故障排查
- [x] runbook 使用 CONTEXT.md 词汇（出口节点/区域池/熔断/failover）

## Comments

- 2026-08-10 实现：`monitor/collect.sh`（池存活/出口IP/节点JSON，被动）+ `report.sh`（汇总/告警/粗归因）；`docs/RUNBOOK.md`（部署+运维+四步排障SOP）。
- 2026-08-10 池侧被动监控方案（采集点/告警规则/归因/SOP）写入 `docs/egress-observability.md`（依 ADR-0007，Phase 1 为连接级；应用级盲区标注）。
- 2026-08-10 实测价值点：对多池 harness 跑 collect/report 时**抓到真实 bug**——easy_proxies 内部 Clash 控制器占 `127.0.0.1:9092`，与 sg 池 mgmt 端口冲突导致该池引擎退出；已修复（sg mgmt→9192）并记录于 ADR-0006「补充发现」。
- 2026-08-10 限制：真机 deploy（ansible 容器安装/ufw）需真机验证；生产多实例网络模式为开放决定（ADR-0006），落 T03 前需定。
- 2026-08-10 说明：原「区域前缀」验证已按 ADR-0006 改为「每区域池实例/端口」；本地因同宿主机出口 IP 无法区分区域国家。
