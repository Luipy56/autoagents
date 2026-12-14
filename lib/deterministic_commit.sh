#!/usr/bin/env bash
# V2-013 optional deterministic stamp commit (no LLM).
# Commits only allowlisted stamp paths when queue has work — mirrors committer local policy spirit.
set -euo pipefail
REPO_ROOT="${1:?repo root}"
MSG="${2:-chore(agents): deterministic stamp}"
cd "$REPO_ROOT"
# Safety: only stage known stamp/meta paths if present
mapfile -t paths < <(git status --porcelain | awk '{print $2}' | grep -E '^(agents/)?(001-gh-reviewer|005-marketing|007-quality|008-enhancement|telemetry|state)/' || true)
if ((${#paths[@]} == 0)); then
  echo "deterministic_commit: nothing allowlisted to commit"
  exit 0
fi
git add -- "${paths[@]}"
if git diff --cached --quiet; then
  echo "deterministic_commit: nothing staged"
  exit 0
fi
git commit -m "$MSG"
echo "deterministic_commit: committed"
