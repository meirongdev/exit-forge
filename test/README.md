# exit-forge — 本地运行期测试（docker-compose）

用容器复刻「4 出口节点（gost）+ 中央 easy_proxies」拓扑，验证**运行期行为**，再上真机。

## 目录

```
test/
├── docker-compose.yml          # gost ×4 + easy_proxies
├── easyproxies/config.yaml     # 中央池配置（schema 依官方 config.example.yaml）
├── gost/<name>.yaml             # 每节点 gost 配置（与 Ansible role 的 config.yaml.j2 同源）
└── verify.sh                    # 验证脚本
```

## 运行

```bash
cd test
docker compose up -d --build
./verify.sh
```

## 验证内容

1. 池端点 HTTP 代理 + 认证 → 出网（能看到 exit IP）
2. 池端点 SOCKS5 + 认证 → 出网
3. 错误认证 → 被拒绝（407/401）
4. 管理 API `/api/nodes` → 4 个节点在线
5. 故障转移：`docker compose stop gost-sg2` → 等待 ≈黑名单/重试周期 → 重跑 `./verify.sh` 的前两项仍可出网，说明流量切到其余节点；再 `docker compose start gost-sg2` 恢复

## 已知限制（重要）

- Docker 容器从**宿主机同一公网 IP** NAT 出去 → 所有节点被 GeoIP 归为同一国家，**区域池的国家归属无法在本地区分**。本 harness 验证的是「池/认证/健康检查/故障转移」。
- 区域前缀路由（如 `/jp/` `/sg/`）在当前 easy_proxies 版本是否仍支持及如何配置，留待**工单 04** 专门核实（现版 config.example.yaml 的 geoip 仅作节点地域标记，未含 1221 路由端点）。
- 各省份出口国家是否真正确，只能上真机验证。
