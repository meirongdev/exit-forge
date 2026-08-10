#!/usr/bin/env bash
# exit-forge local runtime verification
# pre-req: docker compose up -d in this dir
set -uo pipefail

POOL=http://pooluser:poolpass@127.0.0.1:2323
IPIFY=https://api.ipify.org
API=http://127.0.0.1:9091

fail=0
pass() { printf '  [PASS] %s\n' "$1"; }
bad()  { printf '  [FAIL] %s\n' "$1"; fail=1; }

echo "[1/5] pool endpoint HTTP proxy + auth -> egress"
if ip=$(curl -sS -x "$POOL" --max-time 20 "$IPIFY" 2>/dev/null) && [[ -n "$ip" ]]; then
  pass "proxy egress exit_ip=$ip"
else
  bad "cannot reach egress via pool endpoint"
fi

echo "[2/5] pool endpoint SOCKS5 + auth -> egress"
if ip2=$(curl -sS -x socks5h://pooluser:poolpass@127.0.0.1:2323 --max-time 20 "$IPIFY" 2>/dev/null) && [[ -n "$ip2" ]]; then
  pass "socks5 egress exit_ip=$ip2"
else
  bad "socks5 via pool endpoint failed"
fi

echo "[3/5] wrong auth must be rejected"
http_code=$(curl -s -o /dev/null -w '%{http_code}' -x http://wrong:wrong@127.0.0.1:2323 --max-time 15 http://api.ipify.org 2>/dev/null)
# https CONNECT: proxy drops the connection on bad auth (curl exits nonzero)
if curl -s -o /dev/null -x http://wrong:wrong@127.0.0.1:2323 --max-time 15 "https://api.ipify.org" 2>/dev/null; then
  bad "https bad-auth unexpectedly allowed"
else
  if [[ "$http_code" == "407" ]]; then
    pass "rejected (http=407, https conn dropped)"
  else
    bad "http_code=$http_code (expected 407)"
  fi
fi

echo "[4/5] management API node list (~4 nodes)"
nodes=$(curl -sS --max-time 10 "$API/api/nodes" 2>/dev/null || true)
if [[ -n "$nodes" ]]; then
  count=$(printf '%s' "$nodes" | grep -o '"name"' | wc -l | tr -d ' ')
  pass "API returned ~$count nodes"
else
  bad "management API unreachable (/api/nodes)"
fi

echo "[5/5] failover (manual step, see test/README.md)"
echo "     stop a node then re-run checks 1/2 to observe remaining egress."

echo
if [[ $fail -eq 0 ]]; then echo "ALL PASS"; else echo "SOME FAILED"; exit 1; fi
