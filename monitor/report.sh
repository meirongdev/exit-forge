#!/usr/bin/env bash
# report.sh — 汇总 collect.sh 采集的状态，做初步归因
#
# 输出：
#   - 每池可见性/存活 + 出口IP
#   - 出口 IP 变化（对照历史 → 疑似 A5）
#   - 每池节点原始 JSON 中命中 offline/blacklist/health 关键字的摘要（疑似 B1/A1 等）
#   - 简单告警（高价值易观测优先）
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE="$DIR/state"

echo "== 池侧被动观测报告 =="
echo "时间:$(date '+%Y-%m-%d %H:%M:%S')"
echo

while IFS= read -r line; do
  [[ -z "$line" || "$line" == \#* ]] && continue
  IFS=: read -r name pport mport <<<"$line"
  status="$STATE/${name}.status"
  [[ -f "$status" ]] || { echo "pool=${name}: 无采集数据(未运行 collect)"; continue; }

  # 最近一次状态
  last=$(tail -1 "$status")
  ts=$(awk '{print $1}' <<<"$last"); code=$(awk '{print $2}' <<<"$last"); egress=$(awk '{print $3}' <<<"$last")

  # 出口 IP 变化：与上一次非空记录比对
  prev=""; tail -n +1 "$status" | sed '$d' | awk '$3!=""{p=$3} END{print p}' | read -r prev
  ipnote=""
  [[ -n "$prev" && -n "$egress" && "$prev" != "$egress" ]] && ipnote="  [疑似A5 出口IP变化: $prev -> $egress]"

  # 本池节点摘要（关键词命中）
  jf="$STATE/${name}-nodes.json"
  nodehint=""
  if [[ -f "$jf" && -s "$jf" ]]; then
    off=$(grep -oE '"(offline|dead|down)"[: ]*true|"blacklisted"[: ]*true' "$jf" | sort -u | tr '\n' ' ')
    [[ -n "$off" ]] && nodehint="  节点命中:${off}"
  fi

  echo "pool=${name} port=${pport} code=${code} egress=${egress:-'-'}${ipnote}"
  [[ -n "$nodehint" ]] && echo "   ${nodehint}"
done < "$DIR/pools.conf"

echo
echo "== 告警要点 =="
echo "  D1 中央故障  : 任一池 code=000(端口/代理不可达)"
echo "  A5 出口IP变化 : 见各池 [疑似A5] 标记"
echo "  B1 节点异常  : 见各池 节点命中 关键字"
echo "  注意：状态码为连接级(被动)。应用级(403/429/软封锁)需网关(Phase2)或业务反馈，见 docs/egress-observability.md"
