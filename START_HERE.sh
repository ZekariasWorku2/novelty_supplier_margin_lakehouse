#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
[[ -f .env ]] || cp .env.example .env
cat <<MSG
Starter environment prepared.

1. Edit .env:
     nano .env
2. Check prerequisites:
     make prereq
3. Initialize Python/dbt:
     make init
4. Follow:
     docs/DEPLOYMENT_RUNBOOK.md
MSG
