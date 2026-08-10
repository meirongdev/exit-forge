# exit-forge — 本地运行期测试（docker-compose）

用容器复刻「4 出口节点（gost）+ 多区域 easy_proxies 池」拓扑，验证**运行期行为**，再上真机。

## 目录

```
test/
├── docker-compose.yml          # gost ×4 + 多池 easy_proxies（main/sg/jp/cn）
├── easyproxies/<pool>.yaml      # 每池配置（与 ansible role 的 config.yaml.j2 同源）
├── gost/<name>.yaml             # 每节点 gost 配置
└── monitor/                     # 池侧被动观测工具（collect/report）
```

## 运行

```bash
cd test
docker compose up -d
cd ../monitor && PROBE_EGRESS=1 ./collect.sh && ./report.sh
```

## 验证内容

1. 每池端点 HTTP 代理 + 认证 → 出网（能看到 exit IP）
2. 错误认证 → 被拒绝（407/断连）
3. 管理 API `/api/nodes` → 各池节点在线
4. 故障转移：`docker compose stop gost-sg2` → 重跑 collect/report，观察只有对应池受影响/或池接管
5. 多池共存：4 个池实例、独立端口、独立 WebUI/API

## 已知限制与实测发现（重要）

- Docker 容器从**宿主机同一公网 IP** NAT 出去 → 所有节点被 GeoIP 归为同一国家，**区域池的国家归属无法在本地区分**；本 harness 验证的是「多池共存/认证/健康/故障转移/隔离」。
- 各省份出口国家是否真正确，只能上真机验证。
- **实测发现（已复现并修复）**：easy_proxies 内部 sing-box 的 Clash 控制器默认占 `127.0.0.1:9092`，**管理端口避开 9092**（本 harness sg=9192）。相关生产网络模式决策见 ADR-0006「补充发现」。

## 观测工具

`monitor/collect.sh`（采集）+ `monitor/report.sh`（汇总/告警/粗归因），对接每池管理 API 与池端点探活；对多池 harness 直接可跑演示。详见 `docs/RUNBOOK.md`。
