# Qwen Code — 项目指引

## Agent skills

### Issue tracker

本地 markdown 追踪：`.scratch/<feature-slug>/` 下每工单一个文件。见 `docs/agents/issue-tracker.md`。

### Triage labels

未配置（Phase 1 无入站工单，不使用 triage）。

### Domain docs

single-context：根目录 `CONTEXT.md` + `docs/adr/`。见 `docs/agents/domain.md`。

---

## 项目定位

exit-forge = 自建代理池 + 智能出口选路。Phase 1 目标：自有 4 节点（SG×2、CN×1、JP×1）作为出站出口，正向代理池按目标地理位置自动选出口（Geo 路由）。完整架构见 `自建代理池与智能出口架构设计文档.md`。
