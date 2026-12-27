# Runbook — Periodic Check-In

> **How to run:** A check-in is its own **STEP** (see `METHOD.md` §5), run one substep at a time
> like any other: *"run substep N.1"*, then N.2, and so on.
>
> **Its PLAN is thin** — you don't author substep prompts for it. Its eight substeps *are* this
> runbook. Copy them into the PLAN's substep table and record their status there like any other
> substep:
> - **N.1 — Code against still-correct docs** (notes only)
> - **N.2 — Docs against code** (notes only)
> - **N.3 — Apply the drift fixes**
> - **N.4 — Conditional coverage and the security-review gate**
> - **N.5 — Risks and debt**
> - **N.6 — The project's own working docs**
> - **N.7 — Tests and periodic audits**
> - **N.8 — Close-out**
>
> **The report is built as you go.** N.1 creates it from
> `templates/reports/check-in-report-template.md` as
> `reports/YYYY-MM-DD-step-NNNN-check-in-report.md` in the docs hub. Each substep fills its own
> sections; where a sweep found nothing, say so rather than leaving the section out.

## Why this runbook exists
It's easy to get so in the weeds that things get missed, like doc drift, security issues,
regression testing, etc. The check-in STEP prevents too much debt from accumulating unnoticed.

This is a **review + verification** STEP: it writes no new features — it fixes docs, files bugs,
proves the tests pass, and may make a small corrective code or test fix to clear a failing test
(N.7). Code that has drifted from a doc is filed, never fixed here.

## Comparing the docs and the code  *(substeps N.1–N.3)*

N.1 and N.2 compare the same docs and code from opposite ends, because each direction catches
problems the other misses. **Both only take notes: neither changes a doc, the code, a registry
row or a remote.** Run each in a fresh chat. N.2 keeps its notes outside the report until they are
complete, then adds them, because opening the report shows N.1's: a pass that has seen the other's
answers tends to find them again. N.3 then applies the fixes.

Both passes cover each **non-`Deprecated`** `architecture/NN-*.md`, and the high-drift areas at
least: the Data Model architecture doc (`architecture/*-data-model.md`) vs. the real
schema/migrations; the Architecture Overview architecture doc
(`architecture/*-architecture-overview.md`) and `registries/repos.yml` vs. the real
components/repos; the Infrastructure & Deployment architecture doc and the Environments
architecture doc vs. the deployed infrastructure and environments; the Interface Contracts
architecture doc vs. the published and generated artifacts; security vs. the auth and secrets
handling actually in place; the Test Strategy architecture doc's **CI gates** vs. the gates
actually running (the method check runs only from a repository root: the workspace root's in a
mono-repo-for-now project, the docs hub's in a multi-repo one; confirm it is there, for the
project's CI platform (`templates/ci/README.md`, "Method integrity"), whether or not the doc names
it; in a mono-repo-for-now project, a code folder's own test starter never runs); the Glossary
architecture doc vs. the terms the code now uses.

### N.1 — Code against still-correct docs  *(notes only)*

**Do not read N.2's notes**, wherever they are, if that pass has already run.

Start from the code. Find where it diverges from a decision the doc still gets *right*, and note
each one in the report's *Code vs. still-correct docs* section. Such a finding becomes a bug or
follow-up STEP in N.3, never a doc edit that blesses the drift.

### N.2 — Docs against code  *(notes only)*

**Do not open the check-in report, and do not read N.1's notes, until your own notes are
complete.** The report holds N.1's notes. Keep yours in a file of their own in
`Upcoming Prompts/`, under the report's section names. When this pass is finished, copy them into
the report and delete the file. Every "note … in the report's section" below means that file
until then.

**Start with the mechanical pass.** From the workspace root, run
`Code/{{PROJECT}}-docs/scripts/check.sh --check-in` — it catches the *structural* drift this
substep otherwise checks by hand, and its output names each check. If the check-in is worked in a
worktree, run that copy's own `scripts/check.sh --check-in` instead: the workspace root's reads
the trunk's docs. Note every `[FAIL]` and `[WARN]` in the report's *Mechanical pass* section,
registry ones included.

Then start from the docs. Note each claim an architecture doc makes that the code no longer
bears out (a stale doc) in the report's *Architecture docs vs. code* section, and any row of
`architecture/README.md`'s index that disagrees with the docs actually present (a row per doc).
Then check the five areas below, noting what you find in each one's section of the report, except
STEP worktrees: check 11 finds those, so they are already in *Mechanical pass*. Each ends with what
to do about a finding: that is N.3's work. In N.2, note the finding and do nothing else.

**The repo registry.** `scripts/check.sh --check-in` makes three mechanical checks on
`registries/repos.yml`, and only those three.

- **The `layout:` line.** Fix each failure `check.sh --check-in` names. A missing line is a
  warning: add it, and until it is there the remote check below does not run. A `mono` registry
  with a row that has its own `remote:` is a separate repository, which a mono-repo-for-now
  project cannot hold: convert first, by `runbooks/splitting-repos.md` Case 2, which also changes
  the line to `multi`.
- **A row with no `location:`** fails the run. Ask the human where that repo lives and write it
  into the row; don't guess a path. **So does a row the doctor cannot read** — one that does not
  start with its `- name:` line; show the human that row. **A registry with no rows in it at all
  is a warning**, and that one is not a decision: every project has a row for the docs hub and one
  for `prompts/`, so one with neither has lost them — restore the rows from git history.
- **A row with no `remote:` recorded** is a warning. If the repo already has a remote, record the
  URL. If it has none, give it one — **created private**, widening being a separate decision made
  deliberately later — then push to it and record the URL, because the row records that a remote
  exists and does not prove anything was pushed to it. Or decide here that local-only is still
  fine. **Nothing records that decision**: the warning returns every check-in, which is the point.
  In the mono-repo-for-now layout only the workspace-root row is ever named — the folder rows live
  inside that one repository, so whatever backs the root up backs them up too.

**A repo missing from the registry**, or a row whose Architecture Overview entry is **absent, or
disagrees with it**, is fixed by **re-running the registration** (`runbooks/register-repo.md`),
never by editing either side by hand. An Architecture Overview with no Repos section in it has an
entry for no row at all, so every repo in the project goes back through the registration.

- **Repo READMEs** — sweep each `registries/repos.yml` row present on this machine, and let its
  README decide which case applies. Leave out the docs hub's row and `prompts/`: their READMEs are
  Throughstone's own, an upgrade replaces them, and they take no added section.
  **Stamped from `templates/repo-readme-template.md`** (`runbooks/register-repo.md` step 2 says
  how that is recognised) — review the whole file: the **Overview** still describes what the repo
  *is*, the **Setup / Running / Testing** steps still work from a clean checkout, and any
  `ARCHITECTURE.md` still matches the code and the design — or, if there is none, whether the
  repo has since grown the internal complexity that warrants one; if it has, file a follow-up
  STEP to write it.
  **Carrying a `## Role in <project>` section instead**, written in that file's own markup — review
  only that section, through to the next heading at its level, and leave the rest of the file alone;
  if the repo has an `ARCHITECTURE.md`, check it against the design too, but raise any drift in the
  check-in report rather than editing it.
  **Neither marker, or no README at all** — re-run the registration (`runbooks/register-repo.md`),
  which is safe to re-run and finishes whatever an earlier run left waiting; in the
  mono-repo-for-now layout do that only for the workspace-root row, and leave a folder with neither
  marker as it is.
- **Interface contract artifacts** — any artifact named by `architecture/*-interface-contracts.md` (OpenAPI /
  GraphQL / protobuf / event schema / JSON Schema / public package interface, etc.) still
  matches what the service, worker, CLI, library, or import/export path actually exposes. Treat a
  mismatch as a real defect (fix the contract, or file a bug if the implementation is wrong).
- **Docstrings** — spot-check that docstrings describe what the code *now does*, not what it
  was first written to do. A docstring that lies is worse than none; fix it in place (a doc
  fix, not a bug STEP).
- **STEP worktrees and merged STEP branches** — `scripts/check.sh --check-in` names, in the
  registered repos on this machine, each worktree whose STEP is `Done` or `Abandoned`, each one
  outside `worktrees/`, each one whose folder is gone, and each STEP branch another branch
  already holds (`runbooks/collaboration.md` §10, *STEP worktrees*). It cannot see a branch
  merged by squash, since no other branch holds its commits. A worktree whose STEP is `Done` and
  a merged STEP branch are cleared with the user, as `prompts/README.md` recipe step 7 says,
  forcing nothing; an `Abandoned` STEP's worktree and branch are cleared the same way, with no
  merge; a worktree whose folder is gone is forgotten with `git worktree prune`. A worktree
  outside `worktrees/` whose STEP is still running may stay where it is until its STEP closes, or
  move to `worktrees/step-NNNN/<repo>/` (in mono-repo-for-now, `worktrees/step-NNNN/`): make the
  folder above it first, since git does not (if `worktrees/` is not there yet, make it as
  `runbooks/collaboration.md` §10 says, with its `.gitignore`), then run `git worktree move` with
  that whole destination.
  The worktrees an agent tool keeps in its own `.claude/worktrees/` are named only, and left to
  that tool.

### N.3 — Apply the drift fixes

Read both passes' notes. Where N.1 and N.2 disagree about the same mismatch — one says the code
drifted, the other that the doc is stale — put it to the user, and record their ruling in the
report's *Disagreements* section. Apply everything else, and fill in each finding's Action:

- **A stale doc** → **fix the doc** and bump its Version Log (`METHOD.md` §6); if a real decision
  was made in code but never recorded, **write an ADR** (`templates/adr-template.md`) and update
  the doc to match.
- **Code that drifted from a still-correct doc** → **don't "fix" the doc to bless the drift**, and
  don't fix the code here either. File it as a bug / follow-up STEP, however small.
- **A `check.sh` `[FAIL]`** gets fixed. A `[WARN]` gets a decision rather than a reflex fix.
- **The repo registry, repo READMEs, interface contracts, docstrings, and STEP worktrees and
  branches** → as each area in N.2 says.

Then re-run `check.sh --check-in`, the copy N.2 ran. A `[FAIL]` still there gets fixed, and a new
`[WARN]` gets a decision. The remote check runs only once the `layout:` line is in.

## N.4 — Conditional coverage and the security-review gate

### Conditional-session coverage

Re-evaluate conditional architecture coverage against the system as it exists now. Enumerate
every `templates/architecture-sessions/conditional-*.md` file — do not use a hard-coded topic
list. For each template:

- Read its applicability rule and invocation. Compare the rule with the current architecture,
  implemented code, deployed surfaces, data handled, and product behavior.
- Find its latest recorded disposition. Start with the archived STEP-1 PLAN under
  `prompts/*/step-0001/` (or the in-flight PLAN in `Upcoming Prompts/` if STEP-1 is not yet
  archived), then consider later check-in reports under `reports/` and conditional follow-up STEPs. Do not
  edit archived plans or reports; this check-in report records the new current disposition.
- Confirm that an applicable conditional has a completed output architecture doc, or that
  the latest `Deferred` / `N/A` reason remains valid.
- If the conditional now applies but was never run, its old reason is no longer valid, or
  its existing doc needs a material re-interview rather than an ordinary drift correction,
  first check for an existing `Planned` or `In progress` follow-up for the same template.
  Report and retain that STEP if one exists; do not create a duplicate. Otherwise add a
  **separate follow-up STEP** to `prompts/STEP-index.md` for that conditional. Record which
  earlier assumption changed. Title the row `Conditional session: <topic>` so the
  next-action resolver prioritizes it before ordinary planned implementation work. Do not
  run the architecture interview inside the check-in.

For the shape of a conditional follow-up STEP, see `METHOD.md` §4, "Adding a session".

### Security-review gate

Read `registries/security-reviews.yml`, then check each level against its own "Run S0 / S1 / S2"
list in `runbooks/security-review.md`.

If a review is due, add a separate STEP for it; do not run S1 or S2 inside this check-in. Use a
**Security Baseline STEP** for S0, a **Security Review STEP** for S1, and a **Security Audit
STEP** for S2.
Update `registries/security-reviews.yml` only when a review actually runs.

## N.5 — Risks and debt

Review `registries/risks.yml`. For every open or monitoring item, decide whether the revisit
trigger has fired, the severity/owner still matches reality, and the documents its `refs:` entries
point to still exist and still explain the risk. Close items that are mitigated, update stale rows,
create missing source artifacts, and file follow-up STEPs for anything whose trigger has fired or
whose severity is no longer acceptable.

## N.6 — The project's own working docs

- **Runbooks** — read each runbook the project filled in or added against the current
  architecture and deployment: its steps still work, and the commands, paths and services it names
  still exist. Fix a stale step in place (a doc fix, not a bug STEP). Throughstone's own procedure
  runbooks, such as this one, change when the project upgrades, not here.
- **Rules for agents** — read every rule in `rules.md`, and in the rules section of root
  `.throughstone/local-user.md` on this machine. Check that each still applies, still says why,
  hasn't passed its until date, its facts are still true, and it isn't being applied wider than
  its words. In `AGENTS.md`, `METHOD.md` and `prompts/README.md`, read what changed since the last
  check-in, and flag any project rule added there, since it belongs in `rules.md`. Ask the user
  whether rules have piled up anywhere else, such as a tool's memory; if so, run
  `runbooks/gather-agent-rules.md`. List what fails in the check-in report with a recommendation;
  change, move or remove a rule only on the user's yes. A rule you move keeps its date and whose
  message it was where those are known; otherwise it gets today's date and "confirmed at
  check-in".
- **The local profile's paragraphs** — while root `.throughstone/local-user.md` is open, compare
  the paragraph under each of its two values with the one `CALIBRATION.md` gives for that value.
  Replace a paragraph that is missing, describes a different value, or no longer says the same
  thing; leave one that is close enough. Change nothing else in the file, and tell the user in one
  line what you did.
- **Coding standards** — ask the user whether any need a review, and review the ones they name
  against the current stack and code.
- **Notes** — go through `notes.md` with the user: remove what's done or no longer wanted, and
  turn open work that's ready to plan into a STEP.

## N.7 — Tests and periodic audits
- Run **every** test suite — in every repo or code folder you can reach — and name any you can't,
  so a partial sweep reads as partial rather than as clean.
- Record the result: pass/fail counts, anything skipped, and coverage if you track it. Put
  durable test-result or coverage-report details under `reports/test-results/` and summarize the
  important outcome in the check-in report.
- Any failure is a finding for this check-in — fix it here if small, or file it as a bug
  STEP if not.
- Ask the user which periodic audits or rotations to run with this check-in: the dependency audit
  (`runbooks/dependency-supply-chain.md` Parts 2–3), the secrets rotation
  (`runbooks/secrets-rotation.md` Part 1), and any the project's own docs add. Run the ones they
  choose and record each one's result in the report; name the others as not run. What an audit
  finds in code or CI is filed as a bug or follow-up STEP, not fixed here.

## N.8 — Close-out
Fill in the report's Carry-Forward and Summary. Then apply any doc fixes still outstanding
(Version Logs bumped), add any new ADRs to `adr/README.md`, add any bug or conditional follow-up
STEPs the check-in spawned to `prompts/STEP-index.md`, archive the thin check-in PLAN under
`prompts/` like any other completed STEP, and then mark the check-in STEP `Done` in the index.

**Then schedule the next one.** Ask the user when it should be. They answer in their own terms;
turn that into a STEP number or a date and write it into `overview.md`'s
`<!-- NEXT-CHECK-IN: … -->` line, replacing whatever is there, and write the same STEP number or
date into the report's Summary. If they don't answer, don't invent a date: leave the line as it
is, say in the Summary that the next one isn't scheduled yet, and tell them it is still waiting
on them. Then merge the check-in's branch into the trunk and clear it away, as every STEP's
close does (`prompts/README.md`, recipe step 7).
