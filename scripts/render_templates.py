#!/usr/bin/env python3
"""Render {{VARIABLE}} placeholders from .env into build/."""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ENV_PATH = ROOT / ".env"
TEMPLATE_ROOTS = [
    ROOT / "aws" / "iam" / "templates",
    ROOT / "sql" / "snowflake" / "templates",
]
BUILD = ROOT / "build"


def load_env(path: Path) -> dict[str, str]:
    values: dict[str, str] = dict(os.environ)
    if not path.exists():
        raise SystemExit("Missing .env. Copy .env.example to .env first.")
    for raw in path.read_text().splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        values[key.strip()] = value.strip().strip('"').strip("'")
    values.setdefault("LOAD_DATE", "")
    if not values["LOAD_DATE"]:
        from datetime import date
        values["LOAD_DATE"] = date.today().isoformat()
    values.setdefault("BATCH_ID", "")
    if not values["BATCH_ID"]:
        values["BATCH_ID"] = values["LOAD_DATE"].replace("-", "") + "_01"
    return values


def render_text(text: str, values: dict[str, str], source: Path) -> str:
    missing: set[str] = set()

    def repl(match: re.Match[str]) -> str:
        key = match.group(1)
        value = values.get(key, "")
        if value == "":
            missing.add(key)
        return value

    rendered = re.sub(r"\{\{([A-Z0-9_]+)\}\}", repl, text)
    if missing:
        print(f"WARNING {source.name}: empty values for {', '.join(sorted(missing))}", file=sys.stderr)
    return rendered


def main() -> None:
    values = load_env(ENV_PATH)
    BUILD.mkdir(exist_ok=True)
    for base in TEMPLATE_ROOTS:
        for src in base.rglob("*.tpl"):
            rel = src.relative_to(base)
            out_dir = BUILD / ("aws" if "iam" in str(base) else "snowflake") / rel.parent
            out_dir.mkdir(parents=True, exist_ok=True)
            out = out_dir / src.name.removesuffix(".tpl")
            out.write_text(render_text(src.read_text(), values, src))
            print(out.relative_to(ROOT))


if __name__ == "__main__":
    main()
