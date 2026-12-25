#!/usr/bin/env bash
#
# Regression coverage for the method check every generated project ships, on both platforms: the
# GitHub Actions workflow (.github/workflows/method-check.yml) and the GitLab CI/CD job
# (templates/ci/gitlab/method-check.yml, placed as .gitlab/ci/method-check.yml as
# templates/ci/README.md says). The commands in its doctor step must fail when the doctor fails,
# and succeed when it passes. Only those commands are run; the step's other keys are not read.
#
# The GitHub step is run the way GitHub Actions runs a `shell: bash` step — `bash --noprofile
# --norc -eo pipefail`. The GitLab script runs under `sh -e`, the stricter of the shells a runner
# may use. Each runs with CI set, from the root of a fresh clone of the repository it sits in.
# The step runs the doctor from one of two places, and this test covers both. In a docs hub that
# is its own repository, as in multi-repo CI, the step runs scripts/check.sh at the root. Under a
# mono project's workspace root it runs Code/<project>-docs/scripts/check.sh, even when the root
# has a scripts/check.sh of its own. With no check.sh in either place, the step fails with its own
# message and runs nothing else.
#
# Nothing here parses YAML, so the step is lifted out of the workflow as text. A wrong lift cannot
# pass: an empty one is reported, and every run with a doctor must print the doctor's own RESULT
# line, so a step that never reaches the doctor fails its case.

set -uo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/throughstone-method-check-test.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT

SLUG="gate"
WORKFLOW=".github/workflows/method-check.yml"
GITLAB_TEMPLATE="templates/ci/gitlab/method-check.yml"
GITLAB_JOB=".gitlab/ci/method-check.yml"
failures=0
bad() { printf 'FAIL: %s\n' "$1" >&2; failures=$((failures + 1)); }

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

# bootstrap LAYOUT — generate a project in that layout and echo its workspace root.
bootstrap() {
  local work="$TMP_ROOT/$1"
  copy_template "$work"
  (
    cd "$work"
    ./init.sh \
      --non-interactive \
      --slug="$SLUG" \
      --desc="Method-check workflow test" \
      --license=mit \
      --holder="Throughstone Test" \
      --layout="$1" \
      --collab=solo \
      --remotes=no
  ) >"$TMP_ROOT/$1.init.out" 2>&1 || {
    bad "$1: init.sh failed"
    sed -n '1,40p' "$TMP_ROOT/$1.init.out" >&2
    return 1
  }
  printf '%s\n' "$work"
}

# gitlab_doctor_step FILE — print the `- |` block under the method-check job's `script:`, without
# its YAML indentation. The block ends at the first line indented no deeper than the `- |`.
gitlab_doctor_step() {
  awk '
    /^method-check:/ { job = 1; next }
    job && !body && /^[[:space:]]*- \|[[:space:]]*$/ { match($0, /^ */); key = RLENGTH; body = 1; next }
    body {
      blank = ($0 ~ /^[[:space:]]*$/)
      match($0, /^ */)
      if (!blank && RLENGTH <= key) exit
      if (!blank && !ind) ind = RLENGTH
      print substr($0, ind + 1)
    }
  ' "$1"
}

# doctor_step FILE — print the `run: |` block of the step whose name starts "Run method doctor",
# without its YAML indentation. The block ends at the first line indented no deeper than `run:`.
doctor_step() {
  awk '
    /^[[:space:]]*- name: Run method doctor/ { step = 1; next }
    step && !body && /^[[:space:]]*run:[[:space:]]*\|[[:space:]]*$/ { match($0, /^ */); key = RLENGTH; body = 1; next }
    body {
      blank = ($0 ~ /^[[:space:]]*$/)
      match($0, /^ */)
      if (!blank && RLENGTH <= key) exit
      if (!blank && !ind) ind = RLENGTH
      print substr($0, ind + 1)
    }
  ' "$1"
}

# drift HUB — give the docs hub an architecture document with none of its required fields: one
# hard failure, which the doctor reports in either layout.
drift() {
  mkdir -p "$1/architecture"
  printf '# Drift\n' > "$1/architecture/01-drift.md"
}

# own_check HUB — break the docs hub, and give the workspace root two folders above it a
# scripts/check.sh of the project's own that always passes. The step must still reach the doctor.
own_check() {
  drift "$1"
  mkdir -p "$1/../../scripts"
  printf '#!/usr/bin/env bash\necho "project check: ok"\n' > "$1/../../scripts/check.sh"
}

# no_doctor HUB — take the docs hub's scripts/check.sh away. The repository has no other.
no_doctor() {
  rm "$1/scripts/check.sh"
}

# gate LABEL REPO HUB [BREAK] — clone REPO in place of the job's checkout step, run BREAK on the
# docs hub inside the clone (HUB is its path there), then run the doctor step from the clone's
# root. PLATFORM picks the step: github, or gitlab, which first places the hub's GitLab job at the
# clone's root. The clone sits two levels down because the doctor takes the workspace root to be two
# folders above the docs hub, and that must stay inside this test's directory. GATE_STATUS is the
# step's exit status and GATE_OUT what it printed.
gate() {
  local label="$1" repo="$2" hub="$3" break_with="${4:-}" clone step
  clone="$TMP_ROOT/$label/ci/$(basename "$repo")"
  step="$TMP_ROOT/$label.step.sh"
  git clone -q "$repo" "$clone" || { bad "$label: could not clone $repo"; return 1; }
  [ -z "$break_with" ] || "$break_with" "$clone/$hub"
  if [ "$PLATFORM" = gitlab ]; then
    mkdir -p "$clone/.gitlab/ci"
    cp "$clone/$hub/$GITLAB_TEMPLATE" "$clone/$GITLAB_JOB" || { bad "$label: no $GITLAB_TEMPLATE"; return 1; }
    gitlab_doctor_step "$clone/$GITLAB_JOB" > "$step"
    [ -s "$step" ] || { bad "$label: found no script block under method-check: in $GITLAB_JOB"; return 1; }
    GATE_OUT="$(cd "$clone" && CI=true sh -e "$step" 2>&1)"
  else
    doctor_step "$clone/$WORKFLOW" > "$step"
    [ -s "$step" ] || { bad "$label: found no run step under \"Run method doctor\" in $WORKFLOW"; return 1; }
    GATE_OUT="$(cd "$clone" && CI=true bash --noprofile --norc -eo pipefail "$step" 2>&1)"
  fi
  GATE_STATUS=$?
}

# outcome LABEL WANT — WANT is pass or fail. The step's exit status must agree, and the doctor
# must have printed the matching RESULT line.
outcome() {
  local label="$1" want="$2" result=OK
  if [ "$want" = pass ]; then
    [ "$GATE_STATUS" -eq 0 ] || bad "$label — expected the step to succeed, got exit $GATE_STATUS"
  else
    result=FAIL
    [ "$GATE_STATUS" -ne 0 ] || bad "$label — expected the step to fail, got exit 0"
  fi
  case "$GATE_OUT" in
    *"RESULT: $result"*) ;;
    *) bad "$label — expected the doctor to run to RESULT: $result"; printf '%s\n' "$GATE_OUT" | tail -5 >&2 ;;
  esac
}

# no_doctor_outcome LABEL — the step must fail, and print its own message and nothing else: a
# step that went on to run a check.sh that is not there would print the shell's error too.
no_doctor_outcome() {
  local label="$1"
  [ "$GATE_STATUS" -ne 0 ] || bad "$label — expected the step to fail, got exit 0"
  [ "$GATE_OUT" = "No Throughstone check.sh found." ] \
    || { bad "$label — expected only 'No Throughstone check.sh found.', got:"; printf '%s\n' "$GATE_OUT" | tail -5 >&2; }
}

multi="$(bootstrap multi)" || exit 1
mono="$(bootstrap mono)"   || exit 1

for PLATFORM in github gitlab; do
  # A docs hub that is its own repository: CI checks out the hub, and the step finds
  # scripts/check.sh at its root.
  gate "$PLATFORM-hub-healthy" "$multi/Code/$SLUG-docs" . \
    && outcome "$PLATFORM: hub repository, healthy project" pass
  gate "$PLATFORM-hub-failing" "$multi/Code/$SLUG-docs" . drift \
    && outcome "$PLATFORM: hub repository, doctor failing" fail

  # A mono project: CI checks out the workspace root, and the step finds the docs hub under Code/,
  # even when the root has a scripts/check.sh of its own.
  gate "$PLATFORM-mono-healthy" "$mono" "Code/$SLUG-docs" \
    && outcome "$PLATFORM: mono workspace root, healthy project" pass
  gate "$PLATFORM-mono-failing" "$mono" "Code/$SLUG-docs" drift \
    && outcome "$PLATFORM: mono workspace root, doctor failing" fail
  gate "$PLATFORM-mono-own-check" "$mono" "Code/$SLUG-docs" own_check \
    && outcome "$PLATFORM: mono workspace root, own scripts/check.sh, doctor failing" fail

  # No check.sh in either place the step looks.
  gate "$PLATFORM-hub-no-doctor" "$multi/Code/$SLUG-docs" . no_doctor \
    && no_doctor_outcome "$PLATFORM: hub repository, no check.sh"
  gate "$PLATFORM-mono-no-doctor" "$mono" "Code/$SLUG-docs" no_doctor \
    && no_doctor_outcome "$PLATFORM: mono workspace root, no check.sh"
done

if [ "$failures" -ne 0 ]; then
  printf 'method-check workflow: %d FAILURE(S)\n' "$failures" >&2
  exit 1
fi
echo "method-check workflow: PASS"
