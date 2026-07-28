#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ENV_FILE="${ROOT_DIR}/.env"

log() { printf '\n[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"; }
warn() { printf '\nWARNING: %s\n' "$*" >&2; }
die() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

load_env() {
  [[ -f "$ENV_FILE" ]] || die "Missing .env. Run: cp .env.example .env"
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a

  AWS_REGION="${AWS_REGION:-us-east-1}"
  AWS_PROFILE="${AWS_PROFILE:-default}"
  LOAD_DATE="${LOAD_DATE:-$(date '+%Y-%m-%d')}"
  BATCH_ID="${BATCH_ID:-${LOAD_DATE//-/}_01}"
  export AWS_REGION AWS_PROFILE LOAD_DATE BATCH_ID

  if [[ -z "${AWS_ACCOUNT_ID:-}" ]]; then
    AWS_ACCOUNT_ID="$(aws sts get-caller-identity --profile "$AWS_PROFILE" --query Account --output text 2>/dev/null || true)"
    export AWS_ACCOUNT_ID
  fi
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "Required command not found: $1"
}

aws_cli() {
  aws --profile "$AWS_PROFILE" --region "$AWS_REGION" "$@"
}

confirm() {
  local prompt="$1"
  if [[ "${AUTO_CONFIRM:-false}" == "true" ]]; then return 0; fi
  read -r -p "$prompt [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]] || die "Cancelled."
}

ensure_dir() { mkdir -p "$1"; }
