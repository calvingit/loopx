#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
expect() {
  local actual
  actual="$(bash "$ROOT/loopx" classify --json "$1")"
  [ "$actual" = "$2" ] || { printf 'Expected %s, got %s\n' "$2" "$actual" >&2; exit 1; }
}
expect 'HTTP 429 Too Many Requests' '{"class":"rate_limit","retryable":true}'
expect 'HTTP 503' '{"class":"server","retryable":true}'
expect 'invalid API key' '{"class":"auth","retryable":false}'
expect 'Conversation interrupted' '{"class":"user_interrupt","retryable":false}'
expect 'something else' '{"class":"unknown","retryable":false}'
[ "$(bash "$ROOT/loopx" classify 'HTTP 429')" = rate_limit ]
if bash "$ROOT/loopx" classify --json >/dev/null 2>&1; then
  echo 'Missing text must fail' >&2; exit 1
fi
if bash "$ROOT/loopx" status --json >/dev/null 2>&1; then
  echo '--json must not be accepted by status' >&2; exit 1
fi
echo 'PASS: JSON classifier smoke tests'
