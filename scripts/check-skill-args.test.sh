#!/bin/bash
# Skill arguments: a one-digit $N in a SKILL.md body fails naming the file, line and token,
# once per hit; text Claude Code leaves as written, $ARGUMENTS[N] and frontmatter pass;
# a root with no skills fails. The cases match what Claude Code 2.1.358 rendered.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
check="$here/check-skill-args.sh"
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
mkdir -p "$sandbox/skills/bad" "$sandbox/skills/good"

run() { rc=0; out=$(SKILL_ARGS_ROOT="$sandbox" bash "$check" 2>&1) || rc=$?; }

cat > "$sandbox/skills/good/SKILL.md" <<'MD'
---
name: good
description: costs $5 flat
---
`$40-80` $12 $1M $5k $1_a $1.50 $1,000 ${1}
\$5 and \\\$5
$ARGUMENTS $ARGUMENTS[0]
MD
run
[ "$rc" -eq 0 ] || { echo "FAIL: text left as written should pass"; echo "$out"; exit 1; }

cat > "$sandbox/skills/bad/SKILL.md" <<'MD'
---
name: bad
description: costs $9 flat
---
between $5 and $50,000
clean line
`$2-80` then $3.
\\$4
$6, $7/mo
```
awk $1
```
ends $8
MD
run
[ "$rc" -eq 1 ] || { echo "FAIL: a one-digit \$N should exit 1, got $rc"; echo "$out"; exit 1; }
want='5: $5
7: $2
7: $3
8: $4
9: $6
9: $7
11: $1
13: $8'
got=$(echo "$out" | sed -n 's|^skills/bad/SKILL.md:\([0-9]*: \$[0-9]\) is .*|\1|p')
[ "$got" = "$want" ] || { echo "FAIL: expected these hits:"; echo "$want"; echo "got:"; echo "$out"; exit 1; }
! echo "$out" | grep -qF 'skills/good/' || { echo "FAIL: the clean skill should not be named"; echo "$out"; exit 1; }

rm -r "$sandbox/skills/bad" "$sandbox/skills/good"
run
[ "$rc" -ne 0 ] && echo "$out" | grep -qF 'no skills found' || { echo "FAIL: a root with no skills should fail"; echo "$out"; exit 1; }
echo "check-skill-args.test: PASS"
