#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT_DIR/dist"
APP_NAME="boplay-tv7-roku"
STAMP="$(date +%Y%m%d_%H%M%S)"
OUT_FILE="$OUT_DIR/${APP_NAME}_${STAMP}.zip"

mkdir -p "$OUT_DIR"
cd "$ROOT_DIR"

rm -f "$OUT_FILE"
if command -v zip >/dev/null 2>&1; then
  zip -r "$OUT_FILE" manifest source components images >/dev/null
else
	OUT_FILE="$OUT_FILE" python3 - <<'PY'
import os
import zipfile

root = os.getcwd()
out_file = os.environ.get("OUT_FILE")
if not out_file:
	raise SystemExit("OUT_FILE env var missing")

paths = ["manifest", "source", "components", "images"]
with zipfile.ZipFile(out_file, "w", compression=zipfile.ZIP_DEFLATED) as zf:
	for p in paths:
		full = os.path.join(root, p)
		if os.path.isfile(full):
			zf.write(full, arcname=p)
		else:
			for dirpath, _, filenames in os.walk(full):
				for fn in filenames:
					f = os.path.join(dirpath, fn)
					arc = os.path.relpath(f, root)
					zf.write(f, arcname=arc)
PY
fi

echo "✅ Package created: $OUT_FILE"
