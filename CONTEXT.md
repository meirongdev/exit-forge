# exit-forge — Domain Glossary

> single-context 领域词典。由 `/grill-with-docs` 与 `/domain-modeling` 维护。
> 工单标题、测试名、变量命名一律用这里的术语，不漂移。

## 出口节点 (exit node)
一台出口 VPS 上运行的 **gost** 代理（SOCKS5+HTTP、账密认证）。其功能是把该机的公网 IP 作为出站出口提供给代理池消费。一台 VPS = 一个出口节点。

## 上游节点 (upstream node)
easy_proxies 聚合的每一个出口节点。节点来源：`nodes` 内联 / `nodes.txt` / 订阅 URL。Phase 1 用内联或 nodes.txt 静态配置 4 台自有节点。

## 代理池 / 中央层 (pool)
跑在 **SG1** 上的 easy_proxies 实例。聚合全部上游节点，做健康检查 + 负载均衡 + 区域选路，对外暴露统一代理端点（默认 2323）与 GeoIP 路由端点（默认 1221）以及 WebUI/API（9091）。

## 区域池 (region pool)
easy_proxies GeoIP 路由器按节点 IP 的国家（MaxMind GeoLite2-Country）自动归类的池：`jp` / `kr` / `us` / `hk` / `tw` / `sg` / `other`。Phase 1 会用到 `sg`（SG1+SG2）、`jp`（JP1）、中国节点按需归 `other` 或自定义。

## 区域选路 (region routing)
客户端通过 HTTP 代理路径前缀（如 `/jp/`、`/sg/`）或 HTTPS CONNECT 目标前缀，选择走哪个**区域池**。Phase 1 采用**手动选区域池**，不做目标→区域的自动推断。区域池内部沿用主池的调度算法。

## 健康检查 (health check)
代理池对节点的周期性探测（成功率 / 延迟），失败达阈值后触发熔断。easy_proxies 参数：`failure_threshold`（默认 3）、`blacklist_duration`（默认 24h）。

## 熔断 / 黑名单 (blacklist)
连续失败达阈值的节点被临时剔除，到期或手动释放后重新加入。可经 WebUI / API 手动拉黑放行。

## 故障转移 (failover)
对健康节点拨号失败时，自动重试到另一个健康节点（`retry_enabled` / `retry_attempts`）。

## 调度算法 (scheduling)
主池 / 区域池内部的选节点策略：`sequential`（轮询）、`random`、`balance`（最少连接）、`latency`（最低延迟）。

## Sticky Session
easy_proxies 可将某客户端源 IP 固定到指定出口（`listener.port + 1` 的专用端口）。Phase 1 可选，默认关闭。

## 管控机 (control host)
运行 `ansible-playbook` 的机器（用户本地 / 跳板机），持有到各出口 VPS 的 SSH 凭据。

## inventory / host_vars
Ansible 主机清单（`inventory/hosts.yml`）与按主机变量（`inventory/host_vars/<host>.yml`）。Phase 1 提供 template（占位符），由用户填入真实 IP / SSH 用户 / 节点账密。

## 节点账密
每个 gost 出口节点的 SOCKS5+HTTP 用户名密码，存于 `host_vars`，easy_proxies 据此连接上游节点。
