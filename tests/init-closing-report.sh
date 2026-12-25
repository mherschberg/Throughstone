#!/usr/bin/env bash
#
# Regression coverage for what init.sh reports about the repositories it made: the per-repo lines,
# what it records in the registry about them, whether it uses the folder's own origin,
# and an ending chosen by what the run did — the general backup-setup section only when no remote
# was asked for, a statement that the project was pushed when a backup completed, and neither when
# one failed. Every ending has a summary of what the run did, and closes on the handoff command.

set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/throughstone-closing-report-test.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT

STUB_BIN="$TMP_ROOT/stub-bin"
mkdir -p "$STUB_BIN"
cp "$ROOT/tests/fixtures/gh-stub.sh" "$STUB_BIN/gh"
chmod +x "$STUB_BIN/gh"

FAILED=0

# copy_template DEST - copy HEAD plus current working-tree changes, without Git metadata.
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

bare_remote() {
  git init --bare -q -b main "$1"
}

# refusing_remote PATH - a bare remote that rejects every push.
refusing_remote() {
  bare_remote "$1"
  printf '#!/bin/sh\nexit 1\n' >"$1/hooks/pre-receive"
  chmod +x "$1/hooks/pre-receive"
}

# first_push_only_remote PATH - a bare remote that takes a branch it does not have yet and rejects
# every later push to it, so a run's first push lands and its registry push does not.
first_push_only_remote() {
  bare_remote "$1"
  printf '#!/bin/sh\nwhile read -r old new ref; do\n  case "$old" in *[!0]*) exit 1 ;; esac\ndone\n' \
    >"$1/hooks/pre-receive"
  chmod +x "$1/hooks/pre-receive"
}

# expect_root_row_remote URL - the committed registry's workspace-root row records URL.
expect_root_row_remote() {
  local row
  row="$(git -C "$W" show "HEAD:Code/$CASE-docs/registries/repos.yml" \
    | awk '/^[[:space:]]*-[[:space:]]*name:/ { n++ } n == 1')"
  grep -Fq 'location: "."' <<<"$row" || fail "the first registry row is not the workspace root"
  grep -Fxq "    remote: \"$1\"" <<<"$row" || { fail "the workspace-root row does not record $1"; printf '%s\n' "$row" >&2; }
}

# clone_of_throughstone WORK URL - make WORK look like a clone of Throughstone: the template
# committed, with URL as its origin.
clone_of_throughstone() {
  ( cd "$1" && git init -q && git add -A \
      && git -c user.name="Throughstone Test" -c user.email="throughstone-test@example.invalid" \
        commit -qm "Throughstone" \
      && git remote add origin "$2" )
}

fail() {
  echo "FAIL: $CASE — $*" >&2
  FAILED=1
}

# run_init WORK ARGS... - run init.sh inside WORK with the gh stub on PATH, capturing both streams
# in $OUT and the exit status in $STATUS. Everything from the "Done" line on goes to $END.
# CREATE_FAILS=1 before the call makes the stub's `gh repo create` fail.
run_init() {
  local work="$1"; shift
  OUT="$TMP_ROOT/$CASE.out"; END="$TMP_ROOT/$CASE.end"
  GH_REMOTE_ROOT="$TMP_ROOT/$CASE-gh-remotes"
  mkdir -p "$GH_REMOTE_ROOT"
  set +e
  ( cd "$work" && PATH="$STUB_BIN:$PATH" GH_LOG="$TMP_ROOT/$CASE-gh.log" \
      GH_REMOTE_ROOT="$GH_REMOTE_ROOT" GH_STUB_CREATE_FAILS="${CREATE_FAILS:-}" ./init.sh "$@" ) \
      >"$OUT" 2>&1 </dev/null
  STATUS=$?
  set -e
  awk '/Done\.|Done — / { f = 1 } f' "$OUT" > "$END"
  [ -s "$END" ] || fail "no Done line in the output"
}

expect_status() {
  [ "$STATUS" -eq "$1" ] || { fail "expected exit $1, got $STATUS"; cat "$OUT" >&2; }
}

# expect_line TEXT FILE - FILE has a line that is exactly TEXT.
expect_line() {
  grep -Fxq -- "$1" "$2" || fail "expected the line '$1' in $(basename "$2")"
}

expect_in() {
  grep -Fq -- "$1" "$2" || fail "expected '$1' in $(basename "$2")"
}

expect_not_in() {
  if grep -Fq -- "$1" "$2"; then fail "did not expect '$1' in $(basename "$2")"; fi
}

# expect_summary STATUS TEXT - the summary has a line with STATUS and TEXT.
expect_summary() {
  expect_line "$(printf '  %-8s %s' "$1" "$2")" "$END"
}

# expect_handoff_last - the run's last line is the handoff command.
expect_handoff_last() {
  [ "$(tail -n 1 "$OUT")" = "      Read AGENTS.md and follow it." ] \
    || fail "the output does not end with the handoff command"
}

# expect_no_setup_advice - the ending does not include the general backup-setup section.
expect_no_setup_advice() {
  expect_not_in "Recommended optional backup" "$END"
  expect_not_in "To back up" "$END"
  expect_not_in "put the project on a Git host" "$END"
  expect_not_in "https://github.com/" "$END"
}

BASE=(--non-interactive --collab=solo --desc="Closing report")

# --- No backup asked for ------------------------------------------------------------------------

# Mono with no origin. A trunk other than main shows the branch in the report is the run's own.
CASE=mono-none
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=mit --holder="Closing Test" \
  --layout=mono --remotes=no --trunk-branch=trunk
expect_status 0
expect_line "  git repo: . (initial commit on trunk)" "$OUT"
expect_summary "done" "Project files: $CASE (mono-repo-for-now)"
expect_summary "done" "Git repo: the workspace root (initial commit on trunk)"
expect_summary skipped "Remote backup: not asked for"
expect_in "Everything you asked for worked." "$END"
expect_handoff_last
[ "$(git -C "$W" rev-list --count trunk 2>/dev/null)" = "1" ] || fail "the reported commit is not on trunk"
expect_line "  license: ./LICENSE (this repository's license)" "$OUT"
expect_line "  license: Code/$CASE-docs/LICENSE (the canonical copy, same text, which apply-project-license.sh copies from)" "$OUT"
[ -z "$(git -C "$W" remote)" ] || fail "the run attached a remote, so the case does not test what it says"
expect_line "Recommended optional backup:" "$END"
expect_line "  No remote is attached. To back up, create one empty repo on your host, private" "$END"
expect_in "push the root repo's trunk branch to it." "$END"
expect_in "(making it public is a separate decision)" "$END"
expect_in "registries/repos.yml whose" "$END"
expect_not_in "existing origin is kept" "$END"
expect_not_in "Saved:" "$END"
expect_not_in "also pushed" "$END"
# No Throughstone script creates a remote once setup has finished, so the ending does not offer
# the GitHub CLI to create one.
expect_not_in "GitHub CLI" "$END"

# Mono keeping the folder's empty origin: the ending names it, says nothing went to it, and gives
# the push for this run's trunk.
CASE=mono-kept-origin
W="$TMP_ROOT/$CASE"; copy_template "$W"
REMOTE="$TMP_ROOT/$CASE-origin.git"; bare_remote "$REMOTE"
( cd "$W" && git init -q && git remote add origin "$REMOTE" )
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=mono --remotes=no \
  --trunk-branch=release
expect_status 0
[ -z "$(git --git-dir="$REMOTE" for-each-ref)" ] || fail "the kept origin received a push"
expect_line "Recommended optional backup:" "$END"
expect_line "  This folder's existing origin is kept as the project's remote, and nothing was" "$END"
expect_line "    $REMOTE" "$END"
expect_line "  To back up, push the root repo's release branch to it: git push -u origin release" "$END"
expect_summary skipped "Remote backup: not asked for (this folder's origin is kept; nothing was pushed)"
expect_line "  Then record that URL on the row in Code/$CASE-docs/registries/repos.yml whose" "$END"
expect_not_in "No remote is attached" "$END"
expect_not_in "also pushed" "$END"

# Mono with an origin that already has history: it is not reused, so the ending must not describe
# it as kept.
CASE=mono-unused-origin
W="$TMP_ROOT/$CASE"; copy_template "$W"
REMOTE="$TMP_ROOT/$CASE-origin.git"; bare_remote "$REMOTE"
SEED="$TMP_ROOT/$CASE-seed"
git init -q -b main "$SEED"
git -C "$SEED" -c user.name="Throughstone Test" -c user.email="throughstone-test@example.invalid" \
  commit -q --allow-empty -m "Existing history"
git -C "$SEED" push -q "$REMOTE" main
( cd "$W" && git init -q && git remote add origin "$REMOTE" )
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=mono --remotes=no
expect_status 0
expect_in "already has Git history and was not reused" "$OUT"
[ -z "$(git -C "$W" remote)" ] || fail "the run attached a remote, so the case does not test what it says"
expect_line "  No remote is attached. To back up, create one empty repo on your host, private" "$END"
expect_not_in "existing origin is kept" "$END"

# Mono with an origin that cannot be reached: it cannot be shown to be empty, so it is not reused
# either, and the run says why.
CASE=mono-unverifiable-origin
W="$TMP_ROOT/$CASE"; copy_template "$W"
( cd "$W" && git init -q && git remote add origin "$TMP_ROOT/$CASE-missing.git" )
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=mono --remotes=no
expect_status 0
expect_line "  note: existing root origin could not be verified as empty and was not reused:" "$OUT"
expect_line "        $TMP_ROOT/$CASE-missing.git" "$OUT"
expect_not_in "this folder already has an empty origin" "$OUT"
[ -z "$(git -C "$W" remote)" ] || fail "the run attached the origin it could not verify"

# A clone of Throughstone itself: its origin is the template's, not the project's, so it is
# neither reused nor looked at, and there is nothing to say about it. Looking would find history,
# or fail offline, and either answer prints a note in both layouts, so no note means no look.
CASE=mono-throughstone-clone
W="$TMP_ROOT/$CASE"; copy_template "$W"
clone_of_throughstone "$W" "https://github.com/mherschberg/Throughstone.git"
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=mono --remotes=no
expect_status 0
expect_not_in "root origin" "$OUT"
expect_not_in "empty origin" "$OUT"
[ -z "$(git -C "$W" remote)" ] || fail "the run attached Throughstone's origin"

CASE=multi-throughstone-clone
W="$TMP_ROOT/$CASE"; copy_template "$W"
clone_of_throughstone "$W" "git@github.com:mherschberg/Throughstone"
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=multi --remotes=no
expect_status 0
expect_not_in "root origin" "$OUT"
expect_not_in "empty origin" "$OUT"

# Multi: the advice covers both repos, and names the run's trunk.
CASE=multi-none
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=multi --remotes=no \
  --trunk-branch=develop
expect_status 0
expect_line "  git repo: Code/$CASE-docs (initial commit on develop)" "$OUT"
expect_line "  git repo: prompts (initial commit on develop)" "$OUT"
expect_line "Recommended optional backup:" "$END"
expect_line "  No remote was set up for either repo. To back up, do this for each of the two," "$END"
expect_in "push the develop branch to it" "$END"
expect_in "create an empty repo on your host, private (making it public" "$END"
expect_not_in "No remote is attached" "$END"
expect_not_in "Saved:" "$END"
expect_not_in "also pushed" "$END"

# --- A multi-repo folder that already has an origin ---------------------------------------------

# The multi layout does not use the folder's origin. Only a run that asked for no remotes is told
# so, and the note names no flag, since it comes after the point where one could change anything.
CASE=multi-root-origin
W="$TMP_ROOT/$CASE"; copy_template "$W"
REMOTE="$TMP_ROOT/$CASE-origin.git"; bare_remote "$REMOTE"
( cd "$W" && git init -q && git remote add origin "$REMOTE" )
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=multi --remotes=no
expect_status 0
expect_line "  note: existing root origin is not reused in multi-repo mode; add remotes to the docs/prompts repos later." "$OUT"

CASE=multi-root-origin-remotes
W="$TMP_ROOT/$CASE"; copy_template "$W"
REMOTE="$TMP_ROOT/$CASE-origin.git"; bare_remote "$REMOTE"
bare_remote "$TMP_ROOT/$CASE-docs.git"; bare_remote "$TMP_ROOT/$CASE-prompts.git"
( cd "$W" && git init -q && git remote add origin "$REMOTE" )
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=multi \
  --remotes=yes --remote-provider=manual \
  --docs-remote="$TMP_ROOT/$CASE-docs.git" --prompts-remote="$TMP_ROOT/$CASE-prompts.git"
expect_status 0
expect_not_in "existing root origin" "$OUT"

# --- Backup asked for and completed -------------------------------------------------------------

CASE=mono-pushed
W="$TMP_ROOT/$CASE"; copy_template "$W"
REMOTE="$TMP_ROOT/$CASE-remote.git"; bare_remote "$REMOTE"
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=mono \
  --remotes=yes --remote-provider=manual --remote-url="$REMOTE"
expect_status 0
[ "$(git --git-dir="$REMOTE" rev-parse refs/heads/main 2>/dev/null)" = "$(git -C "$W" rev-parse HEAD)" ] \
  || fail "the remote does not hold the local trunk, so the ending's claim is untested"
expect_line "Saved:" "$END"
expect_in "your project is committed locally with Git" "$END"
expect_line "  It is also pushed to the remote named above." "$END"
expect_no_setup_advice
# A mono project's one repository is the workspace root, so that row records the remote.
expect_root_row_remote "$REMOTE"
expect_summary "done" "Registry: that commit pushed to $CASE"

# The same through GitHub: the row records the URL of the repository gh created.
CASE=mono-github
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=mono \
  --remotes=yes --remote-provider=github --owner=closing-test
expect_status 0
expect_summary "done" "GitHub: created and pushed closing-test/$CASE (private)"
expect_root_row_remote "$GH_REMOTE_ROOT/$CASE.git"
expect_summary "done" "Registry: that commit pushed to $CASE"

# Public, not the default, so the visibility in the report is the one the run used.
CASE=multi-github
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=mit --holder="Closing Test" --layout=multi \
  --remotes=yes --remote-provider=github --owner=closing-test --visibility=public
expect_status 0
for repo in "$CASE-docs" "$CASE-prompts"; do
  expect_line "  remote: created closing-test/$repo on GitHub (public)" "$OUT"
  expect_line "  pushed: $GH_REMOTE_ROOT/$repo.git" "$OUT"
  expect_summary "done" "GitHub: created and pushed closing-test/$repo (public)"
done
expect_summary "done" "Registry: that commit pushed to $CASE-docs"
expect_in "Everything you asked for worked." "$END"
expect_not_in "FAILED" "$END"
expect_handoff_last
# Each multi repo's LICENSE is its own; the mono two-copy explanation does not apply.
expect_line "  license: Code/$CASE-docs/LICENSE" "$OUT"
expect_line "  license: prompts/LICENSE" "$OUT"
expect_not_in "canonical copy" "$OUT"
expect_line "Saved:" "$END"
expect_in "both repositories here are committed locally with Git" "$END"
expect_line "  Both are also pushed to the remotes named above." "$END"
expect_no_setup_advice

# --- Backup asked for and not completed ---------------------------------------------------------

# The docs push succeeds and the prompts push is refused: the failure report is the next action,
# so the ending neither prints the general setup section nor says the backup happened, and the
# summary shows the backup as the one thing that failed.
CASE=multi-failed
W="$TMP_ROOT/$CASE"; copy_template "$W"
bare_remote "$TMP_ROOT/$CASE-docs.git"
refusing_remote "$TMP_ROOT/$CASE-prompts.git"
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=multi \
  --remotes=yes --remote-provider=manual \
  --docs-remote="$TMP_ROOT/$CASE-docs.git" --prompts-remote="$TMP_ROOT/$CASE-prompts.git"
expect_status 1
expect_line "Saved:" "$END"
expect_in "both repositories here are committed locally with Git" "$END"
expect_not_in "also pushed" "$END"
expect_no_setup_advice
expect_in "The remote backup did not complete for: $CASE-prompts" "$END"
expect_summary "done" "Remote: $CASE-docs pushed to $TMP_ROOT/$CASE-docs.git"
expect_summary FAILED "Remote: attach and push $CASE-prompts to $TMP_ROOT/$CASE-prompts.git"
expect_in "Everything except the remote backup worked." "$END"
expect_in "    Connect this project to its remote." "$END"
expect_not_in "Everything you asked for worked." "$END"
expect_handoff_last

# GitHub creation fails for both repos after the boundary: the summary marks each one, and the
# note sends the reader to the agent to connect the project to GitHub.
CASE=multi-github-failed
W="$TMP_ROOT/$CASE"; copy_template "$W"
CREATE_FAILS=1 run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=multi \
  --remotes=yes --remote-provider=github --owner=closing-test
expect_status 1
for repo in "$CASE-docs" "$CASE-prompts"; do
  expect_summary FAILED "GitHub: create and push closing-test/$repo"
done
expect_summary "done" "Git repo: Code/$CASE-docs (initial commit on main)"
expect_summary "done" "Git repo: prompts (initial commit on main)"
expect_in "Everything except the GitHub backup worked." "$END"
expect_in "    Connect this project to GitHub." "$END"
expect_handoff_last

# The same through the mono layout: the folder's empty origin is kept and refuses the push.
CASE=mono-failed
W="$TMP_ROOT/$CASE"; copy_template "$W"
REMOTE="$TMP_ROOT/$CASE-origin.git"; refusing_remote "$REMOTE"
( cd "$W" && git init -q && git remote add origin "$REMOTE" )
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=mono --remotes=yes
expect_status 1
expect_line "Saved:" "$END"
expect_in "your project is committed locally with Git" "$END"
expect_not_in "also pushed" "$END"
expect_not_in "existing origin is kept" "$END"
expect_no_setup_advice
expect_in "The remote backup did not complete for: $CASE" "$END"
expect_summary FAILED "Remote: push to this folder's existing origin ($REMOTE)"
expect_in "Everything except" "$END"
expect_handoff_last

# The first push lands and the registry commit that follows it is refused: the remote is left
# without the commit that records the remotes, so the backup is reported as not complete, naming
# the repository that holds the registry.
CASE=multi-registry-push-failed
W="$TMP_ROOT/$CASE"; copy_template "$W"
first_push_only_remote "$TMP_ROOT/$CASE-docs.git"; bare_remote "$TMP_ROOT/$CASE-prompts.git"
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=multi \
  --remotes=yes --remote-provider=manual \
  --docs-remote="$TMP_ROOT/$CASE-docs.git" --prompts-remote="$TMP_ROOT/$CASE-prompts.git"
expect_status 1
expect_summary "done" "Remote: $CASE-docs pushed to $TMP_ROOT/$CASE-docs.git"
expect_summary "done" "Registry: the remote URLs recorded in registries/repos.yml"
expect_summary FAILED "Registry: push that commit to $CASE-docs"
expect_line "  (could not push the registry commit; it is committed in Code/$CASE-docs and not yet sent)" "$OUT"
expect_in "The remote backup did not complete for: $CASE-docs" "$END"
[ "$(git --git-dir="$TMP_ROOT/$CASE-docs.git" rev-parse refs/heads/main)" \
  = "$(git -C "$W/Code/$CASE-docs" rev-parse HEAD~1)" ] \
  || fail "the docs remote does not hold the commit before the registry commit"

CASE=mono-registry-push-failed
W="$TMP_ROOT/$CASE"; copy_template "$W"
first_push_only_remote "$TMP_ROOT/$CASE-remote.git"
run_init "$W" "${BASE[@]}" --slug="$CASE" --license=proprietary --layout=mono \
  --remotes=yes --remote-provider=manual --remote-url="$TMP_ROOT/$CASE-remote.git"
expect_status 1
expect_summary "done" "Remote: $CASE pushed to $TMP_ROOT/$CASE-remote.git"
expect_summary FAILED "Registry: push that commit to $CASE"
expect_line "  (could not push the registry commit; it is committed in the workspace root and not yet sent)" "$OUT"
expect_in "The remote backup did not complete for: $CASE" "$END"

if [ "$FAILED" != "0" ]; then
  exit 1
fi
echo "init.sh closing report: PASS"
