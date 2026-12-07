#!/usr/bin/env bash
# In-game check of every village panel and side icon (verify/<panel>.json) with the real client on
# WebGL (the phones' renderer): AS3 errors, page errors and HTTP 4xx/5xx per panel go to
# out/vv-results.txt, screenshots to out/vv-<panel>-0/1/2.png. Then verify/win-mission.json wins a
# Grade C mission (the battle audit must pass and pay). Uses devenv/secrets/e2e-blue.txt.
#   bash verify/run-all.sh
cd "$(dirname "$0")/.."
: > out/vv-results.txt
for f in verify/*.json; do
  n=$(basename "$f" .json)
  [ "$n" = "win-mission" ] && continue
  LOGIN_FILE=e2e-blue.txt timeout 240 node run.mjs "$f" > /dev/null 2>&1; code=$?
  errs=$(grep -c -E "Error #[0-9]+|TypeError|ReferenceError|RangeError|Uncaught|PAGEERROR|panicked|^HTTP (4|5)[0-9][0-9]" out/console.log)
  echo "$n exit=$code errors=$errs" >> out/vv-results.txt
  grep -E "Error #[0-9]+|TypeError|ReferenceError|RangeError|Uncaught|PAGEERROR|panicked|^HTTP (4|5)[0-9][0-9]" out/console.log | sort | uniq -c | head -8 | sed "s/^/    /" >> out/vv-results.txt
done
LOGIN_FILE=e2e-blue.txt timeout 480 node run.mjs verify/win-mission.json > /dev/null 2>&1; echo "win-mission exit=$?" >> out/vv-results.txt
echo ALLDONE >> out/vv-results.txt
