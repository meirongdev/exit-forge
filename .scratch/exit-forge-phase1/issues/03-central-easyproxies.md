# 03 — 中央 easy_proxies 部署（SG1）

**What to build:** 在 SG1 上用 Docker 部署 easy_proxies 作为正向代理池中央层，聚合已验证的 gost 出口节点（含 SG1 本机 127.0.0.1 的 gost）为上游节点，提供统一代理端点与 WebUI。经池端点出网、WebUI 可见节点健康。

**Blocked by:** 02 — gost node role

**Status:** ready-for-agent

- [ ] `ansible/roles/easyproxies/`：SG1 上安装 docker/compose，部署 easy_proxies（ghcr.io/jasonwong1991/easy_proxies）
- [ ] `config.yaml`：mode=pool，listener（0.0.0.0:2323 + 可选账密）、pool 调度（先 sequential 或 latency）、management（9091 + password）、probe_target
- [ ] 上游节点声明：内联 nodes 或 `nodes.txt`，列出 4 个 gost（含 sg1 127.0.0.1）及其账密；节点按 host_vars 驱动
- [ ] `data`/`logs` 卷持久化；WebUI/API 9091 启动
- [ ] 从管控机 `curl -x http://…:2323 https://api.ipify.org` 出网返回某一出口节点 IP；WebUI 显示节点健康/在线
