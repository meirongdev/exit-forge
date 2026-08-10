# exit-forge — Ansible 交付说明

exit-forge 的全部出口节点与中央层由 Ansible 编排部署。本目录结构：

```
ansible/
├── ansible.cfg            # 默认配置（inventory、become）
├── site.yml               # 顶层 playbook（分 tag）
├── inventory/
│   ├── hosts.yml          # 主机清单（template）：exit_nodes + central
│   └── host_vars/         # 按主机变量：IP / SSH 用户 / gost 账密 / 出口区域
└── roles/
    ├── gost/              # 出口节点代理（工单 02）
    ├── firewall/          # ufw 限源（工单 02）
    └── easyproxies/       # 中央 easy_proxies（工单 03）
```

## 使用前（一次性）

1. **填入真实 inventory**：编辑 `inventory/host_vars/<hostname>.yml`，替换 `YOUR_*` 占位符为真实公网 IP、SSH 用户、gost 账密。**含真实账密的文件不要提交到版本库**（建议 gitignore `host_vars` 或仅提交 template）。
2. 管控机需能 `ssh` 到各出口 VPS（可用 SSH key；如用密码，运行加 `-k`）。

## 运行

```bash
cd ansible

# 校验 inventory 与主机清单（不执行）
ansible-playbook -i inventory/hosts.yml site.yml --list-hosts

# 语法检查（不执行）
ansible-playbook site.yml --syntax-check

# 演练模式（不真正改动）
ansible-playbook site.yml --check

# 分阶段或正式执行
ansible-playbook site.yml --tags gost      # 出口节点代理
ansible-playbook site.yml --tags firewall  # 防火墙限源
ansible-playbook site.yml --tags central   # 中央 easy_proxies
ansible-playbook site.yml                  # 全部
```

## 验证

- `--list-hosts` 应列出 `sg1 sg2 cn1 jp1`（exit_nodes）与 `sg1`（central）。
- 部署 gost 后，从管控机：
  ```bash
  curl -x socks5h://<user>:<pass>@<host>:12345 https://api.ipify.org
  curl -x http://<user>:<pass>@<host>:12345 https://api.ipify.org
  ```
  应返回该节点的出口 IP。

详细部署与运维见 `docs/RUNBOOK.md`（工单 05 补齐）。
