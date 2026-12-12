# {{PROJECT}} — Implementation Planning Session

> **How to run:** Once the architecture STEP (STEP-1) is complete and its
> Cross-Cutting Review is clean, tell your agent *"run the planning session"*. Like the
> architecture sessions it's an interview — it turns the locked architecture into the
> **implementation STEPs** that build the target phase — **Phase 1 on a new project**. It only **outlines** them — a short scope
> each. Authoring the first STEP's PLAN and starting to code is the *next* action, in a fresh
> chat (see "Next" below).
>
> Reads **all** of `architecture/*` (especially the Phasing & Roadmap architecture doc
> `architecture/*-phasing-roadmap.md`, the Architecture Overview architecture doc
> `architecture/*-architecture-overview.md`, and the Interface Contracts architecture doc
> `architecture/*-interface-contracts.md`), `adr/*`, anything still live in `inputs/` (point-in-time
> specs or prior docs you provided — e.g. a protocol spec the build must satisfy; skip
> `inputs/archive/`, and where an `architecture/` doc already covers an input, that doc wins),
> `prompts/STEP-index.md`, `registries/repos.yml`, `registries/risks.yml`, and the Open Questions in
> STEP-1's review summary (`prompts/001-<phase-name>/step-0001/{{PROJECT}}-STEP-1-REVIEW.md`, if
> there is one). Plan any rework the Cross-Cutting Review recorded in those last two as STEPs.
> **Calibrate to the local user profile.** Read both values in root `.throughstone/local-user.md`: **Experience level** sets how much technical background you can assume, **Communication style** sets how much reasoning comes with a decision. They are independent — Level 3 + Explanatory is ordinary. Lead with a recommended default at every level. If the file is missing or either value isn't one of the listed answers, ask the two local-profile questions from `BOOTSTRAP-PROMPT.md` Stage 0, write it, then continue; an explicit chat instruction overrides the profile for this session only. Treat any confusion or request to clarify — in any words, not just those — as a cue, answer in kind, and tell the user up front they can ask. (See `METHOD.md` §4, "Calibrating to the user's experience level".)

## About {{PROJECT}}
{{PROJECT_DESCRIPTION}}
<!-- init.sh fills this from the one-line description given at setup. Running standalone? Read
     overview.md first. -->

## Why this session matters
STEP-1 leaves you with a coherent architecture but no path into code. The instinct is to
"just start building" — which is how the carefully-phased design gets ignored and the work
sprawls. This session does the bridge deliberately: it reads what the architecture
committed to for **the target phase** and lays it out as an ordered list of buildable STEPs — a short
outline each, not a detailed plan. It's the gate between "we know what to build" and "we're
building it."

It is **re-runnable** (in the spirit of `METHOD.md` §4 — here it revises the STEP outline,
not an architecture doc). Run it once now to lay out the target phase's STEPs; re-run it when the
architecture changes and the remaining STEPs need re-planning.

On a re-run, preserve roadmap history: never renumber or delete an existing STEP, and do not
rewrite `Done` work. Reconcile the remaining rows instead — update still-valid `Planned`
scopes, mark a reserved row `Deferred` or `Abandoned` when appropriate, and append genuinely
new work at `max + 1`. If a changed decision affects an `In progress` STEP, revise that
STEP's PLAN with its owner rather than silently replacing its index row.

## How this session works
- One decision at a time; show options where useful; **wait** for the answer.
- When a decision is not obvious, offer plausible options with pros and cons.
  Ask clarifying questions instead of guessing, and use both saved values in root
  `.throughstone/local-user.md` unless the user gives an explicit instruction for this
  session.
- **Target the first uncompleted phase** — the lowest-numbered roadmap phase whose STEPs
  aren't all complete (from `prompts/STEP-index.md` and the Phasing & Roadmap doc),
  **defaulting to Phase 1 on the first run**. A re-run after that phase is done targets the
  next; everything below plans that one phase — **the target phase**.
- Pull the target phase's scope from the Phasing & Roadmap architecture doc
  (`architecture/*-phasing-roadmap.md`) and the component
  boundaries from the Architecture Overview architecture doc
  (`architecture/*-architecture-overview.md`), plus the contract policy from
  `architecture/*-interface-contracts.md`. Don't re-litigate architecture here — if a
  decision feels wrong, that's a signal to **re-run the relevant session**, not to decide it
  in passing.
- Keep STEPs **small and runnable** — each should be completable and reviewable on its own.
  Push back on a STEP that's really three STEPs.
- **This session only outlines — it writes no code and no detailed plans.** The output is
  the *list* of the target phase's implementation STEPs, each in a couple of sentences. Each STEP's
  detailed PLAN, substeps, and definition of done are written **later**, when you're about
  to run that STEP (`prompts/README.md` → "Recipe: adding a new STEP"; `METHOD.md` §5).

## What to work through (with the user)
1. **Repo scaffolding.** For each repo the Architecture Overview architecture doc
   (`architecture/*-architecture-overview.md`) / `registries/repos.yml` names, two questions, in
   order.

   **Is it already registered?** A `registries/repos.yml` row naming that repo means it is
   already recorded — `runbooks/register-repo.md` maintains that row and its Architecture Overview
   entry — so there is nothing to do here, whether or not it is cloned on this machine. On an
   ordinary greenfield first run nothing is registered and every repo falls through to the next
   question; on a **re-run**, this is what stops a repo an earlier run created or took on from
   being proposed again.

   **Otherwise: is there already a repository at that location?** The location is the path this
   repo would occupy — its `Code/*` sibling by default (`METHOD.md` §7), or wherever the user
   tells you it already lives. Ask whether that path is the **root of a repository**, or just a
   directory inside one — a component folder in a mono repo is the latter; a repository that
   happens to sit inside another's work tree is still the former, and one with **no commits yet**
   is an empty slot rather than somebody's work, so treat it as absent. **A real repository with a
   thin README is still a repository**, and scaffolding over it would write into somebody's work.

   **No — create it.** The usual case on a first run. **If the path already holds files this
   project did not put there, stop and settle that with the user rather than scaffolding into
   it.** Otherwise the first implementation STEP is almost always *"scaffold the repos and the
   skeleton"*. Where **Inherited code** below has put a baseline check-in ahead of it, that
   check-in goes first and this STEP follows it. Scaffolding means: create each new code repo with
   its README stamped as `runbooks/register-repo.md` step 2 says, wire up the chosen stack, CI,
   and the environment/secrets baseline from the Environments architecture doc, plus any
   interface contract artifact placeholders or repo-local contract files named in the Interface
   Contracts architecture doc — including copying `templates/env-example.txt` into each new code
   repo as its `.env.example`, and adding a **stack-appropriate `.gitignore`** to each new code repo
   (language/build artifacts — `node_modules/`, `__pycache__/`, `target/`, `dist/`, … — plus
   the `.env`, `.env.*`, `!.env.example` and `.secrets` lines so local secrets never get committed,
   and the `**/.claude/*.local.json`, `**/.claude/#*#` and `**/.claude/*~` lines so per-machine
   agent config does not get committed either). Apply the project-license posture too: run
   `Code/{{PROJECT}}-docs/scripts/apply-project-license.sh <new-repo-path>` for every new code
   repo (`runbooks/register-repo.md` step 3). Repository visibility is decided on its own, not read
   off the license. Where a new code repo is given a remote, create it **private** — widening is a
   separate decision, made deliberately later under the rule at the end of this item, and when it
   comes up, say plainly that publishing a proprietary repo makes its source visible without
   granting open-source reuse rights.
   **Each repo's README isn't just stamped — its role one-liner and Overview get filled in**
   (what the repo is and the slice of the system it owns); a repo isn't scaffolded until it can
   explain itself.

   **Yes — it is registered instead of scaffolded.** **No stack wiring, no CI, no `.env.example`,
   no `.gitignore` block and no project `LICENSE`** go into it — it is an existing repository, not
   an empty slot to scaffold into. What does land there is the register action's call, not this
   step's.

   **Both branches end at the one register action** (`runbooks/register-repo.md`), which writes
   the row and the Architecture Overview entry — attempting both, rolling back neither, reporting
   whatever did not land — and is safe to re-run. **That is a STEP's work, not this session's** —
   the action writes on that STEP's branch, and this session writes nothing but the STEP-index
   rows and `overview.md`'s `NEXT-CHECK-IN` line. Here you decide which repos are on which branch
   and say so in the outline of the STEP
   that takes them on; **if any repo needs creating or registering, make sure this phase has a
   STEP that does it** — a later phase that only extends what already exists may have no
   scaffolding STEP to inherit the work.
   Confirm the repo list with the user: which are new, which already exist, and name any you
   could not reach.
   The rule works the same for every repo on that list, new or already there.
   **Making a repo public takes an explicit instruction from the user naming that repo** — a
   license, a public sibling repo, a remote, or a project that calls itself open source is not
   that instruction, and neither is silence. Publishing cannot be taken back: a later
   visibility change does not recall what was already copied.
2. **Inherited code.** Item 1 has established which repos already existed. Settle the part it does
   not answer, by asking rather than working it out: **is any of the code this phase builds on
   code this project did not write, that no check-in has yet run over?** The user knows — whether
   a repo was taken on rather than created, whether the project was set up around a codebase that
   was already there, and what has been run over it since. Don't reach for
   `registries/repos.yml` to answer it; how a repo arrived is not what decides this, and on the
   path where this session is what takes a repo on, nothing has been recorded yet anyway. On an
   ordinary first run nothing is built and the answer is no; ask anyway. After an adopted baseline,
   STEP-1's session rows in the index stay `Planned` by design (`RETCON-PROMPT.md`, the land): leave
   them, and give no STEP the job of changing them.

   **If the answer is yes, that code gets a baseline check-in before anything is built on it.**
   STEP-1 writes documents and runs nothing, so the architecture describes a baseline nobody has
   checked. Title the row `Check-in: baseline` — the same `Check-in` prefix the periodic check-ins
   below use — and give it the ordinary job: `runbooks/check-in.md`, once, end to end, **both**
   substeps. Nothing about that runbook changes here, a failing inherited suite included.

   Place it at the **front** of this phase's STEPs — ahead of the scaffold STEP, so the suite is
   measured on the code as you took it on.
3. **The implementation STEP sequence.** Propose all the target phase's STEPs in dependency order —
   **build or extend what this milestone needs, given what already exists.** On an ordinary first
   run nothing is built yet, so scaffolding and the core data layer come first and you build
   outward from there; that's the usual case, and the typical shape is (a baseline check-in from
   **Inherited code**, where there is one, slots in at the front):
   - **Scaffold** — repos, skeleton, CI, local run + the env/secrets baseline.
   - **Core data layer** — the data model from `architecture/*-data-model.md` made real (schema,
     migrations, access layer).
   - **One STEP per core capability** — each target-phase capability from the phase plan, built
     against the data layer and component boundaries.
   - **Integration / end-to-end** — wire the capabilities together; the launch-criteria
     path from the phase plan works end to end.
   On a **re-run**, a later phase whose scaffold and core data layer already exist, or a first run
   against a codebase that was already there, start
   from what's built and plan the STEPs that **extend** it, rather than re-scaffolding or
   rebuilding what's already there. Adjust to the actual project. Each STEP gets a
   global STEP number (continuing from STEP-1).
4. **Interleave check-in STEPs.** Ask the user directly, with the STEP list in front of them:
   *"after which of these should we stop and do a health check?"* Recommend one about every
   20 STEPs if they have no view, and place each at a sensible breakpoint — after a capability
   lands, not mid-feature — rather than mechanically on a count. A check-in STEP runs
   `runbooks/check-in.md` (doc-drift reconciliation, conditional-session coverage, accepted-risk
   review, and a full test run). Title each row `Check-in` (a scope may follow, e.g.
   `Check-in: phase 1`). For a target phase with only a handful of STEPs, one check-in near the
   end (or none) is fine; use judgment.

   **Then write the first one into `overview.md`'s `<!-- NEXT-CHECK-IN: … -->` line** — the STEP
   number you just placed it at. That line is the record of when a check-in is due
   (`METHOD.md` §5). It matters most on a **re-run**: a line still naming a check-in the project
   has already worked past reads as due on every run until someone moves it.
5. **Outline each STEP — briefly.** For each STEP (including the check-ins), a short outline:
   what it delivers and how it depends on the others. Roughly **2–3 sentences each** — a
   guideline, not a rule. Don't write the detailed plan, the substeps, or the definition of
   done here; those come when the STEP is started.
6. **Ask about acceptance criteria.** A STEP that changes what a user sees or does can state that
   behaviour in its PLAN before the design, as numbered acceptance criteria that its tests and
   its review check against (`prompts/README.md`, step 2 of the recipe). Ask the user whether
   this project wants them. Suggest yes for any project that has or will have users other than
   its author, even if it has none yet; suggest no only for a personal project. With `on`, the
   agent judges each STEP when it plans it and says which way it went; with `off`, PLANs never
   have them.
   Write the answer into `overview.md`'s `<!-- ACCEPTANCE-CRITERIA: … -->` line, adding the line
   below `NEXT-CHECK-IN` if it isn't there.

**Testing note.** When a planned STEP clearly creates a new test surface (API, user flow, data
path, integration boundary, migration, authorization rule, or performance-sensitive path),
mention the expected test tier in the STEP outline. Keep this at the outline level; the
detailed test plan belongs in the STEP PLAN when that STEP starts.

## Output
- **Update `prompts/STEP-index.md`:** add a row for every implementation STEP of the target phase —
  global STEP number, title, status `Planned`, and the short (2–3 sentence) outline as its
  scope — in dependency order after STEP-1. **That list, and the `NEXT-CHECK-IN` and
  `ACCEPTANCE-CRITERIA` lines items 4 and 6 write into `overview.md`, are the whole
  deliverable.** On a re-run, follow the history-preserving rules above instead of adding
  duplicate rows.
  - *In a team:* this batch is a number reservation like any other
    (`runbooks/collaboration.md` §2) — commit it on the shared trunk and push. If the
    push is rejected, move the **whole block** above the new `max` (not just one row), re-scan
    for duplicate numbers, and push again.
- **Then stop.** Don't create any PLAN or substep-prompt files. When the user is ready to
  build, they start the first STEP — and *that* is when its PLAN and any substep prompts get
  authored, per `prompts/README.md`. Starting that STEP still stops after planning; substeps
  run only after explicit approval. Re-run this session if the outline needs revising as the
  project learns.

## Next
The outline **is** the deliverable — author no PLANs here. Once the rows are in
`prompts/STEP-index.md`, tell the user the next action: **start a fresh chat** and start the
lowest-numbered `Planned` implementation STEP, authoring its PLAN and any substep prompts via
`prompts/README.md` ("Recipe: adding a new STEP"), then stopping for approval before any
substep runs. See the next-action resolver
(`METHOD.md` §10).

Start by reading the Phasing & Roadmap architecture doc (`architecture/*-phasing-roadmap.md`), the Architecture Overview architecture doc
(`architecture/*-architecture-overview.md`),
and the Interface Contracts architecture doc (`architecture/*-interface-contracts.md`), then
work through the points above with the user.
