#!/bin/bash
# Antigravity loads at most 24,000 bytes of a skill body and drops the rest with no message.
# Body = the file minus its YAML frontmatter. Fail naming each skill over the limit.
# SKILL_SIZE_ROOT points at a directory holding skills/*/SKILL.md (tests use a fixture).
set -u
root=${SKILL_SIZE_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}
limit=24000
bad=0
for f in "$root"/skills/*/SKILL.md; do
  [ -f "$f" ] || continue
  size=$(sed '1,/^---$/d' "$f" | wc -c | tr -d '[:space:]')
  if [ "$size" -gt "$limit" ]; then
    echo "skill body over $limit bytes: $(basename "$(dirname "$f")") is $size (move reference material to its references/)"
    bad=1
  fi
done
exit $bad
