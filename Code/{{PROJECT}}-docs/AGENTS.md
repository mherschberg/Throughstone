# {{PROJECT}} — Agent Context

> **Canonical** context for any AI agent working in this project. The `CLAUDE.md` and
> `AGENTS.md` pointers at the workspace root point here. Tool-agnostic: Claude Code,
> Codex, and others read this convention. **New session? Start with
> "First action — kickoff or resume?" just below.**
>
> **Paths in this file are relative to the workspace root** (the folder that contains
> `Code/` and `prompts/`) — that's where your agent runs, so every path below can be used
> as-is. Other documents in the docs hub write some paths relative to the hub instead:
> `Code/{{PROJECT}}-docs/METHOD.md` §7, "Path conventions in docs", is the rule.

## First action — kickoff or resume?
**Before doing anything else, decide which mode you're in** by reading the `PROJECT-STATUS`
marker near the top of `Code/{{PROJECT}}-docs/overview.md` (the `<!-- PROJECT-STATUS: … -->`
line). It has one of three values:

If `Code/{{PROJECT}}-docs/overview.md` does not exist, this is still the uninitialized
template/download; tell the user to run `./init.sh` first, then come back with *"Read
AGENTS.md and follow it."*

- **`not-started` → Kickoff mode.** The project hasn't been bootstrapped yet. **Begin the
  kickoff now without waiting to be asked**: read `Code/{{PROJECT}}-docs/BOOTSTRAP-PROMPT.md`
  and follow it from Stage 0. Greet the user briefly, create/update root
  `.throughstone/local-user.md` from the local-profile questions, and — since `Code/{{PROJECT}}-docs/overview.md`
  is still the empty template — **draft the project brief with them in chat** (a couple of
  questions, then you write the first paragraph or two into
  `Code/{{PROJECT}}-docs/overview.md` for review; seed it from the one-line description in
  *What is {{PROJECT}}* below). The user should not have to pre-write `Code/{{PROJECT}}-docs/overview.md` or paste a
  kickoff command. The bootstrap flips the marker to `kickoff-complete` when it finishes.
- **`retcon` → adopting an existing codebase.** The project is being adopted from an
  existing codebase, not designed from scratch. **Do not run the greenfield kickoff.** Read
  `Code/{{PROJECT}}-docs/RETCON-PROMPT.md` and follow it: it is a single PLAN-driven resolver
  over the in-flight **STEP-1 PLAN** (`Upcoming Prompts/{{PROJECT}}-STEP-1-PLAN.md`, a stub
  seeded by `init.sh` whose substeps are the inventory work) — resolve its **lowest open
  substep**. Instead of interviewing the architecture cold, retcon reverse-engineers the
  baseline *from the running code* (inventory → recon map → confirm, then harvest→confirm each
  session). `RETCON-PROMPT.md` flips the marker to `kickoff-complete` when the baseline lands;
  from that instant this is ordinary {{PROJECT}} and resumes from `prompts/STEP-index.md`.
- **`kickoff-complete` → Resume mode.** Kickoff (or a completed retcon adoption) already
  happened. **Do not re-run kickoff.**
  Pick up the next action via the next-action resolver (`Code/{{PROJECT}}-docs/METHOD.md` §10): **run
  `./doctor.sh status` (or `Code/{{PROJECT}}-docs/scripts/status.sh`)** — it resolves §10 mechanically from disk and
  prints where you are, the next action, and when the next check-in is due. Read
  `prompts/STEP-index.md` to confirm (and for the sub-STEP detail the script doesn't carry —
  the in-flight PLAN in `Upcoming Prompts/`), then tell the user what's next. If the script
  isn't available (no shell), fall back to reading the index and applying §10 yourself.

(If the marker is missing entirely — marker loss/corruption —
**ask the project's human which mode this is. Do not infer it from the files.** Tell them the
`PROJECT-STATUS` marker is missing, and ask which of the three this project is — by which door it
came through, not by how far along it feels: a **new** project whose kickoff has not run yet
(`not-started`); a project **adopting an existing codebase**, at any stage before its baseline lands,
including one where no session has started (`retcon`); or one **past that point**, because its
kickoff ran or an adoption landed its baseline (`kickoff-complete`). Restore
the `<!-- PROJECT-STATUS: … -->` line in
`Code/{{PROJECT}}-docs/overview.md` from their answer, then proceed in that mode. Ask rather than
read it off the files: a person answers this in one sentence and cannot be wrong about it, while
the files a project legitimately edits as it goes cannot reliably tell the three apart. If nobody
is available to answer, stop and report the status as indeterminate rather than choosing one.)

## What is {{PROJECT}}
{{PROJECT_DESCRIPTION}}
<!-- init.sh fills this from the one-line description given at setup. Keep it to a tight
     paragraph; details live in the architecture docs. -->

## How this project is built
This project follows the method in **`Code/{{PROJECT}}-docs/METHOD.md`** — read it. In short:
- Work is **Phase ▸ STEP ▸ substep**. Phase 1 is the first milestone (an MVP for a new build). STEP numbers are global.
- Not every change is a STEP. Small, well-understood, low-risk tickets or fixes can use the
  normal issue/branch/PR/test/commit flow. Promote to a STEP when the work needs planning,
  sequencing, coordination, architecture/doc review, or durable context for a future agent.
- **STEP-1 is architecture-first**: design docs + ADRs, *no application code*.
- Durable docs live in `Code/{{PROJECT}}-docs/`:
  - `architecture/` — *what* the system is (versioned, living).
  - `adr/` — *why* it's that way (point-in-time decision records).
  - `inputs/` — point-in-time documents *you* provide that inform the design (specs, prior docs, UI designs); sessions read the live ones here (not `inputs/archive/`) and treat them as a starting point, not living truth (see the inputs rule under Ground rules).
- The roadmap and status are in `prompts/STEP-index.md`.

## Architecture sessions  (how to run one)
When the user says **"STEP-1.N"** or **"session N.M"**, with or without a leading "Run" and
with or without the session label (preferred with the label, e.g.
*"Run STEP-1.1: System Overview, Requirements & Non-Goals"*), read the matching file in
`Code/{{PROJECT}}-docs/templates/architecture-sessions/NN-*.md` and follow it exactly:
interview the user one decision at a time, then write the output architecture doc and update
`prompts/STEP-index.md`. No copy-paste, no special commands.

> **Retcon exception:** if `overview.md` reads `PROJECT-STATUS: retcon`, do **not** interview a
> session here — the project is adopting an existing codebase. Follow `RETCON-PROMPT.md` instead.
> (`METHOD.md` §4, *Running a session*, states the full rule for when a session's interview starts.)

**"STEP-1.N", "Run STEP-1.N: <session label>", "session N.M", and "Run session N.M:
<session label>" are all the user's go-ahead — begin in that same reply.** Don't
acknowledge, summarize the file, restate the plan, or ask whether to start (no "Ready when
you are"). Read root `.throughstone/local-user.md`, `Code/{{PROJECT}}-docs/overview.md`, anything
relevant in `Code/{{PROJECT}}-docs/inputs/` (its live material, not `inputs/archive/`, and what
`Code/{{PROJECT}}-docs/registries/input-captures.yml` says was already taken from it), and
any earlier architecture docs silently, then immediately **ask the session's first question**,
calibrated to the local profile. The user types one short command and expects
the first question back, not a confirmation prompt.

**Conditional sessions** are invoked **by name**, not by number, and their templates live in
`Code/{{PROJECT}}-docs/templates/architecture-sessions/`: *"run the identity-auth
session"* → `conditional-identity-auth.md`; *"run the native-app session"* →
`conditional-native-app.md`; *"run the privacy session"* (or *"run the privacy-compliance
session"*) → `conditional-privacy-compliance.md`.
They're slotted into STEP-1 under a lettered substep (e.g.
`1.6a`, `1.7a`), so if the index's next open substep has a letter suffix, run the matching
`conditional-*.md` by topic rather than looking for a `NN-*.md` file for that number. Each
conditional has an owning session that decides it when the needed facts exist: Native app in
1.3, Privacy/compliance from Data Model / Security, and Identity/auth from Security. A
periodic check-in may also schedule a conditional later as a standalone
`Conditional session: <topic>` follow-up STEP; in that mode, read its active PLAN for the
exact invocation and output-doc number instead of reopening STEP-1.

Each session reads what it needs from disk (`Code/{{PROJECT}}-docs/overview.md`, anything
relevant in `Code/{{PROJECT}}-docs/inputs/` excluding `inputs/archive/`, and earlier architecture
docs), so context can be cleared between sessions — state lives in files. If the user provides a document in chat, save
a copy into `Code/{{PROJECT}}-docs/inputs/` so later sessions and fresh chats can use it.

When STEP-1 is complete (the Cross-Cutting Review passed), the user moves into building by
saying **"run the planning session"** — read
`Code/{{PROJECT}}-docs/templates/planning-session.md` and follow it: it turns the locked
architecture into the Phase-1 implementation STEPs.

## Implementation STEPs  (how to start one)
For implementation STEPs (`STEP-2` and later), a whole-STEP command such as **"run STEP 6"**,
**"run STEP-6"**, **"start STEP 6"**, **"kick off STEP 6"**, or **"do STEP 6"** means:
plan that STEP, then stop for user approval.

For a `Planned` implementation STEP, confirm the scope, author the STEP PLAN and any substep
prompts using `prompts/README.md` ("Recipe: adding a new STEP"), update
`prompts/STEP-index.md`, then present the plan and ask for approval before running any
substep. **Do not interpret a whole-STEP command as permission to execute the substeps you just
created.** Execution starts only when the user explicitly says **"run substep N.M"** (or gives
an equally specific substep command).

For an `In progress` implementation STEP — in a team, the one the user says is theirs — open its
PLAN in `Upcoming Prompts/`, identify the lowest open substep, and wait for the user's explicit
substep command unless the current message already names that substep. Never run multiple substeps
from a whole-STEP command.

## Repos & workspace layout
The `layout:` line in `Code/{{PROJECT}}-docs/registries/repos.yml` says which layout this
project is in (`Code/{{PROJECT}}-docs/METHOD.md` §7). In **multi-repo** the workspace root is a
per-machine shell and each entry below is its own repo; in **mono-repo-for-now** the root is
itself a repo, the pointers are committed files, and these are folders inside it:
- `Code/{{PROJECT}}-docs/` — the docs hub. Almost all durable content lives here.
- `prompts/` — `prompts/STEP-index.md` roadmap + archived STEP plans/substep prompts.
- `Code/{{PROJECT}}-*` — the codebases, created as the architecture names them.

`Code/{{PROJECT}}-docs/registries/repos.yml` is the canonical inventory **and the index to the repos** — each
entry points to a repo or folder whose **README is its "about"** (what it is, how to set it up; plus an
`ARCHITECTURE.md` if it has real internal complexity). A repo joins it by being **registered**
(`Code/{{PROJECT}}-docs/runbooks/register-repo.md`). When an application-code repo is added, its
licence files follow `Code/{{PROJECT}}-docs/runbooks/register-repo.md` step 3. **Before working in
a repo or code folder, read its README first** — the same way you read the architecture docs
before a design change.
In a multi-repo project, `Code/{{PROJECT}}-docs/scripts/setup-workspace.sh` sets up a new
developer's machine (writes the root pointers, then clones the siblings); a mono-repo-for-now
project is just cloned. From the workspace root, `./doctor.sh status`, `./doctor.sh check`, and
`./doctor.sh links` are thin shortcuts to `Code/{{PROJECT}}-docs/scripts/status.sh`,
`Code/{{PROJECT}}-docs/scripts/check.sh`, and `Code/{{PROJECT}}-docs/scripts/links.sh`.
`./doctor.sh links` does not check `Code/{{PROJECT}}-docs/inputs/`: imported documents are kept
as they arrived, broken links included.
New human or agent contributor joining an existing project? Read
`Code/{{PROJECT}}-docs/ONBOARDING.md` for the ordered setup and first-contribution STEP path.
It covers later contributor onboarding; initial project bootstrap still starts from `./init.sh`.

**Workspace-root hygiene (multi-repo):** the workspace root should contain only per-machine
pointers and config (`CLAUDE.md`, `AGENTS.md`, `.claude/`, `.throughstone/`), the root helper
(`doctor.sh`), the repo folders (`Code/*`, `prompts/`), the `Upcoming Prompts/` working
folder (scratch for the in-flight STEP), and `worktrees/`, where STEPs worked in git worktrees
keep them (`Code/{{PROJECT}}-docs/runbooks/collaboration.md` §10). If you create
or find any *other* file at the workspace root, **ask whether it belongs in a repo** —
durable content almost always belongs in `Code/{{PROJECT}}-docs/`. In mono-repo-for-now the root
is itself a repo, so this rule does not apply there.

## Ground rules
- **Calibrate to the local user profile.** Before asking user-facing questions or
  explaining a decision, read root `.throughstone/local-user.md` and use its recorded
  **Experience level** (how much technical background you can assume) and **Elaboration**
  (how much reasoning comes with a decision) as the communication baseline. Each value has a
  paragraph under it saying what it means. If one is missing, add the paragraph
  `Code/{{PROJECT}}-docs/CALIBRATION.md` gives for that value; a line that says `Communication
  style` is this setting under its old name, so change the word to `Elaboration` and keep the
  value. Change nothing else in the file, and tell the user in one line what you did. This file
  is personal local state; don't duplicate its values into STEP plans or prompts. If the file is
  missing or either value isn't one of the listed answers, ask the two local-profile questions
  from `Code/{{PROJECT}}-docs/BOOTSTRAP-PROMPT.md` Stage 0, write it, and continue. An explicit chat instruction overrides the profile for the current
  session only; edit `.throughstone/local-user.md` to change future defaults.
- **Follow the project's rules.** At the start of every session, read
  `Code/{{PROJECT}}-docs/rules.md` and the rules section of root `.throughstone/local-user.md`, and
  follow both. Where they conflict, the project rule wins: follow it and tell the user.
- **A standing rule needs the user's approval of its wording.** When a correction or comment from
  the user might apply beyond the moment (*"don't do that"*), ask whether it should be a standing
  rule. Propose it rewritten as the rule they meant (what it covers, what it doesn't, and why),
  and where it goes: `Code/{{PROJECT}}-docs/rules.md` for everyone on the project, or the rules
  section of `.throughstone/local-user.md` for them alone. Write it only once they approve, with
  the date, their message as the source, and "until changed" unless they name an end. Your own
  observations are notes, not rules: propose one the same way, or leave it out.
- **Keep loose work and notes in `Code/{{PROJECT}}-docs/notes.md`.** Work or notes the user wants
  kept that aren't a STEP, a rule or a risk go there. Read it when it's relevant, not at every
  session start.
- **Use judgment before creating a STEP.** For tiny, well-understood changes that do not affect
  architecture, public contracts, data model, security posture, deployment behavior, multiple
  repos, or accepted risk/debt, keep the record in the issue/PR/commit trail instead of adding
  process overhead.
- During the architecture STEP, produce **Markdown docs + ADRs only — no code**.
- Significant decisions become **ADRs** (`Code/{{PROJECT}}-docs/templates/adr-template.md`); never
  rewrite an accepted ADR's decision — supersede it or append an amendment.
- **Keep the docs true.** When implementation changes an architecture decision, update the
  affected `Code/{{PROJECT}}-docs/architecture/NN-*.md` and bump its Version Log, or write an
  ADR. New code counts too: a new component may need the Architecture Overview architecture
  doc (`Code/{{PROJECT}}-docs/architecture/*-architecture-overview.md`), a new **repo** is **registered**
  (`Code/{{PROJECT}}-docs/runbooks/register-repo.md`), and a new domain term may need the Glossary architecture
  doc — don't let a doc go stale (see
  `Code/{{PROJECT}}-docs/METHOD.md` §6).
- **Inputs are point-in-time; `architecture/` is the living truth.** Treat anything in
  `Code/{{PROJECT}}-docs/inputs/` as a *starting point*, not a current source of truth: where a
  generated `architecture/` or `adr/` doc covers the same ground, the generated doc wins, and an
  input's superseded parts must not be built on. **Read `Code/{{PROJECT}}-docs/inputs/` but not
  `inputs/archive/`** (retired inputs, kept for history). An input may be captured over several
  sessions, so `Code/{{PROJECT}}-docs/registries/input-captures.yml` logs what has been taken from
  each: read an input's entries before building on it — whatever no entry names is still only in the
  input. When a session takes something from an input, add an entry there in the same step, say what
  it took and what later sessions may still need from it, then ask the user whether the input is now
  fully captured; move it to `Code/{{PROJECT}}-docs/inputs/archive/` only on a yes, with an entry
  saying so — a *not yet* leaves it where it is. **Lift architecture-grade inputs — a protocol/API
  spec, a formal contract, a finished design doc — into `architecture/` promptly**, or reference one
  from there when that fits better; `Code/{{PROJECT}}-docs/inputs/README.md` says how and when.
- **Keep accepted risks visible.** Known, accepted risks and deferred technical debt live in
  `Code/{{PROJECT}}-docs/registries/risks.yml`. Add or update a row when security controls,
  dependency fixes, incident follow-ups, or tech debt are consciously deferred. The register is
  an index: reference the architecture decision/section, ADR, issue/follow-up STEP, incident
  report under `Code/{{PROJECT}}-docs/reports/incidents/`, or check-in report under
  `Code/{{PROJECT}}-docs/reports/` that carries the details; create that source first if it
  doesn't exist.
- **Document code as you write it.** Every class, function, and method gets a docstring;
  comment the *why* of non-obvious logic (see
  `Code/{{PROJECT}}-docs/coding-standards/README.md`).
- **Propose a check-in when the scheduled one comes up.** `Code/{{PROJECT}}-docs/overview.md`
  carries `<!-- NEXT-CHECK-IN: … -->` — a STEP number or a date. When it is reached, or when no
  check-in is scheduled at all, proactively propose a **Check-in STEP** that runs
  `Code/{{PROJECT}}-docs/runbooks/check-in.md` (doc-drift reconciliation both ways,
  conditional-session coverage, accepted-risk review, and a full test run). **Ask the user when
  the next one should be and write their answer into that line** — they answer in their own terms
  (*"in about three STEPs"*, *"after the launch"*) and you turn it into a STEP number or a date.
  See `Code/{{PROJECT}}-docs/METHOD.md` §5.
- **Flag milestone docs at a phase/release.** When a phase completes or you cut a release,
  proactively ask the user about **release notes** and **user-facing doc updates** — neither
  is produced by normal STEP work. If the user wants release notes, start from
  `Code/{{PROJECT}}-docs/templates/release-notes-template.md`; end-user docs are otherwise outside this
  method's scope (see `Code/{{PROJECT}}-docs/METHOD.md` §5, *Milestone doc review*).
- **Never commit secrets.** Local dev values live in a gitignored `.env` / `.secrets/`;
  commit only a `.env.example` that documents the required keys. A secret already committed in
  code you read is named by its file and key, never by its value (not in a command, a reply or a
  doc), and is never used to decrypt or reach anything without asking the user.
- Keep **`prompts/STEP-index.md`** current — it's the source of truth for status.
- **Treat STEP-1 as the bootstrap special case.** `init.sh` seeds `STEP-1` as `Planned`; the
  kickoff creates the STEP-1 PLAN. When kickoff closes, flip `STEP-1` to `In progress` and use
  `step-0001-architecture` wherever branch-per-STEP applies.
- **Always say what's next.** End every session/STEP by updating the index, then tell the
  user the next action and to **start a fresh chat** for it. Ask anything this chat must still act
  on first, such as whether an input is fully captured or whether to keep some files, and wait for
  the answer: a question asked beside the hand-off goes unanswered. Answer *"what do I do next?"* by
  running `./doctor.sh status` (or `Code/{{PROJECT}}-docs/scripts/status.sh`) — it runs the **next-action resolver**
  (`Code/{{PROJECT}}-docs/METHOD.md` §10) mechanically from disk (where you are · next action · next check-in) —
  then confirming against `prompts/STEP-index.md`. From disk, never from memory.
- One decision/question cluster at a time. Recommend defaults; flag what they foreclose.

## Working alongside others (humans or other agents)
The rules that bind you as an agent, solo or not:
- **One owner per STEP.** A STEP and all its substeps have a single owner — substeps aren't
  split across people. If work needs to split, make it separate STEPs.
- **Every STEP is worked on a branch** named `step-NNNN-short-name` — the same name in every
  repo it touches. Do this even solo.
- **Reserve the STEP number before working:** take `max + 1` and add the row to
  `prompts/STEP-index.md` on the trunk, never a `step-NNNN` branch, before you branch or write.
- **Flip your STEP's row to `In progress` on the trunk when you start** — in a team, with you
  as its Owner — the next-action resolver reads it.

**When more than one contributor is active** — `Code/{{PROJECT}}-docs/adr/README.md`'s *Who
accepts an ADR* line names anyone but `_solo author_`, or the user has other agents working
STEPs in parallel — read `Code/{{PROJECT}}-docs/runbooks/collaboration.md` §2–§6, §10 (and its
*Multiple AI agents* section) before any STEP and follow it.
