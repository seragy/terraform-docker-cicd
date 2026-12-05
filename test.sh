#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
expected=${EXPECTED_MARKER:-iac-pipeline-ready}
response=""
for attempt in {1..30}; do
  if response=$(docker exec test-client wget -T 2 -qO- http://web 2>/dev/null); then break; fi
  sleep 1
done
[[ -n "$response" ]] || { echo "FAIL: test-client could not reach http://web" >&2; exit 1; }
printf '%s\n' "$response"
[[ "$response" == *"$expected"* ]] || { echo "FAIL: missing expected release marker: $expected" >&2; exit 1; }
# Full-body comparison demonstrates that Nginx serves the mounted file.
[[ "$response" == "$(cat web/index.html)" ]] || { echo "FAIL: mounted content mismatch" >&2; exit 1; }
[[ "$(docker exec test-client wget -T 2 -qO- http://web/health)" == "healthy" ]]
curl --fail --silent --show-error --max-time 5 http://127.0.0.1:8080/health
[[ "$(docker inspect --format '{{.State.Running}}' web)" == "true" ]]
[[ "$(docker inspect --format '{{.State.Running}}' test-client)" == "true" ]]
[[ "$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "/usr/share/nginx/html/index.html"}}{{.Type}}:{{.RW}}{{end}}{{end}}' web)" == "bind:false" ]]
echo "PASS: test-client -> http://web; mounted content matches; /health works internally and on localhost."
