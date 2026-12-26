# Prompts

This is where the project's roadmap and archived STEP plans/prompts live — the record of
*how* the project was built, STEP by STEP. See `Code/{{PROJECT}}-docs/METHOD.md` for the
full method; this README covers the conventions here and the recipe for adding a STEP.

**Licensing:** project-authored roadmap and prompt content follows the posture recorded in the
docs hub's `.throughstone/project-license`. Open-source projects carry that selected project
license in this repository's root `LICENSE`; proprietary projects intentionally do not. A missing
open-source `LICENSE` is an error, not a change of posture. Retained Throughstone-authored seed
content and conventions remain under BSD-3-Clause; see `LICENSE-THROUGHSTONE` at this repository's
root. The two scopes describe different material and neither replaces the other.

**`prompts/` is project-wide** — every STEP is recorded here once, wherever the code it
touches lives. It is **history** (never rewritten); the docs hub (`Code/{{PROJECT}}-docs/`)
is **state** (kept current). Where `prompts/` sits follows the layout: in a multi-repo
project it is its own repo at the workspace root; in mono-repo-for-now it is a folder inside
the root repo (`Code/{{PROJECT}}-docs/METHOD.md` §7). `Upcoming Prompts/` is a workspace
folder for the in-flight STEP, not generally a repo (see
`Code/{{PROJECT}}-docs/METHOD.md` §5).

## Layout

```
prompts/
├── README.md          ← this file (conventions + authoring recipe)
├── STEP-index.md      ← the living roadmap: every STEP, status, scope. Start here.
└── 001-<phase-name>/  ← Phase 1, created when STEP-1 is archived; STEPs land here.
    ├── README.md      ← per-phase summary table
    └── step-NNNN/     ← one folder per completed STEP: its PLAN + all substep prompts
```

The STEP you're *currently* working on lives in `Upcoming Prompts/` (at the workspace root) as
**loose files** — the PLAN, its substep prompts, and any review doc, named per the conventions
below. There's no `step-NNNN/` subfolder while it's in flight; on completion you **gather those
files into a new `step-NNNN/` folder** in the right phase here (see the recipe, step 7).

## Conventions

- **STEP numbers are global** and never reset. Phase 3 might open at STEP-87.
- **Phase folders:** `NNN-kebab-name/` (`001-mvp/`, `002-public-beta/`).
- **STEP folders (archived):** `step-NNNN/`, four-digit zero-padded (`step-0001/`, `step-0087/`).
- **Filenames** are preserved from when they were written:
  - PLAN: `{{PROJECT}}-STEP-N-PLAN.md`
  - Substep prompt: `{{PROJECT}}-STEP-N.M-PROMPT.md` (fractional substeps like `5a` are fine)
- Each phase folder keeps a `README.md` summary table (from
  `Code/{{PROJECT}}-docs/templates/phase-readme-template.md`), updated by hand as STEPs complete.
  Every phase folder — Phase 1 included — is created when its first STEP is archived, named
  `001-<phase-name>/` for the chosen phase (the kebab of the `## Phase 1 — <name>` heading in
  `STEP-index.md`); create its `README.md` from the template at that point.

## From architecture to implementation

The implementation STEPs aren't invented one-by-one from a blank index. After STEP-1's
Cross-Cutting Review passes, run the **implementation planning session**
(`Code/{{PROJECT}}-docs/templates/planning-session.md`, *"run the planning session"*): it
reads the locked architecture and **outlines all the Phase-1 implementation STEPs** into
`STEP-index.md` — a short (2–3 sentence) scope each, in dependency order. It stops there: no
PLANs, no substep prompts. From then on you build the STEPs one at a time, authoring each
STEP's PLAN and any substep prompts with the recipe below **when you start that STEP**. Starting a
STEP means planning it, then stopping for approval before any substep runs.

The outline also interleaves **Check-in STEPs** — asked for, not calculated: the planning
session asks where they belong and records the first one in `Code/{{PROJECT}}-docs/overview.md`'s
`<!-- NEXT-CHECK-IN: … -->` line. Each is titled `Check-in` in the index (a scope may follow,
e.g. `Check-in: phase 1`) and is a full STEP that runs
`Code/{{PROJECT}}-docs/runbooks/check-in.md` (reconcile docs vs. code both ways, re-check
conditional-session coverage, review accepted risks/debt in
`Code/{{PROJECT}}-docs/registries/risks.yml`, and run every test suite). Its completed
report is written under `Code/{{PROJECT}}-docs/reports/`; the archived STEP folder here keeps
the thin PLAN. The agent proposes one when the scheduled point is reached
(see `Code/{{PROJECT}}-docs/METHOD.md` §5).

## When not to add a STEP

Not every ticket, bug fix, or small feature needs this recipe. If the work is small,
well-understood, low-risk, and does not change architecture, public contracts, data model,
security posture, deployment behavior, multiple repos, or accepted risk/debt, use the team's
normal issue, branch, PR, test, and commit flow. Reference any external ticket in the branch,
PR, or commit message instead of reserving a STEP number.

Add or promote to a STEP when the work needs planning context, sequencing, coordination,
cross-repo handling, architecture/doc review, or a durable record that a fresh agent or
teammate will need later.

## Recipe: adding a new STEP

> **Write the PLAN and all its substep prompts in a single chat.** One session that holds
> the whole STEP in mind produces coherent substeps. Then, **while executing** the
> substeps, expect to revise later ones: decisions made in an earlier substep often change
> what a later substep should do. Update those prompts (and the PLAN) as you go — they
> should reflect current intent, not the original guess.
>
> STEP planning is an interactive discussion. Confirm the scope before drafting, ask for
> clarification whenever the work is ambiguous, and when a decision is needed offer
> appropriate options with pros and cons and your recommendation rather than forcing the user
> to start from a blank page.
> A whole-STEP command such as **"run STEP 6"**, **"run STEP-6"**, **"start STEP 6"**,
> **"kick off STEP 6"**, or **"do STEP 6"** means **write or revise this STEP plan and its
> substep prompts, then stop for approval**. It is not permission to execute the substeps.
> For thin STEPs (step 5 below says which), write the thin PLAN and record the runbook/session
> substeps instead of authoring normal substep prompts; still stop for approval before running
> the runbook or session.
> Substep execution requires an explicit substep command such as **"run substep 6.1"**.
> Read both values in root `.throughstone/local-user.md` (the main checkout's, when you work in a
> worktree): **Experience level** sets how much
> technical background you can assume, **Elaboration** sets how much reasoning comes
> with a decision. If the file is missing or either value isn't one of the listed answers,
> ask the two local-profile
> questions from `Code/{{PROJECT}}-docs/BOOTSTRAP-PROMPT.md` Stage 0, create/update the file,
> and continue.
> An explicit chat instruction overrides the profile for the current session only.

1. **Reserve the number in the index.** Look up the STEP in `prompts/STEP-index.md`. If it's
   not there, add a row — and that row *is* the number reservation: take `max + 1` and add the
   row on the trunk, never a `step-NNNN` branch, **before** branching or writing. In a team,
   follow `Code/{{PROJECT}}-docs/runbooks/collaboration.md` §2.
2. **Confirm scope** with the user before writing anything — a STEP is a real commitment.
   Ask clarifying questions where the planned work, dependencies, repo ownership, or order
   are uncertain. When there are real alternatives, present appropriate options with pros
   and cons and let the user choose or adjust. Work the STEP on a branch named
   `step-NNNN-short-name` (the same name in every repo it touches). Working it in git worktrees,
   so it can run beside other STEPs, is optional. If you do,
   `Code/{{PROJECT}}-docs/runbooks/collaboration.md` §10 (*STEP worktrees*) says where they go.
   If `Code/{{PROJECT}}-docs/overview.md`'s `<!-- ACCEPTANCE-CRITERIA: … -->` line reads `on`,
   also judge whether this STEP changes what a user sees or does, and tell the user which way you
   went; they can overrule you. If it does, agree its **acceptance criteria** with them: numbered
   `AC1`, `AC2`, …, each one thing a user can observe, in Given/When/Then where a precondition
   matters. `off`, or no line, means no criteria, and a thin STEP (step 5) never has them.
3. **Plan the tests before finalizing the substeps.** Read the Test Strategy architecture doc
   (`Code/{{PROJECT}}-docs/architecture/*-test-strategy.md`) and decide which test tiers this
   STEP needs: unit, integration, API/contract, end-to-end, security/authorization,
   migration/data, performance, or another project-specific tier. Assign those tests to the
   substeps that create or change the relevant code, and name the final command or CI gate that
   must pass at the end of the STEP. Decide whether tests run as each substep completes or in a
   dedicated final verification substep; both are valid, but the PLAN must say which one this
   STEP uses. If a code-changing substep does not need tests, state the reason in that substep
   instead of leaving the gap implicit. Give each acceptance criterion a test and cite its number
   in that test's Test plan row, or say why it has none.
4. **Write the PLAN** from `Code/{{PROJECT}}-docs/templates/step-plan-template.md`: motivation,
   any acceptance criteria, locked decisions (reference the ADRs/architecture docs it must
   respect), the substep table, test plan, ground rules, and a definition of done. Save it in
   `Upcoming Prompts/`.
5. **Write the substep prompts** from `Code/{{PROJECT}}-docs/templates/substep-prompt-template.md` —
   one per substep, each self-contained (runnable cold in a fresh chat). Author these in
   the same chat as the PLAN. Each code-changing substep's Verification section names the
   relevant tests to create or update and either the exact test command(s) to run before marking
   the substep done or the final verification substep/command that will run them before the STEP
   closes.
   **Thin STEPs are the exception — you author no substep prompts for them.** A STEP is thin
   when its substeps are already defined by a file the method ships: the PLAN points at that
   file and names them, and their status is recorded in the PLAN like any other substep. Two
   families, rather than a list to keep up to date:
   - **Runbook-driven.** `Code/{{PROJECT}}-docs/runbooks/README.md` marks which runbooks are
     STEP-shaped — that list is the one to check. The runbook defines the substeps, including
     how many: the check-in has eight, a repository split has as many as that split's
     shape needs.
   - **Session-driven**, where the substeps are architecture sessions in
     `Code/{{PROJECT}}-docs/templates/architecture-sessions/`. The architecture STEP-1 is the
     large case — its substeps are the interview sessions chosen at kickoff, and their status
     stays in `prompts/STEP-index.md`, where the resolver reads it. An adoption keeps that status
     in its STEP-1 PLAN until it lands (`Code/{{PROJECT}}-docs/RETCON-PROMPT.md`). A **late
     conditional-session follow-up** is the small one: a single substep pointing at the
     applicable `conditional-*.md` file, recording its exact by-name invocation and the assigned
     output-doc number. Don't copy a session into a new prompt. Give that STEP's index row the
     title `Conditional session: <topic>` so the resolver runs it before ordinary planned
     implementation work.
6. **Check the PLAN before anyone builds from it**, unless the STEP is thin (step 5). This
   **consistency check** reads two ways. Outward: compare the PLAN and its substep prompts with
   every ADR, architecture doc (the Test Strategy included) and
   `Code/{{PROJECT}}-docs/registries/risks.yml` row that bears on the STEP's area, not only
   those the PLAN cites. Inward: each prompt produces what the substep table says, in the order
   its dependencies allow, and every code-changing substep and acceptance criterion has its Test
   plan row or a stated reason for none. Fix your own slips in the draft and list them for the
   user. A **conflict**, where the PLAN works only by going against a decision already made, is
   the user's call: change the PLAN, supersede the decision with a new ADR, or accept it as a
   risk in that register. Finding nothing is a result too, so say so.
   Then **update `prompts/STEP-index.md`**: set the STEP's status. Present the PLAN, the substep
   list and what the check found to the user and **stop for approval** before running any
   substep. Do not continue from planning into execution unless the user explicitly asks for a
   specific substep, e.g. `run substep N.1`.
7. **On completion:** commit any of the STEP's work not yet committed, then run the STEP's
   review — your team's standard **PR / code review** (the method doesn't redefine it), plus
   the doc-drift check and, for a STEP that changes code and isn't thin, the **gap check**.
   Compare what was built with the PLAN — its motivation, any acceptance criteria, locked
   decisions, each substep's *Produces* and the test plan — and sort every difference into one
   of four kinds: **missing** (planned, not built), **partial** (begun, not finished),
   **contradicts** (built differently from the PLAN or a decision it locks) and **unrequested**
   (built, never asked for). Show the user each gap with the substep you would add for it. Add
   only the ones they choose, to the end of the PLAN's substep table as `Planned`, each with its
   own prompt (step 5); unrequested work they keep is recorded in the PLAN instead. Finding no
   gaps is a result too, so say so. When the added substeps are done, run the review again. Then
   **gather the STEP's files (PLAN + any substep prompts + review) from `Upcoming Prompts/`
   into a new `step-NNNN/` folder** in the phase folder here and mark it **Done** in the index. (If this is the phase's
   first archived STEP the phase folder won't exist yet — create `001-<phase-name>/` and its
   `README.md` from `phase-readme-template.md` first, naming it for the chosen phase; see
   Conventions.)
   (STEP-1's review is the Cross-Cutting Review; a Check-in STEP is its own review.)
   Then merge the STEP's branch into the trunk in every repo it touched (by PR, if that is how
   your project merges). Merge in the main checkout (after a PR merge, pull the trunk there
   instead), checking out the trunk there first if the STEP was worked in it; never check out
   the trunk inside a worktree. Then clear the STEP away in each repo, forcing nothing:
   - **Its worktree, if it had one.** Run `git status --ignored` in it and ask the user about
     anything listed that can't be rebuilt, such as a `.env` or a local database, because removing
     a worktree deletes its ignored files without asking. Then, from the main checkout, run
     `git worktree remove` on it. Git refuses while the worktree holds uncommitted changes or
     untracked files: show those to the user, and never use `--force`. A worktree an agent tool
     made for itself is left to that tool, and its branch with it: git deletes no branch that a
     worktree still has checked out, even with `-D`.
   - **Its branch.** In the main checkout, on the trunk, run `git branch -d step-NNNN-short-name`.
     Git deletes it only when its commits are also on the remote branch it tracks or, if it
     tracks none or that branch is gone, on the trunk; so after a squash merge it refuses a
     branch that was never pushed or whose remote branch was deleted. If git refuses, show the
     user what is on the branch, and delete it with `-D` only on their yes.
     Branches on the remote follow your host's own settings.

   Then delete the `worktrees/step-NNNN/` folder if one is left, now empty. The main checkout is
   on the trunk, where the next STEP starts. Then tell the user
   the next action via the next-action resolver (`Code/{{PROJECT}}-docs/METHOD.md` §10) — and
   say so as well if a **Check-in STEP** is due, which is a proposal beside the next action
   rather than the next action itself (§10 rule 7).

> **Multiple contributors** all append to `prompts/` (it's shared history, never rewritten).
> Archived `step-NNNN/` folders are write-once, so they don't conflict; the only shared files
> several hands touch are the phase `README.md` and `STEP-index.md` — edit **only your own
> rows** and never re-sort. See `Code/{{PROJECT}}-docs/runbooks/collaboration.md`.
