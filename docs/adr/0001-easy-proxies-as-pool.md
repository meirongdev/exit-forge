# ADR-0001: 用 easy_proxies 作为正向代理池核心

- 状态：Accepted
- 日期：2026-08-10
- 相关：`自建代理池与智能出口架构设计文档.md` §3.2 / §4

## 背景
架构文档在「正向代理池」上给出了二选一：`easy_proxies`（基于 sing-box，有 WebUI）或纯 `sing-box`。需要为 Phase 1 选定实现。

## 决定
正向代理池核心采用 **easy_proxies**（`ghcr.io/jasonwong1991/easy_proxies`，MIT，Docker 部署）。

## 理由
- 开箱即用：WebUI/API（9091）、健康检查、熔断黑名单、故障转移、负载均衡调度开箱即得，无需自建。
- 原生 GeoIP 区域池（MaxMind GeoLite2-Country，自动下载/每日更新），与 Phase 1 区域选路需求吻合。
- 上游节点支持 SOCKS5/HTTP，能直接消费云商/自有的 gost 出口节点。
- 三个运行模式（pool / multi-port / hybrid）与 sticky session 为后续阶段留了演进空间。

## 后果
- 健康检查、调度、GeoIP 的具体行为由 easy_proxies 决定（failure_threshold、blacklist_duration、regional scheduling 等为其配置面）。
- 若未来需要纯 sing-box 的深度定制，需替换实现并重写这块；Phase 1 不在其内。
