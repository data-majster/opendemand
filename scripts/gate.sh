#!/usr/bin/env bash
# Gate projektu — składnia + testy, które istnieją. Bez instalowania niczego.
set -u
fail=0
files=$(git ls-files)

echo "· Python"
py=$(printf '%s\n' "$files" | grep -E '\.py$' || true)
if [ -n "$py" ]; then
  while IFS= read -r f; do
    python3 - "$f" <<'PY' || fail=1
import sys
p = sys.argv[1]
compile(open(p, encoding="utf-8").read(), p, "exec")
PY
  done <<< "$py"
fi

echo "· PHP"
phpf=$(printf '%s\n' "$files" | grep -E '\.php$' || true)
if [ -n "$phpf" ] && command -v php >/dev/null 2>&1; then
  while IFS= read -r f; do
    php -l "$f" >/dev/null || fail=1
  done <<< "$phpf"
fi

echo "· Node"
if [ -f package.json ]; then
  npm test --if-present --silent || fail=1
  npm run lint --if-present --silent || fail=1
fi

echo "· pytest"
if [ -f pyproject.toml ] && command -v pytest >/dev/null 2>&1; then
  pytest -q || fail=1
fi

if [ "$fail" -ne 0 ]; then
  echo "✗ gate: błędy powyżej"
  exit 1
fi
echo "✓ gate: czysto"
