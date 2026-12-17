#!/usr/bin/env bash
#
# Regression coverage for the brand/site -> docs GitHub Pages publish contract.

set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/throughstone-site-publish-test.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT

"$ROOT/brand/publish-site.sh" --check

grep -Fxq 'throughstone.org' "$ROOT/docs/CNAME" || {
  printf 'FAIL: docs/CNAME must contain throughstone.org\n' >&2
  exit 1
}

[ -f "$ROOT/docs/.nojekyll" ] || {
  printf 'FAIL: docs/.nojekyll is missing\n' >&2
  exit 1
}

# --check never publishes. Run a real publish with a copy of the script, in a throwaway brand/ and
# docs/ laid out where the script looks for them from its own path. docs/ starts with both Pages
# files, which the script refuses to run without, and with what an earlier publish leaves behind:
# a page brand/site/ no longer has, and a stale file inside a folder it still has.
site="$TMP_ROOT/brand/site"
pages="$TMP_ROOT/docs"
mkdir -p "$site/sub" "$pages/sub"
cp -p "$ROOT/brand/publish-site.sh" "$TMP_ROOT/brand/publish-site.sh"
printf '<p>index</p>\n' > "$site/index.html"
printf 'p { color: black; }\n' > "$site/sub/a.css"
printf 'throughstone.org\n' > "$pages/CNAME"
: > "$pages/.nojekyll"
printf '<p>stale</p>\n' > "$pages/OLD.html"
printf 'p { color: red; }\n' > "$pages/sub/OLD.css"

set +e
publish_out="$("$TMP_ROOT/brand/publish-site.sh" 2>&1)"
publish_status=$?
set -e

[ "$publish_status" -eq 0 ] || {
  printf 'FAIL: publishing the fixture site exited %s\n%s\n' "$publish_status" "$publish_out" >&2
  exit 1
}
grep -Fxq 'site publish check: PASS' <<<"$publish_out" || {
  printf 'FAIL: publishing did not verify what it wrote\n%s\n' "$publish_out" >&2
  exit 1
}
for rel in index.html sub/a.css; do
  cmp -s "$site/$rel" "$pages/$rel" || {
    printf 'FAIL: publishing did not copy brand/site/%s to docs/%s\n' "$rel" "$rel" >&2
    exit 1
  }
done
for rel in OLD.html sub/OLD.css; do
  [ ! -e "$pages/$rel" ] || {
    printf 'FAIL: publishing left docs/%s, which brand/site/ does not have\n' "$rel" >&2
    exit 1
  }
done
grep -Fxq 'throughstone.org' "$pages/CNAME" || {
  printf 'FAIL: publishing did not keep docs/CNAME\n' >&2
  exit 1
}
[ -f "$pages/.nojekyll" ] || {
  printf 'FAIL: publishing did not keep docs/.nojekyll\n' >&2
  exit 1
}

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  [ -z "${2:-}" ] || printf '%s\n' "$2" >&2
  exit 1
}

# Runs a fixture's copy of the script. Sets site_out (stdout), site_err (stderr) and site_status.
run_site() {
  local root="$1"
  shift
  set +e
  site_out="$("$root/brand/publish-site.sh" "$@" 2>"$TMP_ROOT/stderr")"
  site_status=$?
  set -e
  site_err="$(cat "$TMP_ROOT/stderr")"
}

# A throwaway brand/site and a docs/ that is already current with it. Each case below breaks one
# thing in its own copy, and first runs --check on it unbroken as the control.
current_site() {
  local root="$1"
  mkdir -p "$root/brand/site/sub" "$root/docs"
  cp -p "$ROOT/brand/publish-site.sh" "$root/brand/publish-site.sh"
  printf '<p>index</p>\n' > "$root/brand/site/index.html"
  printf 'p { color: black; }\n' > "$root/brand/site/sub/a.css"
  cp -R "$root/brand/site/." "$root/docs/"
  printf 'throughstone.org\n' > "$root/docs/CNAME"
  : > "$root/docs/.nojekyll"
  run_site "$root" --check
  [ "$site_status" -eq 0 ] && [ "$site_out" = 'site publish check: PASS' ] ||
    fail "control: --check did not pass on a current docs/ (exit $site_status)" "$site_out$site_err"
}

# --check must fail, say so on stderr, and not claim a PASS.
expect_check_fails() {
  local label="$1" message="$2"
  [ "$site_status" -eq 1 ] || fail "$label: --check exited $site_status, not 1" "$site_out$site_err"
  grep -Fq -- "$message" <<<"$site_err" || fail "$label: stderr lacks '$message'" "$site_err"
  ! grep -Fq 'PASS' <<<"$site_out$site_err" || fail "$label: --check still printed PASS" "$site_out"
}

case_root="$TMP_ROOT/check-extra"
current_site "$case_root"
printf '<p>stale</p>\n' > "$case_root/docs/OLD.html"
run_site "$case_root" --check
expect_check_fails 'a page docs/ has and brand/site/ does not' \
  'ERROR: docs/ file list differs from brand/site/. Run brand/publish-site.sh.'
[ -f "$case_root/docs/OLD.html" ] || fail '--check deleted docs/OLD.html; it must not write'

case_root="$TMP_ROOT/check-missing"
current_site "$case_root"
rm "$case_root/docs/sub/a.css"
run_site "$case_root" --check
expect_check_fails 'a page brand/site/ has and docs/ does not' \
  'ERROR: docs/ file list differs from brand/site/. Run brand/publish-site.sh.'
[ ! -e "$case_root/docs/sub/a.css" ] || fail '--check copied docs/sub/a.css; it must not write'

case_root="$TMP_ROOT/check-content"
current_site "$case_root"
printf 'p { color: red; }\n' > "$case_root/docs/sub/a.css"
run_site "$case_root" --check
expect_check_fails 'a page whose content differs' \
  'ERROR: docs/sub/a.css differs from brand/site/sub/a.css. Run brand/publish-site.sh.'
! grep -Fq 'file list differs' <<<"$site_err" ||
  fail 'a content difference was reported as a file-list difference' "$site_err"
grep -Fxq 'p { color: red; }' "$case_root/docs/sub/a.css" || fail '--check rewrote docs/sub/a.css'

# The Pages files: each check and publish refuses without them, or with a CNAME in brand/site/ that
# would be copied over docs/CNAME, and a publish refuses before it deletes or copies anything.
pages_case() {
  local label="$1" message="$2" mode
  for mode in --check publish; do
    case_root="$TMP_ROOT/pages-$label-${mode#--}"
    current_site "$case_root"
    printf '<p>stale</p>\n' > "$case_root/docs/OLD.html"
    printf '<p>new</p>\n' > "$case_root/brand/site/new.html"
    case "$label" in
      no-cname) rm "$case_root/docs/CNAME" ;;
      wrong-cname) printf 'example.org\n' > "$case_root/docs/CNAME" ;;
      no-nojekyll) rm "$case_root/docs/.nojekyll" ;;
      source-cname) printf 'example.org\n' > "$case_root/brand/site/CNAME" ;;
    esac
    if [ "$mode" = publish ]; then
      run_site "$case_root"
    else
      run_site "$case_root" --check
    fi
    [ "$site_status" -eq 1 ] || fail "$label $mode: exited $site_status, not 1" "$site_out$site_err"
    grep -Fq -- "$message" <<<"$site_err" || fail "$label $mode: stderr lacks '$message'" "$site_err"
    [ -f "$case_root/docs/OLD.html" ] || fail "$label $mode: deleted docs/OLD.html before refusing"
    [ ! -e "$case_root/docs/new.html" ] || fail "$label $mode: copied brand/site/new.html before refusing"
  done
}
pages_case no-cname 'docs/CNAME is missing; Throughstone.org relies on this GitHub Pages CNAME file.'
pages_case wrong-cname 'docs/CNAME must contain throughstone.org for the custom domain.'
pages_case no-nojekyll 'docs/.nojekyll is missing; GitHub Pages should bypass Jekyll for this static site.'
pages_case source-cname 'brand/site/CNAME exists; publishing would copy it over docs/CNAME.'
grep -Fxq 'throughstone.org' "$case_root/docs/CNAME" ||
  fail 'a brand/site/CNAME replaced docs/CNAME before the refusal'

# Arguments: help goes to stdout and succeeds; anything else prints usage to stderr, exits 2 and
# leaves docs/ alone.
case_root="$TMP_ROOT/args"
current_site "$case_root"
printf '<p>stale</p>\n' > "$case_root/docs/OLD.html"
for arg in -h --help; do
  run_site "$case_root" "$arg"
  [ "$site_status" -eq 0 ] || fail "$arg exited $site_status, not 0" "$site_out$site_err"
  grep -Fxq 'Usage: brand/publish-site.sh [--check]' <<<"$site_out" ||
    fail "$arg did not print usage on stdout" "$site_out"
  [ -z "$site_err" ] || fail "$arg wrote to stderr" "$site_err"
done
run_site "$case_root" --publish
[ "$site_status" -eq 2 ] || fail "an unknown option exited $site_status, not 2" "$site_out$site_err"
grep -Fxq 'Usage: brand/publish-site.sh [--check]' <<<"$site_err" ||
  fail 'an unknown option did not print usage on stderr' "$site_err"
[ -z "$site_out" ] || fail 'an unknown option wrote to stdout' "$site_out"
[ -f "$case_root/docs/OLD.html" ] || fail 'an unknown option published anyway'

echo "site-publish.sh: PASS"
