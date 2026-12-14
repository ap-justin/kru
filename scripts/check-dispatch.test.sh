#!/bin/bash
# table tests for check-dispatch.sh: the exit code a caller reads (0 the gate would not
# refuse, 2 refused, 3 the check could not run), which stream carries what, and that a
# pre-check leaves nothing in the store. run: bash scripts/check-dispatch.test.sh
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
script="$here/check-dispatch.sh"

# a home of its own, so a stray write to the real store shows up as a failure here
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
mkdir -p "$sandbox/home" "$sandbox/plain" "$sandbox/repo"

# the /plugin options reach the gate through the store helper, so a developer's own
# would switch it in every case below; a case that wants one passes it in envs
strip=(-u KRU_HOME -u KRU_PROJECT -u KRU_PROJECT_STORE -u KRU_STORE_URL -u KRU_STORE_REPO -u KRU_NO_GATE -u CLAUDE_PLUGIN_ROOT)
for var in $(compgen -e | grep '^CLAUDE_PLUGIN_OPTION_'); do strip+=(-u "$var"); done

pass=0 fail=0
out=""; err=""; code=0
envs=()
run() { # payload, optional plugin-root argument; envs holds extra VAR=value pairs
  local payload=$1 arg=${2-}
  local -a cmd=(bash "$script")
  [ -n "$arg" ] && cmd+=("$arg")
  out=$(printf '%s' "$payload" |
    env "${strip[@]}" HOME="$sandbox/home" ${envs[@]+"${envs[@]}"} \
      "${cmd[@]}" 2> "$sandbox/err")
  code=$?
  err=$(cat "$sandbox/err")
  envs=()
}

ok() { # name, condition result already evaluated by the caller
  if [ "$1" = true ]; then pass=$((pass + 1)); else
    fail=$((fail + 1)); printf 'FAIL: %s (exit %s)\n  out: %s\n  err: %s\n' "$2" "$code" "$out" "$err"; fi
}

brief() { # seat, prompt
  jq -nc --arg s "$1" --arg p "$2" --arg c "$sandbox/repo" \
    '{session_id:"test", cwd:$c, tool_input:{subagent_type:$s, prompt:$p, description:"t"}}'
}

# a brief the scans have nothing to say about: anchors by name, no hedge, and both the
# items the gate supplies rather than refuses over already in it
clean="Make SiteHeader stick: it positions its nav absolutely, so the nav leaves the flow on scroll. Use the layout token's top offset. Journal preferences to inbox.md. Report: write your return to reports/header.md"

case_is() { # name, want code, payload, needle in stderr (optional), plugin root (optional)
  local name=$1 want=$2 payload=$3 needle=${4:-} arg=${5-}
  run "$payload" "$arg"
  local good=true
  [ "$code" -eq "$want" ] || good=false
  # stdout is the gate's updatedInput, which a pre-check has nothing to apply it to
  [ -z "$out" ] || good=false
  [ -n "$needle" ] && ! printf '%s' "$err" | grep -qF "$needle" && good=false
  [ "$want" -eq 0 ] && [ -n "$err" ] && good=false
  ok "$good" "$name"
}

ui=react-ui-builder

case_is "a clean brief passes with both streams empty" 0 "$(brief $ui "$clean")"
case_is "a brief the gate only adds to still passes" 0 \
  "$(brief $ui "Make SiteHeader stick: its nav is positioned absolutely, so it leaves the flow on scroll.")"
case_is "a coordinate is refused with the gate's own reason" 2 \
  "$(brief $ui "Fix the sticky header in src/components/Header.tsx:42. inbox.md")" \
  "coordinates instead of named anchors"
case_is "a hedged term is refused" 2 \
  "$(brief $ui "The nav drops on scroll, which may mean the header is absolute. Fix it. inbox.md")" \
  "hedged term"
case_is "a planner brief with no brief.md is refused" 2 \
  "$(brief planner "Plan the header work and publish the tickets. inbox.md")" \
  "refused the dispatch"
case_is "a seat the plugin does not ship is nothing to check" 0 \
  "$(brief not-a-seat "Fix the header in src/components/Header.tsx:42.")"

case_is "a payload that is not JSON stops the check" 3 'not json at all' "not valid JSON"
case_is "an empty payload stops the check" 3 '' "no payload on stdin"
case_is "a payload with no tool_input stops the check" 3 '{"session_id":"test"}' "subagent_type"
case_is "a payload with no seat stops the check" 3 \
  '{"tool_input":{"prompt":"Make SiteHeader stick. inbox.md"}}' "subagent_type"
case_is "a payload with no brief stops the check" 3 \
  '{"tool_input":{"subagent_type":"react-ui-builder"}}' "no .tool_input.prompt"
# without a cwd it can enter, the gate skips its scans of the repo's own files
case_is "a payload with no cwd stops the check" 3 \
  "$(brief $ui "$clean" | jq -c 'del(.cwd)')" "no .cwd"
case_is "a payload whose cwd does not exist stops the check" 3 \
  "$(brief $ui "$clean" | jq -c --arg c "$sandbox/missing" '.cwd = $c')" "no .cwd"
case_is "a tool_input that is not an object stops the check" 3 \
  '{"tool_input":"react-ui-builder"}' "subagent_type"
case_is "a root that holds no plugin stops the check" 3 "$(brief $ui "$clean")" \
  "not a kru plugin root" "$sandbox/plain"

# the gate reads KRU_NO_GATE as "allow everything", so the brief went unchecked: a 0
# there would tell a caller the gate had passed a brief it never read
envs=(KRU_NO_GATE=1)
case_is "a disabled gate stops the check instead of passing" 3 "$(brief $ui "$clean")" "KRU_NO_GATE"
# the /plugin switch reaches the gate as KRU_NO_GATE through scripts/kru-store.sh
envs=(CLAUDE_PLUGIN_OPTION_KRU_NO_GATE=true)
case_is "a gate switched off in /plugin stops the check instead of passing" 3 "$(brief $ui "$clean")" \
  "CLAUDE_PLUGIN_OPTION_KRU_NO_GATE"

# a refusal logs to the refusal log and the session ledger on a real dispatch; a check
# that logged would count one brief twice and age the ledger's cap
refusal=$(brief $ui "Fix the sticky header in src/components/Header.tsx:42. inbox.md")
run "$refusal"
good=true
[ "$code" -eq 2 ] || good=false
[ -e "$sandbox/home/.kru" ] && good=false
ok "$good" "a refusal writes nothing under the default store root"

envs=(KRU_HOME="$sandbox/caller")
run "$refusal"
good=true
[ "$code" -eq 2 ] || good=false
[ -e "$sandbox/caller/refusals.jsonl" ] && good=false
[ -e "$sandbox/caller/audit" ] && good=false
ok "$good" "a caller's own KRU_HOME is not written to either"

# the reason a seat reads is the gate's text, not this script's paraphrase
hook_err=$(printf '%s' "$refusal" |
  env "${strip[@]}" HOME="$sandbox/home" KRU_HOME="$sandbox/hook" \
    bash "$root/hooks/check-handoff.sh" "$root" 2>&1 > /dev/null)
run "$refusal"
good=true
[ "$err" = "$hook_err" ] || good=false
ok "$good" "the refusal line matches the gate's own, word for word"

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
