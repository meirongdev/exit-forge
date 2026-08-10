# 03 — 中央 easy_proxies 部署（SG1）

**What to build:** 在 SG1 上用 Docker 部署 easy_proxies 作为正向代理池中央层，聚合已验证的 gost 出口节点（含 SG1 本机 127.0.0.1 的 gost）为上游节点，提供统一代理端点与 WebUI。经池端点出网、WebUI 可见节点健康。

**Blocked by:** 02 — gost node role

**Status:** implemented

- [x] `ansible/roles/easyproxies/`：SG1 上安装 docker/compose，部署 easy_proxies（ghcr.io/jasonwong1991/easy_proxies）
- [x] `config.yaml`：mode=pool，listener（0.0.0.0:2323 + 可选账密）、pool 调度（先 sequential）、management（9091 + password）、probe_target
- [x] 上游节点声明：由模板遍历 `groups['exit_nodes']` 从 host_vars 自动生成（sg1→127.0.0.1，其余→ansible_host）；config 权限 0600
- [x] `data`/`logs` 卷持久化；WebUI/API 9091 启动
- [ ] 从管控机 `curl -x http://…:2323 https://api.ipify.org` 出网返回某一出口节点 IP；WebUI 显示节点健康/在线

## Comments

- 2026-08-10 实现：easyproxies role（docker.io + docker-compose-v2 安装、/opt/easyproxies{data,logs}、config.yaml.j2 + docker-compose.yml.j2 模板、compose up、端口就绪等待）。生产用 host 网络贴合官方推荐；config 含节点凭据设 0600。
- 2026-08-10 本地验证：`--syntax-check` ✅；用真实 inventory 渲染 config.yaml → 4 个节点 URI 正确生成（sg1→127.0.0.1:12345 特判✓，sg2/cn1/jp1→各自 ansible_host），compose 模板渲染正确 ✅。easy_proxies 运行期行为（认证/健康/故障转移）已在 T02 的容器 harness 实测通过。
- 2026-08-10 限制：docker 安装与真机 deploy 需在真机 Ansible 跑通后验证；本机无法直接跑该 role 的容器安装步骤。
