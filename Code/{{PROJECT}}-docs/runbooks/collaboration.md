# Runbook — Working Together (multiple developers & agents)

The method (`METHOD.md`) describes the structure; this runbook covers how more than one
person — or more than one AI agent — works in it without stepping on each other. Read it
when a second contributor (human or agent) joins; solo, almost everything here is a no-op.

## What this runbook owns — and what it leaves alone
This method is opinionated only about **its own artifacts**. Everything a normal team
already has tooling for, it leaves to that tooling.

- **The method defines:** how a global **STEP number** is reserved without collisions, how
  STEPs are isolated on branches, how the shared **`prompts/STEP-index.md`** is edited without merge
  pain, how decisions are socialized through **ADRs** (and their numbers reserved like STEP
  numbers), how **`prompts/`** (shared history) is appended by many hands, and how a STEP is
  worked in **git worktrees** beside other STEPs.
- **Standard practice, not the method's job:** your branching model beyond the naming and merge
  rules below, PR mechanics and review gates, code-review tooling, issue/bug tracking, CI/CD,
  and release versioning. Use whatever your team already uses.

## The model in one breath
**Every STEP lives on its own branch, so concurrent STEPs are the normal case — git keeps
them isolated.** There is no repo lock and no "one STEP at a time" rule. What must be
coordinated up front are the sequential shared numbers — the **global STEP number** above all
(it gates starting work), and **ADR numbers**, reserved the same way (§6); two contributors
must never reserve the same one. Beyond that, the method *warns* when two in-flight STEPs look likely
to touch the same code, but it never blocks them — branches make overlap safe, just not
free.

## 1. Branch per STEP — even solo
Every STEP is worked on a branch named for it:

```
step-NNNN-short-name        e.g. step-0042-payment-webhooks
```

- Use the **same branch name in every repo the STEP touches.** A STEP that spans
  `acme-api` and `acme-web` has a `step-0042-payment-webhooks` branch in *each* — that's how
  one logical STEP stays recognizable across repos.
- This holds **even when you're solo.** It costs nothing alone and means the workflow is
  identical the day a second contributor arrives — no mode switch.
- PR gates, how the branch merges, and when it is deleted on the remote are **standard
  practice** — the method only fixes the name, the cross-repo consistency, and that the branch
  merges into the trunk and is deleted on your machine when its STEP closes
  (`prompts/README.md`, step 7 of "Recipe: adding a new STEP").

## 2. Reserving a STEP number (the one hard rule)
STEP numbers are **global and never reset** (`METHOD.md` §1, §8). `prompts/` is project-wide —
every STEP recorded once, wherever the code it touches lives — so the index in it is the
registry of record. Reserving a number and proposing the STEP are the **same atomic act**, and
it happens **before** you branch or write anything.

**Protocol — identical for humans and agents.** Run it in the repository `prompts/` sits in —
its own repo at the workspace root in a multi-repo project, the root repo in mono-repo-for-now
(`METHOD.md` §7). Every pull, commit and push below is in that repository.

1. **Pull.** Get the current `prompts/STEP-index.md`.
2. **Allocate** the next number: `max(existing STEP numbers) + 1`.
3. **Add the row** to `prompts/STEP-index.md` (number, title, owner = you, status, and a one-line
   scope).
4. **Commit small and push immediately** — a dedicated `reserve STEP-N` commit on the
   **shared trunk** (`{{TRUNK_BRANCH}}`), separate from any other change. `prompts/STEP-index.md` is a shared
   registry: the reserve commit *and every later edit to it* (status flips, archival rows) land
   on the trunk, **never on a `step-NNNN` branch** — the push-reject that referees the race only
   fires when everyone pushes to the same branch, and the duplicate scan (step 6) only works if
   there's one index to scan. The push is what makes the number real and visible to everyone.
5. **If the push is rejected** (someone reserved concurrently), `pull`, then **re-read the
   table, recompute `max + 1`, and move your row to that number**, and push again — **repeat
   until the push is accepted.** Under heavy contention you may renumber more than once.
   Nothing references the number yet, so renumbering is free.
   - **Reserving a batch renumbers as a block.** When the planning session
     (`templates/planning-session.md`) lays down many STEPs in one commit and loses a push
     race, move the **whole batch** above the new `max` — not just one row — then push again.
6. **Scan for a duplicate before every push — even on a clean merge.** A rejected push is *not*
   the only way a duplicate appears: two contributors who each *append* a row can merge with **no
   conflict** (see the note below), so git won't flag it. After any pull/merge and before you
   push, scan the index for a repeated number from the workspace root:
   ```
   grep -oE '^\|[[:space:]]*STEP-[0-9]+' prompts/STEP-index.md | grep -oE 'STEP-[0-9]+' | sort | uniq -d   # prints nothing when clean
   ```
   If it prints anything, recompute `max + 1`, renumber your row, and re-scan until it's empty.

> **Renumber even when the pull merges cleanly.** Two contributors each add a new row, and when
> the rows land in different places — different phase tables, or after different rows — git
> merges them **without a conflict** — leaving
> two `STEP-6` rows that no merge flags. A clean pull is *not* proof you're safe: the duplicate
> scan (step 6) is what catches it, so run it after any pull/merge, recompute `max + 1`, and
> renumber your row; never just re-push the merge commit. (This is also why reserving happens
> *before* you branch — once a `step-NNNN` branch exists in several repos, the duplicate is no
> longer free to fix.)

Do not create the `step-NNNN` branches or start work until the reserving push succeeds.
After that the number is yours; everyone who pulls sees it.

> If your remote supports **file locking** (GitHub / Bitbucket / GitLab), you can lock
> `prompts/STEP-index.md` for the reserve edit and skip the push-race entirely — see §5. The protocol
> above still stands as the baseline (and the duplicate scan is still worth running).

**Flip the row to `In progress` when you start — and push the flip.** Reservation leaves the
row `Planned`; the overlap warning (§4) reads in-flight STEPs *from the shared index*, so the
moment you cut the `step-NNNN` branch and begin work, set the row's **Status** to `In progress`
and its **Owner** to you, in a small commit pushed to the trunk (the same your-row-only edit as
reserve, §5).
The later `Done` / `Abandoned` transitions are pushed the same way. A STEP being worked must
never be left at `Planned` on the shared branch — or have its flip sitting unpushed locally —
or it's invisible to everyone else's overlap check.

> Most numbers are never allocated this way under contention: the **planning session**
> (`templates/planning-session.md`) lays down all of a phase's STEP numbers in one batch
> after STEP-1. The reserve-then-push dance only matters for **ad-hoc STEPs** added later
> (bugs, inserted work) — which is exactly when two people might grab a number at once.

## 3. The shared coordination surface is the index row
While a STEP is in flight its PLAN and substep prompts live in `Upcoming Prompts/`, which is
**per-machine scratch — not a repo, not shared** (`METHOD.md` §5). So a teammate **cannot see
your in-flight PLAN** — they see only your **row in `prompts/STEP-index.md`**. Everything others need
to coordinate must therefore be *in that row*:

- **Owner** — the single person who owns this STEP. **A STEP and all its substeps have one
  owner** — substeps aren't parcelled out to different people. If a body of work needs to
  split across people, split it into separate STEPs, each with its own number, branch, and
  owner; that keeps the unit of ownership the same as the unit of isolation (the branch). The
  owner is informational here (who to talk to), recorded in the STEP PLAN and surfaced in this
  row.
- **Status** — Planned · In progress · Done · **Deferred** · **Abandoned**. A STEP that is
  consciously not needed under the current project shape but may be revisited later is marked
  **Deferred** with a revisit trigger in the PLAN/risk register. A STEP that was reserved but
  won't be built is marked **Abandoned** — its row **stays** (never delete it) so its number is
  never reused (`METHOD.md` §8). `max + 1` always counts deferred and abandoned numbers; don't
  reissue them.
- **Scope** — one line on what the STEP changes. The overlap warning (§4) compares it, so name
  the part of the system it touches.

The full PLAN stays private in `Upcoming Prompts/` by default (the lean choice). A team that
wants in-flight PLANs visible can opt in: make `Upcoming Prompts/` a repo (`METHOD.md` §5
allows this), or commit the PLAN onto the STEP's `step-NNNN` branch in the docs hub (it still
archives to `prompts/` on completion, §7). Most teams don't need to.

## 4. Overlap warning — advisory, never a block
Branches make two STEPs touching the same code *safe* (they merge later) but not *free* (the
merge can hurt). So the method surfaces likely overlap and lets you decide:

- **The shared index row is the coordination surface** (§3) — it's the only thing others can
  see of your in-flight work, so it's the primary check. **When you start a STEP**, read the
  **in-flight** rows in `prompts/STEP-index.md` — `In progress`, plus any `Planned` row that already has
  a `step-*` branch — and compare their **Scope** against your STEP's scope and what its PLAN
  says it will touch. If they overlap, **say so** — then proceed. It's a heads-up, not a gate.
  (This is why the `In progress` flip must be *pushed*, §2: an unpushed status makes a worked
  STEP invisible here.)
- **Agents must do this check and warn the user** before starting work.
- **Optional extra signal — only if your team pushes its `step-*` branches.** A *remote* scan in
  each repo (`git ls-remote --heads origin 'step-*'`, or `git fetch` then
  `git branch -r --list '*step-*'`) lists every live `step-*` branch, which shows the `Planned` rows
  already in flight and catches a STEP whose row someone forgot to flip. But many contributors don't
  push a branch until PR time, so it sees nothing for purely-local work — treat it as a bonus, not
  the primary check, and never lean on a local `git branch --list` (it never sees a teammate's
  branch). Wire the remote scan into CI if you want it.

> **A one-line scope is a rough signal — read the warning as a heads-up, not a verdict.** When
> two scopes look close, a one-line "I'm editing X" to the other STEP's owner settles it.

## 5. Editing shared files without merge pain
A few files are global and edited by everyone. They fall into two kinds:

**Table files** — `prompts/STEP-index.md`, `adr/README.md` (the registry), each phase `README.md`,
and `registries/repos.yml`. These merge best when nobody reflows them:
- Edit **only your own row(s)**; never re-sort or reformat the whole table.
- Land index/registry edits in **small, dedicated commits** and push promptly.
- A conflict here is almost always two edits on **different rows** — keep both.

**Narrative files** — `architecture/NN-*.md`. Prose does **not** merge cleanly, and an
architecture-doc collision is the costliest merge there is, so these are serialized by *not
having two STEPs edit the same doc at once*. The overlap warning (§4) is the catch — **for
narrative files treat it as a real prompt to serialize, not noise**: when two in-flight STEPs
both touch architecture docs, confirm you're not both editing the same doc before proceeding.
Naming the doc in the row's Scope sharpens it. For a small team, a one-line "I'm re-running
session 1.5" is enough. Re-running a session later (`METHOD.md` §4) is fine — just not
concurrently with someone else editing the same doc.

### If your remote enforces file locks, use them on these files
GitHub, Bitbucket, and GitLab all support **Git LFS file locks** (`git lfs lock <file>` /
`git lfs unlock <file>`, run in the file's repo). On a supported remote, locking a shared file
turns the edit-without-merge-pain problem into true mutual exclusion — like a table-level DB lock:
**lock → pull → edit your row (or the doc) → commit → push → unlock**, holding the lock *only*
for that brief edit. It's most valuable on the **narrative files**, where a concurrent merge is
the costliest case above — there the lock guards against a *prose merge*, not a number clash.
(Architecture-doc numbers need no reservation ceremony at all: the docs are separate files with
descriptive names — `06-security-model.md`, not just `06` — so a duplicate number shows up
visibly in `git status` rather than merging into a silent duplicate the way two index rows can,
and it's fixed by renaming one file. The reserve-and-scan protocol is only for the shared
*append-into-one-file* registries: STEP numbers and ADR numbers.) Mark the files lockable once,
in each repo's `.gitattributes`:

```
# prompts/.gitattributes
STEP-index.md      lockable
# Code/{{PROJECT}}-docs/.gitattributes
adr/README.md      lockable
architecture/*.md  lockable
```

The `lockable` attribute does **not** require storing the file in LFS — leave off the
`filter=lfs` part so these stay normal, diffable text files; you only want the lock, not blob
storage.

This is an **optimization, not a replacement.** Locking is a remote-host feature, so it can't
be the method's baseline (the method is tool-agnostic — solo, no remote, and other remotes have
no locks), and a lock can be force-broken (`git lfs unlock --force`) or left dangling by a
crashed client. So the universal protocol stays in force underneath it: in particular, **still
run the duplicate scan (§2) after you pull even while holding the lock** — it's cheap insurance.
And never hold a lock while you do other work, or you serialize everyone.

## 6. ADRs are how decisions are socialized
In a team, an architecture decision isn't yours alone — ADRs are the channel for proposing,
reviewing, and recording it. The ADR template already carries the needed states
(`Proposed | Accepted | Rejected | Superseded`).

- **Solo:** author straight to **Accepted** — you're the authority.
- **Team:** a significant decision lands as **Proposed**, gets reviewed (PR / discussion),
  then is flipped to **Accepted** by whoever the team has designated. Record *who accepts*
  in `adr/README.md` (a one-liner: consensus / tech lead / review board) so the authority
  rule is on disk, not folklore.
- **Re-running a session that changes a decision others depend on** goes through this flow —
  you're superseding an ADR, so write the new one as **Proposed**, review it, then **Accept**
  it and mark the old one `Superseded by ADR-XXXX`. Don't silently revise a shared decision;
  the superseding ADR in the registry is how dependents find out.
- **Reserve the ADR number like a STEP number.** ADR numbers are sequential and never reused,
  and the registry in `adr/README.md` is shared — so two authors each appending an `ADR-0005`
  row can merge **cleanly** into a silent duplicate, exactly as two `STEP-6` rows do (§2). A clean
  pull is not proof you're safe. Use the same protocol, on the docs hub's shared trunk: pull,
  take `max + 1` over the registry, add your row and create the `ADR-NNNN-*.md` file, then
  **commit and push immediately** in a dedicated commit. The file holds the whole ADR. Until your
  STEP merges, write a link in it to a doc that exists only on your STEP branch as a plain path,
  not a Markdown link, the form the *Related documents* section of `templates/adr-template.md`
  uses, so the shared trunk keeps passing `./doctor.sh links`. Before every push, even on a clean
  merge, scan for a repeated number from the workspace root:
  ```
  grep -oE '^\|[[:space:]]*ADR-[0-9]+' Code/{{PROJECT}}-docs/adr/README.md | grep -oE 'ADR-[0-9]+' | sort | uniq -d   # prints nothing when clean
  ```
  **If it prints anything — or the push is rejected — recompute `max + 1`, renumber your ADR
  (file + row), and push again;** never re-push the merge as-is. Solo with no remote, this is
  just a local edit.
- **Also announce a new ADR out of band.** Reservation prevents a number collision; it doesn't
  tell anyone a *decision* was made. When an ADR is created or proposed, announce it however
  your team already communicates (email, Slack, the PR). Agents: prompt the user to do this
  rather than assuming it's been done.

## 7. `prompts/` is shared history, appended by everyone
`prompts/` records every STEP once, wherever the code it touches lives, and is **never
rewritten** (`METHOD.md` §5). Many contributors append to it:
- On completion, each gathers their STEP's loose files from `Upcoming Prompts/` into a new
  `step-NNNN/` folder in the phase folder (`prompts/001-<phase-name>/step-NNNN/`, created when
  the phase's first STEP is archived) and adds a row to that phase's `README.md`.
- Archived STEP folders are **write-once**, so they essentially never conflict. The only
  shared files touched on archival are the phase `README.md` and `prompts/STEP-index.md` — handle
  both with the your-row-only rule (§5).

## 8. A STEP that spans repos
A STEP is a **project-wide** unit, recorded once in `prompts/` regardless of how many code
repos it touches — that single record is what keeps the history coherent across repos.
- Its **PLAN lists the repos it touches and the order they merge in** (cross-repo
  sequencing). Reference commits / PRs / tags where ordering matters.
- It uses the **same `step-NNNN` branch name in each repo** (§1).
- If it creates a new repo, **register it** (`runbooks/register-repo.md`) — your row only (§5).

## 9. Going from solo to team
The *structural* habits above you already practice solo — branch-per-STEP (§1) and allocating
the STEP number in the index (§2, a plain local edit with no remote). What **switches on** when
the second contributor arrives is the *coordination*: the push/renumber race (§2), the overlap
warning (§4), the shared-file your-row-only discipline (§5), and the `Proposed → Accepted` ADR
flow (§6). The transition is mostly mechanical:

1. **Stand up the shared remotes — and push your existing history to them first.** A solo
   dev has been committing locally with no remote, so the order matters: (a) create the remote
   for `prompts/`, the docs hub, and every code repo **that has no remote yet**, then
   **`git push` your existing history to each** — otherwise newcomers clone empty repos and the
   STEP-number registry of record is gone. **A repo that already has a remote keeps the one it
   has** — never create a second and never repoint it (`runbooks/register-repo.md`); (b) add the
   `remote:` fields in `registries/repos.yml`, for every repo that has one; (c) have each new
   contributor run `Code/{{PROJECT}}-docs/scripts/setup-workspace.sh`, from the workspace root,
   to clone them. Number reservation (§2) relies on this shared `prompts/` remote.

   **Mono-repo-for-now** (`METHOD.md` §7) has one repo, the workspace root, so this is one
   remote rather than several: create it, push the root repo's existing history to it, and have
   each new contributor clone that single repo. Record it on the row whose `location` is `.`, the
   same as any other repo — `init.sh` writes it when it pushed to the remote itself, and until a row
   has one the check-in flags it, because work with no remote lives on one laptop. A mono project
   may sit without a remote for a while; that warning is the reminder, not an error. But **don't
   run `Code/{{PROJECT}}-docs/scripts/setup-workspace.sh`** — no row in that file is a repo to
   clone (one *is* the repository you already have; the rest are folders inside it), and the
   script is for multi-repo workspaces. It reads the `layout:` line in that file and stops when it
   says `mono`, writing nothing — but **a registry with no `layout:` line does not stop it**, and
   run in a mono clone it then overwrites the committed root `CLAUDE.md`, `AGENTS.md` and
   `doctor.sh` with per-machine copies. Declare the layout (`UPDATING-THROUGHSTONE.md`) before a
   new contributor has the chance. Everything else is the same, including number reservation,
   which needs a shared remote and not a particular number of them. Whether to split is a
   separate question, answered by the architecture rather than by the size of the team — see
   `runbooks/splitting-repos.md`.
2. **Have each contributor create their local profile** (`.throughstone/local-user.md`) during
   onboarding. This records their own Experience level and Elaboration; do not copy
   the original solo maintainer's preferences into project docs.
3. **Record the ADR authority rule** in `adr/README.md` (§6) — decide once who can Accept a
   decision. Agents read that line to know the coordination layer is on (`AGENTS.md`), so
   replace `_solo author_` before the second contributor's first STEP.
4. **Point everyone here.** New contributors read this runbook (and `AGENTS.md`) before their
   first STEP.

That's the whole transition: shared remotes, a written authority rule, and the branch-per-STEP
+ reserve-the-number habits you were already practicing solo.

## 10. STEP worktrees
A STEP can be worked in git worktrees, so that it runs beside other STEPs without touching the
main checkouts. This is optional: a STEP worked in the main checkout, on its branch, is just as
valid.
- **Where they go.** One folder per STEP, `worktrees/step-NNNN/` at the workspace root, holding
  one worktree for each repo the STEP touches, named like that repo's own folder:
  `worktrees/step-0042/{{PROJECT}}-api/`. In mono-repo-for-now the workspace is the one
  repository, so `worktrees/step-NNNN/` is itself the STEP's worktree. Every check-in names a
  worktree anywhere else.
- **The folder.** The first STEP that needs it makes `worktrees/`: copy
  `templates/worktrees-readme.md` to `worktrees/README.md`, and write a `.gitignore` beside it
  holding the one line `*`. Nothing in `worktrees/` is committed unless the user explicitly says
  so; the work inside each worktree is committed to its STEP branch as usual.
- **Making one.** In the repo's main checkout, with the trunk up to date:
  `git worktree add <workspace>/worktrees/step-NNNN/<repo> -b step-NNNN-short-name` (in
  mono-repo-for-now, `<workspace>/worktrees/step-NNNN`). Ignored files don't come along: bring a
  `.env` across by hand, never committing it.
- **The main checkouts stay on the trunk** while STEPs run in worktrees. Numbers are reserved
  (§2), `prompts/STEP-index.md` is edited and branches are merged there, since git checks a
  branch out in only one place at a time. `./doctor.sh` at the workspace root reads the main
  checkouts: run `./doctor.sh status` there, and to check a docs-hub worktree run that copy's own
  `scripts/doctor.sh check` and `scripts/doctor.sh links`.
- **Per-machine files belong to the main checkout.** Read and write `Upcoming Prompts/` and
  `.throughstone/local-user.md` there, never in a worktree. A mono-repo worktree has an empty
  `Upcoming Prompts/` and no root `.throughstone/`.
- **A worktree your agent tool made.** If your tool opened you in a worktree of its own, such as
  one in `.claude/worktrees/`, work there for that repo, make no second copy, and leave removing
  it to the tool.
- **Build output and dependencies.** Keep build output in folders the repo's `.gitignore`
  ignores, so that removing the worktree removes it too; untracked files that are not ignored
  stop the removal. Don't install heavy dependencies afresh in every worktree. Use what shares
  them: a package manager's shared store (pnpm's, for example), a tool's own cache (Terraform's
  `TF_PLUGIN_CACHE_DIR`), or a copy-on-write copy of the main checkout's folder where the file
  system supports one.
- **Two copies running at once.** Docker Compose names a project after its compose file's `name:`
  line or, without one, the folder the file is in, so two copies usually get the same name.
  Copies with the same name share containers and volumes: a `docker compose down -v` in one
  deletes the other's data. Give each copy its own name (`COMPOSE_PROJECT_NAME`, or
  `docker compose -p`) and its own ports. Start a heavy run, such as an image build, an end-to-end
  suite or an emulator, only once the last one has finished: two at once can run the machine out
  of memory.
- **Tools that walk the repo.** In mono-repo-for-now `worktrees/` sits inside the repository, so a
  test runner, linter, bundler or file watcher run from its root walks into every worktree. Add
  `worktrees/` to that tool's ignore list.
- **Closing.** The STEP's close-out removes its worktrees and deletes its merged branch
  (`prompts/README.md`, recipe step 7).

## Multiple AI agents
Agents follow the **same rules as people** — the protocols above are written to be executed by
either, because all the coordinating state lives on disk (`AGENTS.md`, `METHOD.md`, the index,
the ADRs), not in any one tool's memory or conversation. In particular an agent must:
- **Reserve the number before working** (§2): pull, allocate, push, and renumber-and-retry
  until the push is accepted — recomputing `max + 1` even when the pull merged cleanly.
- **Read the index first and warn on overlap** (§4) before starting a STEP.
- **Edit only its own rows** in shared table files (§5).
- Use its own `step-NNNN` branch (§1), so parallel agents — including ones in separate git
  worktrees — never collide in the working tree. Worktrees go in `worktrees/step-NNNN/`, as §10
  says.

> **Worktrees isolate code, not the number reservation.** The reservation race (§2) is
> refereed by `git push` being rejected, which only happens between **independent clones
> sharing a remote**. Git worktrees share one clone (one `.git`, one set of refs) and can't
> both check out the shared trunk (where the reserve commit lands) at once, so
> there's no push/reject between them. Worktree
> agents get working-tree isolation for *code*; to reserve a STEP number an agent works in the
> main checkout of the repository §2 names, which stays on the trunk (§10), one agent at a time.

A fresh agent picks up wherever the files are; no shared conversation is needed.
