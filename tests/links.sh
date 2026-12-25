#!/usr/bin/env bash
#
# Regression coverage for the durable-docs stale-link checker, and for the links in the docs a new
# project starts with.

set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/throughstone-links-test.XXXXXX")"
# The last checks below make folders that cannot be listed, and rm -rf cannot empty those.
trap 'chmod -R u+rwx "$TMP_ROOT" 2>/dev/null; rm -rf "$TMP_ROOT"' EXIT

assert_contains() {
  local output="$1" expected="$2"
  if ! grep -Fq "$expected" <<<"$output"; then
    printf 'FAIL: expected output to contain: %s\n' "$expected" >&2
    printf '%s\n' "$output" >&2
    return 1
  fi
}

# assert_line OUTPUT LINE — LINE is one whole line of OUTPUT. A finding whose target text runs on,
# such as a title kept in the destination, still contains the shorter one.
assert_line() {
  local output="$1" expected="$2"
  if ! grep -Fxq -- "$expected" <<<"$output"; then
    printf 'FAIL: expected output to have the line: %s\n' "$expected" >&2
    printf '%s\n' "$output" >&2
    return 1
  fi
}

fixture="$TMP_ROOT/workspace"
mkdir -p "$fixture/Code/acme-docs/scripts" \
  "$fixture/Code/acme-docs/runbooks" \
  "$fixture/Code/acme-docs/templates" \
  "$fixture/Code/acme-docs/inputs/archive" \
  "$fixture/Code/acme-docs/adr" \
  "$fixture/prompts" \
  "$fixture/Upcoming Prompts"

cp -p "$ROOT/Code/{{PROJECT}}-docs/scripts/links.sh" "$fixture/Code/acme-docs/scripts/links.sh"

cat > "$fixture/README.md" <<'README'
# Root Readme

See [docs](Code/acme-docs/README.md), [local heading](#root-readme), and
[defined reference][docs-ref], and [repo-hosted discussions](../../discussions).

[docs-ref]: Code/acme-docs/README.md
README

# A link can climb out of the workspace and come back in under another name, here through a
# symlink beside it. It lands inside the workspace, so it is checked like any other link.
ln -s workspace "$TMP_ROOT/workspace-alias"
printf '\n[back in](../workspace-alias/Code/acme-docs/README.md)\n' >> "$fixture/README.md"

cat > "$fixture/ARTIFACT-TRAIL.md" <<'ARTIFACTS'
# Artifact Trail

See [docs](Code/acme-docs/README.md).
ARTIFACTS

# links.sh is scoped to four root files by name, and two of them are the pointers the whole method
# depends on.
cat > "$fixture/AGENTS.md" <<'AGENTSMD'
# Agents

Context lives in [the docs hub](Code/acme-docs/README.md).
AGENTSMD

cat > "$fixture/CLAUDE.md" <<'CLAUDEMD'
# Claude

Context lives in [the docs hub](Code/acme-docs/README.md).
CLAUDEMD

# Everything a link parser must NOT read: a fenced block, an HTML comment, and an inline code
# span. Each names a file that does not exist, so if the suppression engine stops suppressing,
# the clean run below reports findings instead of RESULT: OK.
cat > "$fixture/Code/acme-docs/suppressed.md" <<'SUPPRESSED'
# Suppressed

```markdown
[in a fenced block](never-written.md)
```

<!--
[in an HTML comment](never-written.md)
-->

A link written as `[inline code](never-written.md)` is an example, not a link.
SUPPRESSED

# A heading with a symbol between spaces gets one hyphen for each space, as on GitHub, so the link
# to "Risks & mitigations" below must pass. A heading that holds a Markdown link gets its anchor
# from the link's text, so the link to "3.2 The rule" below must pass too.
cat > "$fixture/Code/acme-docs/README.md" <<'DOCS'
# Docs Hub

See [the runbook](runbooks/check-in.md#check-in),
[its risks](runbooks/check-in.md#risks--mitigations), [its rule](runbooks/check-in.md#32-the-rule-adr-0006-decision-1)
and [the root readme](../../README.md).
External links such as [example](https://example.com) are skipped.
DOCS

cat > "$fixture/Code/acme-docs/runbooks/check-in.md" <<'RUNBOOK'
# Check In

## Risks & mitigations

### 3.2 The rule ([ADR-0006](../adr/ADR-0006-forgetful-programs-start-small.md), decision 1)
RUNBOOK

cat > "$fixture/Code/acme-docs/adr/ADR-0006-forgetful-programs-start-small.md" <<'ADR'
# ADR-0006: Forgetful programs start small
ADR

# Link syntax the parser has to read as Markdown does. Every link here resolves, so the clean run
# below fails if any of them is misread; parser-broken.md, further down, gives each its broken
# twin, which must be reported. A repeated heading gets -1, -2 ... after its slug, as on GitHub. A
# line starting with # inside a fence is not a heading, and a ~~~ fence hides a link as a ```
# one does. A destination may sit in angle brackets or be percent-encoded, which lets it hold a
# space, and may hold balanced parentheses; a title after it is not part of it. A collapsed
# reference takes its label from its text, in any letter case. An escaped bracket opens no link.
# A footnote definition looks like a reference definition, but its text is prose, not a
# destination; a link inside it is still a link.
printf '# Two Words\n' > "$fixture/Code/acme-docs/runbooks/two words.md"
printf '# File One\n' > "$fixture/Code/acme-docs/runbooks/file(1).md"
cat > "$fixture/Code/acme-docs/parser.md" <<'PARSER'
# Parser

## Setup

## Setup

Both [setup](#setup) and [the second setup](#setup-1) are anchors.

~~~text
[in a tilde fence](never-written.md)
~~~

```bash
# Not a heading
```

In angle brackets: [two words](<runbooks/two words.md>).
Percent-encoded: [two words again](runbooks/two%20words.md).
Collapsed: [Docs Ref][].
Escaped: \[not a link](never-written.md), and \[nor this][nowhere].
Titled: [titled](runbooks/check-in.md "The check-in").
Parenthesised: [numbered](runbooks/file(1).md).
Footnoted.[^1]

[docs ref]: README.md
[^1]: A footnote, with [a link](runbooks/check-in.md).
PARSER

cat > "$fixture/Code/acme-docs/templates/generated.md" <<'TEMPLATE'
# Generated Template

This generated-context link should not be checked here: [future file](future-output.md).
TEMPLATE

# Imported documents are kept as they arrived, so a broken link in one must not fail the run. Each
# link climbs out of inputs/ and lands on a missing path inside the workspace; one above the
# workspace root is skipped anyway and would prove nothing. A fully captured input is moved to
# inputs/archive/, so retired.md below sits there: a skip covering only the top of inputs/ would
# let its broken link fail the run.
cat > "$fixture/Code/acme-docs/inputs/imported.md" <<'INPUT'
# Imported Spec

See [the service spec](../../../src/spec.md).
INPUT

cat > "$fixture/Code/acme-docs/inputs/archive/retired.md" <<'ARCHIVED'
# Retired Spec

See [the old service spec](../../../../src/spec.md).
ARCHIVED

cat > "$fixture/prompts/legacy.md" <<'PROMPTS'
[legacy missing](missing.md)
PROMPTS

cat > "$fixture/Upcoming Prompts/active.md" <<'UPCOMING'
[active missing](missing.md)
UPCOMING

set +e
output="$("$fixture/Code/acme-docs/scripts/links.sh" 2>&1)"
status=$?
set -e
[ "$status" -eq 0 ] || {
  printf 'FAIL: expected links.sh on the clean fixture to exit 0, got %s\n' "$status" >&2
  printf '%s\n' "$output" >&2
  exit 1
}
assert_contains "$output" "RESULT: OK"

# Runbooks/ below has the wrong letter case, and so does MIRROR/, the name of a symlink to the hub.
# A case-insensitive disk, such as macOS's, opens both anyway, so the links work there and break on
# a case-sensitive one. Resolving the symlink would hide the second. The next link writes the
# "Risks & mitigations" anchor with one hyphen, which is dead on GitHub, so it must fail. The last
# keeps the target of a heading's link in its anchor, which is dead on GitHub too.
ln -s acme-docs "$fixture/Code/mirror"
cat > "$fixture/Code/acme-docs/broken.md" <<'BROKEN'
# Broken

[missing file](missing.md)
[missing anchor](runbooks/check-in.md#missing-anchor)
[undefined reference][missing-ref]
[wrong case](Runbooks/check-in.md)
[wrong-case symlink](../MIRROR/runbooks/check-in.md)
[collapsed anchor](runbooks/check-in.md#risks-mitigations)
[anchor with a target](runbooks/check-in.md#32-the-rule-adr-0006adradr-0006-forgetful-programs-start-smallmd-decision-1)
BROKEN

# The broken twins of parser.md's links, one per line, in the order they appear there; the escaped
# link's twin is the same link without its backslash. Then come an anchor on a file that is not
# Markdown, where no heading can define one; a footnote whose own link is broken, which must still
# be reported; and a reference definition whose destination is broken.
cat > "$fixture/Code/acme-docs/parser-broken.md" <<'PARSERBROKEN'
# Parser Broken

[a third setup](parser.md#setup-2)
[a fenced heading](parser.md#not-a-heading)
[missing, in angle brackets](<runbooks/no such.md>)
[missing, percent-encoded](runbooks/no%20such.md)
[An Undefined Collapsed Reference][]
[unescaped](never-written.md)
[missing, titled](never-written.md "A title")
[missing, parenthesised](runbooks/gone(1).md)
[an anchor on a script](scripts/links.sh#usage)
[^2]: A footnote, with [a broken link](never-written.md).
[gone]: never-written.md
PARSERBROKEN

# A broken link in each of the four root files has to be reported too. The clean run is checked
# only for RESULT: OK, which holds whether or not a root file is read, so a finding attributed to
# it is what shows that the file is in scope. README.md's is the last one added below.
printf '\n[pointer to nowhere](never-written.md)\n' >> "$fixture/AGENTS.md"
printf '\n[pointer to nowhere](never-written.md)\n' >> "$fixture/CLAUDE.md"
printf '\n[tour stop to nowhere](never-written.md)\n' >> "$fixture/ARTIFACT-TRAIL.md"

# A missing file reached through the symlink beside the workspace is reported like any other.
printf '\n[missing, back in](../workspace-alias/never-written.md)\n' >> "$fixture/README.md"

set +e
output="$("$fixture/Code/acme-docs/scripts/links.sh" 2>&1)"
status=$?
set -e

[ "$status" -eq 1 ] || {
  printf 'FAIL: expected links.sh to exit 1, got %s\n' "$status" >&2
  printf '%s\n' "$output" >&2
  exit 1
}
assert_contains "$output" "links to missing file: missing.md"
assert_contains "$output" "links to missing anchor: runbooks/check-in.md#missing-anchor"
assert_contains "$output" \
  "broken.md:8 links to missing anchor: runbooks/check-in.md#risks-mitigations"
assert_contains "$output" \
  "broken.md:9 links to missing anchor: runbooks/check-in.md#32-the-rule-adr-0006adradr-0006-forgetful-programs-start-smallmd-decision-1"
assert_contains "$output" "uses undefined reference link: [missing-ref]"
assert_contains "$output" "broken.md:6 links to path with wrong case: Runbooks/check-in.md"
assert_contains "$output" "→ fix: use Code/acme-docs/runbooks/check-in.md"
assert_contains "$output" \
  "broken.md:7 links to path with wrong case: ../MIRROR/runbooks/check-in.md"
assert_contains "$output" "AGENTS.md:5 links to missing file: never-written.md"
assert_line "$output" "  [FAIL] CLAUDE.md:5 links to missing file: never-written.md"
assert_line "$output" "  [FAIL] ARTIFACT-TRAIL.md:5 links to missing file: never-written.md"
assert_contains "$output" \
  "README.md:10 links to missing file: ../workspace-alias/never-written.md"

pb="  [FAIL] Code/acme-docs/parser-broken.md"
assert_line "$output" "$pb:3 links to missing anchor: parser.md#setup-2"
assert_line "$output" "$pb:4 links to missing anchor: parser.md#not-a-heading"
assert_line "$output" "$pb:5 links to missing file: runbooks/no such.md"
assert_line "$output" "$pb:6 links to missing file: runbooks/no%20such.md"
assert_line "$output" "$pb:7 uses undefined reference link: [An Undefined Collapsed Reference]"
assert_line "$output" "$pb:8 links to missing file: never-written.md"
assert_line "$output" "$pb:9 links to missing file: never-written.md"
assert_line "$output" "$pb:10 links to missing file: runbooks/gone(1).md"
assert_line "$output" "$pb:11 links to anchor on a non-Markdown target: scripts/links.sh#usage"
assert_line "$output" "$pb:12 links to missing file: never-written.md"
assert_line "$output" "$pb:13 links to missing file: never-written.md"
# parser.md resolves in full, so no finding may name it.
if grep -Fq 'Code/acme-docs/parser.md:' <<<"$output"; then
  printf 'FAIL: parser.md has only working links, yet links.sh reported it\n%s\n' "$output" >&2
  exit 1
fi

# The script takes no options, and it needs python3. Both stop the run before any link is read.
set +e
output="$("$fixture/Code/acme-docs/scripts/links.sh" --fix 2>"$TMP_ROOT/links.err")"
status=$?
set -e
[ "$status" -eq 2 ] || {
  printf 'FAIL: expected links.sh to exit 2 on an option, got %s\n' "$status" >&2
  exit 1
}
[ "$(cat "$TMP_ROOT/links.err")" = "links.sh: unknown option: --fix" ] || {
  printf 'FAIL: links.sh did not name the unknown option\n' >&2
  cat "$TMP_ROOT/links.err" >&2
  exit 1
}
[ -z "$output" ] || {
  printf 'FAIL: links.sh checked links despite an unknown option\n%s\n' "$output" >&2
  exit 1
}

# A PATH with only what the script needs before python3: bash for its shebang, and dirname.
nopython="$TMP_ROOT/no-python-bin"
mkdir -p "$nopython"
ln -s "$(command -v bash)" "$nopython/bash"
ln -s "$(command -v dirname)" "$nopython/dirname"
set +e
output="$(PATH="$nopython" "$fixture/Code/acme-docs/scripts/links.sh" 2>"$TMP_ROOT/links.err")"
status=$?
set -e
[ "$status" -eq 1 ] || {
  printf 'FAIL: expected links.sh without python3 to exit 1, got %s\n' "$status" >&2
  cat "$TMP_ROOT/links.err" >&2
  exit 1
}
[ "$(cat "$TMP_ROOT/links.err")" = "links.sh: python3 is required to parse Markdown links" ] || {
  printf 'FAIL: links.sh did not say python3 is missing\n' >&2
  cat "$TMP_ROOT/links.err" >&2
  exit 1
}
[ -z "$output" ] || {
  printf 'FAIL: links.sh printed a report without python3\n%s\n' "$output" >&2
  exit 1
}

# The letter-case check lists each folder on a link's path. A folder above the workspace that
# cannot be listed must not matter, and one inside it that cannot be listed is a finding, not a
# crash. Mode 111 lets a folder be entered but not listed, except by a user who can list any
# folder, such as root. There the checks are skipped, since they would test nothing.
locked="$TMP_ROOT/locked"
hub="$locked/workspace/Code/acme-docs"
mkdir -p "$hub/scripts" "$hub/sealed"
cp -p "$ROOT/Code/{{PROJECT}}-docs/scripts/links.sh" "$hub/scripts/links.sh"
printf '# Root Readme\n' > "$locked/workspace/README.md"
printf '# Docs Hub\n\nSee [the root readme](../../README.md).\n' > "$hub/README.md"
printf '# Sealed\n' > "$hub/sealed/page.md"
chmod 111 "$locked"
if ls "$locked" >/dev/null 2>&1; then
  echo "links.sh: skipping the unlistable-folder checks: this user can list a mode-111 folder"
else
  set +e
  output="$("$hub/scripts/links.sh" 2>&1)"
  status=$?
  set -e
  [ "$status" -eq 0 ] || {
    printf 'FAIL: expected links.sh under an unlistable parent to exit 0, got %s\n' "$status" >&2
    printf '%s\n' "$output" >&2
    exit 1
  }
  assert_contains "$output" "RESULT: OK"

  printf '\nSee [a sealed page](sealed/page.md).\n' >> "$hub/README.md"
  chmod 111 "$hub/sealed"
  set +e
  output="$("$hub/scripts/links.sh" 2>&1)"
  status=$?
  set -e
  chmod 755 "$hub/sealed" "$locked"
  [ "$status" -eq 1 ] || {
    printf 'FAIL: expected links.sh to exit 1 on an unlistable folder, got %s\n' "$status" >&2
    printf '%s\n' "$output" >&2
    exit 1
  }
  assert_contains "$output" \
    "[FAIL] Code/acme-docs/README.md:5 links through a folder that cannot be listed: sealed/page.md"
  assert_contains "$output" "→ fix: give read access to Code/acme-docs/sealed"
  assert_contains "$output" "RESULT: FAIL"
fi

# A new project's docs have no stale link, in either layout. Its CI runs only check.sh, so a link
# the template breaks would otherwise reach every new project unreported.

# copy_template DEST — build a template fixture from HEAD, then overlay current worktree changes,
# so uncommitted edits are under test.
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

for layout in mono multi; do
  work="$TMP_ROOT/new-$layout"
  copy_template "$work"
  ( cd "$work" && ./init.sh --non-interactive --slug="links$layout" --desc="Links test" \
      --license=mit --holder="Throughstone Test" --layout="$layout" --collab=solo --remotes=no
  ) >"$work.init.out" 2>&1 || {
    printf 'FAIL: init.sh failed for a new %s project\n' "$layout" >&2
    sed -n '1,40p' "$work.init.out" >&2
    exit 1
  }
  set +e
  output="$( cd "$work" && ./doctor.sh links 2>&1 )"
  status=$?
  set -e
  [ "$status" -eq 0 ] || {
    printf 'FAIL: a new %s project has stale links (exit %s)\n' "$layout" "$status" >&2
    printf '%s\n' "$output" >&2
    exit 1
  }
  assert_contains "$output" "RESULT: OK"
done

echo "links.sh: PASS"
