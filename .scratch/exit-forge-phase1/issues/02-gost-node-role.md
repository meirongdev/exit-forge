# 02 — 出口节点 gost role + 防火墙限源

**What to build:** 每台出口 VPS 跑起一个**带账密认证**的 gost 代理（SOCKS5+HTTP），作为 easy_proxies 的上游节点；节点 ufw 仅放行中央 easy_proxies 的访问来源。从管控机 `curl -x` 能经该节点出网并看到正确出口 IP。

**Blocked by:** 01 — Ansible 骨架

**Status:** ready-for-agent

- [ ] `ansible/roles/gost/`：安装 gost（二进制/仓库）、`/etc/gost/config.yaml`（SOCKS5 + HTTP，账密取自 host_vars，监听 0.0.0.0:port）、systemd 单元、开机自启
- [ ] `ansible/roles/firewall/`：ufw 开启，放行 SSH、放出；入站代理端口仅允许中央 easy_proxies IP（sg1 的公网来源）
- [ ] SG1 的 gost 监听 127.0.0.1（供本机 easy_proxies 复用，外部不暴露）
- [ ] 幂等可重复运行
- [ ] 至少一台真实节点部署后：`curl -x socks5h://user:pass@<host>:<port> https://api.ipify.org` 返回该节点出口 IP
