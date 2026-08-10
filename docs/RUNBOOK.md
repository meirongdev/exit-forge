# exit-forge — 运维 Runbook

> 关联：`docs/egress-observability.md`（故障模式目录与被动监控方案）、ADR-0001/0004/0006/0007。
> 部署为 Ansible 编排；观测为池侧被动（Monitor 工具）。

## 1. 部署（一次性的，需真机 inventory）

前置：管控机已能 SSH 到 4 台出口 VPS；填 `ansible/inventory/host_vars/*.yml` 真实值（IP / SSH 用户 / gost 账密），以及 `inventory/group_vars/exit_nodes.yml` 的 `central_public_ip`。

```bash
cd ansible
ansible-playbook -i inventory/hosts.yml site.yml --list-hosts   # 校验主机
ansible-playbook site.yml --tags gost                            # 1) 出口节点 gost + firewall
ansible-playbook site.yml --tags central                         # 2) 中央多池 easy_proxies
```

> **部署前必须先定 ADR-0006「补充发现」的开放决策**（多实例网络模式：host vs bridge / SG1-self 的 gost 绑定方式）。本地 harness 已用 bridge 验证多池共存，但真机部署的 gost 绑定与池网络需按该决策落地。

## 2. 启动/停止（中央层）

```bash
docker compose -f /opt/easyproxies/docker-compose.yml up -d   # 起全部池
docker compose -f /opt/easyproxies/docker-compose.yml ps
docker compose -f /opt/easyproxies/docker-compose.yml restart  # 配置变更后
```

## 3. 加/删节点（配置即代码）

1. 在 `inventory/hosts.yml` 的 `exit_nodes` 组加/删主机，并在 `host_vars/` 建对应文件（`exit_region` + `gost.*`）。
2. 重跑 `ansible-playbook site.yml --tags gost`（装 gost）→ `--tags central`（池config 自动重生成，按区域过滤节点）。
3. `monitor/collect.sh` 跑一轮，确认新节点健康。

## 4. 池侧被动观测

```bash
cd monitor
PROBE_EGRESS=1 ./collect.sh   # 例行采集（建议 cron 每 30s，egress 探测每 5-10min 一次）
./report.sh                   # 汇总：存活 / 出口IP连续性 / 节点命中 / 告警要点
```

- `pools.conf` 与 role 的 `easy_proxies_pools` 保持一致。
- 观测为**连接级**；应用级状态码/软封锁是盲区（见 5 和 egress-observability.md G4/A2）。

## 5. 排障 SOP ——「请求有问题，是不是 IP 的问题」（四步判别）

1. **换节点重放**同请求（同区域池内换，或跨池）：换节点好 → 疑该 IP；换节点仍失败 → 非该 IP（目标/中央/请求本身）。
2. **跳过代理直连 VPS**（管控机 `ssh <node>` 裸 curl）：直连失败 → 节点网络/DNS；直连好而经 gost 失败 → 节点代理配置。
3. **按失败形态归类**：
   - 仅某些目标经该节点失败、换节点即好 → 定向封（A1）
   - 高频下间歇失败、偶发 429/验证码、延迟爬升后失败 → 限流（A4）
   - 特定目的地连续 `exit 56`/RST → 网络层干扰（A6）
   - 所有节点对同一目标都失败 → 目标全局（F1）
   - 直连 VPS 也失败 → 节点网络/DNS（B3）
4. **对称性 + 时间窗口对照**：列对称（某目标全节点挂）= 目标侧；行不对称（仅某节点跨多目标挂）= 该 IP/节点；对照 easy_proxies 熔断时间判定「突变封锁 vs 渐变限流」。

## 6. 网关就绪（Phase 2）

统一入口网关落地后，作为应用级观测点（状态码/软封锁/业务归因）；需池侧「按请求上报节点归属」（见 ADR-0007 §3.5）。

## 7. 安全与注意

- `host_vars` 与 `easyproxies/data/*/config.yaml` 含节点/池凭据，勿提交真实值（见 `.gitignore`）。
- gost 端口 `ufw` 仅放行中央 IP（第 1 步 firewall role 已配置）。
- 探测/见 egress-observability.md：主动探测频率克制，避免诱发目标限流。
