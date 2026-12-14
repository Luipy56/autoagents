#!/usr/bin/env bash
# V2-001 regression: harness mode normalize + fallback.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck source=../harness_mode.sh
source "${ROOT}/lib/harness_mode.sh"

fail=0
assert_eq() {
  local got="$1" want="$2" label="$3"
  if [[ "$got" != "$want" ]]; then
    echo "FAIL $label: got='$got' want='$want'" >&2
    fail=1
  else
    echo "ok $label"
  fi
}

assert_eq "$(harness_mode_normalize '')" legacy "empty→legacy"
assert_eq "$(harness_mode_normalize 'LEGACY')" legacy "LEGACY"
assert_eq "$(harness_mode_normalize 'standard')" standard "standard"
assert_eq "$(harness_mode_normalize 'review')" review "review"
assert_eq "$(harness_mode_normalize 'minimal')" standard "minimal alias"
assert_eq "$(harness_mode_normalize 'nope')" 'invalid:nope' "invalid"

AGENT_HARNESS_MODE=legacy AGENT_V2_STANDARD_READY=0 AGENT_V2_REVIEW_READY=0 harness_mode_init
assert_eq "$AGENT_HARNESS_MODE_RESOLVED" legacy "init legacy resolved"
assert_eq "$AGENT_HARNESS_MODE_EFFECTIVE" legacy "init legacy effective"
assert_eq "$AGENT_HARNESS_MODE_FALLBACK" 0 "init legacy no fallback"

AGENT_HARNESS_MODE=standard AGENT_V2_STANDARD_READY=0 harness_mode_init
assert_eq "$AGENT_HARNESS_MODE_RESOLVED" standard "init std resolved"
assert_eq "$AGENT_HARNESS_MODE_EFFECTIVE" legacy "init std fallback effective"
assert_eq "$AGENT_HARNESS_MODE_FALLBACK" 1 "init std fallback flag"

AGENT_HARNESS_MODE=standard AGENT_V2_STANDARD_READY=1 harness_mode_init
assert_eq "$AGENT_HARNESS_MODE_EFFECTIVE" standard "init std ready"
assert_eq "$AGENT_HARNESS_MODE_FALLBACK" 0 "init std ready no fallback"

AGENT_HARNESS_MODE=review AGENT_V2_REVIEW_READY=0 harness_mode_init
assert_eq "$AGENT_HARNESS_MODE_EFFECTIVE" legacy "init review fallback"

AGENT_HARNESS_MODE=bogus harness_mode_init
assert_eq "$AGENT_HARNESS_MODE_RESOLVED" legacy "invalid→legacy resolved"
assert_eq "$AGENT_HARNESS_MODE_EFFECTIVE" legacy "invalid→legacy effective"

if (( fail )); then
  echo "test_harness_mode: FAILED" >&2
  exit 1
fi
echo "test_harness_mode: all ok"
