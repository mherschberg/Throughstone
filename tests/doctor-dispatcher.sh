#!/usr/bin/env bash
#
# Regression coverage for the root doctor.sh wrapper and the docs-hub dispatcher it execs, and for
# what each prints when what it runs is missing.

set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/throughstone-doctor-test.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT

# assert_contains OUTPUT EXPECTED — a fixed-string substring test, so the rest of OUTPUT can
# change without failing it.
assert_contains() {
  local output="$1" expected="$2"
  if ! grep -Fq "$expected" <<<"$output"; then
    printf 'FAIL: expected output to contain: %s\n' "$expected" >&2
    printf '%s\n' "$output" >&2
    return 1
  fi
}

# Build a minimal generated-workspace shape with fake helper scripts, and stamp the root wrapper's
# docs-hub path the way init.sh does. The dispatcher test cares that doctor.sh finds and execs the
# right helper, forwarding any extra arguments and handing back its exit code; the helpers'
# behavior is covered by their own tests (tests/status-*.sh, tests/check-*.sh, tests/links.sh).
fixture="$TMP_ROOT/workspace"
mkdir -p "$fixture/Code/acme-docs/scripts"
cp -p "$ROOT/doctor.sh" "$fixture/doctor.sh"
perl -pi -e 's/\Q{{PROJECT}}\E/acme/g' "$fixture/doctor.sh"
cp -p "$ROOT/Code/{{PROJECT}}-docs/scripts/doctor.sh" \
  "$fixture/Code/acme-docs/scripts/doctor.sh"

cat > "$fixture/Code/acme-docs/scripts/status.sh" <<'STATUS'
#!/usr/bin/env bash
printf 'status helper: %s\n' "$*"
STATUS
chmod +x "$fixture/Code/acme-docs/scripts/status.sh"

cat > "$fixture/Code/acme-docs/scripts/check.sh" <<'CHECK'
#!/usr/bin/env bash
printf 'check helper: %s\n' "$*"
exit "${FAKE_CHECK_EXIT:-0}"
CHECK
chmod +x "$fixture/Code/acme-docs/scripts/check.sh"

cat > "$fixture/Code/acme-docs/scripts/links.sh" <<'LINKS'
#!/usr/bin/env bash
printf 'links helper: %s\n' "$*"
LINKS
chmod +x "$fixture/Code/acme-docs/scripts/links.sh"

# Help output is the user-facing command list. These checks look only for the usage line and for
# each helper command's name anywhere in it.
help_output="$("$ROOT/doctor.sh" --help)"
assert_contains "$help_output" "Usage: ./doctor.sh <command> [args]"
assert_contains "$help_output" "status"
assert_contains "$help_output" "check"
assert_contains "$help_output" "links"

# A bare call is help: the same text on stdout, and exit 0. Check it at the root wrapper and at
# the hub dispatcher itself, which the root wrapper setup-workspace.sh writes also execs.
for entry in doctor.sh Code/acme-docs/scripts/doctor.sh; do
  set +e
  bare_output="$("$fixture/$entry" 2>/dev/null)"
  bare_status=$?
  set -e
  [ "$bare_status" -eq 0 ] || {
    printf 'FAIL: expected bare %s to exit 0, got %s\n' "$entry" "$bare_status" >&2
    exit 1
  }
  [ "$bare_output" = "$help_output" ] || {
    printf 'FAIL: expected bare %s to print the help text on stdout, got:\n%s\n' "$entry" "$bare_output" >&2
    exit 1
  }
done

# The implemented commands should be thin pass-throughs to the docs-hub helpers.
output="$("$fixture/doctor.sh" status alpha beta)"
assert_contains "$output" "status helper: alpha beta"

output="$("$fixture/doctor.sh" check --verbose)"
assert_contains "$output" "check helper: --verbose"

output="$("$fixture/doctor.sh" links --sample)"
assert_contains "$output" "links helper: --sample"

# A helper's exit code is the caller's verdict — check.sh exits non-zero on a FAIL — so the
# dispatcher must hand it back unchanged.
set +e
FAKE_CHECK_EXIT=3 "$fixture/doctor.sh" check > /dev/null
check_status=$?
set -e
[ "$check_status" -eq 3 ] || {
  printf 'FAIL: expected doctor.sh check to return the helper exit code 3, got %s\n' "$check_status" >&2
  exit 1
}

# Multi-repo workspace roots are per-machine and not committed, so setup-workspace.sh must
# regenerate the root wrapper for later developers' machines.
setup_fixture="$TMP_ROOT/setup-workspace"
mkdir -p "$setup_fixture/Code"
cp -R "$ROOT/Code/{{PROJECT}}-docs" "$setup_fixture/Code/acme-docs"
"$setup_fixture/Code/acme-docs/scripts/setup-workspace.sh" > "$TMP_ROOT/setup-workspace.out"
[ -x "$setup_fixture/doctor.sh" ] || {
  printf 'FAIL: setup-workspace.sh did not create an executable root doctor.sh\n' >&2
  exit 1
}
setup_fixture_abs="$(cd "$setup_fixture" && pwd)"
output="$("$setup_fixture/doctor.sh" status)"
assert_contains "$output" "Throughstone status — $setup_fixture_abs"

# Unknown commands should fail before reaching a helper and use a stable CLI error code.
set +e
unknown_output="$("$fixture/doctor.sh" nope 2>&1)"
unknown_status=$?
set -e
[ "$unknown_status" -eq 2 ] || {
  printf 'FAIL: expected unknown command to exit 2, got %s\n' "$unknown_status" >&2
  exit 1
}
assert_contains "$unknown_output" "unknown command: nope"

# Help takes no arguments; a trailing one is the same usage error as an unknown command.
set +e
help_extra_output="$("$fixture/doctor.sh" help extra 2>&1)"
help_extra_status=$?
set -e
[ "$help_extra_status" -eq 2 ] || {
  printf 'FAIL: expected help with a trailing argument to exit 2, got %s\n' "$help_extra_status" >&2
  exit 1
}
assert_contains "$help_extra_output" "doctor.sh: unknown command: extra"

# -h is the short form of --help: the same text, exit 0.
set +e
short_help_output="$("$ROOT/doctor.sh" -h 2>&1)"
short_help_status=$?
set -e
[ "$short_help_status" -eq 0 ] && [ "$short_help_output" = "$help_output" ] || {
  printf 'FAIL: expected doctor.sh -h to print the --help text and exit 0, got %s:\n%s\n' \
    "$short_help_status" "$short_help_output" >&2
  exit 1
}

# expect_missing LABEL EXPECTED CMD... — CMD exits 1 and names what it could not run on stderr,
# and runs nothing in its place.
expect_missing() {
  local label="$1" expected="$2" err out status
  shift 2
  set +e
  err="$("$@" 2>&1 >/dev/null)"
  out="$("$@" 2>/dev/null)"
  status=$?
  set -e
  [ "$status" -eq 1 ] || {
    printf 'FAIL: expected %s to exit 1, got %s\n' "$label" "$status" >&2
    exit 1
  }
  assert_contains "$err" "$expected"
  [ -z "$out" ] || {
    printf 'FAIL: expected %s to print nothing on stdout, got:\n%s\n' "$label" "$out" >&2
    exit 1
  }
}

# Every command above reached its helper, so these are their controls: the same fixture with one
# helper gone, and one no longer executable. The dispatcher names the helper it could not run.
fixture_abs="$(cd "$fixture" && pwd)"
rm "$fixture/Code/acme-docs/scripts/links.sh"
expect_missing "doctor.sh links with links.sh gone" \
  "doctor.sh: helper is missing or not executable: $fixture_abs/Code/acme-docs/scripts/links.sh" \
  "$fixture/doctor.sh" links
chmod -x "$fixture/Code/acme-docs/scripts/status.sh"
expect_missing "doctor.sh status with status.sh not executable" \
  "doctor.sh: helper is missing or not executable: $fixture_abs/Code/acme-docs/scripts/status.sh" \
  "$fixture/doctor.sh" status

# One level up, the same for both root wrappers: the one init.sh stamps and the one
# setup-workspace.sh writes. Each names the dispatcher it could not run.
chmod -x "$fixture/Code/acme-docs/scripts/doctor.sh"
expect_missing "the root doctor.sh with the dispatcher not executable" \
  "doctor.sh: dispatcher is missing or not executable: $fixture_abs/Code/acme-docs/scripts/doctor.sh" \
  "$fixture/doctor.sh" help
rm "$setup_fixture/Code/acme-docs/scripts/doctor.sh"
expect_missing "the setup-workspace.sh wrapper with the dispatcher gone" \
  "doctor.sh: dispatcher is missing or not executable: $setup_fixture_abs/Code/acme-docs/scripts/doctor.sh" \
  "$setup_fixture/doctor.sh" status

echo "doctor.sh dispatcher: PASS"
