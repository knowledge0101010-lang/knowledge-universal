#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
for f in README.md SECURITY.md CONTRIBUTING.md .gitignore .editorconfig; do
  [ -f "$f" ] || { echo "missing: $f"; fail=1; }
done

# Tracked secret-looking files must not exist.
if git ls-files | grep -E '(^|/)\.env($|\.)|\.(pem|key)$' | grep -v '\.env\.example$' >/dev/null; then
  echo "tracked secret-looking file found (path withheld from value check)"; fail=1
fi

# Markdown files should end with a newline.
while IFS= read -r -d '' f; do
  [ -s "$f" ] && [ -n "$(tail -c1 "$f")" ] && { echo "no trailing newline: $f"; fail=1; }
done < <(find . -path ./.git -prune -o -name '*.md' -print0)

[ "$fail" -eq 0 ] && echo "check: OK"
exit "$fail"
