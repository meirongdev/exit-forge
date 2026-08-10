# 02 — 出口节点 gost role + 防火墙限源

**What to build:** 每台出口 VPS 跑起一个**带账密认证**的 gost 代理（SOCKS5+HTTP），作为 easy_proxies 的上游节点；节点 ufw 仅放行中央 easy_proxies 的访问来源。从管控机 `curl -x` 能经该节点出网并看到正确出口 IP。

**Blocked by:** 01 — Ansible 骨架

**Status:** implemented

- [x] `ansible/roles/gost/`：安装 gost（二进制/仓库）、`/etc/gost/config.yaml`（SOCKS5 + HTTP，账密取自 host_vars，监听 0.0.0.0:port）、systemd 单元、开机自启
- [x] `ansible/roles/firewall/`：ufw 开启，放行 SSH、放出；入站代理端口仅允许中央 easy_proxies IP（sg1 的公网来源）
- [x] SG1 的 gost 监听 127.0.0.1（供本机 easy_proxies 复用，外部不暴露）
- [x] 幂等可重复运行
- [ ] 至少一台真实节点部署后：`curl -x socks5h://user:pass@<host>:<port> https://api.ipify.org` 返回该节点出口 IP

## Comments

- 2026-08-10 gost 语法经后台 research 权威确认（go-gost/x 源码 + 官方文档）：`handler.type: auto` 同一端口服务 HTTP+SOCKS5；`auth` 为 handler 级（username/password）；flag 用 `-C`；gost 前台运行。
- 2026-08-10 实现：config.yaml.j2 模板（auto handler + handler.auth）、systemd 模板（-C /etc/gost/config.yaml）、gost/firewall role、混合 ARM/x86 架构自动探测（x86_64→amd64 / aarch64→arm64，可用 gost_arch_override 强制）。
- 2026-08-10 本地实测（test/ docker-compose）：HTTP 出网✅ SOCKS5 出网✅ 错误认证拒绝(407/断连)✅ API 4 节点✅ 故障转移(停 sg2 后池仍出网)✅。
- 2026-08-10 限制说明：install/systemd/ufw 的真实执行需在真机 Ansible 跑通后验证（本机无法跑 systemd+ufw）；运行期配置行为已由容器 harness 验证。
