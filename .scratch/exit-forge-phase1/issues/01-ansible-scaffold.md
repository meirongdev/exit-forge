# 01 — Ansible 骨架 + inventory template

**What to build:** 一个结构正确、可运行的 Ansible 工程，用于编排 exit-forge 的全部出口节点与中央层部署。用户在本地管控机填入真实 inventory 后，能对 4 台出口主机执行 playbook。

**Blocked by:** None — 可立即开始

**Status:** implemented

- [x] `ansible/inventory/hosts.yml`（template）：group（exit_nodes）含 sg1/sg2/cn1/jp1，与 `central` 组
- [x] `ansible/inventory/host_vars/<host>.yml`（占位符）：host IP、ssh user、gost 账密、出口 region
- [x] `ansible/roles/` 目录骨架（gost / easyproxies / firewall 三个 role 的空壳 + tasks/main.yml 占位）或按 T2/T3 扩展
- [x] `ansible/site.yml` 顶层 playbook（tag 分阶段：gost / firewall / central）
- [x] `ansible/ansible.cfg`：默认 remote_user、host key 处理等
- [x] `ansible/README.md`：如何填 inventory、如何运行 `--list-hosts` / `--check` / 正式跑
- [x] 用户在填真实值后 `ansible-playbook -i inventory/hosts.yml site.yml --list-hosts` 能正确列出主机

## Comments

- 2026-08-10 实现：`ansible/` 完整骨架落地（cfg / inventory / host_vars / site.yml / 3 个 role 空壳 / README）。
- 2026-08-10 验证：`ansible-playbook site.yml --syntax-check` ✅ 无错；`--list-hosts` ✅ exit_nodes=4（sg1/cn1/sg2/jp1）, central=1（sg1）。验收全部通过。
