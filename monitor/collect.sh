#!/usr/bin/env bash
# collect.sh — 池侧被动数据采集（跑在管控机 / easy_proxies 所在机）
#
# 采集（全部被动、轻量）：
#   1) 每池端点存活（经池代理请求一固定目标，记 HTTP 状态码/出口IP）
#   2) 每池节点状态原始 JSON（easy_proxies 管理 API /api/nodes）落盘
#   PROBE_EGRESS=1 时额外记录出口 IP（约 5-10min 一次，属低频探针）
#
# 用法：PROBE_EGRESS=1 ./collect.sh    # 例行采集
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE="$DIR/state"
mkdir -p "$STATE"
TS=$(date +%s)
POOL_USER="${MONITOR_POOL_USER:-pooluser}"
POOL_PASS="${MONITOR_POOL_PASS:-poolpass}"
PROBE_TARGET="${MONITOR_PROBE_TARGET:-http://example.com}"

while IFS= read -r line; do
  [[ -z "$line" || "$line" == \#* ]] && continue
  IFS=: read -r name pport mport <<<"$line"

  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 \
        -x "http://${POOL_USER}:${POOL_PASS}@127.0.0.1:${pport}" "$PROBE_TARGET" 2>/dev/null)
  code=${code:-000}

  egress=""
  if [[ "${PROBE_EGRESS:-0}" == "1" ]]; then
    egress=$(curl -s --max-time 10 \
      -x "http://${POOL_USER}:${POOL_PASS}@127.0.0.1:${pport}" "https://api.ipify.org" 2>/dev/null || true)
  fi

  # 状态行：TS code egress
  printf '%s %s %s\n' "$TS" "$code" "$egress" >> "$STATE/${name}.status"

  # 节点原始 JSON 落盘（供 report 解析；schema 依 easy_proxies API）
  curl -sS --max-time 8 "http://127.0.0.1:${mport}/api/nodes" 2>/dev/null > "$STATE/${name}-nodes.json" || true

  echo "pool=${name} port=${pport} code=${code} egress=${egress:-'-'}"
done < "$DIR/pools.conf"
