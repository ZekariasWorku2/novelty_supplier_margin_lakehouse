#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"

[[ -f "$ENV_FILE" ]] || cp "$ROOT_DIR/.env.example" "$ENV_FILE"
load_env
require_cmd python3

log "Creating Python virtual environment"
python3 -m venv "$ROOT_DIR/.venv"
# shellcheck disable=SC1091
source "$ROOT_DIR/.venv/bin/activate"
python -m pip install --upgrade pip
python -m pip install -r "$ROOT_DIR/requirements.txt"

log "Creating local working directories"
mkdir -p "$ROOT_DIR/data/extracts/$LOAD_DATE" "$ROOT_DIR/build" "$ROOT_DIR/logs"

cat <<MSG
Local environment initialized.

Next:
  1. Edit $ENV_FILE
  2. Configure a Snowflake CLI/SnowSQL connection named: $SNOWFLAKE_CONNECTION
  3. Run: make aws-foundation
MSG
