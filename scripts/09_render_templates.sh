#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env
python3 "$ROOT_DIR/scripts/render_templates.py"
