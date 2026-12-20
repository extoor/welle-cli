#!/bin/sh
# DAB Band III scan through an rtl_tcp server with the welle-cli image: one welle-cli container (read-only, non-root,
# no capabilities, web interface published on 127.0.0.1 only) is retuned channel by channel over its web interface,
# and the mux.json of every channel is saved as <out dir>/<channel>.json (summary: dab-summary.py).
# rtl_tcp serves one client: nothing else can use the receiver during the scan (about 40 channels x seconds).
# Usage: dab-scan.sh <image> <rtl_tcp host:port> <out dir> [seconds per channel, default 20] [gain, default -1 = auto]
set -eu
if [ $# -lt 3 ]; then sed -n '2,6p' "$0" >&2; exit 2; fi
image=$1 src=$2 out=$3 secs=${4:-20} gain=${5:--1}
case "$src" in *[!A-Za-z0-9.:-]* | *:*:* | :* | *: | '') echo "bad rtl_tcp address '$src'" >&2; exit 2 ;; esac
case "$src" in *:*) ;; *) echo "rtl_tcp address needs host:port" >&2; exit 2 ;; esac
case "$secs" in *[!0-9]* | '' | 0) echo "bad seconds '$secs'" >&2; exit 2 ;; esac
case "$gain" in -1 | [0-9] | [0-9][0-9] | [0-9][0-9][0-9]) ;; *) echo "bad gain '$gain'" >&2; exit 2 ;; esac
port=7979
name=welle-scan
url="http://127.0.0.1:$port"
channels="5A 5B 5C 5D 6A 6B 6C 6D 7A 7B 7C 7D 8A 8B 8C 8D 9A 9B 9C 9D 10A 10N 10B 10C 10D
  11A 11N 11B 11C 11D 12A 12N 12B 12C 12D 13A 13B 13C 13D 13E 13F"

mkdir -p "$out"
docker run -d --name "$name" --read-only --cap-drop ALL --security-opt no-new-privileges \
  --memory 512m --pids-limit 128 -p "127.0.0.1:$port:$port" \
  "$image" -F "rtl_tcp,$src" -c 5A -g "$gain" -w "$port" -T > /dev/null
trap 'docker logs "$name" > "$out/welle-cli.log" 2>&1 || true; docker rm -f "$name" > /dev/null 2>&1 || true' EXIT
trap 'exit 130' INT TERM

i=0
until curl -fsS --max-time 2 "$url/mux.json" -o /dev/null 2> /dev/null; do
  i=$((i + 1))
  if [ "$i" -ge 30 ]; then echo "welle-cli web interface did not come up" >&2; exit 1; fi
  sleep 1
done
for ch in $channels; do
  curl -fsS --max-time 5 -X POST --data "$ch" "$url/channel" > /dev/null
  sleep "$secs"
  curl -fsS --max-time 10 "$url/mux.json" -o "$out/$ch.json"
  echo "$ch" >&2
done
