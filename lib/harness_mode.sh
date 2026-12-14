# harness_mode.sh — AutoAgents V2 mode switch skeleton (V2-001)
# shellcheck shell=bash
#
# AGENT_HARNESS_MODE: legacy | standard | review (case-insensitive aliases ok)
# Default: legacy (production-safe until STANDARD is validated).
#
# Until STANDARD/REVIEW execution paths are implemented, those modes resolve to
# the LEGACY pipeline with an explicit warning. Missing/invalid values → legacy.

harness_mode_normalize() {
  local raw="${1:-}"
  raw="$(printf '%s' "$raw" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
  case "$raw" in
    '' | legacy | a | classic | stock) printf 'legacy' ;;
    standard | std | c | minimal) printf 'standard' ;;
    review | b | reviewed) printf 'review' ;;
    *) printf 'invalid:%s' "$raw" ;;
  esac
}

# Sets globals:
#   AGENT_HARNESS_MODE_RESOLVED  — legacy|standard|review (what was requested, normalized)
#   AGENT_HARNESS_MODE_EFFECTIVE — pipeline actually used this cycle
#   AGENT_HARNESS_MODE_FALLBACK  — 1 if standard/review fell back to legacy
harness_mode_init() {
  local normalized requested effective fallback=0
  normalized="$(harness_mode_normalize "${AGENT_HARNESS_MODE:-legacy}")"
  if [[ "$normalized" == invalid:* ]]; then
    echo "harness_mode: invalid AGENT_HARNESS_MODE='${AGENT_HARNESS_MODE}' — using legacy" >&2
    requested='legacy'
  else
    requested="$normalized"
  fi

  # Feature flags: flip to 1 when V2-005 / V2-007 land.
  local standard_ready="${AGENT_V2_STANDARD_READY:-0}"
  local review_ready="${AGENT_V2_REVIEW_READY:-0}"

  case "$requested" in
    legacy)
      effective='legacy'
      ;;
    standard)
      if [[ "$standard_ready" == "1" ]]; then
        effective='standard'
      else
        effective='legacy'
        fallback=1
        echo "harness_mode: STANDARD requested but not implemented yet (AGENT_V2_STANDARD_READY!=1) — using LEGACY path" >&2
      fi
      ;;
    review)
      if [[ "$review_ready" == "1" ]]; then
        effective='review'
      else
        effective='legacy'
        fallback=1
        echo "harness_mode: REVIEW requested but not implemented yet (AGENT_V2_REVIEW_READY!=1) — using LEGACY path" >&2
      fi
      ;;
  esac

  AGENT_HARNESS_MODE_RESOLVED="$requested"
  AGENT_HARNESS_MODE_EFFECTIVE="$effective"
  AGENT_HARNESS_MODE_FALLBACK="$fallback"
  export AGENT_HARNESS_MODE_RESOLVED AGENT_HARNESS_MODE_EFFECTIVE AGENT_HARNESS_MODE_FALLBACK
}

harness_mode_log() {
  echo "harness_mode: requested=${AGENT_HARNESS_MODE_RESOLVED:-?} effective=${AGENT_HARNESS_MODE_EFFECTIVE:-?} fallback=${AGENT_HARNESS_MODE_FALLBACK:-0}" >&2
}

# True if the LEGACY fragmented FEAT pipeline should run (today: always until STANDARD exists).
harness_mode_use_legacy_pipeline() {
  [[ "${AGENT_HARNESS_MODE_EFFECTIVE:-legacy}" == "legacy" ]]
}
