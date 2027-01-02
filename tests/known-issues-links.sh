#!/usr/bin/env bash
#
# Keeps KNOWN-ISSUES.md pointing at lists that exist.
#
# A project that stays on an older release reads KNOWN-ISSUES.md from main, and each of its lines
# sends the agent to one release's "Staying on X is fine" list, at that release's tag: in
# upgrades/R.md from 2.3 on, in UPDATING-THROUGHSTONE.md before that, when the migrations sat in
# the guide.
# A wrong anchor or tag fails quietly: the page opens and the list is not there. So every release
# line must have the shape
#   - **R** fixes problems in P: [the list](https://github.com/mherschberg/Throughstone/blob/vR.../
#     Code/%7B%7BPROJECT%7D%7D-docs/<upgrades/R.md or UPDATING-THROUGHSTONE.md>#<anchor of
#     "R migration">), under "Staying on P is fine".
# P is a release, or a whole series such as 1.x. The release's text must contain a bold sentence
# that opens `**Staying on P is fine.` and may run on, as 2.0's does: the whole of upgrades/R.md when
# that file exists, else the guide's `### R migration` section. Both are read from the working tree
# rather than from each tag: a release's file stays in upgrades/ once written, and a line is added
# in the release that writes its file, before that release's tag exists.

set -uo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FILE="$ROOT/KNOWN-ISSUES.md"
GUIDE="$ROOT/Code/{{PROJECT}}-docs/UPDATING-THROUGHSTONE.md"
UPGRADES="$ROOT/Code/{{PROJECT}}-docs/upgrades"

for f in "$FILE" "$GUIDE"; do
  [ -f "$f" ] || { printf 'FAIL: no such file: %s\n' "$f" >&2; exit 1; }
done

# split_release R — true from 2.3 on, the release that gave each migration its own file. A line
# links the release's text at its tag, so which file it names is decided by the release, not by
# what the working tree holds: 2.2's file exists here, but not at v2.2.0.
split_release() {
  awk -v r="$1" 'BEGIN { split(r, a, "."); exit !(a[1] > 2 || (a[1] == 2 && a[2] >= 3)) }'
}

failures=0
bad() { printf 'FAIL: KNOWN-ISSUES.md line %s: %s\n' "$1" "$2" >&2; failures=$((failures + 1)); }

ver='[0-9]+(\.[0-9]+)+'
base='https://github\.com/mherschberg/Throughstone/blob/v([0-9.]+)/Code/%7B%7BPROJECT%7D%7D-docs/(upgrades/[0-9.]+\.md|UPDATING-THROUGHSTONE\.md)#([a-z0-9-]+)'
prev='[0-9]+(\.[0-9]+|\.x)+'
line_re="^- \*\*($ver)\*\* fixes problems in ($prev): \[the list\]\($base\), under \"Staying on ($prev) is fine\"\.$"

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
  path="${BASH_REMATCH[6]}"
  anchor="${BASH_REMATCH[7]}"
  p_again="${BASH_REMATCH[8]}"
  [ "$tag" = "$r" ] || [ "$tag" = "$r.0" ] || bad "$n" "release $r links to tag v$tag"
  if split_release "$r"; then
    [ "$path" = "upgrades/$r.md" ] || bad "$n" "release $r links to $path; from 2.3 on the list is in upgrades/$r.md"
  else
    [ "$path" = "UPDATING-THROUGHSTONE.md" ] || bad "$n" "release $r links to $path; before 2.3 the list is in the guide"
  fi
  [ "$p" = "$p_again" ] || bad "$n" "says it fixes $p but points under \"Staying on $p_again is fine\""
  want="$(printf '%s migration' "$r" | tr -d '.' | tr ' ' '-')"
  [ "$anchor" = "$want" ] || bad "$n" "anchor #$anchor should be #$want"
  if [ -f "$UPGRADES/$r.md" ]; then
    where="upgrades/$r.md"
    section="$(cat "$UPGRADES/$r.md")"
    [ "$(head -n 1 "$UPGRADES/$r.md")" = "# $r migration" ] \
      || bad "$n" "$where does not open with \"# $r migration\""
  else
    where="the guide's \"### $r migration\" section"
    section="$(awk -v h="### $r migration" '
      $0 == h { on = 1; next }
      on && /^##/ { exit }
      on { print }
    ' "$GUIDE")"
  fi
  if [ -z "$section" ]; then
    bad "$n" "neither upgrades/$r.md nor a \"### $r migration\" section of the guide exists"
  elif ! printf '%s\n' "$section" | grep -Fq "**Staying on $p is fine."; then
    bad "$n" "$where has no \"Staying on $p is fine.\" list"
  fi
done < "$FILE"

[ "$releases" -gt 0 ] || bad "-" "no release lines found"

if [ "$failures" -gt 0 ]; then
  printf '%s failure(s)\n' "$failures" >&2
  exit 1
fi
printf 'PASS: KNOWN-ISSUES.md: %s release line(s), each pointing at its list\n' "$releases"
