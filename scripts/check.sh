#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Checking Python syntax and missing-key safety..."
python3 -m py_compile "$ROOT/python/generate.py"
if env -u POYO_API_KEY python3 "$ROOT/python/generate.py" >/dev/null 2>&1; then
  echo "FAIL: python/generate.py must fail safely without POYO_API_KEY" >&2
  exit 1
fi

if command -v node >/dev/null 2>&1; then
  echo "Checking Node.js syntax and missing-key safety..."
  node --check "$ROOT/node/index.mjs"
  if env -u POYO_API_KEY node "$ROOT/node/index.mjs" >/dev/null 2>&1; then
    echo "FAIL: node/index.mjs must fail safely without POYO_API_KEY" >&2
    exit 1
  fi
else
  echo "SKIP: node not found in PATH (Node syntax check will run in CI on Node 22)"
fi

echo "Validating JSON payloads against Qwen Image 3.5 schema..."
python3 - "$ROOT" <<'PY'
import json, pathlib, re, sys

root = pathlib.Path(sys.argv[1])
allowed_sizes = {"1:1", "4:3", "3:4", "16:9", "9:16", "3:2", "2:3", "21:9", "auto"}
allowed_formats = {"png", "jpeg", "webp"}
allowed_expansion = {"agent", "direct"}

payloads = sorted((root / "payloads").glob("*.json"))
assert payloads, "No payload JSON files found"

for path in payloads:
    data = json.loads(path.read_text(encoding="utf-8"))
    assert data.get("model") == "qwen-image-3.5", f"{path.name}: wrong model"
    inp = data.get("input") or {}
    prompt = (inp.get("prompt") or "").strip()
    assert 1 <= len(prompt) <= 5000, f"{path.name}: prompt length out of range"
    image_urls = inp.get("image_urls")
    if image_urls is not None:
        assert isinstance(image_urls, list) and 1 <= len(image_urls) <= 10, f"{path.name}: image_urls must have 1-10 URLs"
        for u in image_urls:
            assert u.startswith(("http://", "https://")) and "example.com" not in u, f"{path.name}: invalid URL {u}"
    if "size" in inp:
        assert inp["size"] in allowed_sizes, f"{path.name}: invalid size"
    res = inp.get("resolution", "1K")
    assert res in {"1K", "2K"}, f"{path.name}: invalid resolution"
    if "n" in inp:
        assert isinstance(inp["n"], int) and 1 <= inp["n"] <= 6, f"{path.name}: invalid n"
    fmt = inp.get("output_format", "png")
    assert fmt in allowed_formats, f"{path.name}: invalid output_format"
    bg = inp.get("background", "auto")
    assert bg in {"auto", "transparent"}, f"{path.name}: invalid background"
    if bg == "transparent":
        assert fmt in {"png", "webp"}, f"{path.name}: transparent requires png/webp"
    consistent = bool(inp.get("consistent_edit", False))
    if consistent:
        assert image_urls, f"{path.name}: consistent_edit requires image_urls"
        assert bg != "transparent", f"{path.name}: consistent_edit conflicts with transparent"
    if "prompt_expansion_mode" in inp:
        assert inp["prompt_expansion_mode"] in allowed_expansion, f"{path.name}: invalid prompt_expansion_mode"
    if "seed" in inp:
        assert isinstance(inp["seed"], int) and 0 <= inp["seed"] <= 2147483647, f"{path.name}: invalid seed"
    print(f"  OK {path.name}")

secret_re = re.compile(r"poyo_[A-Za-z0-9_-]{20,}")
for path in root.rglob("*"):
    if not path.is_file() or any(p in {".git", "node_modules", "__pycache__"} for p in path.parts):
        continue
    text = path.read_text(encoding="utf-8", errors="ignore")
    assert not secret_re.search(text), f"Possible API key in {path}"

print("All offline checks passed.")
PY
