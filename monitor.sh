#!/usr/bin/env bash
export PYTHONIOENCODING=utf-8
TOKEN="${GH_TOKEN:?需要 GH_TOKEN 环境变量}"
REPO="zhangyongkuanhan/k2p-firmware"
RUN_ID="47012599065"
LOG="$(cd "$(dirname "$0")" && pwd)/monitor.log"
: > "$LOG"
LAST=""

for i in $(seq 1 240); do
  JOBS=$(curl -s -m 20 -H "Authorization: Bearer $TOKEN" \
    "https://api.github.com/repos/$REPO/actions/runs/$RUN_ID/jobs")

  SNAP=$(echo "$JOBS" | python -c "
import sys, json
try:
    d = json.load(sys.stdin)
    j = d['jobs'][0]
    print('STATUS|%s|%s' % (j['status'], j.get('conclusion') or '-'))
    for s in j.get('steps', []):
        print('STEP|%s|%s|%s' % (s['name'], s['status'], s.get('conclusion') or '-'))
except Exception as e:
    print('ERR|%s' % e)
" 2>/dev/null)

  if [ "$SNAP" != "$LAST" ]; then
    {
      echo "==== $(date +%H:%M:%S) ===="
      echo "$SNAP"
    } >> "$LOG"
    LAST="$SNAP"
  fi

  case "$SNAP" in
    *"STATUS|completed"*) break ;;
  esac
  sleep 45
done

echo "MONITOR_EXIT $(date +%H:%M:%S)" >> "$LOG"
