#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"

commands=(aws python3 jq sqlcmd)
optional=(snow snowsql dbt)

log "Checking required commands"
missing=0
for cmd in "${commands[@]}"; do
  if command -v "$cmd" >/dev/null 2>&1; then printf '  OK   %s\n' "$cmd"; else printf '  MISS %s\n' "$cmd"; missing=1; fi
done

printf '\nSnowflake/dbt commands (installed during or after init):\n'
for cmd in "${optional[@]}"; do
  if command -v "$cmd" >/dev/null 2>&1; then printf '  OK   %s\n' "$cmd"; else printf '  INFO %s not currently found\n' "$cmd"; fi
done

[[ $missing -eq 0 ]] || die "Install missing required tools. See docs/PREREQUISITES.md."

log "Checking AWS identity"
load_env
aws sts get-caller-identity --profile "$AWS_PROFILE"

log "Prerequisite check passed"
