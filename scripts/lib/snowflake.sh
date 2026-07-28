#!/usr/bin/env bash
set -euo pipefail

run_snowflake_file() {
  local file="$1"
  if command -v snow >/dev/null 2>&1; then
    snow sql -c "$SNOWFLAKE_CONNECTION" -f "$file"
  elif command -v snowsql >/dev/null 2>&1; then
    snowsql -c "$SNOWFLAKE_CONNECTION" -f "$file"
  else
    echo "Neither Snowflake CLI ('snow') nor SnowSQL ('snowsql') is installed." >&2
    return 1
  fi
}
