#!/usr/bin/env bash
#
# Structural checks on the GitHub Actions workflows: the two the template ships to projects
# (Code/{{PROJECT}}-docs/.github/workflows/method-check.yml and templates/ci/code-repo-ci.yml) and
# the suite's own .github/workflows/tests.yml. They hold the rules from
# coding-standards/github-actions.md, read from the files as text. No GitHub runner runs here; the
# method check's run step is run by tests/method-check-workflow.sh. When Ruby is installed, each
# file must also parse as YAML.
#
# Checked, in each of the three files:
#   - Every action, the commented examples' included, is pinned to a 40-hex commit SHA with its
#     version in a comment.
#   - Every job has timeout-minutes.
#   - The only permissions block is the top-level `contents: read`.
#   - Every actions/checkout step sets persist-credentials: false.
#   - The triggers are exactly the ones its header promises: pull requests, and pushes to the
#     trunk branch (the templates) or to main and the dev lines (tests.yml).
# And:
#   - code-repo-ci.yml's last step is "Configure me", which ends in exit 1.
#   - tests.yml has a job named "Scaffold test suite", and no other workflow does: the branch
#     rulesets require a check of that name, and a renamed job leaves them waiting for a check
#     that never reports.

set -uo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HUB="$ROOT/Code/{{PROJECT}}-docs"
METHOD_CHECK="$HUB/.github/workflows/method-check.yml"
CODE_REPO_CI="$HUB/templates/ci/code-repo-ci.yml"
SUITE="$ROOT/.github/workflows/tests.yml"
SUITE_JOB_NAME="Scaffold test suite"

failures=0
bad() { printf 'FAIL: %s\n' "$1" >&2; failures=$((failures + 1)); }

for f in "$METHOD_CHECK" "$CODE_REPO_CI" "$SUITE"; do
  [ -f "$f" ] || { printf 'FAIL: no such file: %s\n' "$f" >&2; exit 1; }
done

# block FILE KEY — print the top-level KEY: line and the lines under it, up to the next top-level
# key, leaving out comments and blank lines.
block() {
  awk -v key="$2:" '
    $0 == key { b = 1; print; next }
    /^[^ #]/ { b = 0 }
    b && !/^[[:space:]]*(#|$)/
  ' "$1"
}

TEMPLATE_ON="on:
  push:
    branches:
      - '{{TRUNK_BRANCH}}'
  pull_request:"
SUITE_ON="on:
  push:
    branches:
      - main
      - 'dev-*'
  pull_request:
  workflow_dispatch:"

for f in "$METHOD_CHECK" "$CODE_REPO_CI" "$SUITE"; do
  name="${f#"$ROOT"/}"

  # Commented examples count: they are what people uncomment.
  uses="$(grep -E '^[[:space:]]*(#[[:space:]]*)?(-[[:space:]]+)?uses:' "$f")"
  [ -n "$uses" ] || bad "$name: found no uses: lines"
  unpinned="$(printf '%s\n' "$uses" | grep -Ev 'uses: [^@[:space:]]+@[0-9a-f]{40} # v[0-9][^[:space:]]*$')"
  [ -z "$unpinned" ] || bad "$name: action not pinned to a commit SHA with its version: $unpinned"

  jobs="$(awk '/^jobs:/ { j = 1; next } /^[^ #]/ { j = 0 } j && /^  [^ #-][^:]*:[[:space:]]*$/' "$f" | wc -l | tr -d ' ')"
  timeouts="$(grep -Ec '^    timeout-minutes: [0-9]+([[:space:]]|$)' "$f")"
  [ "$jobs" -gt 0 ] || bad "$name: found no jobs"
  [ "$jobs" = "$timeouts" ] || bad "$name: $jobs job(s) but $timeouts timeout-minutes"

  perms="$(block "$f" permissions)"
  [ "$perms" = "permissions:
  contents: read" ] || bad "$name: top-level permissions are '$perms', expected contents: read alone"
  others="$(grep -Ev '^[[:space:]]*#' "$f" | grep -Ec '^[[:space:]]+permissions:')"
  [ "$others" = 0 ] || bad "$name: $others permissions block(s) besides the top-level one"

  # A step starts at a `      - ` line; a checkout step must set persist-credentials: false
  # before the next one starts.
  checkouts="$(grep -Ec '^[^#]*uses: actions/checkout@' "$f")"
  [ "$checkouts" -gt 0 ] || bad "$name: no actions/checkout step"
  leaky="$(awk '
    function end_step() { if (co && !pc) n++; co = 0; pc = 0 }
    /^[[:space:]]*#/ { next }
    /^      - / { end_step() }
    /uses: actions\/checkout@/ { co = 1 }
    /^[[:space:]]+persist-credentials: false[[:space:]]*$/ { pc = 1 }
    END { end_step(); print n + 0 }
  ' "$f")"
  [ "$leaky" = 0 ] || bad "$name: $leaky checkout step(s) without persist-credentials: false"

  want="$TEMPLATE_ON"
  [ "$f" != "$SUITE" ] || want="$SUITE_ON"
  got="$(block "$f" on)"
  [ "$got" = "$want" ] || bad "$name: triggers are
$got
expected
$want"
done

# The unconfigured test job's last step is "Configure me", and it ends in exit 1.
last_step="$(grep -E '^      - ' "$CODE_REPO_CI" | tail -1)"
[ "$last_step" = '      - name: Configure me' ] \
  || bad "code-repo-ci.yml: the last step is '$last_step', expected '- name: Configure me'"
last_line="$(grep -Ev '^[[:space:]]*$' "$CODE_REPO_CI" | tail -1)"
[ "$last_line" = '          exit 1' ] \
  || bad "code-repo-ci.yml: the last line is '$last_line', expected 'exit 1'"

# The required check: a job-level name, four spaces in, once, in tests.yml and no other workflow.
job_line="    name: $SUITE_JOB_NAME"
[ "$(grep -Fxc -- "$job_line" "$SUITE")" = 1 ] \
  || bad ".github/workflows/tests.yml: expected one job named '$SUITE_JOB_NAME'"
for f in "$ROOT"/.github/workflows/*.yml "$ROOT"/.github/workflows/*.yaml; do
  [ -f "$f" ] && [ "$f" != "$SUITE" ] || continue
  if grep -Eq "^[[:space:]]+name: ['\"]?${SUITE_JOB_NAME}['\"]?[[:space:]]*\$" "$f"; then
    bad "${f#"$ROOT"/}: also names a job '$SUITE_JOB_NAME'"
  fi
done

if command -v ruby >/dev/null 2>&1; then
  for f in "$METHOD_CHECK" "$CODE_REPO_CI" "$SUITE"; do
    ruby -ryaml -e 'YAML.safe_load(File.read(ARGV[0]))' "$f" >/dev/null 2>&1 \
      || bad "${f#"$ROOT"/}: does not parse as YAML"
  done
else
  echo "note: no ruby, so the YAML parse check was skipped"
fi

if [ "$failures" -ne 0 ]; then
  printf 'github-ci starter: %d FAILURE(S)\n' "$failures" >&2
  exit 1
fi
echo "github-ci starter: PASS"
