#!/usr/bin/env bash
# Measure one analyze run. Stall 180s without CPU or dump growth. Ceiling 3600s.
# Writes dump, stderr, RSS samples, and a one-line summary into the slice dir.
set -u
root=/span
slice="$root/.dev-notes/activities/span-v1-contexts/artifacts/bg/M5/job-repair"
tag=${1:?tag}
analysis=${2:?analysis}
method=${3:?method}
xtu=${4:?xtu}
stall_s=${5:-180}
ceiling_s=${6:-3600}
dump="$slice/${tag}.dump"
err="$slice/${tag}.err"
rss="$slice/${tag}.rss.log"
sum="$slice/${tag}.summary"
: >"$dump"
: >"$err"
: >"$rss"

oom_kill() {
  if [ -r /sys/fs/cgroup/memory.events ]; then
    awk '/^oom_kill / { print $2 }' /sys/fs/cgroup/memory.events
  else
    echo missing
  fi
}

before_oom=$(oom_kill)
extra=()
if [ "$method" = callstring ]; then
  extra=(--context=callstring --k=2)
else
  extra=(--context=value)
fi

start=$(date +%s.%N)
wall0=$(date +%s)
/span/span/bin/span analyze --log-level=error --analysis="$analysis" \
  --mode=inter --entry=main --dump-facts=bb "${extra[@]}" "$xtu" >"$dump" 2>"$err" &
pid=$!
peak_rss=0
peak_hwm=0
stall_from=$wall0
last_cpu=-1
last_dump=-1
reason=exit
while kill -0 "$pid" 2>/dev/null; do
  now_s=$(date +%s)
  if [ -r "/proc/$pid/status" ]; then
    rss_kb=$(awk '/^VmRSS:/ { print $2 }' "/proc/$pid/status")
    hwm_kb=$(awk '/^VmHWM:/ { print $2 }' "/proc/$pid/status")
    if [ -n "${rss_kb:-}" ] && [ "$rss_kb" -gt "$peak_rss" ]; then peak_rss=$rss_kb; fi
    if [ -n "${hwm_kb:-}" ] && [ "$hwm_kb" -gt "$peak_hwm" ]; then peak_hwm=$hwm_kb; fi
  fi
  cpu=$(awk '{ print $14 + $15 }' "/proc/$pid/stat" 2>/dev/null || true)
  dump_sz=$(wc -c <"$dump" | tr -d ' ')
  printf 't=%s rss_kb=%s hwm_kb=%s cpu=%s dump=%s\n' "$now_s" "${rss_kb:-0}" "${hwm_kb:-0}" "${cpu:-0}" "$dump_sz" >>"$rss"
  if [ -n "$cpu" ] && { [ "$cpu" != "$last_cpu" ] || [ "$dump_sz" != "$last_dump" ]; }; then
    last_cpu=$cpu
    last_dump=$dump_sz
    stall_from=$now_s
  fi
  if [ $((now_s - wall0)) -ge "$ceiling_s" ]; then
    reason=ceiling
    kill "$pid" 2>/dev/null || true
    sleep 1
    kill -9 "$pid" 2>/dev/null || true
    break
  fi
  if [ $((now_s - stall_from)) -ge "$stall_s" ]; then
    reason=stall
    kill "$pid" 2>/dev/null || true
    sleep 1
    kill -9 "$pid" 2>/dev/null || true
    break
  fi
  sleep 2
done
wait "$pid"
rc=$?
end=$(date +%s.%N)
wall=$(awk -v a="$start" -v b="$end" 'BEGIN { printf "%.1f", b - a }')
after_oom=$(oom_kill)
dump_sz=$(wc -c <"$dump" | tr -d ' ')
err_sz=$(wc -c <"$err" | tr -d ' ')
printf 'exit=%s wall=%s reason=%s peak_rss_kb=%s peak_hwm_kb=%s peak_hwm_gb=%s dump_bytes=%s err_bytes=%s oom_before=%s oom_after=%s\n' \
  "$rc" "$wall" "$reason" "$peak_rss" "$peak_hwm" "$(awk -v k="$peak_hwm" 'BEGIN { printf "%.2f", k/1024/1024 }')" \
  "$dump_sz" "$err_sz" "$before_oom" "$after_oom" >"$sum"
cat "$sum"
