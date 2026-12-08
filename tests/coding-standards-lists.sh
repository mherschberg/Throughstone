#!/usr/bin/env bash
#
# Keeps the hand-written lists of coding standards in step with coding-standards/ itself.
#
# Each standard is a file in Code/{{PROJECT}}-docs/coding-standards/ other than README.md. It is a
# cross-cutting standard when its opening blockquote says "cross-cutting", and a language standard
# otherwise. Every standard must appear in, and no list may name a file missing from, each of:
#   - coding-standards/README.md, the first bullet under "How this works": language files before
#     the first "cross-cutting", cross-cutting files after it.
#   - coding-standards/README.md, the Files table: one row per standard, with "(cross-cutting)" in
#     the Language cell of exactly the cross-cutting rows.
#   - templates/architecture-sessions/12-test-strategy.md, decision 9: the "already ships" bullet
#     names exactly the language files, and the bold list of the "are cross-cutting" bullet names
#     exactly the cross-cutting files.
#   - METHOD.md, the `coding-standards/` folder entry: exactly the cross-cutting files.
# Decision 7 of the same session names languages in prose, so it is checked one way: the name each
# language standard opens its title with (Python, C#, Kotlin) appears there as a whole word.
# Cross-cutting standards may have a coverage default there but need not, and prose such as
# JavaScript has no standard of its own, so nothing is checked in the other direction.
#
# UPDATING-THROUGHSTONE.md names only the standards added since the last release, and the README
# bullet on framework sections only the files that have them, so neither is a full list.

set -uo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HUB="$ROOT/Code/{{PROJECT}}-docs"
CS="$HUB/coding-standards"
README="$CS/README.md"
SESSION="$HUB/templates/architecture-sessions/12-test-strategy.md"
METHOD="$HUB/METHOD.md"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/throughstone-standards-lists-test.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT

failures=0
bad() { printf 'FAIL: %s\n' "$1" >&2; failures=$((failures + 1)); }

for f in "$README" "$SESSION" "$METHOD"; do
  [ -f "$f" ] || { printf 'FAIL: no such file: %s\n' "$f" >&2; exit 1; }
done

# span FILE START END: the lines of FILE from the first line matching START up to, not including,
# the next line matching END.
span() {
  awk -v s="$2" -v e="$3" 'on && $0 ~ e { exit } $0 ~ s { on = 1 } on' "$1"
}

# bullets: join each list item of the text on stdin onto one line, so a wrapped item is searched
# as a whole. An item starts at a line whose first non-blank character is a dash.
bullets() {
  awk '/^[[:space:]]*- / { if (b != "") print b; b = $0; next }
       b != "" { sub(/^[[:space:]]+/, " "); b = b $0 }
       END { if (b != "") print b }'
}

# mdnames: the sorted, distinct `name.md` file names on stdin, written in backticks.
mdnames() { grep -oE '`[a-z0-9-]+\.md`' | tr -d '`' | sort -u; }

# --- 1. The standards, and which kind each one is ---------------------------------------------
: > "$TMP_ROOT/lang"
: > "$TMP_ROOT/cross"
: > "$TMP_ROOT/names"
for f in "$CS"/*.md; do
  b="$(basename "$f")"
  [ "$b" = README.md ] && continue
  # The opening blockquote is the run of lines starting with ">" after the title.
  kind="$(awk 'NR == 1 { next }
               /^>/ { seen = 1; if (tolower($0) ~ /cross-cutting/) cross = 1; next }
               !seen && /^[[:space:]]*$/ { next }
               { exit }
               END { print (!seen ? "none" : (cross ? "cross" : "lang")) }' "$f")"
  case "$kind" in
    cross) echo "$b" >> "$TMP_ROOT/cross" ;;
    lang)
      echo "$b" >> "$TMP_ROOT/lang"
      name="$(awk 'NR == 1 { if (sub(/^# /, "") && sub(/ coding standards.*/, "")) { sub(/ \/.*/, ""); print } exit }' "$f")"
      if [ -n "$name" ]; then
        printf '%s\t%s\n' "$b" "$name" >> "$TMP_ROOT/names"
      else
        bad "$b: its title does not read \"# <Language> coding standards\", so its language name for 12-test-strategy.md decision 7 is unknown"
      fi
      ;;
    *) bad "$b: no opening blockquote after the title, so it is neither a language nor a cross-cutting standard" ;;
  esac
done
sort -o "$TMP_ROOT/lang" "$TMP_ROOT/lang"
sort -o "$TMP_ROOT/cross" "$TMP_ROOT/cross"
sort "$TMP_ROOT/lang" "$TMP_ROOT/cross" > "$TMP_ROOT/all"
[ -s "$TMP_ROOT/lang" ] || bad "no language standards found in $CS"
[ -s "$TMP_ROOT/cross" ] || bad "no cross-cutting standards found in $CS"

# compare PLACE KIND EXPECTED ACTUAL: report each standard of KIND missing from PLACE, and each
# file PLACE names that is not a standard of that kind.
compare() {
  local place="$1" kind="$2" expected="$3" actual="$4" f
  if [ ! -s "$actual" ]; then
    bad "$place: found no file names there; has its wording changed?"
    return
  fi
  for f in $(comm -23 "$expected" "$actual"); do
    bad "$f is a $kind standard missing from $place"
  done
  for f in $(comm -13 "$expected" "$actual"); do
    if grep -qxF "$f" "$TMP_ROOT/all"; then
      bad "$place names $f, which is not a $kind standard"
    else
      bad "$place names $f, which is not a standard in coding-standards/"
    fi
  done
}

# --- 2. coding-standards/README.md, "How this works" ------------------------------------------
place="coding-standards/README.md (How this works, first bullet)"
first="$(span "$README" '^## How this works' '^## ' | bullets | head -n 1)"
case "$first" in
  *cross-cutting*)
    printf '%s\n' "${first%%cross-cutting*}" | mdnames > "$TMP_ROOT/hw-lang"
    printf '%s\n' "${first#*cross-cutting}" | mdnames > "$TMP_ROOT/hw-cross"
    compare "$place, before \"cross-cutting\"" language "$TMP_ROOT/lang" "$TMP_ROOT/hw-lang"
    compare "$place, after \"cross-cutting\"" cross-cutting "$TMP_ROOT/cross" "$TMP_ROOT/hw-cross"
    ;;
  *) bad "$place: no \"cross-cutting\" separating the language files from the cross-cutting ones" ;;
esac

# --- 3. coding-standards/README.md, the Files table --------------------------------------------
place="coding-standards/README.md (Files table)"
span "$README" '^## Files' '^## ' | awk -F'|' '
  /^\|/ && match($3, /`[a-z0-9-]+\.md`/) {
    f = substr($3, RSTART + 1, RLENGTH - 2)
    print f, ($2 ~ /\(cross-cutting\)/ ? "cross" : "lang")
  }' > "$TMP_ROOT/rows"
for f in $(awk '{ print $1 }' "$TMP_ROOT/rows" | sort | uniq -d); do
  bad "$place has more than one row for $f"
done
awk '$2 == "lang" { print $1 }' "$TMP_ROOT/rows" | sort -u > "$TMP_ROOT/tbl-lang"
awk '$2 == "cross" { print $1 }' "$TMP_ROOT/rows" | sort -u > "$TMP_ROOT/tbl-cross"
compare "$place, rows without \"(cross-cutting)\"" language "$TMP_ROOT/lang" "$TMP_ROOT/tbl-lang"
compare "$place, rows marked \"(cross-cutting)\"" cross-cutting "$TMP_ROOT/cross" "$TMP_ROOT/tbl-cross"

# --- 4. 12-test-strategy.md, decision 9 ---------------------------------------------------------
span "$SESSION" '^[0-9]+[.] [*][*]Coding standards per language' '^([0-9]+[.] [*][*]|## )' | bullets \
  > "$TMP_ROOT/d9"
grep -F 'already ships' "$TMP_ROOT/d9" | mdnames > "$TMP_ROOT/d9-lang"
compare "12-test-strategy.md (decision 9, \"already ships\" bullet)" language \
  "$TMP_ROOT/lang" "$TMP_ROOT/d9-lang"
grep -F 'are cross-cutting' "$TMP_ROOT/d9" | sed 's/are cross-cutting.*//' | mdnames > "$TMP_ROOT/d9-cross"
compare "12-test-strategy.md (decision 9, \"are cross-cutting\" bullet)" cross-cutting \
  "$TMP_ROOT/cross" "$TMP_ROOT/d9-cross"

# --- 5. METHOD.md, the coding-standards/ folder entry -------------------------------------------
# The entry runs from "`coding-standards/` (" to the first semicolon after it.
tr '\n' ' ' < "$METHOD" | awk '{
    i = index($0, "`coding-standards/` (")
    if (i) { t = substr($0, i); j = index(t, ";"); print (j ? substr(t, 1, j) : t) }
  }' | mdnames > "$TMP_ROOT/method"
compare "METHOD.md (the coding-standards/ folder entry)" cross-cutting \
  "$TMP_ROOT/cross" "$TMP_ROOT/method"

# --- 6. 12-test-strategy.md, decision 7 ---------------------------------------------------------
place="12-test-strategy.md (decision 7, coverage defaults)"
span "$SESSION" '^[0-9]+[.] [*][*]Coverage tooling' '^([0-9]+[.] [*][*]|## )' > "$TMP_ROOT/d7"
if [ ! -s "$TMP_ROOT/d7" ]; then
  bad "$place: not found; has its wording changed?"
else
  while IFS="$(printf '\t')" read -r f name; do
    # A whole word: neither neighbour is a letter or digit, so Java does not match JavaScript.
    awk -v w="$name" '{ s = s " " $0 } END {
        s = s " "; n = length(w); p = 0
        while ((i = index(substr(s, p + 1), w)) > 0) {
          i += p
          if (substr(s, i - 1, 1) !~ /[A-Za-z0-9]/ && substr(s, i + n, 1) !~ /[A-Za-z0-9]/) exit 0
          p = i
        }
        exit 1
      }' "$TMP_ROOT/d7" || bad "$f is a language standard, and its language \"$name\" is missing from $place"
  done < "$TMP_ROOT/names"
fi

if [ "$failures" -gt 0 ]; then
  printf 'coding standards lists: %d failure(s)\n' "$failures" >&2
  exit 1
fi
echo "coding standards lists ($(wc -l < "$TMP_ROOT/lang" | tr -d ' ') language, $(wc -l < "$TMP_ROOT/cross" | tr -d ' ') cross-cutting): PASS"
