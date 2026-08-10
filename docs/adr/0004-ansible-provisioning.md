# ADR-0004: 用 Ansible（template inventory）交付节点部署

- 状态：Accepted
- 日期：2026-08-10
- 相关：架构文档 §3.3 / §10 Phase 1

## 背景
需要把 gost 装到 4 台出口 VPS、把 easy_proxies 装到中央机。交付机制在 wizard（交互单机脚本）与 Ansible 之间选择。

## 决定
用 **Ansible** 编排部署：repo 内提供 `ansible/` 目录，含 `inventory/hosts.yml`（template）与 `inventory/host_vars/<host>.yml`（占位符），各角色 playbook（`gost`、`easyproxies`、`firewall`）。用户在自己的**管控机**上填入真实 IP / SSH 用户 / 凭据后运行 `ansible-playbook`。

## 理由
- 配置即代码、可重复、可扩展到更多节点，契合架构的扩展路线。
- inventory 用 template + host_vars 占位符，凭据不落入版本库明文（由用户在本地填）。
- SSH 落在唯一能登机的用户侧，符合最低权限。

## 后果
- 用户需提供真实 inventory（IP/SSH）。部署的最终执行由用户发起，我提供 playbook 与校验命令。
- 需要 Ansible 管控机已能 SSH 到各出口 VPS；如果不满足，需先完成 SSH（ansible 用 key 或 `-k`）。
