#!/usr/bin/env bash
# Push github-deploy/dbs-study/index.html to tndus2489/dbs-study and enable GitHub Pages.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"

gh repo view tndus2489/dbs-study >/dev/null

if [ ! -d .git ]; then
  git init -b main
  git remote add origin https://github.com/tndus2489/dbs-study.git
fi

git add index.html
if ! git diff --cached --quiet; then
  git -c user.name="tndus2489" -c user.email="tndus2489@users.noreply.github.com" commit -m "DBS 성경연구 배포"
fi
git push -u origin main

# Enable GitHub Pages from main branch root
if ! gh api /repos/tndus2489/dbs-study/pages >/dev/null 2>&1; then
  gh api -X POST /repos/tndus2489/dbs-study/pages --input - <<'JSON'
{"source":{"branch":"main","path":"/"}}
JSON
fi

# Wait for the live URL
for i in $(seq 1 12); do
  code="$(curl -s -o /dev/null -w '%{http_code}' https://tndus2489.github.io/dbs-study/ || true)"
  echo "check $i: HTTP $code"
  [ "$code" = "200" ] && exit 0
  sleep 10
done
exit 1
