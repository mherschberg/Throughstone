#!/usr/bin/env bash
#
# Regression coverage for STEP worktrees in the doctor scripts (runbooks/collaboration.md §10,
# "STEP worktrees").
#
# Two things are pinned. The first is where the scripts think the workspace is when they run from a
# linked git worktree. In a multi-repo project the docs hub is a repository of its own, so two
# folders up from a worktree of it under worktrees/step-NNNN/ is worktrees/, not the workspace:
# check.sh, status.sh and links.sh must take the workspace from the hub's main checkout instead. In
# a mono-repo project a worktree is a whole copy of the workspace, so two folders up is right, and
# the copy's own files, its STEP index included, are the ones read.
#
# The second is check 11, which runs only with --check-in. It names what a STEP left behind: a
# worktree whose STEP is Done or Abandoned, one outside worktrees/, one whose folder is gone, and a
# step-* branch another branch already contains. It names an agent tool's own .claude/worktrees/
# without asking anyone to remove them. Every finding is a warning, so the run still exits 0.
#
# The temporary folder's name holds a space, because real workspaces often have one.

set -uo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/throughstone step-worktrees.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT

SLUG="wt"
failures=0
note() { printf '  %s\n' "$1"; }
bad()  { printf 'FAIL: %s\n' "$1" >&2; failures=$((failures + 1)); }
g()    { git -c user.name="Throughstone Test" -c user.email="throughstone-test@example.invalid" "$@"; }

# copy_template DEST — build a template fixture from HEAD, then overlay current worktree
# changes. Archiving rather than copying the live tree leaves ignored maintainer files behind,
# so the fixture is the shape a user downloads; the overlay keeps uncommitted edits under test.
copy_template() {
  local dest="$1" file
  mkdir -p "$dest"
  # Through a file, not a pipe: tar can close a pipe before git has written the archive's last
  # bytes, and git then dies of SIGPIPE without a word.
  git -C "$ROOT" archive HEAD >"$TMP_ROOT/template.tar"
  tar -xf "$TMP_ROOT/template.tar" -C "$dest"
  while IFS= read -r -d '' file; do
    if [ -e "$ROOT/$file" ]; then
      mkdir -p "$dest/$(dirname "$file")"
      cp -p "$ROOT/$file" "$dest/$file"
    else
      rm -f "$dest/$file"
    fi
  done < <(
    {
      git -C "$ROOT" diff --name-only -z HEAD
      git -C "$ROOT" ls-files --others --exclude-standard -z
    }
  )
}

# bootstrap LAYOUT — generate a project in that layout, and echo its workspace root.
bootstrap() {
  local work="$TMP_ROOT/base-$1"
  copy_template "$work"
  (
    cd "$work"
    ./init.sh \
      --non-interactive \
      --slug="$SLUG" \
      --desc="STEP worktrees test" \
      --license=mit \
      --holder="Throughstone Test" \
      --layout="$1" \
      --collab=solo \
      --remotes=no
  ) >"$TMP_ROOT/$1.init.out" 2>&1 || {
    bad "init.sh failed for the $1 layout"
    sed -n '1,40p' "$TMP_ROOT/$1.init.out" >&2
    return 1
  }
  printf '%s\n' "$work"
}

# fixture BASE LABEL — a fresh copy of a generated project, made before any worktree exists, so the
# copy holds no worktree pointer back into the base.
fixture() {
  cp -R "$1" "$TMP_ROOT/case-$2"
  (cd "$TMP_ROOT/case-$2" && pwd -P)
}

# add_rows INDEX ROWS — put STEP rows straight after the STEP-1 row of a STEP index.
add_rows() {
  python3 - "$1" "$2" <<'PY'
import re, sys
path, rows = sys.argv[1], sys.argv[2]
text = open(path).read()
row = re.search(r'^\| STEP-1 \|.*$', text, re.M).group(0)
open(path, 'w').write(text.replace(row, row + '\n' + rows, 1))
PY
}

expect_in()     { case "$1" in *"$2"*) ;; *) bad "$3: expected to find: $2"; printf '%s\n' "$1" | sed 's/^/    | /' >&2 ;; esac; }
expect_line()   { printf '%s\n' "$1" | grep -qxF -- "$2" || { bad "$3: expected the line: $2"; printf '%s\n' "$1" | sed -n '1,3p;' | sed 's/^/    | /' >&2; }; }
expect_not_in() { case "$1" in *"$2"*) bad "$3: did not expect: $2"; printf '%s\n' "$1" | sed 's/^/    | /' >&2 ;; esac; }
section() { printf '%s\n' "$1" | awk -v n="$2" 'index($0, n ". ") == 1 { f = 1 } f && /^Summary/ { exit } f && index($0, n ". ") != 1 && /^[0-9]+\. / { exit } f'; }

echo "Bootstrapping a multi-repo and a mono-repo project ..."
MULTI="$(bootstrap multi)" || exit 1
MONO="$(bootstrap mono)" || exit 1

# --- Multi-repo: the scripts run from a worktree of the docs hub ---------------
echo "Multi-repo, run from a docs-hub worktree under worktrees/step-0002/ ..."
WS="$(fixture "$MULTI" multi)"
HUB="$WS/Code/$SLUG-docs"
WT="$WS/worktrees/step-0002/$SLUG-docs"
g -C "$HUB" worktree add -q "$WT" -b step-0002-two || bad "could not add the docs-hub worktree"
printf 'no version header here\n' > "$WT/architecture/99-planted.md"

out="$(env -u CI bash "$WT/scripts/check.sh" 2>&1)"
expect_line   "$out" "Throughstone check — $WS" "check.sh from the worktree: the workspace root"
expect_not_in "$out" "no prompts/STEP-index.md" "check.sh from the worktree: the STEP index"
expect_in     "$(section "$out" 7)" "only the expected pointers" "check.sh from the worktree: worktrees/ at the root"
expect_in     "$out" "worktrees/step-0002/$SLUG-docs/architecture/99-planted.md" "check.sh from the worktree: a finding names the copy it read"

# status.sh prints advice to act on, so it reads and names the main checkout's hub even from a
# worktree whose own overview.md says something else.
main_status="$(bash "$HUB/scripts/status.sh" 2>&1)"
sed -i.bak 's/PROJECT-STATUS: not-started/PROJECT-STATUS: retcon/' "$WT/overview.md" && rm -f "$WT/overview.md.bak"
grep -q 'PROJECT-STATUS: retcon' "$WT/overview.md" || bad "could not change the worktree copy's overview.md"
wt_status="$(bash "$WT/scripts/status.sh" 2>&1)"
g -C "$WT" checkout -q -- overview.md
[ "$main_status" = "$wt_status" ] || {
  bad "status.sh from the worktree differs from the main checkout"
  diff <(printf '%s\n' "$main_status") <(printf '%s\n' "$wt_status") | sed 's/^/    | /' >&2
}

expect_in "$(bash "$WT/scripts/links.sh" 2>&1)" "0 fail(s)" "links.sh from the worktree"
printf 'See [the plan](missing-plan.md).\n' > "$WT/planted-link.md"
expect_in "$(bash "$WT/scripts/links.sh" 2>&1)" "worktrees/step-0002/$SLUG-docs/planted-link.md:1 links to missing file" \
  "links.sh from the worktree: a finding names the copy from the workspace root"
rm -f "$WT/planted-link.md"

# An agent tool may make its own worktree inside the hub (.claude/worktrees/); it finds the root too.
TOOL="$HUB/.claude/worktrees/tool-x"
g -C "$HUB" worktree add -q "$TOOL" -b tool-branch || bad "could not add the tool-style worktree"
out="$(env -u CI bash "$TOOL/scripts/check.sh" 2>&1)"
expect_line   "$out" "Throughstone check — $WS" "check.sh from a tool's worktree: the workspace root"
expect_not_in "$out" "no prompts/STEP-index.md" "check.sh from a tool's worktree: the STEP index"
[ "$(bash "$TOOL/scripts/status.sh" 2>&1)" = "$main_status" ] || bad "status.sh from a tool's worktree differs from the main checkout"
expect_in "$(bash "$HUB/scripts/links.sh" 2>&1)" "0 fail(s)" "links.sh from the main checkout with a tool's worktree in the hub"

# --- Check 7: worktrees/ is allowed at the root, and a stray entry is not ----------
echo "Check 7 with worktrees/ and a stray entry at the root ..."
mkdir "$WS/stray-thing"
sec="$(section "$(env -u CI bash "$HUB/scripts/check.sh" 2>&1)" 7)"
expect_in     "$sec" "stray-thing" "check 7: a stray root entry is still named"
expect_not_in "$sec" " worktrees" "check 7: worktrees/ is not named as a stray"
rmdir "$WS/stray-thing"

# --- Check 11: what a STEP left behind --------------------------------------------
echo "Check 11 with each kind of leftover planted ..."
add_rows "$WS/prompts/STEP-index.md" "| STEP-2 | Two | | Done | x |
| STEP-3 | Three | | In progress | x |
| STEP-7 | Seven | | Abandoned | x |
| STEP-9 | Nine | | Done | x |"
# Outside the place: a worktree of the prompts repo inside Code/.
g -C "$WS/prompts" worktree add -q "$WS/Code/elsewhere" -b step-0003-three || bad "could not add the outside worktree"
# Gone: a worktree whose folder was deleted by hand.
g -C "$HUB" worktree add -q "$WS/worktrees/step-0004/$SLUG-docs" -b step-0004-four || bad "could not add the gone worktree"
rm -rf "$WS/worktrees/step-0004"
# Abandoned: a worktree in its place whose STEP was dropped.
g -C "$HUB" worktree add -q "$WS/worktrees/step-0007/$SLUG-docs" -b step-0007-dropped || bad "could not add the abandoned worktree"
# Merged: a step branch merged into main and checked out nowhere. Not merged: one with its own commit.
g -C "$HUB" branch step-0005-merged
g -C "$WT" checkout -q step-0005-merged && echo a > "$WT/merged.txt" && g -C "$WT" add merged.txt \
  && g -C "$WT" commit -qm merged && g -C "$WT" checkout -q step-0002-two
g -C "$HUB" merge -q --no-ff step-0005-merged -m "merge step-0005" || bad "could not merge step-0005"
g -C "$HUB" branch step-0006-open step-0005-merged
g -C "$WT" checkout -q step-0006-open && echo b > "$WT/open.txt" && g -C "$WT" add open.txt \
  && g -C "$WT" commit -qm open && g -C "$WT" checkout -q step-0002-two
# Pushed: the remote-tracking branch of the same name holds it, which is not a merge.
g -C "$HUB" update-ref refs/remotes/origin/step-0006-open step-0006-open

# A STEP worktree made inside a tool's worktree is still a STEP worktree, outside worktrees/.
g -C "$WS/prompts" worktree add -q "$TOOL/nested-step" -b step-0009-nested || bad "could not add the nested worktree"
# A tool's worktree whose folder is gone is still the tool's.
g -C "$HUB" worktree add -q "$HUB/.claude/worktrees/tool-gone" -b tool-gone-branch || bad "could not add the gone tool worktree"
rm -rf "$HUB/.claude/worktrees/tool-gone"
# A STEP branch whose commits only a detached HEAD holds is not merged.
g -C "$WS/prompts" checkout -q -b step-0008-wip && echo w > "$WS/prompts/wip.txt" && g -C "$WS/prompts" add wip.txt \
  && g -C "$WS/prompts" commit -qm wip \
  && g -C "$WS/prompts" checkout -q --detach "$(git -C "$WS/prompts" rev-parse step-0008-wip)"

full="$(env -u CI bash "$HUB/scripts/check.sh" --check-in 2>&1)"
status=$?
sec="$(section "$full" 11)"
expect_in "$sec" "worktrees/step-0002/$SLUG-docs (step-0002-two): STEP-2 is Done" "check 11: a Done STEP's worktree"
expect_in "$sec" "Code/elsewhere (step-0003-three): outside worktrees/" "check 11: a worktree outside worktrees/"
expect_not_in "$sec" "STEP-3 is" "check 11: a running STEP's status is not a reason"
expect_in "$sec" "worktrees/step-0007/$SLUG-docs (step-0007-dropped): STEP-7 is Abandoned" "check 11: an Abandoned STEP's worktree"
expect_in "$sec" "worktrees/step-0004/$SLUG-docs (step-0004-four): its folder is gone" "check 11: a worktree whose folder is gone"
merged_line="$(printf '%s\n' "$sec" | grep "Code/$SLUG-docs: step-" || true)"
expect_in     "$merged_line" "step-0005-merged" "check 11: a merged STEP branch"
expect_not_in "$merged_line" "step-0006-open" "check 11: a STEP branch with work of its own"
expect_not_in "$merged_line" "step-0002-two" "check 11: a STEP branch a worktree has checked out"
tool_line="$(printf '%s\n' "$sec" | grep -F '[PASS] worktree(s) an agent tool' || true)"
expect_in     "$tool_line" "[PASS]" "check 11: a tool's own worktree is named, not warned about"
expect_in     "$tool_line" ".claude/worktrees/tool-x (tool-branch)" "check 11: a tool's own worktree is named"
expect_in     "$tool_line" ".claude/worktrees/tool-gone (tool-gone-branch) (folder gone)" "check 11: a tool's worktree whose folder is gone is still the tool's"
expect_not_in "$tool_line" "nested-step" "check 11: a STEP worktree inside a tool's worktree is not the tool's"
expect_in     "$sec" "Code/$SLUG-docs/.claude/worktrees/tool-x/nested-step (step-0009-nested): outside worktrees/; STEP-9 is Done" "check 11: a STEP worktree inside a tool's worktree"
close_list="$(printf '%s\n' "$sec" | awk '/to close out:/ { f = 1; next } f && /→ fix:/ { exit } f')"
expect_not_in "$close_list" "tool-gone" "check 11: a tool's worktree whose folder is gone is not sent to close-out"
expect_not_in "$close_list" "tool-x (tool-branch)" "check 11: a tool's own worktree is not sent to close-out"
expect_not_in "$sec" "step-0008-wip" "check 11: a STEP branch only a detached HEAD holds"
[ "$status" -eq 0 ] || bad "check.sh --check-in exited $status with only warnings to report"

sec="$(section "$(env -u CI bash "$HUB/scripts/check.sh" 2>&1)" 11)"
expect_in     "$sec" "skipped — run with --check-in" "check 11 without --check-in"
expect_not_in "$sec" "to close out" "check 11 without --check-in"

CLEAN="$(fixture "$MULTI" clean)"
expect_in "$(section "$(env -u CI bash "$CLEAN/Code/$SLUG-docs/scripts/check.sh" --check-in 2>&1)" 11)" \
  "no leftover STEP worktree or merged STEP branch in 2 repo(s)" "check 11 on a project with nothing left behind"

# Check 11 asks only rows that are repositories of their own. A registered folder that is not a
# checkout, in a workspace that itself sits inside some other repository, must not report that
# other repository's worktrees.
OUTER="$TMP_ROOT/outer"
mkdir -p "$OUTER" && g -C "$OUTER" init -q && g -C "$OUTER" commit -q --allow-empty -m outer
g -C "$OUTER" worktree add -q "$TMP_ROOT/outer-worktree" -b outer-branch || bad "could not add the outer worktree"
cp -R "$MULTI" "$OUTER/ws"
mkdir "$OUTER/ws/Code/plain"
cat >> "$OUTER/ws/Code/$SLUG-docs/registries/repos.yml" <<'YAML'

  - name: "plain"
    location: "Code/plain/"
    type: service
    added_as: created
    description: "A folder that is not a checkout yet."
YAML
expect_not_in "$(section "$(env -u CI bash "$OUTER/ws/Code/$SLUG-docs/scripts/check.sh" --check-in 2>&1)" 11)" \
  "outer-worktree" "check 11 in a workspace inside another repository"

# --- Mono-repo: a worktree of the root repo is a whole workspace ---------------------
echo "Mono-repo, run from a worktree at worktrees/step-0002/ ..."
MWS="$(fixture "$MONO" mono)"
mkdir "$MWS/worktrees"
printf '*\n' > "$MWS/worktrees/.gitignore"
printf '# worktrees/\n' > "$MWS/worktrees/README.md"
MWT="$MWS/worktrees/step-0002"
g -C "$MWS" worktree add -q "$MWT" -b step-0002-mono || bad "could not add the mono worktree"
[ -z "$(git -C "$MWS" status --porcelain)" ] || bad "mono: worktrees/ with its .gitignore of * still shows in git status"
add_rows "$MWT/prompts/STEP-index.md" "| STEP-2 | Two | | Bogus | x |"
out="$(env -u CI bash "$MWT/Code/$SLUG-docs/scripts/check.sh" 2>&1)"
expect_in     "$out" 'STEP-2 -> "Bogus"' "mono: check.sh in the worktree reads the branch's STEP index"
expect_not_in "$(env -u CI bash "$MWS/Code/$SLUG-docs/scripts/check.sh" 2>&1)" "Bogus" "mono: the main checkout keeps its own STEP index"
g -C "$MWS" worktree add -q "$MWS/.claude/worktrees/tool-m" -b tool-m-branch || bad "could not add the mono tool worktree"
sec="$(section "$(env -u CI bash "$MWT/Code/$SLUG-docs/scripts/check.sh" --check-in 2>&1)" 11)"
expect_in "$sec" "no leftover STEP worktree or merged STEP branch in 1 repo(s)" "mono: a running STEP's worktree in the main checkout's worktrees/ is not named, run from that worktree"
expect_in "$sec" "left to that tool: .claude/worktrees/tool-m (tool-m-branch)" "mono: a tool's own worktree at the root is named"
expect_line "$(bash "$MWT/Code/$SLUG-docs/scripts/status.sh" 2>&1)" "Throughstone status — $MWT" "mono: status.sh in the worktree takes the worktree as the workspace"
expect_line "$(bash "$MWT/Code/$SLUG-docs/scripts/links.sh" 2>&1)" "Throughstone links — $MWT" "mono: links.sh in the worktree takes the worktree as the workspace"

if [ "$failures" -gt 0 ]; then
  echo "check-step-worktrees: $failures failure(s)"
  exit 1
fi
echo "check-step-worktrees: PASS"
