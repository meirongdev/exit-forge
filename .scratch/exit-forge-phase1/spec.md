# exit-forge — Phase 1 Spec

> 由 `/grill-with-docs` 产出，2026-08-10。定义 Phase 1 范围，作为切工单的依据。

## 范围
自有 4 节点（SG1、SG2、CN1、JP1）作为出站出口；正向代理池自动做健康检查/负载均衡/**区域选路**；跑通并验证。**不含**：统一入口 gateway（Phase 2）、云 IP（Phase 3）、生产加固（Phase 4）。

## 决定（见 docs/adr/0001..0005）
1. 正向代理池 = **easy_proxies**（sing-box 引擎，Docker）
2. 选路 = **手动区域池**（路径前缀 `/jp/` `/sg/`），非自动目标推断
3. 中央层 = **SG1**，SG1 兼作 SG 出口（SG 池 = SG1 + SG2）
4. 节点代理 = **gost**（SOCKS5+HTTP，账密）
5. 访问控制 = **账密 + ufw 仅放行中央 IP**
6. 交付 = **Ansible**，template inventory 用户填真实值
7. GeoIP 数据源 = easy_proxies 内置 MaxMind GeoLite2-Country（自动下载/更新）

## 组件
- `ansible/`：inventory（template）+ host_vars + roles（gost / easyproxies / firewall）+ site.yml
- 中央 easy_proxies：docker-compose.yml + config.yaml（nodes 聚合 + geoip 区域池 + pool 调度）
- 出口节点：gost 服务（SOCKS5+HTTP 账密），ufw 限源
- 验证：脚本 probing 池与各区域前缀 + 熔断/故障转移

## 验收标准（整体）
- [ ] 通过池端点（2323）可出网，exit IP 来自自有节点
- [ ] 通过区域前缀（/sg/ /jp/）选择不同出口区域池，且出口国家正确（SG、JP、CN）
- [ ] WebUI（9091）可视：节点健康状态、流量、区域池
- [ ] 停用一个节点后被熔断/故障转移，整体不中断
- [ ] 部署过程可 Repeat（配置即代码，Ansible 幂等）
- [ ] runbook 文档化部署与运维操作

> 注：涉及真实 VPS 的部署动作由用户（管控机）执行 Ansible 触发；工单交付 playbook/配置/脚本/runbook，并在可行处提供验证命令。
