#!/usr/bin/env bash
#
# Structural checks on the GitLab CI/CD starter (Code/{{PROJECT}}-docs/templates/ci/gitlab/): the
# rules from coding-standards/gitlab-ci.md that it must keep, read from the files as text. No
# GitLab server runs here, so GitLab's own validation is `glab ci lint` or CI Lint, as
# templates/ci/README.md says. When Ruby is installed, each file must also parse as YAML; the
# method check's script is run by tests/method-check-workflow.sh.
#
# Checked:
#   - The root file runs pipelines for merge requests and for pushes to the default branch only,
#     makes jobs interruptible, and includes exactly the two job files the folder ships, at the
#     paths templates/ci/README.md names.
#   - No file uses `only:` or `except:`.
#   - Every image, the commented examples' included, is pinned by digest, and every job, the
#     examples' included, has a timeout.
#   - The test job fails until it is configured.

set -uo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CI_DIR="$ROOT/Code/{{PROJECT}}-docs/templates/ci"
GL="$CI_DIR/gitlab"
PIPELINE="$GL/gitlab-ci.yml"
METHOD_CHECK="$GL/method-check.yml"
TEST_JOB="$GL/test.yml"
README="$CI_DIR/README.md"

failures=0
bad() { printf 'FAIL: %s\n' "$1" >&2; failures=$((failures + 1)); }

for f in "$PIPELINE" "$METHOD_CHECK" "$TEST_JOB" "$README"; do
  [ -f "$f" ] || { printf 'FAIL: no such file: %s\n' "$f" >&2; exit 1; }
done

# has FILE LINE — FILE holds LINE exactly, as a whole line.
has() { grep -Fxq -- "$2" "$1" || bad "${1#"$ROOT"/}: no line '$2'"; }

has "$PIPELINE" 'workflow:'
has "$PIPELINE" '    - if: $CI_PIPELINE_SOURCE == "merge_request_event"'
has "$PIPELINE" '    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH'
has "$PIPELINE" 'default:'
has "$PIPELINE" '  interruptible: true'

# Every rule under workflow: is one of the two above: a third would run pipelines the README
# does not promise.
rules="$(awk '/^workflow:/ { w = 1; next } /^[^ #]/ { w = 0 } w && /- if:/' "$PIPELINE" | wc -l | tr -d ' ')"
[ "$rules" = 2 ] || bad "gitlab-ci.yml: expected 2 workflow rules, found $rules"

# The includes name the job files the folder ships, at the paths the README tells people to copy
# them to.
includes="$(sed -n 's/^  - local: //p' "$PIPELINE" | sort | tr '\n' ' ')"
[ "$includes" = ".gitlab/ci/method-check.yml .gitlab/ci/test.yml " ] \
  || bad "gitlab-ci.yml: includes are '$includes', expected .gitlab/ci/method-check.yml and .gitlab/ci/test.yml"
for pair in 'gitlab-ci.yml:.gitlab-ci.yml' 'method-check.yml:.gitlab/ci/method-check.yml' 'test.yml:.gitlab/ci/test.yml'; do
  grep -Fq "\`gitlab/${pair%%:*}\` → \`${pair#*:}\`" "$README" \
    || bad "templates/ci/README.md does not say to copy gitlab/${pair%%:*} to ${pair#*:}"
done

for f in "$PIPELINE" "$METHOD_CHECK" "$TEST_JOB"; do
  name="${f#"$GL"/}"
  if grep -Eq '^[[:space:]]*(only|except):' "$f"; then
    bad "$name: uses only:/except: (use rules:)"
  fi
  # Commented examples count: they are what people uncomment.
  unpinned="$(grep -E '^[[:space:]#]*image:' "$f" | grep -Ev '@sha256:[0-9a-f]{64}([[:space:]]|$)')"
  [ -z "$unpinned" ] || bad "$name: image not pinned by digest: $unpinned"
  images="$(grep -Ec '^[[:space:]#]*image:' "$f")"
  timeouts="$(grep -Ec '^[[:space:]#]*timeout:' "$f")"
  [ "$images" = "$timeouts" ] || bad "$name: $images job(s) with an image but $timeouts timeout(s)"
done
[ "$(grep -Ec '^[[:space:]]*image:' "$METHOD_CHECK")" = 1 ] || bad "method-check.yml: expected one job with an image"

# The unconfigured test job ends in exit 1.
last="$(awk '/^test:/ { t = 1; next } /^[^ ]/ { t = 0 } t && /^    - / { l = $0 } END { print l }' "$TEST_JOB")"
[ "$last" = '    - exit 1' ] || bad "test.yml: the test job's last script line is '$last', expected '- exit 1'"

if command -v ruby >/dev/null 2>&1; then
  for f in "$PIPELINE" "$METHOD_CHECK" "$TEST_JOB"; do
    ruby -ryaml -e 'YAML.safe_load(File.read(ARGV[0]))' "$f" >/dev/null 2>&1 \
      || bad "${f#"$GL"/}: does not parse as YAML"
  done
else
  echo "note: no ruby, so the YAML parse check was skipped"
fi

if [ "$failures" -ne 0 ]; then
  printf 'gitlab-ci starter: %d FAILURE(S)\n' "$failures" >&2
  exit 1
fi
echo "gitlab-ci starter: PASS"
