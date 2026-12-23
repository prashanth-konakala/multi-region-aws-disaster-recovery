#!/usr/bin/env bash
# Read-only health check for one or more URLs.
# Usage: ./scripts/health-check.sh https://app.example.com/health [more-urls...]
set -u

if [ "$#" -eq 0 ]; then
  echo "Usage: $0 <url> [url...]" >&2
  exit 2
fi

fail=0
for url in "$@"; do
  code=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 10 "$url" || echo "000")
  if [ "$code" -ge 200 ] && [ "$code" -lt 400 ]; then
    echo "OK   $code  $url"
  else
    echo "FAIL $code  $url"
    fail=1
  fi
done
exit "$fail"
