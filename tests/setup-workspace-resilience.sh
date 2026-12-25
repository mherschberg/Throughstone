#!/usr/bin/env bash
#
# Regression coverage for scripts/setup-workspace.sh — the script every developer after the
# first runs, in a multi-repo project, to assemble the project on their machine.
#
# One property is under test in Parts 1 to 3: the workspace always gets assembled. The script
# clones each repo the registry lists with a remote, and one that does not arrive is reported
# while the run goes on, so a repository the contributor may not even need never stops the run.
# Every one of those cases asserts the same thing: the run exits 0, and the workspace it left
# behind is one a contributor can use — the two Markdown pointers naming the docs hub the run
# itself reported and carrying the text init.sh leaves at a project root, and a doctor.sh that
# reaches the dispatcher inside it. Presence alone would not show that, because three zero-byte
# files satisfy it. Parts 0, 4 and 5 test other properties, and each says which.
#
# Several of the cases in Parts 1 to 3 also check where a clone is allowed to land. A registered
# location is always a path relative to the workspace root, and one that breaks that shape is
# never cloned into: it could put a repository outside the workspace — or, for a tilde, into a
# literal `~` directory — wherever the path is writable. Those cases assert the absence of a
# clone, not just the presence of a message. One case is the other side of the same rule: a repo
# that cannot move is reached through a symlink at a workspace-relative location, and that must
# still be left alone. Two are about rows that do not start with their `- name:` line: a registry
# holding one clones nothing, since that row's fields sit under the row above it, and says to fix
# the row even when every row is written that way. And a registry that holds no rows says so,
# rather than announcing a clone step that clones nothing.
#
# Assertions read the output as well as the exit status: almost every case exits 0, so a test
# that only looked at $? could not tell a clone from a refusal.

set -uo pipefail
export LC_ALL=C
# Nobody is there to answer a prompt, so git and ssh must never ask for a password or a host key,
# here or in the script under test, and ssh gives up on a connection after five seconds.
# UNREACHABLE below is an ssh remote on a host that does not exist.
export GIT_TERMINAL_PROMPT=0
export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o ConnectTimeout=5"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/throughstone-setup-workspace-test.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT

failures=0
note() { printf '  %s\n' "$1"; }
bad()  { printf 'FAIL: %s\n' "$1" >&2; failures=$((failures + 1)); }
# Compare prose on whitespace-collapsed text: these documents hard-wrap, nothing pins where they
# wrap, and a re-wrap is not a change of words. Same normalization doc-contract.sh uses.
flat() { tr -s ' \t\n' ' ' < "$1"; }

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

# bootstrap NAME LAYOUT LICENSE — generate a project and echo its workspace root. Never an
# all-default configuration: a fixture that always makes the same choices cannot tell a value
# init.sh fills in from one hardcoded to match it.
bootstrap() {
  local name="$1" layout="$2" license="$3"
  local work="$TMP_ROOT/$name"
  copy_template "$work"
  (
    cd "$work"
    ./init.sh \
      --non-interactive \
      --slug="$name" \
      --desc="Workspace setup resilience test" \
      --license="$license" \
      --holder="Throughstone Test" \
      --layout="$layout" \
      --collab=team \
      --remotes=no
  ) >"$TMP_ROOT/$name.init.out" 2>&1 || {
    bad "$name: init.sh failed"
    sed -n '1,40p' "$TMP_ROOT/$name.init.out" >&2
    return 1
  }
  printf '%s\n' "$work"
}

# teammate LABEL DOCS_SRC — build the workspace a second developer actually starts from: the
# docs hub cloned by hand into Code/<project>-docs/, and nothing else. Every pointer file is
# absent, which is what makes "the workspace was assembled" a real assertion rather than a
# statement about files the fixture already had.
teammate() {
  local label="$1" docs_src="$2"
  local tw="$TMP_ROOT/tw-$label"
  rm -rf "$tw"
  mkdir -p "$tw/Code"
  cp -R "$docs_src" "$tw/Code/$(basename "$docs_src")"
  # Where the same project's workspace root is, as init.sh left it for the first developer. Both
  # roots name the hub at the same relative path, so their pointers are the same text and one is
  # the yardstick for the other. Recorded beside the fixture rather than inside it, so nothing
  # under test can read it, and passed this way because the caller reads $tw out of a subshell.
  ( cd "$docs_src/../.." && pwd ) > "$tw.canon"
  printf '%s\n' "$tw"
}

registry_of() { set -- "$1"/Code/*-docs/registries/repos.yml; printf '%s\n' "$1"; }
setup_of()    { set -- "$1"/Code/*-docs/scripts/setup-workspace.sh; printf '%s\n' "$1"; }
# hub_of ROOT — the docs hub's path relative to a workspace root, read from the directory that is
# there rather than from anything a run printed.
hub_of()      { set -- "$1"/Code/*-docs; printf '%s\n' "Code/$(basename "$1")"; }

# add_row TW — append a registry row, read from stdin, to a teammate workspace's registry.
add_row() { cat >> "$(registry_of "$1")"; }

# run_setup TW — run the workspace setup from the workspace root, capturing output and status
# in the globals SETUP_OUT / SETUP_STATUS.
run_setup() {
  local tw="$1" script
  script="$(setup_of "$tw")"
  SETUP_OUT="$(cd "$tw" && "$script" 2>&1)"
  SETUP_STATUS=$?
}

# assert_assembled LABEL TW — the guarantee the whole script exists to provide.
#
# Presence is not that guarantee; a pointer that points somewhere is. All three of these files
# exist only to name the docs hub — the two Markdown pointers so an agent opened at the root can
# find it, doctor.sh so `./doctor.sh` reaches the dispatcher inside it — and `-e` is satisfied by
# a zero-byte file, so the run could announce a docs hub and write pointers to nothing.
#
# Three checks, and no one of them covers another. A pointer is compared against the hub the run
# itself announced, which catches a pointer naming no hub at all but not a hub path that is wrong
# in the announcement too. Its text is compared against the pointer init.sh left at the project's
# own root, which is the only check that can see a pointer that points correctly and says less
# than it should. And doctor.sh is run, which is the only way to find out whether the path the
# wrapper was written with resolves.
assert_assembled() {
  local label="$1" tw="$2" f canon canon_hub docs_rel help_out help_status
  [ "$SETUP_STATUS" -eq 0 ] || bad "$label: expected exit 0, got $SETUP_STATUS"
  for f in AGENTS.md CLAUDE.md doctor.sh; do
    [ -e "$tw/$f" ] || bad "$label: the workspace has no $f"
  done
  [ -x "$tw/doctor.sh" ] || bad "$label: doctor.sh is not executable"

  docs_rel="$(printf '%s\n' "$SETUP_OUT" | sed -n 's/^Docs hub:[[:space:]]*//p' | head -n1)"
  if [ -z "$docs_rel" ]; then
    bad "$label: the run never reported which docs hub it wrote into"
  else
    # Pointing at the hub and saying what init.sh said are different properties, and neither
    # covers the other: the first compares the file against the hub this run announced, the
    # second against the file the project's own creator got. A pointer written thinner than that
    # one still points, so only the second can see a contributor after the first being handed a
    # degraded version of the handoff every agent reads before anything else. Each file is
    # compared against its own counterpart, which is also what makes writing one file's wording
    # into both of them fail: their prose differs in one clause, the one naming the reader.
    canon="$(cat "$tw.canon")"
    canon_hub="$(hub_of "$canon")"
    for f in AGENTS.md CLAUDE.md; do
      grep -Fq "$docs_rel/AGENTS.md" "$tw/$f" \
        || bad "$label: $f does not point at $docs_rel/AGENTS.md"
      # The yardstick has to be a pointer before it can serve as one, or a future change that
      # emptied the generated root would leave a comparison an equally empty file satisfies.
      # Asked of the yardstick's own hub, not of the hub this run announced: whether init.sh
      # left a usable pointer is not a question about anything the script under test printed,
      # and keying it there would let a wrong announcement report the fixture as the broken one.
      if ! grep -Fq "$canon_hub/AGENTS.md" "$canon/$f"; then
        bad "$label: the generated project's own $f does not name $canon_hub/AGENTS.md, so there is nothing to compare against"
      elif [ "$(flat "$canon/$f")" != "$(flat "$tw/$f")" ]; then
        bad "$label: $f is not the text init.sh leaves at a project root"
        # Diff what was compared. The two writers wrap differently, so a raw diff of the files
        # is not clean and would bury the words that changed in line-break churn.
        diff <(flat "$canon/$f" | tr ' ' '\n') <(flat "$tw/$f" | tr ' ' '\n') >&2
      fi
    done
  fi

  # doctor.sh is a wrapper the script writes around the docs hub's dispatcher, and running it is
  # the only way to find out whether the path it was written with resolves. `help` is the one
  # command that reaches the dispatcher without running a project check, so it costs nothing to
  # run in every case. An empty file exits 0 and prints nothing; a wrapper pointed at a hub that
  # is not there exits 1 and says so — neither can produce the dispatcher's own usage banner.
  help_out="$("$tw/doctor.sh" help 2>&1)"; help_status=$?
  if [ "$help_status" -ne 0 ]; then
    bad "$label: ./doctor.sh help exited $help_status: $help_out"
  else
    case "$help_out" in
      *"Throughstone project helper dispatcher"*) ;;
      *) bad "$label: ./doctor.sh help did not reach the dispatcher: $help_out" ;;
    esac
  fi
}

assert_out() {
  case "$SETUP_OUT" in
    *"$2"*) ;;
    *) bad "$1: output does not mention: $2" ;;
  esac
}
assert_not_out() {
  case "$SETUP_OUT" in
    *"$2"*) bad "$1: output should not mention: $2" ;;
  esac
}

# assert_cloned LABEL DIR — a clone that arrived, not just a directory shaped like one.
# `git clone` creates .git before it writes a single working-tree file, so `[ -d .git ]` is true
# even for a clone that fetched every object and then checked nothing out — which is exactly what
# a remote whose HEAD names a branch it does not carry produces, exit 0 and all. Ask the
# repository what it holds instead of asking the filesystem: `ls-files` reads the index, which is
# empty for precisely that clone, and nothing but git can put an entry in it, so a stray file at
# the location cannot satisfy this either.
assert_cloned() {
  [ -d "$2/.git" ] || { bad "$1: expected a clone at $2"; return; }
  [ -n "$(git -C "$2" ls-files)" ] || bad "$1: the clone at $2 checked out no files"
}
assert_not_cloned() {
  [ -e "$2" ] && bad "$1: nothing should have been written to $2"
}

# bare_remote PATH [BRANCH] — create a bare fixture remote whose HEAD names BRANCH (default
# `main`, which is what every fixture in this file is pushed as). `git init --bare` alone
# leaves HEAD at `init.defaultBranch`, and where that is unset — CI, and any machine nobody has
# configured — that is `refs/heads/master`: a branch the pushed content never reaches. Cloning
# such a remote exits 0 but checks nothing out, so every case that needs a real checkout would
# fail on the fixture rather than on the script. Name the branch at creation, the way a real host
# does.
bare_remote() {
  git init --bare -q -b "${2:-main}" "$1"
}

# A real, local, cloneable remote. Without one, "the clone was refused" and "the clone failed"
# look identical, and the out-of-workspace cases below are exactly about a clone that would
# otherwise have succeeded. The seed below is pushed as `main`, which is why this one takes the
# helper's default: a bare HEAD naming anything else checks nothing out.
REACHABLE="$TMP_ROOT/reachable.git"
bare_remote "$REACHABLE"
seed="$TMP_ROOT/seed"
mkdir -p "$seed"
(
  cd "$seed"
  git init -q
  printf 'seed\n' > README.md
  git add -A
  git -c user.email=test@example.com -c user.name=Test commit -qm "seed"
  git branch -M main
  git push -q "$REACHABLE" main
) >/dev/null 2>&1 || bad "fixture: could not prepare the reachable remote"

UNREACHABLE="git@setup-workspace-test.invalid:team/partner-billing.git"

# A remote with nothing wrong with it but one ref: it carries the seed on `main`, and its HEAD
# names a branch nobody created — the accident `bare_remote` exists to avoid, built here on
# purpose. Cloning it exits 0, fetches every object, and checks nothing out. Both halves are
# asserted, because a remote that had quietly become EMPTY would also clone empty and also trip
# the warning, and the case would then pass while no longer exercising the mismatch it is named
# for.
DANGLING_HEAD="$TMP_ROOT/dangling-head.git"
bare_remote "$DANGLING_HEAD" no-such-branch
git -C "$seed" push -q "$DANGLING_HEAD" main >/dev/null 2>&1 \
  || bad "fixture: could not seed the dangling-HEAD remote"
git -C "$DANGLING_HEAD" rev-parse --verify -q refs/heads/main >/dev/null 2>&1 \
  || bad "fixture is not exercising the shape it claims: the dangling remote carries no content"
git -C "$DANGLING_HEAD" rev-parse --verify -q HEAD >/dev/null 2>&1 \
  && bad "fixture is not exercising the shape it claims: the dangling remote HEAD resolves"

echo "Generating projects in both layouts ..."
multi="$(bootstrap multi multi apache-2.0)" || exit 1
mono="$(bootstrap mono mono bsd-3)" || exit 1
MULTI_DOCS="$multi/Code/multi-docs"
MONO_DOCS="$mono/Code/mono-docs"
note "multi: $MULTI_DOCS"
note "mono:  $MONO_DOCS"

# --- Part 0. The generated projects carry no unresolved template placeholders ----------------
# Not a property of setup-workspace.sh, and it is here for what the two bootstraps above already
# provide: a pair covering both layouts with a real project license stamped. init.sh step 3 turns
# {{PROJECT}} into the slug. Miss a file, such as METHOD.md, and the project still passes its own
# `./doctor.sh check`, while every path in that file that carries the token is wrong.
#
# The list below is what a generated project is allowed to keep: the fill-in-the-blank templates,
# the seeded STEP index, documents that quote a token, and init.sh itself, which setup leaves as
# the template shipped it. Holding it as a literal means a newly leaked file arrives as an added
# line rather than as silence, and comparing the whole set rather than hunting for stragglers
# doubles as the positive control: a grep that had quietly stopped seeing files comes up short
# here instead of passing on an empty result.
RETAINED_PLACEHOLDERS="$TMP_ROOT/placeholders-retained"
cat > "$RETAINED_PLACEHOLDERS" <<'EOF'
Code/DOCS/BOOTSTRAP-PROMPT.md
Code/DOCS/RETCON-PROMPT.md
Code/DOCS/UPDATING-THROUGHSTONE.md
Code/DOCS/coding-standards/github-actions.md
Code/DOCS/coding-standards/kubernetes.md
Code/DOCS/coding-standards/php.md
Code/DOCS/templates/adr-template.md
Code/DOCS/templates/architecture-doc-template.md
Code/DOCS/templates/licenses/Apache-2.0.txt
Code/DOCS/templates/licenses/BSD-3-Clause.txt
Code/DOCS/templates/licenses/MIT.txt
Code/DOCS/templates/licenses/README.md
Code/DOCS/templates/phase-readme-template.md
Code/DOCS/templates/release-notes-template.md
Code/DOCS/templates/repo-readme-template.md
Code/DOCS/templates/reports/check-in-report-template.md
Code/DOCS/templates/reports/incidents/incident-postmortem-report-template.md
Code/DOCS/templates/reports/recon-map-report-template.md
Code/DOCS/templates/reports/test-results/test-results-summary-template.md
Code/DOCS/templates/retcon-preanswer-sheet.md
Code/DOCS/templates/retcon-step-1-plan-stub.md
Code/DOCS/templates/step-index-seed.md
Code/DOCS/templates/step-plan-template.md
Code/DOCS/templates/substep-prompt-template.md
init.sh
prompts/STEP-index.md
EOF

# assert_no_placeholders SLUG WORK — sweep one generated workspace root. The slug doubles as the
# label: both projects are named for their layout.
assert_no_placeholders() {
  local slug="$1" work="$2"
  local leaked named actual="$TMP_ROOT/placeholders-$slug"

  # The three tokens init.sh replaces across the tree. They have to be named rather than inferred
  # from the file list, because many of the files pinned above legitimately hold other {{ tokens:
  # a {{PROJECT}} that survived inside one of those would leave that list entirely unchanged.
  # init.sh holds all three: setup skips it, so it is compared with the template's copy instead.
  leaked="$( cd "$work" && grep -rlF --exclude-dir=.git \
    -e '{{PROJECT}}' -e '{{PROJECT_DESCRIPTION}}' -e '{{TRUNK_BRANCH}}' . 2>/dev/null \
    | sed -e 's|^\./||' -e '/^init\.sh$/d' | sort )"
  if [ -n "$leaked" ]; then
    bad "$slug: init.sh left a token it owns unresolved in $(printf '%s\n' "$leaked" | wc -l | tr -d ' ') file(s)"
    printf '%s\n' "$leaked" >&2
  fi
  cmp -s "$ROOT/init.sh" "$work/init.sh" \
    || bad "$slug: setup changed or removed init.sh; a project keeps the copy the template shipped"

  # Absence is only half of it: a substitution that resolved to NOTHING passes every other check
  # in this function. One character in one of init.sh's perl expressions — a mistyped %ENV key —
  # empties that token in every file and leaves no placeholder behind. So assert the value arrived
  # as well as the token leaving. This covers {{PROJECT}} only: the docs hub's own path is the one
  # string every generated project spells out, in its pointers, its runbooks and its registry.
  if ! ( cd "$work" && grep -rqF --exclude-dir=.git "Code/$slug-docs" . 2>/dev/null ); then
    bad "$slug: nothing names Code/$slug-docs — the {{PROJECT}} substitution resolved to nothing"
  fi

  # Every other file still holding a {{ token has to be one the project is meant to keep. The
  # docs hub is named for the slug, so normalise that one directory out of the path; without it
  # the two layouts spell the same files two different ways.
  ( cd "$work" && grep -rlF '{{' . --exclude-dir=.git 2>/dev/null ) \
    | sed -e 's|^\./||' -e "s|^Code/$slug-docs/|Code/DOCS/|" | sort > "$actual"
  diff -u "$RETAINED_PLACEHOLDERS" "$actual" \
    || bad "$slug: the files still holding a {{ token have drifted (- expected, + found); a file meant to keep one goes in RETAINED_PLACEHOLDERS in this test"

  # A content grep never looks at a path, so the find below does. The docs hub ships as the
  # literal directory Code/{{PROJECT}}-docs and step 3 renames it; a generated path that still
  # carries a token, that one or any other, is caught here.
  named="$( find "$work" -name .git -prune -o -name '*{{*' -print 2>/dev/null )"
  if [ -n "$named" ]; then
    bad "$slug: a generated path still contains a placeholder"
    printf '%s\n' "$named" >&2
  fi
}

echo "Sweeping both generated projects for unresolved placeholders ..."
assert_no_placeholders multi "$multi"
assert_no_placeholders mono  "$mono"

# --- Part 1. A clone that cannot happen never costs the contributor the workspace -----------

echo "A repo whose remote nobody can reach ..."
tw="$(teammate unreachable "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "partner-billing"
    location: "Code/partner-billing/"
    type: service
    added_as: adopted
    remote: "$UNREACHABLE"
    description: "A repo this contributor cannot reach."
EOF
run_setup "$tw"
assert_assembled "unreachable remote" "$tw"
assert_out "unreachable remote" "warning: could not clone"
assert_out "unreachable remote" "did not arrive"

# The other way a repo fails to arrive, and the quiet one. git clone exits 0 here: it fetches
# everything and checks nothing out, because the remote has no commit on the branch its HEAD
# names. assert_cloned already knows a .git alone is not a clone; this holds the script to the
# same thing, in both of the places it decides. An empty checkout is still the root of a work
# tree, so the re-run below is the half that keeps the directory git left behind from being
# adopted as the repo.
#
# Neither assertion can be satisfied by git's own voice: run_setup captures stderr, so git's
# "remote HEAD refers to nonexistent ref" is inside SETUP_OUT, and an assertion on it would pass
# even if the script said nothing. "nothing checked out" and "did not arrive" are strings only
# the script writes.
echo "A remote that clones with nothing checked out ..."
tw="$(teammate danglinghead "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "multi-api"
    location: "Code/multi-api/"
    type: service
    added_as: created
    remote: "$DANGLING_HEAD"
    description: "A reachable remote with no commit on the branch its HEAD names."
EOF
run_setup "$tw"
assert_assembled "dangling remote HEAD" "$tw"
assert_out "dangling remote HEAD" "nothing checked out"
assert_out "dangling remote HEAD" "did not arrive"
# What the run met, asserted as state: git left a .git and no commit at HEAD. Without this the
# case could pass over a clone that failed outright, which is a different repair.
[ -e "$tw/Code/multi-api/.git" ] \
  || bad "dangling remote HEAD: fixture is wrong — git did not leave the directory behind"
git -C "$tw/Code/multi-api" rev-parse --verify -q HEAD >/dev/null 2>&1 \
  && bad "dangling remote HEAD: fixture is wrong — the checkout is not empty"

# The re-run half. The directory is still there, so a re-run meets it again and has to reach the
# same answer rather than adopting it — and must not say "could not clone", which would send this
# contributor to check a connection that works and would never say that the directory has to be
# deleted first. This directory holds nothing but .git, so deleting it is the right advice and
# the run gives it.
run_setup "$tw"
assert_assembled "dangling remote HEAD re-run" "$tw"
assert_not_out "dangling remote HEAD re-run" "exists: Code/multi-api/"
assert_out "dangling remote HEAD re-run" "no commit at HEAD"
assert_out "dangling remote HEAD re-run" "delete Code/multi-api/"
assert_out "dangling remote HEAD re-run" "did not arrive"
assert_not_out "dangling remote HEAD re-run" "could not clone"
[ -e "$tw/Code/multi-api/.git" ] \
  || bad "dangling remote HEAD re-run: the run removed what was at the location"

# The same unresolvable HEAD over somebody's work, which is the shape that makes the advice
# matter. `git init` and a file that was never committed is a real thing to find at a registered
# location, and init.sh refuses to destroy it for the same reason. The repo still has not arrived
# and is still counted, but the run must not tell the contributor to delete the directory, and
# must not describe it as holding nothing.
echo "A location holding an uncommitted git init over real files ..."
tw="$(teammate unborn "$MULTI_DOCS")"
mkdir -p "$tw/Code/multi-api"
git init -q "$tw/Code/multi-api"
printf 'work in progress\n' > "$tw/Code/multi-api/main.py"
git -C "$tw/Code/multi-api" add -A
git -C "$tw/Code/multi-api" rev-parse --verify -q HEAD >/dev/null 2>&1 \
  && bad "uncommitted git init: the fixture is not the shape it claims — HEAD resolves"
add_row "$tw" <<EOF

  - name: "multi-api"
    location: "Code/multi-api/"
    type: service
    added_as: created
    remote: "$REACHABLE"
    description: "A repo someone started by hand and has not committed to yet."
EOF
run_setup "$tw"
assert_assembled "uncommitted git init" "$tw"
assert_out "uncommitted git init" "no commit at HEAD"
assert_out "uncommitted git init" "did not arrive"
assert_not_out "uncommitted git init" "delete Code/multi-api/"
assert_not_out "uncommitted git init" "exists: Code/multi-api/"
[ -f "$tw/Code/multi-api/main.py" ] \
  || bad "uncommitted git init: the work at the location is gone"

# A `.git` that git cannot use, at a location inside a workspace that is itself under a checkout.
# This is why the run asks git about the location's own .git before asking for HEAD: asked from
# the location alone, git's discovery walks up, so an enclosing repository would answer for it
# and the run would report a repo that is not there as present — silently, and on every later
# run. The enclosing repo is the fixture's whole point; without it this shape is merely
# unreadable rather than wrongly readable.
echo "A .git git cannot use, inside an enclosing repository ..."
enclosing="$TMP_ROOT/enclosing"
rm -rf "$enclosing"
mkdir -p "$enclosing"
git init -q "$enclosing"
git -C "$enclosing" -c user.email=test@example.com -c user.name=Test commit -q --allow-empty -m enclosing
tw="$(teammate enclosed "$MULTI_DOCS")"
cp -R "$tw" "$enclosing/ws"
# The only case that moves a fixture after building it, so the only one that has to carry the
# yardstick teammate() recorded beside it. A move that forgets fails loudly rather than quietly:
# assert_assembled reports that it has nothing to compare against.
cp "$tw.canon" "$enclosing/ws.canon"
tw="$enclosing/ws"
mkdir -p "$tw/Code/multi-api/.git"
[ "$(git -C "$tw/Code/multi-api" rev-parse --show-toplevel 2>/dev/null)" = "$(cd "$enclosing" && pwd -P)" ] \
  || bad "unusable .git: the fixture is not the shape it claims — the location does not resolve to the enclosing repo"
add_row "$tw" <<EOF

  - name: "multi-api"
    location: "Code/multi-api/"
    type: service
    added_as: created
    remote: "$REACHABLE"
    description: "A location whose .git is not a git directory at all."
EOF
run_setup "$tw"
assert_assembled "unusable .git" "$tw"
assert_not_out "unusable .git" "exists: Code/multi-api/"
assert_out "unusable .git" "git cannot read the repository"
assert_out "unusable .git" "did not arrive"

echo "Something that is not a git checkout already sitting at the location ..."
tw="$(teammate occupied "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "multi-api"
    location: "Code/multi-api/"
    type: service
    added_as: created
    remote: "$REACHABLE"
    description: "A slot a stray folder already occupies."
EOF
mkdir -p "$tw/Code/multi-api"
printf 'stray\n' > "$tw/Code/multi-api/notes.txt"
run_setup "$tw"
assert_assembled "occupied location" "$tw"
assert_out "occupied location" "warning: could not clone"

echo "A project with no registries/ at all ..."
tw="$(teammate noregistry "$MULTI_DOCS")"
rm -rf "$tw"/Code/*-docs/registries
run_setup "$tw"
assert_assembled "no registries/" "$tw"
assert_out "no registries/" "skipping clone step"

# The docs hub's path is worked out with python3 when it is there. Without it the run falls back
# to Code/ plus the hub's folder name, and still assembles the workspace. The stand-in on PATH
# fails the way a missing interpreter does.
echo "A machine where python3 does not run ..."
tw="$(teammate nopython "$MULTI_DOCS")"
nopy="$TMP_ROOT/no-python"
mkdir -p "$nopy"
printf '#!/bin/sh\nexit 127\n' > "$nopy/python3"
chmod +x "$nopy/python3"
PATH="$nopy:$PATH" run_setup "$tw"
assert_assembled "no python3" "$tw"
assert_out "no python3" "Docs hub:       $(hub_of "$tw")"

# --- Part 2. A clone only ever lands at a path relative to the workspace root ---------------

echo "An absolute location left over from the first developer's machine ..."
tw="$(teammate absolute "$MULTI_DOCS")"
outside="$TMP_ROOT/outside-the-workspace/partner-billing"
rm -rf "$TMP_ROOT/outside-the-workspace"
add_row "$tw" <<EOF

  - name: "partner-billing"
    location: "$outside"
    type: service
    added_as: adopted
    remote: "$REACHABLE"
    description: "An absolute path, with a remote that really does work."
EOF
run_setup "$tw"
assert_assembled "absolute location" "$tw"
assert_out "absolute location" "a location must be a path relative to the workspace root"
assert_not_out "absolute location" "cloning $REACHABLE -> $outside"
assert_out "absolute location" "did not arrive"
assert_not_cloned "absolute location" "$outside"

# The same shape, but with a real checkout sitting at it — what a bad row looks like on the one
# machine it was written from. The existing-checkout test matches there and would report the row
# as fine, so the shape guard has to run first or that machine, the one best placed to fix the
# row, is told nothing at all. Nothing is written either way: assert the checkout is undisturbed.
echo "A prohibited location that already holds a checkout on this machine ..."
tw="$(teammate authored "$MULTI_DOCS")"
authored="$TMP_ROOT/authored-elsewhere"
rm -rf "$authored"
git clone -q "$REACHABLE" "$authored" >/dev/null 2>&1
printf 'local work\n' > "$authored/uncommitted.txt"
add_row "$tw" <<EOF

  - name: "partner-billing"
    location: "$authored"
    type: service
    added_as: adopted
    remote: "$REACHABLE"
    description: "An absolute path that really does resolve on this machine."
EOF
run_setup "$tw"
assert_assembled "authored-here location" "$tw"
assert_out "authored-here location" "a location must be a path relative to the workspace root"
assert_out "authored-here location" "did not arrive"
assert_not_out "authored-here location" "exists: $authored"
[ -f "$authored/uncommitted.txt" ] || bad "authored-here location: the checkout there was disturbed"

# A tilde is not an absolute path and does not reach out with `..`, so the shape guard needs its
# own pattern for it. The clone loop reads the location out of a variable, where the shell
# performs no tilde expansion, so an unskipped tilde location is cloned into a literal `~`
# directory under the workspace root and counted as a clone that worked. Assert the directory is
# absent, not just the message.
echo "A location that starts with a tilde ..."
tw="$(teammate tilde "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "home-lib"
    location: "~/tw-tilde-lib/"
    type: library
    added_as: adopted
    remote: "$REACHABLE"
    description: "A home-relative path from the first developer's machine."
EOF
run_setup "$tw"
assert_assembled "tilde location" "$tw"
assert_out "tilde location" "a location must be a path relative to the workspace root"
assert_out "tilde location" "did not arrive"
assert_not_cloned "tilde location" "$tw/~"

echo "A location reaching out of the workspace with .. ..."
tw="$(teammate dotdot "$MULTI_DOCS")"
escaped="$TMP_ROOT/tw-dotdot-escaped"
rm -rf "$escaped"
add_row "$tw" <<EOF

  - name: "escaper"
    location: "../tw-dotdot-escaped/"
    type: service
    added_as: adopted
    remote: "$REACHABLE"
    description: "A relative path that leaves the workspace."
EOF
run_setup "$tw"
assert_assembled "dotdot location" "$tw"
assert_out "dotdot location" "a location must be a path relative to the workspace root"
assert_out "dotdot location" "did not arrive"
assert_not_cloned "dotdot location" "$escaped"

# `..` anywhere as a whole path segment is the same escape, not only at the start: on its own, in
# the middle, and at the end. Each is skipped by name, and the count of repos that did not arrive
# is exact, since the count is what tells a contributor how much of the summary to read. Only the
# middle one would land in a folder of its own outside the workspace, so it is the one whose
# folder is checked; for all three, the skip line naming the location shows the guard answered.
echo "A location with .. alone, in the middle, or at the end ..."
tw="$(teammate dotdotsegments "$MULTI_DOCS")"
midescaped="$TMP_ROOT/tw-mid-escaped"
rm -rf "$midescaped"
add_row "$tw" <<EOF

  - name: "parent"
    location: ".."
    type: service
    added_as: adopted
    remote: "$REACHABLE"
    description: "The folder above the workspace."

  - name: "middle"
    location: "Code/../../tw-mid-escaped/"
    type: service
    added_as: adopted
    remote: "$REACHABLE"
    description: "A path that climbs out partway through."

  - name: "trailing"
    location: "Code/multi-api/.."
    type: service
    added_as: adopted
    remote: "$REACHABLE"
    description: "A path that ends by climbing back out."
EOF
run_setup "$tw"
assert_assembled "dotdot segments" "$tw"
assert_out "dotdot segments" "skipped: .. — a location must be a path relative to the workspace root"
assert_out "dotdot segments" "skipped: Code/../../tw-mid-escaped/ — a location must be a path relative"
assert_out "dotdot segments" "skipped: Code/multi-api/.. — a location must be a path relative"
assert_out "dotdot segments" "3 repo(s) above did not arrive"
assert_not_out "dotdot segments" "cloning $REACHABLE"
assert_not_cloned "dotdot segments" "$midescaped"

# Control: a name that only contains two dots is an ordinary location, and is cloned.
echo "A location whose name contains two dots ..."
tw="$(teammate dotsinname "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "dots"
    location: "Code/multi..api/"
    type: service
    added_as: created
    remote: "$REACHABLE"
    description: "Two dots inside a name, not a path segment."
EOF
run_setup "$tw"
assert_assembled "dots in a name" "$tw"
assert_cloned "dots in a name" "$tw/Code/multi..api"
assert_not_out "dots in a name" "did not arrive"

# Each row's location and remote are its own. The walk clears both at every `- name:` line, so a
# row with no remote does not borrow the remote of the row above it, and a row with no location
# does not borrow the location of the row above it. Either would clone into Code/local-only/.
echo "Rows that leave out a remote or a location ..."
tw="$(teammate rowreset "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "multi-api"
    location: "Code/multi-api/"
    type: service
    added_as: created
    remote: "$REACHABLE"
    description: "A row with both."

  - name: "local-only"
    location: "Code/local-only/"
    type: library
    added_as: created
    description: "A row with a location and no remote."

  - name: "remote-only"
    type: library
    added_as: created
    remote: "$REACHABLE"
    description: "A row with a remote and no location."
EOF
run_setup "$tw"
assert_assembled "row reset" "$tw"
assert_cloned "row reset" "$tw/Code/multi-api"
assert_not_cloned "row reset" "$tw/Code/local-only"
assert_not_out "row reset" "-> Code/local-only/"
assert_not_out "row reset" "did not arrive"

# The escape hatch for a repo that genuinely cannot move: it stays where it is and a symlink at
# a workspace-relative location points at it, so the row is the same on every machine. Two
# mechanics carry it — the location is contained, so it passes the shape guard on its text, and
# the existing-checkout branch reaches `.git` through the link because `-e` follows symlinks.
# This case holds both: the shape guard must stay silent on the link, and the run must report the
# checkout behind it as existing rather than try to clone over the link.
# Uncommitted local work, so the failure that matters — the checkout replaced or cleared, the
# contributor's own work gone with it — is caught as state. The `exists:` line below is printed
# by the branch that skips the clone, but a maintainer who restructures the clone loop could
# print it and still re-clone or clear the directory.
echo "A repo that cannot move, reached through a symlink at a workspace-relative location ..."
tw="$(teammate symlink "$MULTI_DOCS")"
immovable="$TMP_ROOT/immovable-lib"
rm -rf "$immovable"
git clone -q "$REACHABLE" "$immovable" >/dev/null 2>&1
printf 'local work\n' > "$immovable/uncommitted.txt"
ln -s "$immovable" "$tw/Code/immovable-lib"
add_row "$tw" <<EOF

  - name: "immovable-lib"
    location: "Code/immovable-lib/"
    type: library
    added_as: adopted
    remote: "$REACHABLE"
    description: "A repo that cannot move, linked at a workspace-relative location."
EOF
run_setup "$tw"
assert_assembled "symlinked location" "$tw"
assert_out "symlinked location" "exists: Code/immovable-lib/"
[ -L "$tw/Code/immovable-lib" ] || bad "symlinked location: the link is gone or was replaced"
[ -f "$immovable/uncommitted.txt" ] || bad "symlinked location: uncommitted work in the real checkout is gone"
assert_not_out "symlinked location" "a location must be a path relative to the workspace root"
assert_not_out "symlinked location" "did not arrive"

# git reads a leading `-` as an option, so without the `--` in the clone git stops with
# `unknown switch` and the repo does not arrive. Nothing else in the suite passes git a value it
# could mistake for a flag, so deleting the `--` is invisible without this case.
echo "A location that begins with a dash ..."
tw="$(teammate dash "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "dash-lib"
    location: "-dash-lib/"
    type: library
    added_as: adopted
    remote: "$REACHABLE"
    description: "A location whose first character git could read as an option."
EOF
run_setup "$tw"
assert_assembled "dash location" "$tw"
assert_cloned "dash location" "$tw/-dash-lib"
assert_not_out "dash location" "did not arrive"

echo "A location outside Code/ but inside the workspace is still cloned ..."
tw="$(teammate vendored "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "partner-lib"
    location: "vendor/partner-lib/"
    type: library
    added_as: adopted
    remote: "$REACHABLE"
    description: "Outside the Code/* shell, inside the workspace root."
EOF
run_setup "$tw"
assert_assembled "vendored location" "$tw"
assert_cloned "vendored location" "$tw/vendor/partner-lib"
assert_not_out "vendored location" "did not arrive"

# A row is read from its `- name:` line. This registry's second row starts on a bare `-`, so it is
# not read, and its fields overwrite the first row's: the first repo would never arrive and nothing
# would say so, and a row out of order the same way pairs one repo's remote with another's location.
# When the list's entries and the rows read disagree, nothing is cloned — assert both locations
# stay empty, not just the message.
echo "A registry row that does not start with its - name: line ..."
tw="$(teammate unreadrow "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "multi-api"
    location: "Code/multi-api/"
    type: service
    added_as: created
    remote: "$REACHABLE"
    description: "A row the parser reads."
  -
    name: "multi-web"
    location: "Code/multi-web/"
    type: app
    added_as: created
    remote: "$REACHABLE"
    description: "A row that starts on a bare dash."
EOF
run_setup "$tw"
assert_assembled "unread row" "$tw"
assert_out "unread row" "does not start with its - name: line"
assert_not_cloned "unread row" "$tw/Code/multi-api"
assert_not_cloned "unread row" "$tw/Code/multi-web"

# The same two repos written the other way round: every row starts with its `location:`, so the
# walk reads none of them while the list still holds two entries. Which arm answers is what this
# case pins — the rows are there and need reordering, and a registry with no rows in it needs its
# rows restored, so the count check has to speak first or the advice is for the wrong file.
echo "A registry whose every row starts with its location ..."
tw="$(teammate everyrowunread "$MULTI_DOCS")"
cat > "$(registry_of "$tw")" <<EOF
repos:
  - location: "Code/multi-api/"
    name: "multi-api"
    remote: "$REACHABLE"
  - location: "Code/multi-web/"
    name: "multi-web"
    remote: "$REACHABLE"
EOF
run_setup "$tw"
assert_assembled "every row unread" "$tw"
assert_out "every row unread" "does not start with its - name: line"
assert_not_out "every row unread" "holds no repo rows"
assert_not_cloned "every row unread" "$tw/Code/multi-api"
assert_not_cloned "every row unread" "$tw/Code/multi-web"

# A registry that is still there and holds no rows at all. A deleted registry fails the `-f` test
# and says it is skipping the clone step. An empty one gets past every other check before the
# clone step, so without the arm that names it the run would announce the clone step and clone
# nothing. The counts above cannot see this, because rows and entries agree at zero. The same
# three shapes tests/check-repo-registry.sh pins for check.sh — the file emptied outright, the
# `repos:` key left with nothing under it, and every row commented out — because the two readers
# have to agree about what counts as no rows, which is the drift tests/registry-reader-parity.sh
# exists to catch in the fields they read. Each asserts the message and the absence of the clone
# announcement, since the announcement is what would make this read as success.
echo "A registry that holds no rows ..."
for shape in emptied keyonly commented; do
  tw="$(teammate "norows-$shape" "$MULTI_DOCS")"
  case "$shape" in
    emptied)   : > "$(registry_of "$tw")" ;;
    keyonly)   printf 'repos:\n' > "$(registry_of "$tw")" ;;
    commented) printf 'repos:\n  # - name: "parked"\n  #   location: "Code/parked/"\n' > "$(registry_of "$tw")" ;;
  esac
  run_setup "$tw"
  assert_assembled "registry with no rows ($shape)" "$tw"
  assert_out "registry with no rows ($shape)" "holds no repo rows"
  assert_out "registry with no rows ($shape)" "restore the rows from"
  assert_not_out "registry with no rows ($shape)" "Cloning sibling repos"
  assert_not_out "registry with no rows ($shape)" "does not start with its - name: line"
done

# --- Part 3. The ordinary paths still work --------------------------------------------------

echo "The happy path, a re-run over it, and a location containing a space ..."
tw="$(teammate happy "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "multi-api"
    location: "Code/multi-api/"
    type: service
    added_as: created
    remote: "$REACHABLE"
    description: "An ordinary sibling repo."

  - name: "multi web"
    location: "Code/multi web/"
    type: app
    added_as: created
    remote: "$REACHABLE"
    description: "A location with a space in it."
EOF
run_setup "$tw"
assert_assembled "happy path" "$tw"
assert_cloned "happy path" "$tw/Code/multi-api"
assert_cloned "space in location" "$tw/Code/multi web"
assert_not_out "happy path" "did not arrive"
# The two per-machine folders the run also makes at the root.
for d in .claude .throughstone; do
  [ -d "$tw/$d" ] || bad "happy path: the workspace has no $d/"
done

run_setup "$tw"
assert_assembled "re-run" "$tw"
assert_out "re-run" "exists: Code/multi-api/"
assert_not_out "re-run" "did not arrive"

# Every other case starts from a root with no pointers at all, or one this same build wrote a
# moment ago, so none of them asks the question a contributor upgrading an existing machine asks:
# does a run replace a pointer that is already there? It is the only way their machine gets the
# full text, since pulling the docs hub writes nothing at the root, and it is what
# UPDATING-THROUGHSTONE.md's migration entry tells them to do. Seeded with the shorter pointer an
# earlier release wrote, so the fixture is the state those machines are actually in.
echo "A root already holding the shorter pointers an earlier release wrote ..."
tw="$(teammate stalepointers "$MULTI_DOCS")"
stale_hub="$(hub_of "$tw")"
for f in AGENTS.md CLAUDE.md; do
  cat > "$tw/$f" <<EOF
# $f

The canonical agent context lives in the docs repo:
**\`$stale_hub/AGENTS.md\`** (tool-agnostic). Read it — and the methodology it points to in
\`$stale_hub/METHOD.md\` — before working here.

This is a per-machine pointer (the workspace root is not a repo). Edit the canonical file
in the docs repo, not this one.
EOF
  # The fixture is worth nothing if it already holds what the run is supposed to add. grep -F,
  # because the marker is Markdown bold and this shell's grep reads ** as a repetition operator.
  grep -Fq '**Agents:**' "$tw/$f" \
    && bad "stale pointers: the fixture is not the shape it claims — $f already carries the handoff"
done
run_setup "$tw"
assert_assembled "stale pointers" "$tw"

# A repo supplied by hand need not be a plain clone. A linked worktree and an initialized
# submodule are both repositories and both keep `.git` as a FILE, so the script's
# existing-checkout test has to ask whether `.git` exists and not whether it is a directory —
# otherwise the run tries to clone over a checkout that is already there, git refuses, and the
# repo is reported missing on every run.
# The worktree is the shape built here: both reach the same predicate by the same route, and this
# one needs no `protocol.file.allow` override to create. The `exists:` line alone would not hold
# the case — a maintainer restructuring the clone loop could print it and still re-clone — so
# the checkout's own state is asserted after the run as well.
echo "A registered checkout whose .git is a FILE — a linked worktree ..."
tw="$(teammate worktree "$MULTI_DOCS")"
wtsrc="$TMP_ROOT/worktree-source"
rm -rf "$wtsrc"
git clone -q "$REACHABLE" "$wtsrc" >/dev/null 2>&1
git -C "$wtsrc" worktree add -q "$tw/Code/multi-api" -b wtbranch >/dev/null 2>&1
[ -f "$tw/Code/multi-api/.git" ] \
  || bad "linked worktree: the fixture is not the shape it claims — Code/multi-api/.git is not a file"
wt_gitfile="$(cat "$tw/Code/multi-api/.git" 2>/dev/null)"
printf 'local work\n' > "$tw/Code/multi-api/uncommitted.txt"
add_row "$tw" <<EOF

  - name: "multi-api"
    location: "Code/multi-api/"
    type: service
    added_as: adopted
    remote: "$REACHABLE"
    description: "Supplied by hand as a linked worktree, then met by a later run."
EOF
run_setup "$tw"
assert_assembled "linked worktree" "$tw"
assert_out "linked worktree" "exists: Code/multi-api/"
assert_not_out "linked worktree" "could not clone"
assert_not_out "linked worktree" "did not arrive"
[ "$(cat "$tw/Code/multi-api/.git" 2>/dev/null)" = "$wt_gitfile" ] \
  || bad "linked worktree: Code/multi-api/.git is no longer the worktree's gitfile"
[ "$(git -C "$tw/Code/multi-api" rev-parse --abbrev-ref HEAD 2>&1)" = "wtbranch" ] \
  || bad "linked worktree: the checkout at Code/multi-api/ is no longer the worktree"
[ -f "$tw/Code/multi-api/uncommitted.txt" ] \
  || bad "linked worktree: uncommitted work in the worktree is gone"

echo "A target directory that exists but is empty ..."
tw="$(teammate emptydir "$MULTI_DOCS")"
add_row "$tw" <<EOF

  - name: "multi-api"
    location: "Code/multi-api/"
    type: service
    added_as: created
    remote: "$REACHABLE"
    description: "An empty slot waiting for the clone."
EOF
mkdir -p "$tw/Code/multi-api"
run_setup "$tw"
assert_assembled "empty target dir" "$tw"
assert_cloned "empty target dir" "$tw/Code/multi-api"

# --- Part 4. The layout the project declares --------------------------------------------------
# collaboration.md §9 says not to run this script in a mono-repo-for-now project, and the script
# stops on a registry that declares `layout: mono` rather than trusting the reader. There the
# workspace root IS the repository: its CLAUDE.md, AGENTS.md and doctor.sh are committed files that
# step 1 would replace with per-machine copies, and the clone step has nothing to clone because
# every row is the repository the reader already has or a folder inside it.
#
# What it reads is the `layout:` line the registry declares, never the shape of the workspace — a
# script cannot tell one workspace shape from another by looking. This fixture is a teammate
# workspace around the docs hub a mono project generated, and the control at the end of this part
# is the same hub declaring multi: between them, that line is what decides.
echo "The registry a mono project generates ..."
tw="$(teammate monoshape "$MONO_DOCS")"
grep -q '^layout: mono$' "$(registry_of "$tw")" \
  || bad "fixture: the mono project's registry does not declare layout: mono, so this case proves nothing"
run_setup "$tw"
assert_out "a mono declaration" "declares layout: mono"
assert_out "a mono declaration" "nothing has been written"
assert_not_out "a mono declaration" "Writing per-machine pointers"
assert_not_out "a mono declaration" "Cloning sibling repos"
assert_not_out "a mono declaration" "Done."
[ "$SETUP_STATUS" -eq 0 ] || bad "a mono declaration — stopping is not an error, expected exit 0, got $SETUP_STATUS"
# Nothing written is the point of stopping there, and the three files step 1 would have replaced
# are the ones a mono project has committed. The teammate fixture holds none of them to start
# with, so their absence afterwards is the whole assertion.
for f in CLAUDE.md AGENTS.md doctor.sh; do
  [ -e "$tw/$f" ] && bad "a mono declaration — $f was written after the run said nothing had been"
done

# A declaration nobody can read stops it too, and that asymmetry is the point: what is on the far
# side of this decision is replacing files a repository has committed, so a value the script cannot
# make sense of is not a reason to go ahead as though it said multi. A line typed by hand is
# exactly where a misspelling comes from.
echo "A declaration this script cannot read ..."
tw="$(teammate badlayout "$MONO_DOCS")"
perl -pi -e 's/^layout: mono$/layout: Mono/' "$(registry_of "$tw")"
grep -q '^layout: Mono$' "$(registry_of "$tw")" \
  || bad "fixture: the declaration was not changed, so this case proves nothing"
run_setup "$tw"
assert_out "an unreadable declaration" "cannot read"
assert_out "an unreadable declaration" "Nothing has been written"
assert_not_out "an unreadable declaration" "Writing per-machine pointers"
[ "$SETUP_STATUS" -eq 1 ] || bad "an unreadable declaration — the run did not happen, expected exit 1, got $SETUP_STATUS"
for f in CLAUDE.md AGENTS.md doctor.sh; do
  [ -e "$tw/$f" ] && bad "an unreadable declaration — $f was written after the run said nothing had been"
done

# A `layout:` line with no value is a declaration too, and an unreadable one: it stops the run the
# same way. Only a registry with no layout: line at all goes ahead without saying multi.
echo "A layout: line with no value ..."
tw="$(teammate emptylayout "$MONO_DOCS")"
perl -pi -e 's/^layout: mono$/layout:/' "$(registry_of "$tw")"
grep -q '^layout:$' "$(registry_of "$tw")" \
  || bad "fixture: the declaration was not emptied, so this case proves nothing"
run_setup "$tw"
assert_out "an empty declaration" 'declares a layout this script cannot read: "".'
assert_out "an empty declaration" "Nothing has been written"
[ "$SETUP_STATUS" -eq 1 ] || bad "an empty declaration — expected exit 1, got $SETUP_STATUS"
for f in CLAUDE.md AGENTS.md doctor.sh .claude .throughstone; do
  [ -e "$tw/$f" ] && bad "an empty declaration — $f was written after the run said nothing had been"
done

# A registry the script cannot open stops it the same way, before anything is written: it cannot
# tell what the file declares, and in a mono project the root files it would replace are committed.
# Step 0's read skips a file it cannot open, which would count as declaring nothing. The registry
# here is the mono project's, since a mono project is the one a run that went ahead would damage.
echo "A registry this script cannot read ..."
tw="$(teammate unreadable "$MONO_DOCS")"
chmod 000 "$(registry_of "$tw")"
# chmod 000 does not stop a privileged reader, and the case would then fail on the script's
# output without saying why. Establish the precondition rather than assume it.
head -c1 "$(registry_of "$tw")" >/dev/null 2>&1 \
  && bad "an unreadable registry: the fixture is still readable, so this case proves nothing"
run_setup "$tw"
chmod 644 "$(registry_of "$tw")"
assert_out "an unreadable registry" "Fix that file's permissions"
assert_out "an unreadable registry" "Nothing has been written"
assert_not_out "an unreadable registry" "Writing per-machine pointers"
[ "$SETUP_STATUS" -eq 1 ] \
  || bad "an unreadable registry — the run did not happen, expected exit 1, got $SETUP_STATUS"
for f in CLAUDE.md AGENTS.md doctor.sh; do
  [ -e "$tw/$f" ] \
    && bad "an unreadable registry — $f was written after the run said nothing had been"
done

# And the same registry declaring multi is the control: only that line may decide, so a guard keyed
# on anything else about this hub, such as its missing .git or the `.` row its registry already
# has, fails here even where it passes the cases above. The control also gets a second `.` row,
# with a remote, which the guard does not read: the script treats it as a clone target like any
# other, so the run tries to clone into the workspace root and warns that it could not.
echo "The same registry declaring the other layout ..."
tw="$(teammate monoroot "$MONO_DOCS")"
perl -pi -e 's/^layout: mono$/layout: multi/' "$(registry_of "$tw")"
grep -q '^layout: multi$' "$(registry_of "$tw")" \
  || bad "fixture: the declaration was not changed, so the control is not a control"
add_row "$tw" <<EOF

  - name: "extra-root"
    location: "."
    type: mono
    added_as: created
    remote: "$REACHABLE"
    description: "The workspace root, which is never an empty clone target."
EOF
run_setup "$tw"
assert_assembled "a multi declaration over the same rows" "$tw"
assert_not_out "a multi declaration over the same rows" "declares layout: mono"
assert_out "a multi declaration over the same rows" "warning: could not clone"

# --- Part 5. An option ------------------------------------------------------------------------
# The script takes none, so one passed is a usage error before anything is written: exit 2, the
# message on stderr, and none of the files a run would have made. The same workspace with no
# option is the control.
echo "An option passed to a script that takes none ..."
tw="$(teammate option "$MULTI_DOCS")"
option_err="$(cd "$tw" && "$(setup_of "$tw")" --force 2>&1 >/dev/null)"
option_out="$(cd "$tw" && "$(setup_of "$tw")" --force 2>/dev/null)"
option_status=$?
[ "$option_status" -eq 2 ] || bad "an option — expected exit 2, got $option_status"
case "$option_err" in
  *"setup-workspace.sh: unknown option: --force"*) ;;
  *) bad "an option — stderr does not name it: $option_err" ;;
esac
[ -z "$option_out" ] || bad "an option — expected nothing on stdout, got: $option_out"
for f in CLAUDE.md AGENTS.md doctor.sh .claude .throughstone; do
  [ -e "$tw/$f" ] && bad "an option — $f was written by a run that should not have started"
done
run_setup "$tw"
assert_assembled "the same workspace without the option" "$tw"

if [ "$failures" -eq 0 ]; then
  printf 'PASS: setup-workspace.sh assembles the workspace, or stops before writing anything, in every case\n'
  exit 0
fi
printf 'FAILED: %d assertion(s)\n' "$failures" >&2
exit 1
