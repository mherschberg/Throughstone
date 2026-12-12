#!/usr/bin/env bash
#
# Contract coverage for the prose documents that other files open, quote, or parse.
#
# Truncate METHOD.md or runbooks/check-in.md to one line and every other test in tests/ still
# passes. Elsewhere the suite pins only a line or two of AGENTS.md, and checks only that
# BOOTSTRAP-PROMPT.md keeps a placeholder. That matters more here than in a normal repo, because
# in this one the documents ARE part of the machinery: several state, in words, a rule that a
# script enforces in code somewhere else. When those two drift the script keeps working and the
# document quietly starts lying — METHOD.md can teach a STEP status the doctor hard-FAILs, or
# tell agents to schedule a check-in without naming the NEXT-CHECK-IN line status.sh reads — and
# without this file nothing notices.
#
# So this file pins only the parts of a document that have an identified reader: a script that
# greps for the exact string, a sibling document that quotes it, or a template a generated
# project is checked against. Wherever possible the expected value is DERIVED from the
# enforcing code rather than written down a second time, so the assertion tracks the enforcer
# instead of becoming another copy of the rule that can drift on its own. Every derived list is
# checked for being non-empty before it is used. That floor catches an extraction that stops
# matching outright; it does not catch one that stops matching some of what it used to, so an
# extraction pattern here is worth reading as carefully as the assertion it feeds.
#
# There is deliberately no line-count floor: a document full of the wrong words passes one.
#
# This runs against the template repo, not a generated project.

set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOCS="$ROOT/Code/{{PROJECT}}-docs"

METHOD="$DOCS/METHOD.md"
AGENTS="$DOCS/AGENTS.md"
BOOT="$DOCS/BOOTSTRAP-PROMPT.md"
ONBOARD="$DOCS/ONBOARDING.md"
CHECKIN="$DOCS/runbooks/check-in.md"
CHECK_SH="$DOCS/scripts/check.sh"
STATUS_SH="$DOCS/scripts/status.sh"
SETUP_SH="$DOCS/scripts/setup-workspace.sh"
DOCTOR_SH="$DOCS/scripts/doctor.sh"
OVERVIEW_TPL="$DOCS/templates/overview-template.md"
ARCH_TPL="$DOCS/templates/architecture-doc-template.md"
REGISTER="$DOCS/runbooks/register-repo.md"
README_TPL="$DOCS/templates/repo-readme-template.md"
SESSIONS="$DOCS/templates/architecture-sessions"

fail() { echo "FAIL: $*" >&2; exit 1; }

shopt -s nullglob

for f in "$METHOD" "$AGENTS" "$BOOT" "$ONBOARD" "$CHECKIN" "$CHECK_SH" "$STATUS_SH" \
         "$SETUP_SH" "$DOCTOR_SH" "$OVERVIEW_TPL" "$ARCH_TPL" "$REGISTER" "$README_TPL" \
         "$ROOT/prompts/README.md" "$DOCS/templates/step-index-seed.md" "$DOCS/adr/README.md" \
         "$ROOT/AGENTS.md" "$ROOT/CLAUDE.md" "$DOCS/templates/planning-session.md"; do
  [ -f "$f" ] || fail "expected file is missing: ${f#$ROOT/}"
done

# These documents hard-wrap, so a sentence one file quotes out of another routinely straddles a
# newline and a plain grep for it finds nothing. Compare on whitespace-collapsed text instead.
#
# Note the shape of every negative test below: "if grep ...; then fail; fi", never a bare
# "! grep". Under set -e a bare "!" statement mid-script is inert — nothing reads its status —
# so an assertion written that way can never fail. (There is no backtick anywhere in this file
# on purpose: one inside a comment inside a $(...) is enough to break the whole script.)
# Every grep below that feeds a variable ends in "|| true" for one reason: with set -e and
# pipefail, a grep that matches nothing fails its pipeline and aborts the script mid-assignment,
# exiting 1 with no message at all. The check after each one reports the empty match instead.
flat() { tr -s ' \t\n' ' ' < "$1"; }
contains() {  # contains FILE STRING — substring test on the flattened file
  case "$(flat "$1")" in *"$2"*) return 0 ;; *) return 1 ;; esac
}
section() {   # section FILE N — the body of "## N. …" up to the next "## "
  awk -v n="$2" '$0 ~ "^## " n "\\. " { f = 1; print; next } /^## /{ f = 0 } f' "$1"
}

# --- 1. Section citations resolve --------------------------------------------
# Both the helpers and the documents send a reader to a numbered section by number —
# check.sh prints "See Code/<project>-docs/METHOD.md §1." under a finding, and AGENTS.md points
# at METHOD.md §10 for the resolver. Nothing else checks those: links.sh checks Markdown link
# targets, and a "§7" in running prose is not a link, so a renumbered section can leave every
# citation of it pointing somewhere else.
CITERS=(
  "$CHECK_SH" "$STATUS_SH" "$SETUP_SH"
  "$AGENTS" "$BOOT" "$ONBOARD" "$CHECKIN" "$METHOD"
  "$ROOT/prompts/README.md" "$DOCS/templates/step-index-seed.md" "$DOCS/adr/README.md"
  "$DOCS/templates/planning-session.md"
)
cites="$(
  for f in "${CITERS[@]}"; do
    # A citation such as "…/METHOD.md §10" is reduced to "METHOD.md 10". The path prefix
    # varies (a shell variable in the scripts, the generated path in the docs), so the
    # basename is what gets resolved below.
    flat "$f" | grep -oE '[A-Za-z0-9_/{}.-]+\.md.{0,3}§[0-9]+' \
      | sed -E 's|.*/||; s|\.md.*§|.md |' || true
  done | sort -u
)"
# A global floor only: a file above can lose its last section citation without being wrong, so
# one per file is not required. What it catches is the extraction breaking outright.
[ -n "$cites" ] || fail "found no '<doc>.md §N' citations at all — this check has stopped reading anything"
case "$cites" in *"METHOD.md "*) : ;; *) fail "no METHOD.md section citation found; check.sh, status.sh and AGENTS.md all carry several, so the extraction above is broken" ;; esac

cited_docs=""
while read -r doc sec; do
  [ -n "${doc:-}" ] || continue
  hits="$(find "$DOCS" -name "$doc" -type f)"
  case "$(printf '%s\n' "$hits" | grep -c .)" in
    1) : ;;
    *) fail "citation '$doc §$sec' names a basename that is not unique under the docs hub; make the citation specific or narrow this check" ;;
  esac
  grep -qE "^## $sec\. " "$hits" || fail "$doc has no '## $sec.' section, but it is cited as '$doc §$sec' — renumbering a section silently redirects every reference to it"
  case " $cited_docs " in *" $doc "*) : ;; *) cited_docs="$cited_docs $doc" ;; esac
done <<< "$cites"

# Every cited document's numbered sections must run 1..N with nothing missing or out of order.
# The citations above only prove the numbers used still exist; this catches a number skipped,
# repeated or out of order. A section inserted with the rest renumbered in order passes both,
# and leaves citations of the renumbered sections pointing at the wrong content.
for doc in $cited_docs; do
  file="$(find "$DOCS" -name "$doc" -type f)"
  nums="$(grep -oE '^## [0-9]+\. ' "$file" | grep -oE '[0-9]+' || true)"
  [ -n "$nums" ] || fail "$doc is cited by section number but has no '## N.' headings left"
  i=1
  for n in $nums; do
    [ "$n" -eq "$i" ] || fail "$doc numbered sections are not 1..N in order (found §$n where §$i was expected)"
    i=$((i + 1))
  done
done

# --- 2. BOOTSTRAP-PROMPT.md's stages ------------------------------------------
# AGENTS.md, METHOD.md, ONBOARDING.md, the planning session and the session templates send the
# agent to a stage of the kickoff BY NUMBER — "ask the two local-profile questions from
# BOOTSTRAP-PROMPT.md Stage 0". A stage that is renamed, renumbered or dropped makes every one of
# those instructions a dead end.
stages="$(
  for f in "$AGENTS" "$METHOD" "$ONBOARD" "$CHECKIN" "$SESSIONS"/*.md "$DOCS/templates/planning-session.md"; do
    [ -f "$f" ] || continue
    flat "$f" | grep -oE 'BOOTSTRAP-PROMPT\.md.{0,3}Stage [0-9]+' | grep -oE '[0-9]+$' || true
  done | sort -un
)"
[ -n "$stages" ] || fail "no 'BOOTSTRAP-PROMPT.md Stage N' citations found — the session templates all carry one, so this check has stopped reading anything"
for s in $stages; do
  grep -qE "^### Stage $s([^0-9]|$)" "$BOOT" || fail "BOOTSTRAP-PROMPT.md has no 'Stage $s' heading, but other documents send the agent there by that number"
done

# --- 3. The STEP status vocabulary --------------------------------------------
# METHOD.md §1 teaches the status vocabulary; check.sh check 3 enforces it in awk. Nothing else
# reads both, so a rename on either side would leave METHOD.md teaching a status the doctor
# rejects. Derive the set the doctor actually accepts and require §1 to name each one.
#
# This is one direction, not both: it catches a status check.sh accepts that §1 stopped naming.
# The other direction — §1 growing a sixth status the doctor rejects — is covered only as far as
# the closing sentence goes, since an editor who adds one and updates "These five" to "These six"
# trips the literal below. An editor who adds one and leaves the sentence alone does not, and
# pinning that would mean parsing statuses out of running prose.
statuses="$(grep -oE 'sc != "[^"]*"' "$CHECK_SH" | sed 's/.*"\(.*\)"/\1/' || true)"
[ -n "$statuses" ] || fail "could not read the accepted status values out of check.sh check 3"
m1="$(section "$METHOD" 1)"
[ -n "$m1" ] || fail "METHOD.md has no '## 1.' section — the STEP status vocabulary is taught there"
step_states=0
while IFS= read -r st; do
  [ -n "$st" ] || continue
  if [ "$st" = "N/A" ]; then
    # N/A is the one status check.sh accepts on a substep row only (check.sh check 3 rejects it
    # on a STEP row), so METHOD.md has to introduce it as a substep status, not a STEP state.
    grep -qE 'substep.*N/A|N/A.*substep' "$METHOD" || fail "check.sh accepts 'N/A' on substep rows but METHOD.md never names it as a substep status"
    continue
  fi
  step_states=$((step_states + 1))
  case "$m1" in
    *"$st"*) : ;;
    *) fail "check.sh check 3 accepts the STEP status \"$st\" but METHOD.md §1 does not teach it — a project following METHOD.md would write a status the doctor rejects (or vice versa)" ;;
  esac
done <<< "$statuses"
[ "$step_states" -eq 5 ] || fail "check.sh accepts $step_states STEP statuses, but METHOD.md §1 says \"These five are the only STEP states.\""
case "$m1" in
  *"These five are the only STEP states."*) : ;;
  *) fail "METHOD.md §1 no longer closes the status list with \"These five are the only STEP states.\" — the sentence is what makes the vocabulary exhaustive rather than illustrative" ;;
esac

# --- 4. The kickoff gate marker -----------------------------------------------
# status.sh's kickoff gate greps overview.md for one literal string, and only that string starts
# the kickoff. It is read from the block headed "Kickoff gate", because status.sh tests other
# PROJECT-STATUS values after it. Three documents have to agree with that literal: the template
# a new project's overview.md is copied from (or the gate never arms), AGENTS.md (which decides
# kickoff vs. resume from it), and BOOTSTRAP-PROMPT.md (which flips it at the end of the kickoff).
gate="$(awk -F"'" '/^# --- Kickoff gate/ { k = 1 } k && /grep -q .PROJECT-STATUS/ { print $2; exit }' "$STATUS_SH")"
[ -n "$gate" ] || fail "could not read the PROJECT-STATUS marker status.sh gates on"
gate_name="${gate%%:*}"
contains "$OVERVIEW_TPL" "<!-- $gate -->" || fail "templates/overview-template.md does not carry '<!-- $gate -->' — the kickoff gate would never fire for a project created from it"
contains "$AGENTS" "$gate_name" || fail "AGENTS.md no longer names the $gate_name marker it decides kickoff-vs-resume from"
contains "$BOOT" "<!-- $gate -->" || fail "BOOTSTRAP-PROMPT.md no longer names '<!-- $gate -->' as the line the kickoff flips"
# The value the kickoff writes has no reader in code — status.sh only tests for the gate value
# above — so the only thing that keeps it honest is that both documents name the same one.
for f in "$AGENTS" "$BOOT"; do
  contains "$f" "kickoff-complete" || fail "$(basename "$f") no longer names 'kickoff-complete', the value the kickoff writes over $gate_name; if the two documents disagree the gate is flipped to something AGENTS.md does not recognize"
done

# --- 5. The scheduled-check-in marker -----------------------------------------
# overview.md's NEXT-CHECK-IN line is the record of when a check-in is due, and nothing
# validates it at runtime: status.sh reads what it recognises and treats everything else as
# "none scheduled". Two things therefore have to hold in the documents.
#
# First, the template a new project's overview.md is copied from must seed a value status.sh
# actually recognises, or every project reads as "none scheduled" from its first run.
nci_line="$(grep -F 'NEXT-CHECK-IN:' "$OVERVIEW_TPL" | head -1 || true)"
[ -n "$nci_line" ] || fail "templates/overview-template.md no longer seeds a NEXT-CHECK-IN marker"
nci_val="$(printf '%s\n' "$nci_line" | sed -n 's/.*NEXT-CHECK-IN:[[:space:]]*\(.*\)/\1/p' | sed 's/-->.*//; s/[[:space:]]*$//')"
# The accepted shapes are read out of status.sh rather than restated here, so this cannot pass on
# a template the script has stopped recognising.
nci_re_step="$(awk -F"'" '/^nci_step=/ { print $4 }' "$STATUS_SH")"
nci_re_date="$(awk -F"'" '/^nci_date=/ { print $4 }' "$STATUS_SH")"
[ -n "$nci_re_step" ] && [ -n "$nci_re_date" ] || fail "could not read status.sh's NEXT-CHECK-IN patterns"
grep -qE "$nci_re_step|$nci_re_date" <<<"$nci_val" \
  || fail "templates/overview-template.md seeds a NEXT-CHECK-IN value status.sh does not recognise (\"$nci_val\"); a project created from it would read as having no check-in scheduled"

# Second, the line is written by agents following prose, so every document that tells someone to
# schedule a check-in has to name it.
for f in "$METHOD" "$AGENTS" "$CHECKIN" "$DOCS/templates/planning-session.md"; do
  rel="${f#"$ROOT/"}"
  [ -f "$f" ] || fail "$rel is missing; the scheduled-check-in wording cannot be checked"
  contains "$f" 'NEXT-CHECK-IN' \
    || fail "$rel tells an author about check-ins without naming the NEXT-CHECK-IN line that records when the next one is due"
done

# --- 6. The index-row titles the resolver keys on -----------------------------
# One next-action behaviour is triggered by how a human titles a row in prompts/STEP-index.md:
# status.sh prioritizes a follow-up whose Title begins "Conditional session:". It is an anchored
# regex, and every document that tells an author how to title the row must give a title it
# actually matches — the documents are the only specification an author ever sees.
cond_re="$(awk -F"'" '/grep -qiE/ && /conditional session:/ { print $4 }' "$STATUS_SH" | head -1)"
[ -n "$cond_re" ] || fail "could not read status.sh's Title-matching pattern"

COND_TITLE='Conditional session: '    # the prefix check-in.md tells the author to use
grep -qiE "$cond_re" <<<"${COND_TITLE}identity-auth" || fail "the conditional follow-up title the documents prescribe (\"$COND_TITLE…\") does not match status.sh's pattern, so such a STEP would never be prioritized"

for f in "$METHOD" "$CHECKIN" "$AGENTS"; do
  contains "$f" "$COND_TITLE" || fail "${f#$ROOT/} no longer names the '$COND_TITLE<topic>' row title the next-action resolver prioritizes on"
done

# The same contract for the other title the resolver keys on. A Check-in STEP is invoked whole
# (METHOD.md §10 rule 6), and status.sh tells an In-progress one to wait for "run the check-in"
# rather than for a substep command no author will ever write. That arm is reached only by the
# title, and the pattern is deliberately tight — tight enough that a document drifting to any
# other form would silently stop reaching it.
#
# The extraction deliberately does NOT key on the "^" anchor. Losing that anchor is one of the
# drifts the negative titles below exist to catch, and an extraction that required it would fail
# first, reporting a missing pattern instead of the loosening that actually happened.
checkin_re="$(awk -F"'" '/grep -qiE/ && /check-in/ { print $4 }' "$STATUS_SH" | head -1)"
[ -n "$checkin_re" ] || fail "could not read status.sh's Check-in Title-matching pattern"

# Both documented forms: the bare title, and the title carrying a scope (METHOD.md §5).
for t in 'Check-in' 'Check-in: phase 1' 'Check-in: baseline'; do
  grep -qiE "$checkin_re" <<<"$t" \
    || fail "the Check-in row title the documents prescribe (\"$t\") does not match status.sh's pattern, so such a STEP would be told to wait for a substep command that is never authored for it"
done

# And the direction that keeps the arm off work that only sounds like a check-in: a product STEP
# routed into the check-in runbook is a wrong answer replacing a right one, which is worse than
# the generic answer such a title falls through to.
for t in 'Check-in flow' 'Guest check-in' 'Check-in API v2'; do
  if grep -qiE "$checkin_re" <<<"$t"; then
    fail "status.sh's Check-in pattern also matches the product STEP title \"$t\", which would send ordinary feature work into runbooks/check-in.md"
  fi
done

# The scoped example is what is pinned in the documents rather than the bare word, which is too
# common in their prose to assert on: each of the three carries it exactly once, so the assertion
# fails if the prescription is dropped.
CHECKIN_TITLE='Check-in: phase 1'    # the row title METHOD.md §5 and the planning session prescribe
for f in "$METHOD" "$ROOT/prompts/README.md" "$DOCS/templates/planning-session.md"; do
  contains "$f" "$CHECKIN_TITLE" \
    || fail "${f#$ROOT/} no longer prescribes the '$CHECKIN_TITLE' row title the next-action resolver keys on"
done

# And the phrase side of the same arm, for the reason section 7 below gives: status.sh tells the
# operator to wait for a literal command, and these two documents are what define it. If the
# wording drifts there, the helper names a command nothing teaches.
CHECKIN_INVOCATION='run the check-in'
for f in "$METHOD" "$CHECKIN"; do
  contains "$f" "$CHECKIN_INVOCATION" \
    || fail "status.sh tells the operator to wait for \"$CHECKIN_INVOCATION\" but ${f#$ROOT/} no longer carries that phrase"
done

# --- 7. Conditional sessions are invoked by name ------------------------------
# status.sh prints a literal phrase for the user to type ("run the identity-auth session").
# AGENTS.md and METHOD.md §10 are what teach an agent to recognize that phrase and open the
# matching template. If the wording drifts, the helper's advice invokes nothing.
invocations="$(grep -oE 'cond_example="run the [a-z-]+ session"' "$STATUS_SH" | sed 's/^cond_example="//; s/"$//' || true)"
[ -n "$invocations" ] || fail "could not read the by-name conditional invocations status.sh prints"
while IFS= read -r inv; do
  [ -n "$inv" ] || continue
  contains "$AGENTS" "$inv" || fail "status.sh tells the user to say \"$inv\" but AGENTS.md does not teach that invocation"
  contains "$METHOD" "$inv" || fail "status.sh tells the user to say \"$inv\" but METHOD.md §10 does not list that invocation"
done <<< "$invocations"

# And the other direction: a conditional template is reached by name, never by number, so a
# template AGENTS.md does not name is one no agent can be asked to run.
conditionals=("$SESSIONS"/conditional-*.md)
[ ${#conditionals[@]} -gt 0 ] || fail "no conditional-*.md session templates found under ${SESSIONS#$ROOT/}"
for f in "${conditionals[@]}"; do
  b="$(basename "$f")"
  contains "$AGENTS" "$b" || fail "AGENTS.md does not name $b — conditional sessions are invoked by name, so a template it never names cannot be reached"
done

# --- 8. The helper surface the documents tell people to run -------------------
# doctor.sh dispatches a fixed set of commands. AGENTS.md and ONBOARDING.md are where a human or
# agent learns they exist, so each has to name every command the dispatcher hands to a helper.
cmds="$(grep -oE '^ +run_helper [a-z][a-z0-9-]*' "$DOCTOR_SH" | awk '{ print $2 }' | sort -u || true)"
[ -n "$cmds" ] || fail "could not read the command surface out of scripts/doctor.sh"
for c in $cmds; do
  contains "$AGENTS" "./doctor.sh $c" || fail "AGENTS.md does not document './doctor.sh $c', a command the dispatcher implements"
  contains "$ONBOARD" "./doctor.sh $c" || fail "ONBOARDING.md §4 does not document './doctor.sh $c', a command the dispatcher implements"
done

# --- 9. What setup-workspace.sh leaves at the workspace root ------------------
# ONBOARDING.md §2 tells a new contributor to verify a specific list of files after running
# setup-workspace.sh. On a new machine, that list is the only check of what the script wrote, so
# it has to be the files the script actually writes.
rootfiles="$(
  { sed -n 's/^for name in \(.*\); do$/\1/p' "$SETUP_SH" | tr ' ' '\n'
    grep -oE 'cat > "\$ROOT/[^"$]+"' "$SETUP_SH" | sed 's|.*ROOT/||; s|"$||' || true
  } | sed '/^$/d' | sort -u
)"
[ -n "$rootfiles" ] || fail "could not read the root files setup-workspace.sh writes"
onb2="$(section "$ONBOARD" 2)"
[ -n "$onb2" ] || fail "ONBOARDING.md has no '## 2.' section — the workspace setup steps live there"
# Compared as a set, in both directions: a file the helper writes and the list omits is an
# unverified step, and a file the list names and the helper does not write is an instruction that
# fails for every contributor. Set equality also means neither extraction can quietly stop
# matching and leave the other half checking nothing.
onb_list="$(printf '%s\n' "$onb2" | awk '/^- / { gsub(/^- |[^A-Za-z0-9._\/-]/, ""); if (length($0)) print }' | sort -u)"
[ -n "$onb_list" ] || fail "ONBOARDING.md §2 no longer lists any files to verify after setup-workspace.sh runs"
if [ "$onb_list" != "$rootfiles" ]; then
  fail "ONBOARDING.md §2 tells the contributor to verify [$(printf '%s' "$onb_list" | tr '\n' ' ')] but setup-workspace.sh writes [$(printf '%s' "$rootfiles" | tr '\n' ' ')] at the workspace root"
fi

# --- 10. The architecture-doc header contract ---------------------------------
# check.sh check 4 FAILs any architecture/NN-*.md missing these fields — but it reads only the
# architecture docs, never the template they are written from, and the scaffold has none of its
# own. Lose a field in the template and every project built afterwards fails its own doctor on
# its own first architecture doc.
fields="$(awk -F"'" '/^# --- 4\./{ f = 1 } /^# --- 5\./{ f = 0 } f && /grep -q/ { print $2 }' "$CHECK_SH")"
[ -n "$fields" ] || fail "could not read the required architecture-doc fields out of check.sh check 4"
m6="$(section "$METHOD" 6)"
[ -n "$m6" ] || fail "METHOD.md has no '## 6.' section — the architecture-doc header fields are taught there"
while IFS= read -r fld; do
  [ -n "$fld" ] || continue
  grep -qiF "$fld" "$ARCH_TPL" || fail "templates/architecture-doc-template.md is missing '$fld', which check.sh check 4 requires of every architecture doc"
  bare="${fld//\*/}"
  case "$(printf '%s' "$m6" | tr '[:upper:]' '[:lower:]')" in
    *"$(printf '%s' "$bare" | tr '[:upper:]' '[:lower:]')"*) : ;;
    *) fail "METHOD.md §6 does not teach the '$bare' header field that check.sh check 4 requires" ;;
  esac
done <<< "$fields"

# runbooks/check-in.md's drift sweep skips a Deprecated doc, one of §6's Status rungs. Rename the
# rung in METHOD.md and that branch matches nothing, silently sweeping the wrong set.
case "$m6" in
  *"**Deprecated**"*) : ;;
  *) fail "METHOD.md §6 no longer teaches the 'Deprecated' Status rung, which runbooks/check-in.md's drift sweep skips" ;;
esac
contains "$CHECKIN" "Deprecated" || fail "runbooks/check-in.md no longer names the 'Deprecated' Status rung its drift sweep skips"

# --- 11. The section the root pointers send every agent to --------------------
# The root AGENTS.md/CLAUDE.md — and setup-workspace.sh, which regenerates them on a new machine
# in a multi-repo project — promise that the canonical AGENTS.md "opens with" a section of this
# exact name. The canonical AGENTS.md's own banner sends a new session to it by name, status.sh
# names it when the kickoff marker is missing, and METHOD.md §10 cites it. Rename or move it and
# the first instruction every agent receives points at nothing.
first_h2="$(grep -m1 -E '^## ' "$AGENTS" | sed 's/^## //' || true)"
[ "$first_h2" = "First action — kickoff or resume?" ] || fail "the docs hub AGENTS.md no longer opens with the 'First action — kickoff or resume?' section (first section is now: $first_h2)"
# The quotes keep the canonical AGENTS.md's heading, which has none, from matching its own banner.
for p in "$ROOT/AGENTS.md" "$ROOT/CLAUDE.md" "$SETUP_SH" "$AGENTS"; do
  contains "$p" "\"$first_h2\"" || fail "${p#$ROOT/} quotes a different section name than the one ${AGENTS#$ROOT/} actually opens with"
done
# status.sh prints the name from inside an echo, where its quotes are escaped, so match it bare.
contains "$STATUS_SH" "$first_h2" || fail "${STATUS_SH#$ROOT/} names a different section than the one ${AGENTS#$ROOT/} actually opens with"
contains "$METHOD" '"First action"' || fail "METHOD.md §10 no longer points a resuming agent at AGENTS.md's \"First action\""

# --- 12. The seeded overview does not trip the doctor it ships with -----------
# check.sh check 6 WARNs when overview.md carries the personal-preference sections its pattern
# names: preferences belong in .throughstone/local-user.md, not overview.md (as some projects may
# have). The template a project's overview.md is copied from must not carry them, or every new
# project warns about its own seed on its first doctor run.
legacy_re="$(awk -F"'" '/legacy_profile_fields=/ { print $2 }' "$CHECK_SH")"
[ -n "$legacy_re" ] || fail "could not read check.sh check 6's legacy-profile pattern"
if grep -qE "$legacy_re" "$OVERVIEW_TPL"; then
  fail "templates/overview-template.md carries a legacy personal-preference section that check.sh check 6 warns about"
fi

# --- 13. The marker registration recognises its own README by ----------------
# runbooks/register-repo.md step 2 decides what to do with a repo README by asking whether this
# method stamped it, and its test for that is text the stamping itself leaves behind:
# templates/repo-readme-template.md is headings, guidance and one block of literal prose, its
# Licensing section, whose last sentence names the LICENSE-THROUGHSTONE notice. No script tells a
# stamped README from any other -- check.sh reads registries/repos.yml and stops -- so there is
# no enforcer to derive from, and the template is the closest thing: it is the artifact stamping
# copies. Rename or empty that section and the runbook tests for a string nothing writes any
# more: every README stamped from then on reads as one the method did not write, and a re-run can
# append a second statement of the repo role beside the one already there.
#
# Two limits, stated rather than implied. This pins that step 2 names the marker; it cannot pin
# that step 2 still takes its three cases in order, which is what keeps a re-run from taking a
# README the method stamped for somebody else's and adding a Role section to it. And the marker
# is distinctive, not unique: step 3 writes the notice file into every repo, so a README somebody
# else wrote can honestly come to name it -- which is why the runbook asks rather than assumes
# when a README carries the marker and a Role section.
lic_head="$(grep -m1 -E '^## Licen' "$README_TPL" || true)"
[ -n "$lic_head" ] || fail "templates/repo-readme-template.md has no top-level Licensing section; runbooks/register-repo.md step 2 recognises a README this method stamped by that section, so its test would match nothing"
# Read the section BODY, not the file: a mention anywhere else in the template would keep passing
# after the section a stamped README actually carries was deleted.
lic_body="$(awk '/^## Licen/ { f = 1; next } /^## / { f = 0 } f' "$README_TPL" | tr -s ' \t\n' ' ' || true)"
[ -n "$lic_body" ] || fail "the Licensing section of templates/repo-readme-template.md is empty; the sentence in it is half of what marks a README as stamped"
lic_token="$(printf '%s\n' "$lic_body" | grep -oE 'LICENSE-[A-Z]+' | sort -u | head -1 || true)"
[ -n "$lic_token" ] || fail "the Licensing section of templates/repo-readme-template.md names no LICENSE-<NAME> notice file, so stamping leaves nothing behind to recognise it by"
# register-repo.md's steps are ordered-list items, not '## N.' headings, so section() cannot reach
# them. The range is scoped to step 2 because step 3 applies the licence and names both halves of
# the marker, which would satisfy this check without step 2 saying anything at all. The d flag
# stops the range reopening on the worked example numbered list further down the file.
reg_step2="$(awk '/^3\. / { if (f) { f = 0; d = 1 } } /^2\. / { if (!d) f = 1 } f' "$REGISTER" | tr -s ' \t\n' ' ' || true)"
[ -n "$reg_step2" ] || fail "could not read step 2 out of runbooks/register-repo.md, the step that decides a repo README"
case "$reg_step2" in
  *"templates/repo-readme-template.md"*) : ;;
  *) fail "runbooks/register-repo.md step 2 is not the README step any more, so this check is reading the wrong step" ;;
esac
for m in "$lic_head" "$lic_token"; do
  case "$reg_step2" in
    *"$m"*) : ;;
    *) fail "runbooks/register-repo.md step 2 does not name \"$m\", half of the test that tells a README this method stamped from one it did not; without it a re-run can add a Role section to a README that already states the role" ;;
  esac
done

# runbooks/check-in.md sweeps repo READMEs with the same three-way split, and it has to route to
# the runbook for the first case rather than restate the test. Two documents answering the same
# question in their own words is how they come to answer it differently.
sweep="$(awk '/^- \*\*Repo READMEs\*\*/ { f = 1; print; next } /^- \*\*/ { f = 0 } f' "$CHECKIN" | tr -s ' \t\n' ' ' || true)"
[ -n "$sweep" ] || fail "runbooks/check-in.md no longer has a Repo READMEs sweep, or its first bullet has been renamed"
case "$sweep" in
  *"runbooks/register-repo.md"*) : ;;
  *) fail "the Repo READMEs sweep no longer names runbooks/register-repo.md, the one place the cases it branches on are defined" ;;
esac
if grep -qF "$lic_token" <<<"$sweep"; then
  fail "runbooks/check-in.md's Repo READMEs sweep now names $lic_token itself; the test for a stamped README belongs in runbooks/register-repo.md step 2 and nowhere else, or the two documents are free to drift apart"
fi

# --- 14. The STEP review's gap check ------------------------------------------
# Step 7 of the recipe in prompts/README.md is the one place the gap check is defined: its four
# kinds, and that the user chooses which gaps become substeps. Every PLAN's Definition of done is
# copied from the STEP PLAN template, so that line is what an agent has open when it reviews a STEP,
# and METHOD.md section 10 is where a resuming agent is told to run the review. Both point at the
# recipe rather than restate it, and a renamed step would leave them pointing at nothing.
PLAN_TPL="$DOCS/templates/step-plan-template.md"
recipe7="$(awk '/^7\. \*\*On completion:\*\*/ { f = 1 } /^> \*\*Multiple contributors\*\*/ { f = 0 } f' "$ROOT/prompts/README.md" | tr -s ' \t\n' ' ' || true)"
[ -n "$recipe7" ] || fail "could not read step 7 (On completion) out of the recipe in prompts/README.md"
for k in "**missing**" "**partial**" "**contradicts**" "**unrequested**" "Add only the ones they choose"; do
  case "$recipe7" in
    *"$k"*) : ;;
    *) fail "step 7 of the recipe in prompts/README.md no longer defines the gap check's \"$k\"" ;;
  esac
done
plan_dod="$(awk '/^## Definition of done/ { f = 1; next } /^## / { f = 0 } f' "$PLAN_TPL" | tr -s ' \t\n' ' ' || true)"
case "$plan_dod" in
  *"gap check"*"prompts/README.md, step 7 of the recipe"*) : ;;
  *) fail "the STEP PLAN template's Definition of done no longer has the gap check line pointing at step 7 of the recipe in prompts/README.md" ;;
esac
for p in "step 7 of the recipe in" "the gap check included"; do
  contains "$METHOD" "$p" || fail "METHOD.md section 10 no longer sends the STEP review to step 7 of the recipe in prompts/README.md (missing: $p)"
done

# --- 15. The acceptance-criteria setting ------------------------------------------
# overview.md's ACCEPTANCE-CRITERIA line says whether STEP PLANs state acceptance criteria. No
# script reads it: the agent planning a STEP does, following step 2 of the recipe in
# prompts/README.md. So the literal has three writers and one reader that must agree: the overview
# template seeds it, the planning session writes it, and the recipe reads it. The PLAN template's
# section and its Definition-of-done line point at that recipe step, and the gap check in step 7
# compares against the criteria.
ac_line="$(grep -F '<!-- ACCEPTANCE-CRITERIA:' "$OVERVIEW_TPL" | head -1 || true)"
case "$ac_line" in
  '<!-- ACCEPTANCE-CRITERIA: on -->'|'<!-- ACCEPTANCE-CRITERIA: off -->') : ;;
  *) fail "templates/overview-template.md no longer seeds an ACCEPTANCE-CRITERIA line reading on or off (found: \"$ac_line\")" ;;
esac
recipe2="$(awk '/^2\. \*\*Confirm scope\*\*/ { f = 1 } /^3\. / { f = 0 } f' "$ROOT/prompts/README.md" | tr -s ' \t\n' ' ' || true)"
[ -n "$recipe2" ] || fail "could not read step 2 (Confirm scope) out of the recipe in prompts/README.md"
for k in "<!-- ACCEPTANCE-CRITERIA:" "**acceptance criteria**" "AC1"; do
  case "$recipe2" in
    *"$k"*) : ;;
    *) fail "step 2 of the recipe in prompts/README.md no longer says when a STEP has acceptance criteria (missing: $k)" ;;
  esac
done
contains "$DOCS/templates/planning-session.md" "<!-- ACCEPTANCE-CRITERIA:" \
  || fail "templates/planning-session.md no longer names the ACCEPTANCE-CRITERIA line it writes into overview.md"
contains "$PLAN_TPL" "## Acceptance criteria <!-- Only when step 2 of the recipe in prompts/README.md" \
  || fail "the STEP PLAN template's Acceptance criteria section no longer points at step 2 of the recipe in prompts/README.md"
case "$plan_dod" in
  *"Each acceptance criterion is met"*) : ;;
  *) fail "the STEP PLAN template's Definition of done no longer has the acceptance-criteria line" ;;
esac
case "$recipe7" in
  *"any acceptance criteria"*) : ;;
  *) fail "step 7 of the recipe in prompts/README.md no longer has the gap check compare against a PLAN's acceptance criteria" ;;
esac

echo "document contract ($(printf '%s\n' "$cites" | grep -c .) section citations, ${#conditionals[@]} conditional templates, marker $lic_token): PASS"
