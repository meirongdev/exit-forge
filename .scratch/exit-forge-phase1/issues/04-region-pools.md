# 04 — 区域池配置 + 区域选路验证

**What to build:** 启用 easy_proxies 的 GeoIP 区域池，把节点按出口国家归入区域池（SG1/SG2→sg、JP1→jp、CN1→other/自定义），通过区域前缀（`/sg/` `/jp/`）路由到对应区域池；验证各区域出口国家正确。

**Blocked by:** 03 — central easy_proxies

**Status:** ready-for-agent

## Comments

- 2026-08-10 重要待核实：官方 `config.example.yaml`（main 分支）现版的 `geoip` 仅描述为「为节点打地域标签 / WebUI 筛选」，**未含**早期 README 提到的「1221 区域前缀路由端点」。区域前缀路由（如 /jp/ /sg/，ADR-0002 基础）在当前 easy_proxies 版本是否还支持、如何配置，须在实现本工单时**先核实**（查 docs/ 与 README_ZH，必要时实测）。若已不支持，需更新 ADR-0002 并改用其它区域选路手段。

- [ ] config 启用 `geoip`（MaxMind GeoLite2-Country 自动下载/每日更新），配置 GeoIP 路由端点（1221）
- [ ] 确认节点自动归类到正确区域池；明确中国节点的池归属（other 或显式 cn）
- [ ] 通过 `/sg/` `/jp/` 前缀（`curl -x http://…:1221` + 目标路径）验证出口国家分别为 SG / JP / CN
- [ ] 记录各区域池的 nodes 与调度；文档说明业务方如何使用区域前缀选出口
