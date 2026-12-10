#!/bin/bash
# Skill body size: a body over 24,000 bytes fails naming the skill and its size;
# the frontmatter does not count toward the limit; a body at exactly the limit passes.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
check="$here/check-skill-size.sh"
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
mkdir -p "$sandbox/skills/small" "$sandbox/skills/edge" "$sandbox/skills/huge" "$sandbox/skills/fm"

fixture() { # dir, body bytes, frontmatter filler bytes
  { printf -- '---\nname: %s\ndescription: %s\n---\n' "$1" "$(head -c "$3" /dev/zero | tr '\0' x)"
    head -c "$2" /dev/zero | tr '\0' y; } > "$sandbox/skills/$1/SKILL.md"
}
fixture small 100 5
fixture edge 24000 5
fixture fm 100 30000
fixture huge 24001 5

rc=0
out=$(SKILL_SIZE_ROOT="$sandbox" bash "$check" 2>&1) || rc=$?
[ "$rc" -ne 0 ] || { echo "FAIL: an oversized body should exit nonzero"; echo "$out"; exit 1; }
echo "$out" | grep -qF 'huge is 24001' || { echo "FAIL: expected the skill name and size"; echo "$out"; exit 1; }
for ok in small edge fm; do
  ! echo "$out" | grep -qF "$ok is" || { echo "FAIL: $ok should pass"; echo "$out"; exit 1; }
done

rm -r "$sandbox/skills/huge"
SKILL_SIZE_ROOT="$sandbox" bash "$check" >/dev/null 2>&1 || { echo "FAIL: all bodies within the limit should pass"; exit 1; }
echo "check-skill-size.test: PASS"
