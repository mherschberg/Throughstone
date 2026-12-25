#!/usr/bin/env bash
#
# Regression coverage for what init.sh checks, and says, before its destructive boundary: a gh that
# cannot create the repositories, the same URL for two repos, a manual remote that has history or
# cannot be reached, flags that contradict each other or name no value init.sh knows, an answer
# --non-interactive leaves missing, a slug too long or already in use, a licence text missing from
# the template, free text that cannot be written into the generated files, a reused origin, a
# proprietary push to a repository setup did not create, files a mono project's first commit would
# take in, files of the user's that setup would write over or fill placeholders in, and a Git that
# cannot commit. A refusal must leave the template untouched.

set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/throughstone-pre-boundary-test.XXXXXX")"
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

# path_without_gh - echo a PATH with everything the current one has except gh. Resetting PATH to
# /usr/bin:/bin would leave gh visible wherever it is installed there, as on a GitHub runner.
path_without_gh() {
  local mirror="$TMP_ROOT/no-gh-bin" dir
  rm -rf "$mirror"
  mkdir -p "$mirror"
  local IFS=:
  for dir in $PATH; do
    unset IFS
    [ -d "$dir" ] && ln -s "$dir"/* "$mirror/" 2>/dev/null
    IFS=:
  done
  unset IFS
  rm -f "$mirror/gh"
  printf '%s\n' "$mirror"
}

# caution_names URL - the proprietary caution, not some other line, lists URL.
caution_names() {
  grep -A3 -F "note: this project is proprietary" "$PRE" | grep -Fxq -- "        $1" \
    || fail "the caution did not name $1"
}

fail() {
  echo "FAIL: $CASE — $*" >&2
  FAILED=1
}

# run_init WORK ARGS... - run init.sh inside WORK with the gh stub on PATH, capturing both streams
# in $OUT and the exit status in $STATUS. Everything printed before the boundary goes to $PRE.
# UNREACHABLE=1 before the call makes the stub fail as gh does with no connection; RUN_PATH=...
# replaces the PATH the run sees; INPUT=FILE types FILE's lines as the answers.
run_init() {
  local work="$1"; shift
  OUT="$TMP_ROOT/$CASE.out"; PRE="$TMP_ROOT/$CASE.pre"
  GH_LOG="$TMP_ROOT/$CASE-gh.log"; GH_REMOTE_ROOT="$TMP_ROOT/$CASE-gh-remotes"
  : > "$GH_LOG"; mkdir -p "$GH_REMOTE_ROOT"
  set +e
  ( cd "$work" && PATH="${RUN_PATH:-$STUB_BIN:$PATH}" GH_LOG="$GH_LOG" GH_REMOTE_ROOT="$GH_REMOTE_ROOT" \
      GH_STUB_UNREACHABLE="${UNREACHABLE:-}" ./init.sh "$@" ) >"$OUT" 2>&1 <"${INPUT:-/dev/null}"
  STATUS=$?
  set -e
  sed -n '1,/Detaching from the template/p' "$OUT" > "$PRE"
}

# expect_refused WORK TEXT [STATUS] - the run exited STATUS (2 when not given), said TEXT, and
# stopped before the boundary with the template still in place.
expect_refused() {
  local work="$1" text="$2" want="${3:-2}"
  [ "$STATUS" -eq "$want" ] || fail "expected exit $want, got $STATUS"
  grep -Fq -- "$text" "$OUT" || fail "expected '$text' in the output"
  if [ ! -f "$work/README.md" ] || [ ! -d "$work/Code/{{PROJECT}}-docs" ] || [ ! -d "$work/tests" ]; then
    fail "the template was changed before the refusal"
  fi
  if grep -Fq "Detaching from the template" "$OUT"; then
    fail "the run crossed the boundary"
  fi
}

expect_finished() {
  [ "$STATUS" -eq 0 ] || { fail "expected exit 0, got $STATUS"; cat "$OUT" >&2; }
}

expect_pre() {
  grep -Fq -- "$1" "$PRE" || fail "expected '$1' before the boundary"
}

expect_not_in() {
  if grep -Fq -- "$1" "$2"; then fail "did not expect '$1' in $(basename "$2")"; fi
}

BASE=(--non-interactive --collab=solo)

# --- Git must be able to commit --------------------------------------------------------------

# A Git with no name or email cannot make the commits setup ends with, so init.sh stops before its
# first question. It must also exit non-zero: a script or an agent running setup reads the exit
# status, not the message. The global config sets no identity and forbids guessing one, as a
# machine whose hostname has no domain does, and every variable Git would take an identity from
# is unset.
CASE=git-cannot-commit
W="$TMP_ROOT/$CASE"; copy_template "$W"
printf '[user]\n\tuseConfigOnly = true\n' > "$TMP_ROOT/$CASE.gitconfig"
OUT="$TMP_ROOT/$CASE.out"
set +e
( cd "$W" && env -u GIT_AUTHOR_NAME -u GIT_AUTHOR_EMAIL -u GIT_COMMITTER_NAME -u GIT_COMMITTER_EMAIL \
    -u EMAIL GIT_CONFIG_GLOBAL="$TMP_ROOT/$CASE.gitconfig" GIT_CONFIG_NOSYSTEM=1 \
    ./init.sh "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=mit --holder="Throughstone Test" \
    --layout=multi --remotes=no ) >"$OUT" 2>&1 </dev/null
STATUS=$?
set -e
[ "$STATUS" -eq 1 ] || fail "expected exit 1, got $STATUS"
grep -Fq "it cannot create commits with your current configuration" "$OUT" \
  || { fail "expected the Git configuration message"; cat "$OUT" >&2; }
grep -Fq 'git config --global user.email' "$OUT" || fail "expected the fix to be shown"
if [ ! -f "$W/README.md" ] || [ ! -d "$W/Code/{{PROJECT}}-docs" ] || [ ! -d "$W/tests" ]; then
  fail "the template was changed"
fi

# --- gh must be able to create the repositories ------------------------------------------------

CASE=gh-unreachable
W="$TMP_ROOT/$CASE"; copy_template "$W"
UNREACHABLE=1 run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" \
  --license=proprietary --layout=multi --remotes=yes --owner=throughstone-test
expect_refused "$W" "the gh CLI could not reach GitHub as a signed-in user"
expect_not_in "repo create" "$GH_LOG"

# The second name, so the check is known to cover every repository and not only the first.
CASE=gh-repo-exists-multi
W="$TMP_ROOT/$CASE"; copy_template "$W"
mkdir -p "$TMP_ROOT/$CASE-gh-remotes"; bare_remote "$TMP_ROOT/$CASE-gh-remotes/$CASE-prompts.git"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" \
  --license=proprietary --layout=multi --remotes=yes --owner=throughstone-test
expect_refused "$W" "throughstone-test/$CASE-prompts already exists on GitHub"
expect_not_in "repo create" "$GH_LOG"

CASE=gh-repo-exists-mono
W="$TMP_ROOT/$CASE"; copy_template "$W"
mkdir -p "$TMP_ROOT/$CASE-gh-remotes"; bare_remote "$TMP_ROOT/$CASE-gh-remotes/$CASE.git"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" \
  --license=proprietary --layout=mono --remotes=yes --owner=throughstone-test
expect_refused "$W" "throughstone-test/$CASE already exists on GitHub"
expect_not_in "repo create" "$GH_LOG"

# Must proceed: a usable gh, and both lookups happen before anything is created.
CASE=gh-ready
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" \
  --license=proprietary --layout=multi --remotes=yes --owner=throughstone-test
expect_finished
printf 'api user --silent\nrepo view throughstone-test/%s-docs --json name\nrepo view throughstone-test/%s-prompts --json name\n' \
  "$CASE" "$CASE" > "$TMP_ROOT/$CASE-gh.expected"
head -n 3 "$GH_LOG" | cmp -s - "$TMP_ROOT/$CASE-gh.expected" \
  || { fail "gh was not checked before creating"; cat "$GH_LOG" >&2; }
[ "$(grep -c '^repo create' "$GH_LOG")" -eq 2 ] || fail "expected two repositories created"
# The run creates these repositories and knows their visibility, so there is nothing to caution.
expect_not_in "this project is proprietary" "$OUT"

# --- the GitHub owner ------------------------------------------------------------------------

# A pasted profile address is reduced to the owner name before any repository is named.
CASE=gh-owner-url
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" \
  --license=proprietary --layout=mono --remotes=yes --owner=https://github.com/throughstone-test/
expect_finished
grep -Fxq "repo view throughstone-test/$CASE --json name" "$GH_LOG" \
  || { fail "the owner was not taken from the URL"; cat "$GH_LOG" >&2; }

# Anything still not a bare name, such as a repository path, is refused before the boundary.
CASE=gh-owner-invalid
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" \
  --license=proprietary --layout=mono --remotes=yes --owner=github.com/throughstone-test/repo
expect_refused "$W" "invalid --owner 'github.com/throughstone-test/repo'"
[ ! -s "$GH_LOG" ] || { fail "gh was called with an invalid owner"; cat "$GH_LOG" >&2; }

# --- the same URL for both repos --------------------------------------------------------------

CASE=duplicate-url
W="$TMP_ROOT/$CASE"; copy_template "$W"
bare_remote "$TMP_ROOT/$CASE-remote.git"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=proprietary --layout=multi \
  --remotes=yes --remote-provider=manual \
  --docs-remote="$TMP_ROOT/$CASE-remote.git" --prompts-remote="$TMP_ROOT/$CASE-remote.git"
expect_refused "$W" "the docs and prompts repos need different remote URLs"
[ -z "$(git --git-dir="$TMP_ROOT/$CASE-remote.git" for-each-ref)" ] || fail "the remote was pushed to"

# --- manual remotes must be empty and reachable ---------------------------------------------------

# seeded_remote PATH - a bare remote that already has a commit on main.
seeded_remote() {
  bare_remote "$1"
  git init -q -b main "$1-seed"
  git -C "$1-seed" -c user.name="Throughstone Test" -c user.email="throughstone-test@example.invalid" \
    commit -q --allow-empty -m "Existing history"
  git -C "$1-seed" push -q "$1" main
}

# A URL setup did not create is checked before anything changes, each one on its own: one with
# history would be written over, and one that cannot be reached would fail after the boundary. The
# controls are the manual cases below, whose remotes are empty.
CASE=manual-history-project
W="$TMP_ROOT/$CASE"; copy_template "$W"
seeded_remote "$TMP_ROOT/$CASE-remote.git"
SEEDED="$(git --git-dir="$TMP_ROOT/$CASE-remote.git" rev-parse main)"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=proprietary --layout=mono \
  --remotes=yes --remote-provider=manual --remote-url="$TMP_ROOT/$CASE-remote.git"
expect_refused "$W" "project remote already has Git history and will not be overwritten:"
expect_pre "  $TMP_ROOT/$CASE-remote.git"
[ "$(git --git-dir="$TMP_ROOT/$CASE-remote.git" rev-parse main)" = "$SEEDED" ] || fail "the remote was pushed to"

CASE=manual-history-prompts
W="$TMP_ROOT/$CASE"; copy_template "$W"
bare_remote "$TMP_ROOT/$CASE-docs.git"; seeded_remote "$TMP_ROOT/$CASE-prompts.git"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=proprietary --layout=multi \
  --remotes=yes --remote-provider=manual \
  --docs-remote="$TMP_ROOT/$CASE-docs.git" --prompts-remote="$TMP_ROOT/$CASE-prompts.git"
expect_refused "$W" "prompts remote already has Git history and will not be overwritten:"
[ -z "$(git --git-dir="$TMP_ROOT/$CASE-docs.git" for-each-ref)" ] || fail "the docs remote was pushed to"

CASE=manual-unreachable-docs
W="$TMP_ROOT/$CASE"; copy_template "$W"
bare_remote "$TMP_ROOT/$CASE-prompts.git"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=proprietary --layout=multi \
  --remotes=yes --remote-provider=manual \
  --docs-remote="$TMP_ROOT/$CASE-missing.git" --prompts-remote="$TMP_ROOT/$CASE-prompts.git"
expect_refused "$W" "could not verify docs remote as empty/reachable:"
expect_pre "  $TMP_ROOT/$CASE-missing.git"

# --- answers that are missing, unknown or contradictory -----------------------------------------

# check_refused NAME TEXT ARGS... - a --non-interactive run with ARGS stops before the boundary
# with TEXT and calls gh for nothing. --collab is left to ARGS, so INIT_COLLAB can be its only
# source.
check_refused() {
  CASE="$1"; local text="$2"; shift 2
  W="$TMP_ROOT/$CASE"; copy_template "$W"
  run_init "$W" --non-interactive "$@"
  expect_refused "$W" "$text"
  [ ! -s "$GH_LOG" ] || { fail "gh was called"; cat "$GH_LOG" >&2; }
}

# check_dry_run NAME ARGS... - the control beside a refusal: a --non-interactive dry run with
# ARGS gets through every check.
check_dry_run() {
  CASE="$1"; shift
  W="$TMP_ROOT/$CASE"; copy_template "$W"
  run_init "$W" --non-interactive --dry-run "$@"
  expect_finished
  grep -Fq "Dry run: nothing was changed." "$OUT" || fail "the dry run did not reach its end"
}

PLAIN=(--desc="Checks" --license=proprietary)

# --non-interactive has a default for every answer but the slug, the description, the licence, an
# open-source licence's holder, and, once remotes are asked for, the GitHub owner or the URLs.
check_dry_run defaults --slug=defaults "${PLAIN[@]}"
expect_pre "  Starting from: a new project"
expect_pre "  Layout:        multi-repo"
expect_pre "  Working:       solo"
expect_pre "  Remotes:       none"
check_refused required-slug "--slug is required in --non-interactive mode." "${PLAIN[@]}"
check_refused required-desc "missing required value (--non-interactive): One-line description" \
  --slug=required-desc --license=proprietary
check_refused required-license "--license is required in --non-interactive mode" \
  --slug=required-license --desc="Checks"
check_refused required-holder "missing required value (--non-interactive): Copyright holder" \
  --slug=required-holder --desc="Checks" --license=mit
check_refused required-owner "missing required value (--non-interactive): GitHub owner/org" \
  --slug=required-owner "${PLAIN[@]}" --remotes=yes
check_refused required-remote-url "missing required value (--non-interactive): Project repo remote URL" \
  --slug=required-remote-url "${PLAIN[@]}" --layout=mono --remotes=yes --remote-provider=manual
check_refused required-prompts-remote "missing required value (--non-interactive): Prompts repo remote URL" \
  --slug=required-prompts-remote "${PLAIN[@]}" --remotes=yes --docs-remote="$TMP_ROOT/unused.git"

# A value outside the ones --help lists is refused, from a flag or from its environment variable.
# Other spellings of a listed value are accepted, whatever their case.
check_dry_run spellings --slug=spellings "${PLAIN[@]}" --layout=Mono-Repo --collab=TEAM --remotes=N
expect_pre "  Layout:        mono-repo for now"
expect_pre "  Working:       team"
check_refused layout-invalid "invalid layout 'triple' (multi | mono) — from --layout or INIT_LAYOUT." \
  --slug=layout-invalid "${PLAIN[@]}" --layout=triple
INIT_LAYOUT=triple check_refused layout-invalid-env "invalid layout 'triple'" \
  --slug=layout-invalid-env "${PLAIN[@]}"
check_refused collab-invalid "invalid collab 'duo' (solo | team) — from --collab or INIT_COLLAB." \
  --slug=collab-invalid "${PLAIN[@]}" --collab=duo
INIT_COLLAB=duo check_refused collab-invalid-env "invalid collab 'duo'" \
  --slug=collab-invalid-env "${PLAIN[@]}"
check_refused remotes-invalid "invalid --remotes 'maybe' (yes | no)." \
  --slug=remotes-invalid "${PLAIN[@]}" --remotes=maybe
check_refused provider-invalid "invalid --remote-provider 'gitlab' (github | manual)." \
  --slug=provider-invalid "${PLAIN[@]}" --remotes=yes --remote-provider=gitlab

# Flags that contradict each other. The controls: caution-mono-url above is owner-with-manual
# without --owner, and reuse-github-flags-no-gh is the github provider without gh, where nothing
# has to be created.
bare_remote "$TMP_ROOT/combo-remote.git"
bare_remote "$TMP_ROOT/combo-docs.git"; bare_remote "$TMP_ROOT/combo-prompts.git"
check_refused url-with-github "manual remote URL flags require --remote-provider=manual." \
  --slug=url-with-github "${PLAIN[@]}" --layout=mono --remotes=yes --remote-provider=github \
  --remote-url="$TMP_ROOT/combo-remote.git"
RUN_PATH="$(path_without_gh)" check_refused github-without-gh \
  "--remotes=yes with --remote-provider=github needs the 'gh' CLI, which isn't installed." \
  --slug=github-without-gh "${PLAIN[@]}" --remotes=yes --owner=throughstone-test
check_refused owner-with-manual "--owner is only used with --remote-provider=github." \
  --slug=owner-with-manual "${PLAIN[@]}" --layout=mono --remotes=yes --remote-provider=manual \
  --remote-url="$TMP_ROOT/combo-remote.git" --owner=throughstone-test
check_refused provider-without-remotes "--remote-provider requires --remotes=yes." \
  --slug=provider-without-remotes "${PLAIN[@]}" --remotes=no --remote-provider=manual
check_refused owner-without-remotes "--owner requires --remotes=yes with --remote-provider=github." \
  --slug=owner-without-remotes "${PLAIN[@]}" --remotes=no --owner=throughstone-test
check_refused urls-without-remotes "remote URL flags require --remotes=yes (or omit --remotes)." \
  --slug=urls-without-remotes "${PLAIN[@]}" --remotes=no \
  --docs-remote="$TMP_ROOT/combo-docs.git" --prompts-remote="$TMP_ROOT/combo-prompts.git"
# As the refusal says, the same URLs with --remotes left out set up remotes.
check_dry_run urls-imply-remotes --slug=urls-imply-remotes "${PLAIN[@]}" \
  --docs-remote="$TMP_ROOT/combo-docs.git" --prompts-remote="$TMP_ROOT/combo-prompts.git"
expect_pre "                 docs:    $TMP_ROOT/combo-docs.git"

# The slug names Code/<slug>-docs and every repository, so one too long for that, or one whose
# folder is already here, is refused. 64 characters is the most allowed.
SLUG64="$(printf '%064d' 0 | tr 0 a)"
check_dry_run slug-64 --slug="$SLUG64" "${PLAIN[@]}"
check_refused slug-65 "invalid --slug '${SLUG64}a' (65 characters is too long — keep it to 64)." \
  --slug="${SLUG64}a" "${PLAIN[@]}"

# with_docs_folder CASE NAME - a template copy that already has Code/NAME-docs; sets CASE and W.
with_docs_folder() {
  CASE="$1"; W="$TMP_ROOT/$CASE"; copy_template "$W"; mkdir -p "$W/Code/$2-docs"
}

with_docs_folder slug-docs-here slug-docs-here
run_init "$W" --non-interactive --slug="$CASE" "${PLAIN[@]}"
expect_refused "$W" "invalid --slug '$CASE' (Code/$CASE-docs already exists here"
# Another slug's folder is not in the way.
with_docs_folder slug-docs-other someone-else
run_init "$W" --non-interactive --dry-run --slug="$CASE" "${PLAIN[@]}"
expect_finished

# An open-source licence's text comes from the template, so a template without it stops the run
# before anything changes. It exits 1, as a broken template is not a wrong answer. A proprietary
# project writes no licence text, so the same template is no obstacle to one.
CASE=license-text-missing
W="$TMP_ROOT/$CASE"; copy_template "$W"
rm "$W/Code/{{PROJECT}}-docs/templates/licenses/MIT.txt"
run_init "$W" --non-interactive --slug="$CASE" --desc="Checks" --license=mit --holder="Test"
expect_refused "$W" "project license template is missing: Code/{{PROJECT}}-docs/templates/licenses/MIT.txt" 1
CASE=license-text-missing-proprietary
W="$TMP_ROOT/$CASE"; copy_template "$W"
rm "$W/Code/{{PROJECT}}-docs/templates/licenses/MIT.txt"
run_init "$W" --non-interactive --dry-run --slug="$CASE" "${PLAIN[@]}"
expect_finished

# --- free text written into the generated files -----------------------------------------------

# check_text_refused NAME TEXT FLAGS... - a bad value for --desc or --holder, or a blank
# --adr-authority, is refused.
check_text_refused() {
  CASE="$1"; local text="$2"; shift 2
  W="$TMP_ROOT/$CASE"; copy_template "$W"
  run_init "$W" "${BASE[@]}" --slug="$CASE" --layout=multi --remotes=no "$@"
  expect_refused "$W" "$text"
}

check_text_refused holder-spaces "a blank value is not an answer: Copyright holder" \
  --desc="Checks" --license=mit --holder='   '
# --collab=team overrides BASE's --collab=solo: the last flag given wins.
check_text_refused adr-authority-spaces "a blank value is not an answer: Who accepts ADRs" \
  --desc="Checks" --license=proprietary --collab=team --adr-authority='   '
check_text_refused desc-tab-space "a blank value is not an answer: One-line description" \
  --desc="$(printf '\t ')" --license=proprietary
check_text_refused desc-newline "invalid --desc (or INIT_DESC): it must be a single line" \
  --desc="$(printf 'First line\n# Heading')" --license=proprietary
check_text_refused desc-carriage-return "invalid --desc (or INIT_DESC): it must be a single line" \
  --desc="$(printf 'First line\r# Heading')" --license=proprietary
check_text_refused holder-newline "invalid --holder (or INIT_HOLDER): it must be a single line" \
  --desc="Checks" --license=mit --holder="$(printf 'Acme\nSecond line')"
check_text_refused desc-placeholder "invalid --desc (or INIT_DESC): it must not contain a {{NAME}} placeholder" \
  --desc='Uses {{TRUNK_BRANCH}} here' --license=proprietary
check_text_refused holder-placeholder "invalid --holder (or INIT_HOLDER): it must not contain a {{NAME}} placeholder" \
  --desc="Checks" --license=mit --holder='{{PROJECT}} Inc'

# Must proceed: braces that are not a placeholder are kept exactly as given.
CASE=desc-braces
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc='Renders {{templates}} fast' \
  --license=proprietary --layout=multi --remotes=no
expect_finished
grep -Fxq 'Renders {{templates}} fast' "$W/Code/$CASE-docs/AGENTS.md" \
  || fail "the description was not written as given"

# A typed answer is asked again rather than refused.
CASE=desc-typed-again
W="$TMP_ROOT/$CASE"; copy_template "$W"
set +e
( cd "$W" && printf 'Has {{PROJECT}} in it\nPlain description\n' | \
    ./init.sh --mode=new --slug="$CASE" --license=proprietary --layout=multi --collab=solo --remotes=no ) \
  >"$TMP_ROOT/$CASE.out" 2>&1
STATUS=$?
set -e
OUT="$TMP_ROOT/$CASE.out"
expect_finished
grep -Fq -- "-> it must not contain a {{NAME}} placeholder" "$OUT" || fail "the answer was not refused"
grep -Fxq 'Plain description' "$W/Code/$CASE-docs/AGENTS.md" || fail "the second answer was not used"

# --- the folder's own empty origin is named before anything changes ---------------------------

# with_origin CASE - a template copy with an empty origin attached; sets CASE, W and ORIGIN.
with_origin() {
  CASE="$1"
  W="$TMP_ROOT/$CASE"; ORIGIN="$TMP_ROOT/$CASE-origin.git"
  copy_template "$W"; bare_remote "$ORIGIN"
  ( cd "$W" && git init -q && git remote add origin "$ORIGIN" )
}

with_origin reuse-manual
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=mit --holder="Test" \
  --layout=mono --remotes=yes --remote-provider=manual
expect_finished
expect_pre "note: this folder already has an empty origin"
expect_pre "$ORIGIN"
expect_pre "It is reused as the project's remote, and the project will be pushed to it."
expect_pre "  Remote:        this folder's existing origin, which the project is pushed to:"
expect_pre "                 $ORIGIN"
expect_not_in "not creating a repository on GitHub" "$PRE"
# A clean folder with its own .git has nothing stray in it.
expect_not_in "which are not part of the template" "$OUT"

with_origin reuse-no-remotes
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=proprietary \
  --layout=mono --remotes=no
expect_finished
expect_pre "note: this folder already has an empty origin"
expect_pre "It is kept as the project's remote. Nothing will be pushed to it."
expect_pre "  Remote:        this folder's existing origin, kept; nothing is pushed to it:"
# Nothing is pushed, so there is nothing to caution about.
expect_not_in "this project is proprietary" "$OUT"

# The owner and visibility flags name a repository that is not created, so neither applies, and a
# declared public visibility does not stand in for the reused repository's own.
with_origin reuse-github-flags
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=proprietary \
  --layout=mono --remotes=yes --owner=throughstone-test --visibility=public
expect_finished
expect_pre "note: not creating a repository on GitHub"
expect_pre "note: ignoring --owner — no repository is created"
expect_pre "note: ignoring --visibility — no repository is created"
expect_not_in "WARNING: public visibility" "$OUT"
caution_names "$ORIGIN"
[ ! -s "$GH_LOG" ] || { fail "gh was called for a reused origin"; cat "$GH_LOG" >&2; }

# Keeping the origin needs no gh at all, and the flags are still only noted.
with_origin reuse-github-flags-no-gh
RUN_PATH="$(path_without_gh)" run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" \
  --license=proprietary --layout=mono --remotes=yes --owner=throughstone-test --visibility=public
expect_finished
grep -Fq "Note: 'gh' not found" "$OUT" || fail "the run could still see gh"
expect_pre "note: not creating a repository on GitHub"
expect_pre "note: ignoring --owner — no repository is created"
[ -n "$(git --git-dir="$ORIGIN" for-each-ref refs/heads)" ] || fail "nothing was pushed to the origin"

# If the kept origin cannot be attached after the boundary, nothing is created in its place: the
# GitHub path asked for no owner. A git template that already defines an origin makes the attach
# fail.
with_origin reuse-attach-fails
mkdir -p "$TMP_ROOT/$CASE-template"
printf '[remote "origin"]\n\turl = %s\n' "$TMP_ROOT/$CASE-elsewhere.git" > "$TMP_ROOT/$CASE-template/config"
GIT_TEMPLATE_DIR="$TMP_ROOT/$CASE-template" run_init "$W" "${BASE[@]}" --slug="$CASE" \
  --desc="Checks" --license=proprietary --layout=mono --remotes=yes
[ "$STATUS" -eq 1 ] || { fail "expected exit 1, got $STATUS"; cat "$OUT" >&2; }
grep -Fq "could not attach the existing origin" "$OUT" || fail "the attach did not fail as set up"
grep -Fq "The remote backup did not complete for: $CASE" "$OUT" || fail "the failure was not reported"
[ ! -s "$GH_LOG" ] || { fail "gh was called with no owner"; cat "$GH_LOG" >&2; }

# --- a proprietary push to a repository setup did not create -----------------------------------

# manual_multi CASE FLAGS... - multi layout with two empty manual remotes; FLAGS give the licence
# and anything else the case needs.
manual_multi() {
  CASE="$1"; shift
  W="$TMP_ROOT/$CASE"; copy_template "$W"
  bare_remote "$TMP_ROOT/$CASE-docs.git"; bare_remote "$TMP_ROOT/$CASE-prompts.git"
  run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --layout=multi \
    --remotes=yes --remote-provider=manual \
    --docs-remote="$TMP_ROOT/$CASE-docs.git" --prompts-remote="$TMP_ROOT/$CASE-prompts.git" "$@"
}

manual_multi caution-proprietary --license=proprietary
expect_finished
caution_names "$TMP_ROOT/$CASE-docs.git"
caution_names "$TMP_ROOT/$CASE-prompts.git"
expect_not_in "records your intent only" "$OUT"

CASE=caution-mono-url
W="$TMP_ROOT/$CASE"; copy_template "$W"
bare_remote "$TMP_ROOT/$CASE-remote.git"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=proprietary --layout=mono \
  --remotes=yes --remote-provider=manual --remote-url="$TMP_ROOT/$CASE-remote.git"
expect_finished
caution_names "$TMP_ROOT/$CASE-remote.git"

manual_multi caution-open-source --license=mit --holder="Test"
expect_finished
expect_not_in "this project is proprietary" "$OUT"

# A repository declared public gets the warning, and the caution would only repeat it.
manual_multi caution-declared-public --license=proprietary --visibility=public
expect_finished
expect_pre "WARNING: public visibility with a proprietary license"
expect_not_in "this project is proprietary" "$OUT"
# Setup cannot set the visibility of a repository it did not create, and says so.
expect_pre "note: --visibility records your intent only; manual remotes must already have the desired host visibility."

# --- files a mono project's first commit would take in -----------------------------------------

CASE=stray-mono
W="$TMP_ROOT/$CASE"; copy_template "$W"
printf 'notes\n' > "$W/notes.txt"; printf 'KEY=\n' > "$W/.env.example"
for f in .DS_Store .gitattributes TODO.md .env .env.local x.swp .secrets .secrets.baseline; do
  printf 'x\n' > "$W/$f"
done
for d in .claude .dev .dev/.secrets .throughstone .test-fixtures; do
  mkdir -p "$W/$d"; printf 'x\n' > "$W/$d/f"
done
# Not --non-interactive: the remotes question still follows the layout, and the warning has to
# come before it, where stopping is still possible.
set +e
( cd "$W" && printf 'n\n' | ./init.sh --mode=new --slug="$CASE" --desc="Checks" --license=proprietary \
    --layout=mono --collab=solo ) >"$TMP_ROOT/$CASE.out" 2>&1
STATUS=$?
set -e
OUT="$TMP_ROOT/$CASE.out"; PRE="$TMP_ROOT/$CASE.pre"
sed -n '1,/Detaching from the template/p' "$OUT" > "$PRE"
expect_finished
expect_pre "which are not part of the template"
for f in notes.txt .env.example TODO.md .dev .test-fixtures .secrets.baseline; do expect_pre "    $f"; done
for f in .DS_Store .gitattributes .env .env.local x.swp .claude .throughstone .secrets; do
  if grep -Fxq "    $f" "$PRE"; then fail "named $f, which the warning skips"; fi
done
warn_line="$(grep -n -F "not part of the" "$OUT" | head -n 1 | cut -d: -f1)"
ask_line="$(grep -n -F "Online backup / sharing" "$OUT" | head -n 1 | cut -d: -f1)"
[ -n "$warn_line" ] && [ -n "$ask_line" ] && [ "$warn_line" -lt "$ask_line" ] \
  || fail "the warning did not come before the remotes question"
# A warning, not a refusal: every named file is still committed.
for f in notes.txt .env.example TODO.md .dev/f .test-fixtures/f .secrets.baseline; do
  git -C "$W" cat-file -e "HEAD:$f" 2>/dev/null || fail "$f is not in the first commit"
done
# What the warning skips because the .gitignore excludes it stays out of the first commit:
# .secrets as a file here, and as a folder inside .dev/.
for f in .DS_Store .env .env.local x.swp .secrets .dev/.secrets/f; do
  if git -C "$W" cat-file -e "HEAD:$f" 2>/dev/null; then fail "$f is in the first commit"; fi
done

# The multi root is not a repository, so nothing there is committed.
CASE=stray-multi
W="$TMP_ROOT/$CASE"; copy_template "$W"
printf 'notes\n' > "$W/notes.txt"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=proprietary \
  --layout=multi --remotes=no
expect_finished
expect_not_in "which are not part of the template" "$OUT"

# --- The recap, the confirm at a terminal, and --dry-run ------------------------------------------

# tree_digest DIR - one line that changes if any file, folder or link under DIR is added, removed,
# renamed or edited.
tree_digest() {
  ( cd "$1" && { find . | sort; find . -type f -exec cksum {} + | sort; } | cksum )
}

# type_when_asked OUT ANSWER - wait until OUT shows the confirm question, type ANSWER, then hold the
# input open until the run has ended, so the end of input never reaches the run before the answer.
# A person types only once the question is on screen; typed earlier, an answer can be discarded
# before init.sh reads it. Each wait gives up after a minute, so a run that never asks still ends.
type_when_asked() {
  local out="$1" answer="$2" waited=0
  until grep -Fq "these answers? [y/N]" "$out" || [ "$waited" -ge 300 ]; do
    sleep 0.2; waited=$((waited + 1))
  done
  printf '%s\n' "$answer"
  waited=0
  until grep -Eq "setup cancelled|Done" "$out" || [ "$waited" -ge 300 ]; do
    sleep 0.2; waited=$((waited + 1))
  done
}

# run_at_terminal WORK ANSWER ARGS... - run init.sh in WORK with a terminal for its input, as a
# person runs it, answering ANSWER to the confirm. script(1) makes the terminal; its options differ
# between BSD (macOS) and util-linux.
run_at_terminal() {
  local work="$1" answer="$2"; shift 2
  OUT="$TMP_ROOT/$CASE.out"; PRE="$TMP_ROOT/$CASE.pre"
  : > "$OUT"
  set +e
  if [ "$(uname)" = "Darwin" ]; then
    type_when_asked "$OUT" "$answer" | ( cd "$work" && script -q /dev/null ./init.sh "$@" ) >"$OUT" 2>&1
  else
    type_when_asked "$OUT" "$answer" \
      | ( cd "$work" && script -qec "./init.sh $(printf '%q ' "$@")" /dev/null ) >"$OUT" 2>&1
  fi
  STATUS=$?
  set -e
  grep -Fq "these answers? [y/N]" "$OUT" || fail "the run never asked to confirm"
  sed -n '1,/Detaching from the template/p' "$OUT" > "$PRE"
}

# Every answer is shown before the boundary, the repositories about to be created included.
CASE=recap
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Recap check" --license=mit --holder="Recap Holder" \
  --layout=multi --remotes=yes --owner=throughstone-test --trunk-branch=develop
expect_finished
expect_pre "Check these answers before setup changes anything:"
expect_pre "  Project:       $CASE — Recap check"
expect_pre "  Layout:        multi-repo — Code/$CASE-docs/ and prompts/ are each a repo,"
expect_pre "  License:       MIT, copyright Recap Holder"
expect_pre "  Trunk branch:  develop"
expect_pre "  Remotes:       new private GitHub repos, created and pushed to:"
expect_pre "                 throughstone-test/$CASE-docs"
expect_pre "                 throughstone-test/$CASE-prompts"
expect_pre "cannot be undone."

# Input from a pipe or a file is not a person: the run shows the recap and goes on without asking.
CASE=recap-piped
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_init "$W" --mode=new --collab=solo --slug="$CASE" --desc="Recap check" --license=proprietary \
  --layout=multi --remotes=no
expect_finished
expect_pre "  Remotes:       none — saved on this computer only; you can add one later"
expect_not_in "Set up the project with these answers?" "$OUT"

# A dry run asks and checks everything, shows the recap, and leaves the folder exactly as it was.
CASE=dry-run
W="$TMP_ROOT/$CASE"; copy_template "$W"
BEFORE="$(tree_digest "$W")"
run_init "$W" "${BASE[@]}" --dry-run --slug="$CASE" --desc="Dry run check" --license=proprietary \
  --layout=multi --remotes=yes --owner=throughstone-test
[ "$STATUS" -eq 0 ] || fail "expected exit 0, got $STATUS"
grep -Fq "Dry run: nothing was changed." "$OUT" || fail "the dry run did not say it changed nothing"
grep -Fq "  Project:       $CASE — Dry run check" "$OUT" || fail "the dry run showed no recap"
expect_not_in "Detaching from the template" "$OUT"
expect_not_in "repo create" "$GH_LOG"
[ "$(tree_digest "$W")" = "$BEFORE" ] || fail "the dry run changed the folder"

# A dry run refuses whatever a real run refuses, and INIT_DRY_RUN turns it on as the flag does.
CASE=dry-run-refused
W="$TMP_ROOT/$CASE"; copy_template "$W"
INIT_DRY_RUN=1 UNREACHABLE=1 run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Dry run check" \
  --license=proprietary --layout=multi --remotes=yes --owner=throughstone-test
expect_refused "$W" "the gh CLI could not reach GitHub as a signed-in user"
expect_not_in "Dry run:" "$OUT"

# At a terminal the run asks before the boundary. No stops it with the template untouched.
CASE=terminal-no
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_at_terminal "$W" n --mode=new --collab=solo --slug="$CASE" --desc="Terminal check" \
  --license=proprietary --layout=multi --remotes=no
expect_refused "$W" "setup cancelled; nothing was changed"

# Yes carries on and sets the project up.
CASE=terminal-yes
W="$TMP_ROOT/$CASE"; copy_template "$W"
run_at_terminal "$W" y --mode=new --collab=solo --slug="$CASE" --desc="Terminal check" \
  --license=proprietary --layout=multi --remotes=no
expect_finished
[ -d "$W/Code/$CASE-docs" ] || fail "the run did not set up Code/$CASE-docs"

# --- answers from the environment, and answers typed in ------------------------------------------

# Every answer can come from an INIT_* variable instead of a flag, --non-interactive and --dry-run
# included, and each one shows in the recap. No flag is passed in these runs.
CASE=env-multi
W="$TMP_ROOT/$CASE"; copy_template "$W"
bare_remote "$TMP_ROOT/$CASE-docs.git"; bare_remote "$TMP_ROOT/$CASE-prompts.git"
INIT_NONINTERACTIVE=true INIT_DRY_RUN=yes INIT_MODE=existing INIT_SLUG="$CASE" \
  INIT_DESC="From the environment" INIT_LICENSE=mit INIT_HOLDER="Env Holder" INIT_LAYOUT=multi \
  INIT_REGISTRIES=no INIT_COLLAB=team INIT_ADR_AUTHORITY="the tech lead" INIT_TRUNK_BRANCH=develop \
  INIT_REMOTES=yes INIT_REMOTE_PROVIDER=manual INIT_DOCS_REMOTE="$TMP_ROOT/$CASE-docs.git" \
  INIT_PROMPTS_REMOTE="$TMP_ROOT/$CASE-prompts.git" INIT_VISIBILITY=private run_init "$W"
expect_finished
expect_pre "Dry run: nothing was changed."
expect_pre "  Project:       $CASE — From the environment"
expect_pre "  Starting from: an existing codebase (retcon) — the agent reads your code"
expect_pre "  Layout:        multi-repo — Code/$CASE-docs/ and prompts/ are each a repo,"
expect_pre "  License:       MIT, copyright Env Holder"
expect_pre "  Working:       team — ADRs (architecture decision records) are accepted by the tech lead"
expect_pre "  Trunk branch:  develop"
expect_pre "  Remotes:       your existing repos, pushed to:"
expect_pre "                 docs:    $TMP_ROOT/$CASE-docs.git"
expect_pre "                 prompts: $TMP_ROOT/$CASE-prompts.git"
expect_pre "--registries=no is ignored"
expect_pre "note: --visibility records your intent only"

CASE=env-mono-github
W="$TMP_ROOT/$CASE"; copy_template "$W"
INIT_NONINTERACTIVE=1 INIT_DRY_RUN=1 INIT_MODE=new INIT_SLUG="$CASE" INIT_DESC="Checks" \
  INIT_LICENSE=proprietary INIT_LAYOUT=mono INIT_COLLAB=solo INIT_REMOTES=yes \
  INIT_REMOTE_PROVIDER=github INIT_OWNER=throughstone-test INIT_VISIBILITY=public run_init "$W"
expect_finished
expect_pre "  Layout:        mono-repo for now — one repo at this folder"
expect_pre "  License:       proprietary — no open-source license"
expect_pre "  Remotes:       new public GitHub repos, created and pushed to:"
expect_pre "                 throughstone-test/$CASE"
expect_pre "WARNING: public visibility with a proprietary license"

CASE=env-mono-url
W="$TMP_ROOT/$CASE"; copy_template "$W"
bare_remote "$TMP_ROOT/$CASE-remote.git"
INIT_NONINTERACTIVE=1 INIT_DRY_RUN=1 INIT_SLUG="$CASE" INIT_DESC="Checks" INIT_LICENSE=proprietary \
  INIT_LAYOUT=mono INIT_REMOTE_URL="$TMP_ROOT/$CASE-remote.git" run_init "$W"
expect_finished
expect_pre "  Remote:        your existing repo, pushed to:"
expect_pre "                 $TMP_ROOT/$CASE-remote.git"

# The provider from the environment decides what is asked for next: a URL, not a GitHub owner.
INIT_REMOTE_PROVIDER=manual check_refused env-provider \
  "missing required value (--non-interactive): Project repo remote URL" \
  --slug=env-provider "${PLAIN[@]}" --layout=mono --remotes=yes

# A flag wins over its variable.
CASE="flag-over-env"
W="$TMP_ROOT/$CASE"; copy_template "$W"
INIT_SLUG=from-env INIT_LAYOUT=mono run_init "$W" --non-interactive --dry-run --slug="$CASE" \
  --layout=multi "${PLAIN[@]}"
expect_finished
expect_pre "  Project:       $CASE — Checks"
expect_pre "  Layout:        multi-repo"

# -y and --yes are --non-interactive: a missing slug is refused rather than asked for. An
# INIT_NONINTERACTIVE that is not one of the yes words leaves the run asking, and the question
# finds the input at its end.
for flag in -y --yes; do
  CASE="noninteractive$flag"
  W="$TMP_ROOT/$CASE"; copy_template "$W"
  run_init "$W" "$flag" "${PLAIN[@]}"
  expect_refused "$W" "--slug is required in --non-interactive mode."
done
CASE=noninteractive-env-off
W="$TMP_ROOT/$CASE"; copy_template "$W"
INIT_NONINTERACTIVE=0 run_init "$W" --mode=new "${PLAIN[@]}"
expect_refused "$W" "missing required value (input ended): Project slug"

# Each spelling --mode takes, in any case.
for alias_mode in "greenfield new" "1 new" "Retcon existing" "adopt existing" "2 existing"; do
  read -r alias mode <<< "$alias_mode"
  check_dry_run "mode-$alias" --slug="mode-$(printf '%s' "$alias" | tr '[:upper:]' '[:lower:]')" \
    --mode="$alias" "${PLAIN[@]}"
  case "$mode" in
    new)      expect_pre "  Starting from: a new project" ;;
    existing) expect_pre "  Starting from: an existing codebase (retcon)" ;;
  esac
done

# type_answers CASE LINES... - write LINES to a file for INPUT, one answer a line.
type_answers() {
  INPUT="$TMP_ROOT/$1.in"
  shift
  printf '%s\n' "$@" > "$INPUT"
}

# Asked rather than flagged: no gh, so the remotes question offers URLs instead, and the URL typed
# is the one the project is pushed to. No at that question sets up none.
CASE=typed-no-gh-url
W="$TMP_ROOT/$CASE"; copy_template "$W"; bare_remote "$TMP_ROOT/$CASE-remote.git"
type_answers "$CASE" y y "$TMP_ROOT/$CASE-remote.git"
RUN_PATH="$(path_without_gh)" run_init "$W" --dry-run --mode=new --slug="$CASE" "${PLAIN[@]}" \
  --layout=mono --collab=solo
expect_finished
expect_pre "GitHub auto-creation needs the 'gh' CLI, which is not installed."
expect_pre "  Remote:        your existing repo, pushed to:"
expect_pre "                 $TMP_ROOT/$CASE-remote.git"

CASE=typed-no-gh-none
W="$TMP_ROOT/$CASE"; copy_template "$W"
type_answers "$CASE" y n
RUN_PATH="$(path_without_gh)" run_init "$W" --dry-run --mode=new --slug="$CASE" "${PLAIN[@]}" \
  --layout=mono --collab=solo
expect_finished
expect_pre "GitHub auto-creation needs the 'gh' CLI, which is not installed."
expect_pre "  Remotes:       none"

# With gh, option 2 at the remote menu asks for both URLs.
CASE=typed-menu-urls
W="$TMP_ROOT/$CASE"; copy_template "$W"
bare_remote "$TMP_ROOT/$CASE-docs.git"; bare_remote "$TMP_ROOT/$CASE-prompts.git"
type_answers "$CASE" y 2 "$TMP_ROOT/$CASE-docs.git" "$TMP_ROOT/$CASE-prompts.git"
run_init "$W" --dry-run --mode=new --slug="$CASE" "${PLAIN[@]}" --layout=multi --collab=solo
expect_finished
expect_pre "                 docs:    $TMP_ROOT/$CASE-docs.git"
expect_pre "                 prompts: $TMP_ROOT/$CASE-prompts.git"
[ ! -s "$GH_LOG" ] || { fail "gh was called for typed URLs"; cat "$GH_LOG" >&2; }

# A typed owner that is not a GitHub name is asked again; the answer after it is used. The blank
# line takes the visibility question's default, which comes first.
CASE=typed-owner-again
W="$TMP_ROOT/$CASE"; copy_template "$W"
type_answers "$CASE" y 1 "" "github.com/throughstone-test/repo" "throughstone-test"
run_init "$W" --dry-run --mode=new --slug="$CASE" "${PLAIN[@]}" --layout=mono --collab=solo
expect_finished
expect_pre "  -> 'github.com/throughstone-test/repo' is not a GitHub user or organization name"
expect_pre "                 throughstone-test/$CASE"

# A blank answer to a question with no default is asked again; input that ends there is refused.
CASE=typed-blank-again
W="$TMP_ROOT/$CASE"; copy_template "$W"
type_answers "$CASE" "" "Typed description"
run_init "$W" --dry-run --mode=new --slug="$CASE" --license=proprietary --layout=multi \
  --collab=solo --remotes=no
expect_finished
expect_pre "  -> One-line description is required."
expect_pre "  Project:       $CASE — Typed description"

CASE=typed-blank-ended
W="$TMP_ROOT/$CASE"; copy_template "$W"
type_answers "$CASE" ""
run_init "$W" --mode=new --slug="$CASE" --license=proprietary --layout=multi --collab=solo \
  --remotes=no
expect_refused "$W" "missing required value (input ended): One-line description"
INPUT=

# --- Files setup would write over, and the placeholders it fills ---------------------------------

# The files init.sh looks for before writing its own, read from init.sh so the cases cover each one.
eval "$(sed -n '/^SETUP_WRITES=(/,/^)/p' "$ROOT/init.sh")"
[ "${#SETUP_WRITES[@]}" -gt 0 ] || { echo "FAIL: could not read SETUP_WRITES from init.sh" >&2; exit 1; }

# Each one already here stops the run before the first question, named, and kept as it was.
for path in "${SETUP_WRITES[@]}" "Upcoming Prompts/acme-STEP-1-PLAN.md"; do
  CASE="already-here-$(printf '%s' "$path" | tr -c 'A-Za-z0-9' '-')"
  W="$TMP_ROOT/$CASE"; copy_template "$W"
  mkdir -p "$W/$(dirname "$path")"
  printf 'mine\n' > "$W/$path"
  run_init "$W" "${BASE[@]}" --slug=acme --desc="Checks" --license=proprietary --layout=multi \
    --remotes=no
  expect_refused "$W" "setup stopped: it would replace files that are already here."
  grep -Fxq -- "    $path" "$OUT" || fail "the stop did not name $path"
  [ "$(cat "$W/$path")" = mine ] || fail "$path was changed"
done

# One stop names every such file, so one rerun is enough, and --dry-run stops the same way.
# Deleting them is how the user lets setup write its own: the run then carries on.
CASE=already-here-delete-and-rerun
W="$TMP_ROOT/$CASE"; copy_template "$W"
printf 'mine\n' > "$W/LICENSING.md"
printf 'mine\n' > "$W/prompts/.gitignore"
run_init "$W" "${BASE[@]}" --dry-run --slug="$CASE" --desc="Checks" --license=proprietary \
  --layout=mono --remotes=no
expect_refused "$W" "let setup replace them: delete them and run ./init.sh again."
grep -Fxq "*  NOTICE  *" "$OUT" || fail "the stop did not open with its notice banner"
grep -Fxq "    LICENSING.md" "$OUT" || fail "the stop did not name LICENSING.md"
grep -Fxq "    prompts/.gitignore" "$OUT" || fail "the stop did not name prompts/.gitignore"
rm "$W/LICENSING.md" "$W/prompts/.gitignore"
run_init "$W" "${BASE[@]}" --slug="$CASE" --desc="Checks" --license=proprietary --layout=mono \
  --remotes=no
expect_finished
grep -Fxq "# Licensing" "$W/LICENSING.md" || fail "setup did not write its own LICENSING.md"

# list_files DIR - every file and link under DIR outside .git, as paths relative to DIR, sorted.
list_files() {
  ( cd "$1" && find . -path '*/.git' -prune -o \( -type f -o -type l \) -print ) \
    | sed 's|^\./||' | sort
}

# A fresh template carries on. Every file the run creates that the template does not ship is one
# the check looks for, one setup keeps when it is already there (overview.md, STEP-index.md), or
# one in .github/, which the fresh-template guard covers. A file of the user's outside the
# template's own folders keeps its placeholder text; every file of the template has its filled.
USER_FILE="Code/myapp/header.mustache"
USER_TEXT='Welcome to {{PROJECT}} ({{PROJECT_DESCRIPTION}}), built from {{TRUNK_BRANCH}}'
for layout_mode in "multi existing" "mono new"; do
  read -r layout mode <<< "$layout_mode"
  CASE="writes-listed-$layout"
  W="$TMP_ROOT/$CASE"; copy_template "$W"
  mkdir -p "$W/$(dirname "$USER_FILE")"
  printf '%s\n' "$USER_TEXT" > "$W/$USER_FILE"
  list_files "$W" | sed "s|^Code/{{PROJECT}}-docs/|Code/$CASE-docs/|" | sort > "$TMP_ROOT/$CASE.before"
  run_init "$W" "${BASE[@]}" --mode="$mode" --slug="$CASE" --desc="Checks" --license=mit \
    --holder="Check Holder" --layout="$layout" --remotes=no
  expect_finished
  LISTED=$'\n'
  for path in "${SETUP_WRITES[@]}"; do LISTED+="${path//"{{PROJECT}}"/$CASE}"$'\n'; done
  while IFS= read -r f; do
    case "$f" in
      .github/*|"Code/$CASE-docs/overview.md"|prompts/STEP-index.md) continue ;;
      "Upcoming Prompts/$CASE-STEP-1-PLAN.md") continue ;;
    esac
    case "$LISTED" in
      *$'\n'"$f"$'\n'*) ;;
      *) fail "setup wrote $f, which it does not look for before writing" ;;
    esac
  done < <(list_files "$W" | comm -13 "$TMP_ROOT/$CASE.before" -)
  [ "$(cat "$W/$USER_FILE")" = "$USER_TEXT" ] || fail "setup filled placeholders in $USER_FILE"
  LEFT="$(cd "$W" && find . -path '*/.git' -prune -o -type f -print0 \
    | xargs -0 grep -lE '\{\{(PROJECT|PROJECT_DESCRIPTION|TRUNK_BRANCH)\}\}' \
    | sed 's|^\./||' | grep -vxF -e init.sh -e "$USER_FILE" || true)"
  [ -z "$LEFT" ] || fail "placeholders left unfilled in: $LEFT"
done

if [ "$FAILED" != "0" ]; then
  exit 1
fi
echo "init.sh pre-boundary checks: PASS"
