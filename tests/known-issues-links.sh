#!/usr/bin/env bash
#
# Keeps KNOWN-ISSUES.md pointing at lists that exist.
#
# A project that stays on an older release reads KNOWN-ISSUES.md from main, and each of its lines
# sends the agent to one release's "Staying on X is fine" list in UPDATING-THROUGHSTONE.md, at that
# release's tag. A wrong anchor or tag fails quietly: the page opens and the list is not there. So
# every release line must have the shape
#   - **R** fixes problems in P: [the list](https://github.com/mherschberg/Throughstone/blob/vR.../
#     Code/%7B%7BPROJECT%7D%7D-docs/UPDATING-THROUGHSTONE.md#<anchor of "R migration">), under
#     "Staying on P is fine".
# and the guide must have a `### R migration` section that contains `**Staying on P is fine.**`.
# The guide is read from the working tree rather than from each tag: a release's section stays in
# the guide once written, and a line is added in the release that writes its section, before that
# release's tag exists.

set -uo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FILE="$ROOT/KNOWN-ISSUES.md"
GUIDE="$ROOT/Code/{{PROJECT}}-docs/UPDATING-THROUGHSTONE.md"

for f in "$FILE" "$GUIDE"; do
  [ -f "$f" ] || { printf 'FAIL: no such file: %s\n' "$f" >&2; exit 1; }
done

failures=0
bad() { printf 'FAIL: KNOWN-ISSUES.md line %s: %s\n' "$1" "$2" >&2; failures=$((failures + 1)); }

ver='[0-9]+(\.[0-9]+)+'
base='https://github\.com/mherschberg/Throughstone/blob/v([0-9.]+)/Code/%7B%7BPROJECT%7D%7D-docs/UPDATING-THROUGHSTONE\.md#([a-z0-9-]+)'
line_re="^- \*\*($ver)\*\* fixes problems in ($ver): \[the list\]\($base\), under \"Staying on ($ver) is fine\"\.$"

releases=0
n=0
while IFS= read -r line || [ -n "$line" ]; do
  n=$((n + 1))
  case "$line" in *']('*) ;; *) continue ;; esac
  if ! [[ "$line" =~ $line_re ]]; then
    bad "$n" "a link outside the release-line shape: $line"
    continue
  fi
  releases=$((releases + 1))
  r="${BASH_REMATCH[1]}"
  p="${BASH_REMATCH[3]}"
  tag="${BASH_REMATCH[5]}"
  anchor="${BASH_REMATCH[6]}"
  p_again="${BASH_REMATCH[7]}"
  [ "$tag" = "$r" ] || [ "$tag" = "$r.0" ] || bad "$n" "release $r links to tag v$tag"
  [ "$p" = "$p_again" ] || bad "$n" "says it fixes $p but points under \"Staying on $p_again is fine\""
  want="$(printf '%s migration' "$r" | tr -d '.' | tr ' ' '-')"
  [ "$anchor" = "$want" ] || bad "$n" "anchor #$anchor should be #$want"
  section="$(awk -v h="### $r migration" '
    $0 == h { on = 1; next }
    on && /^##/ { exit }
    on { print }
  ' "$GUIDE")"
  if [ -z "$section" ]; then
    bad "$n" "the guide has no \"### $r migration\" section"
  elif ! printf '%s\n' "$section" | grep -Fq "**Staying on $p is fine.**"; then
    bad "$n" "the guide's \"### $r migration\" section has no \"Staying on $p is fine.\" list"
  fi
done < "$FILE"

[ "$releases" -gt 0 ] || bad "-" "no release lines found"

if [ "$failures" -gt 0 ]; then
  printf '%s failure(s)\n' "$failures" >&2
  exit 1
fi
printf 'PASS: KNOWN-ISSUES.md: %s release line(s), each pointing at its list\n' "$releases"
