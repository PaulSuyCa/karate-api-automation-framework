#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

environment="${1:-dev}"
scope="${2:-full}"
case "$environment" in dev|cert) ;; *) echo "Use dev or cert" >&2; exit 2 ;; esac
case "$scope" in
  post) tag='@PostServerUsuarios' ;;
  full) tag='@ServerUsuarios' ;;
  *) echo "Use post or full" >&2; exit 2 ;;
esac

# Exact release tag, ephemeral data and an OS-assigned loopback-only port.
version='3.8.0'
container="$(docker run --rm -d -p 127.0.0.1::3000 "paulogoncalvesbh/serverest:$version")"
trap 'docker rm -f "$container" >/dev/null 2>&1 || true' EXIT
address="$(docker port "$container" 3000/tcp)"
if [[ ! "$address" =~ ^127\.0\.0\.1:[0-9]+$ ]]; then
  echo "Unexpected ServeRest port mapping" >&2
  exit 1
fi
base_url="http://$address"

ready=0
for attempt in {1..60}; do
  if curl --fail --silent --max-time 2 "$base_url/version" | jq -e --arg v "$version" '.version == $v' >/dev/null; then
    ready=1
    break
  fi
  sleep 1
done
if [[ "$ready" != 1 ]]; then
  echo "ServeRest $version did not become ready" >&2
  exit 1
fi

# Prevent stale reports from satisfying evidence checks.
report_dir="target/karate-reports/$environment/$scope"
rm -rf "$report_dir"
mvn -B -ntp "-Dtest=ServeRestRegressionIT" "-Dkarate.env=$environment" \
  "-Dserverest.baseUrl=$base_url" "-Dregression.tags=$tag" test
test -s "$report_dir/karate-summary.html"
test -s "$report_dir/karate-json/karate-events.jsonl"
