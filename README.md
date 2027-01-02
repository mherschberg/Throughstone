# Throughstone

[![License: BSD 3-Clause](https://img.shields.io/badge/License-BSD_3--Clause-blue.svg)](LICENSE)

A starting structure for building a software project *architecture-first*, with an AI
coding agent (Claude Code, Codex, etc.) as your collaborator. You bring an idea — roughly a
page or two's worth of thinking, though you don't have to write it down first; the kickoff
interview helps you capture it. This scaffold and the agent turn it into a planned,
documented, well-architected project.

It encodes a pattern proven across several real projects:
- **Think before you code.** The first STEP produces architecture docs and decision
  records — *no application code* — so the foundation is deliberate.
- **Decisions get recorded.** Architecture docs say *what* the system is; decision records
  (ADRs) say *why* it's that way. The docs are versioned and kept current; an ADR is never
  rewritten, only amended or superseded.
- **Work is broken into runnable units.** Phases → STEPs → substeps, each substep small enough
  for an agent to execute cleanly in a fresh context.

> **Just want to start?** Jump to the **[Quickstart](#quickstart)** or watch the
> **[videos](#videos)**.

## Why I built this

I kept hearing the same story: a vibe-coded project that started great and then turned
unmaintainable a few months in. Dev shops I know would inherit projects that looked polished
on the surface but were a mess underneath; security holes are rampant in code shipped this
way. Experienced developers know a little upfront planning and a low-overhead, disciplined
approach to coding goes a long way. This project draws upon decades of building software to
give AI coders a framework that nudges them toward the practices experienced engineers take
for granted. I know it works because I've used it on my own projects. Like any tool, it
doesn’t guarantee success, but it should make it easier to do things right and reduce the
risk of creating unmaintainable code.

## Who it's for

- **Experienced developers, leads, and founders.** You may not need this for your own work,
  but it's a useful structure to hand the early-career developers, AI-heavy builders, and
  non-technical founders who keep asking *"how do I even start building with AI?"*
  Throughstone gives them a repeatable process — architecture docs, ADRs, scoped STEPs, and
  review points — so you can review decisions and project shape instead of
  reverse-engineering a pile of generated code later. *(Want it for your own projects? Set
  your local profile to Level 3 + Terse at the start and the sessions stay decision-focused.)*
- **Early-career developers.** You can write code, but the *project-shaping* part — what
  to decide first, how to phase the work, what the architecture should be — is exactly
  where AI agents tend to leave you with a tangle. This puts that discipline up front, so
  what you build holds together past v1.
- **New to building / little or no coding experience.** You have an idea and want to
  build it with an AI agent — but you don't want a mystery box of code you can't
  understand or extend. The sessions interview you in plain language and recommend
  sensible defaults; you bring the idea, the scaffold brings the structure.

**A scope note:** this is built for software meant to stick around (e.g., a product, an
internal business tool, a serious open-source project). For a throwaway proof-of-concept, a
school assignment, or other code you won't maintain, it's likely overkill.

You do **not** need to be a senior architect to use this. The architecture *sessions*
interview you — they ask about the things developers routinely skip (scaling, security,
phasing) and recommend sensible defaults while flagging what each choice forecloses. Two
things keep them approachable whatever your background:

- **Tell it how much you know — and how much you want explained.** Two independent settings
  in your local user profile: your experience level decides how much it assumes you know,
  your elaboration setting decides how much reasoning comes with each decision. A newer
  builder who wants the full reasoning sets Level 1 + Explanatory; a senior developer who just
  wants the call sets Level 3 + Terse. In a team, each contributor keeps their own local
  profile. A one-off instruction in chat overrides that profile for the current session
  only.
- **Ask whenever something's unclear.** At any point you can ask what a question means and get
  it in plainer terms, or ask why it matters and get the reasoning — whichever you asked for.
  The agent also offers when you seem stuck.

That said, "plain language" does not mean "no software concepts." Some topics, like
deployment, observability, authentication, security, or data retention, may still introduce
terms a non-technical user has not seen before. Throughstone tries to tone those topics down
and recommend sensible defaults, but you should expect to ask follow-up questions — and for
production software, get review from an experienced engineer.

> **A note on collaboration.** The scaffold includes conventions for multiple developers and
> agents working together — branch-per-STEP, global STEP-number reservation, an overlap
> warning, and ADR-based decisions (see
> [`runbooks/collaboration.md`](Code/{{PROJECT}}-docs/runbooks/collaboration.md)). In
> practice I've mostly used this on **solo** projects, so that collaboration layer is newer
> and less battle-tested — expect it to need some refinement as it meets real teams.
> Feedback and PRs welcome.

---

## Quickstart

> **Not a developer — or never used a command line?** You can still use this. The steps
> below assume a little comfort with a terminal, but you don't need to understand them
> deeply: you run two setup commands once, and everything after that is a normal
> conversation with your AI agent in plain English. Take it slowly, and if any step is
> unclear or throws an error, paste it to your agent and ask what it means — explaining
> things from scratch is exactly what this is built to do.
>
> Already have an AI agent open on your computer? You can let it drive the setup, too — just
> tell it: *"Read https://github.com/mherschberg/Throughstone/blob/v2.2.0/README.md and walk
> me through getting started, one step at a time."* It can explain each command and, with
> your go-ahead, run them for you.

> **Requirements:** a POSIX shell (`bash`), `git`, and `perl` — `init.sh` uses `perl` for its
> placeholder substitution; all three ship on macOS and nearly every Linux. `gh` is optional
> (only for auto-creating GitHub remotes). Bitbucket, GitLab, and other Git hosts work through
> pre-created remote URLs. The later `setup-workspace.sh` uses `python3` if present (with a
> plain-shell fallback), and `./doctor.sh links` needs it. The methodology, prompts, and
> templates themselves are plain Markdown — these are just for the scripts.

> You can also see the **[videos](#videos)** on how to get started.

1. **Get the files into a folder named for your project.** The folder you download into
   **becomes your project's workspace root** — `init.sh` never renames it — so give it the
   name you want the project to have (e.g. `acme` or `MyCoolMobileApp`, not `Throughstone`). Two ways:
   - **Clone the latest release** into a project-named folder (e.g. `acme`):
     ```bash
     git clone --branch v2.2.0 https://github.com/mherschberg/Throughstone.git acme
     cd acme
     ```
     `--branch` takes a tag here, so this pins the **2.2 release**. Without the flag you get
     `main`, which holds the latest release: Throughstone is built on other branches and
     reaches `main` only when a release ships. Releases are listed under
     [Releases](https://github.com/mherschberg/Throughstone/releases). Git will note a
     *detached HEAD* — that is expected when cloning a tag, and harmless here, because step 2
     removes the template's git history anyway.
   - **Or use GitHub "Use this template" ▸ Create a new repository.** Name the new repo for
     your project, then clone it into a folder of that name (e.g. `acme`). This path copies the
     **default branch**, `main`, which holds the latest release; use the clone above if you want
     a specific version:
     ```bash
     git clone <your-new-repo-url> acme
     cd acme
     ```
     GitHub template repos already contain a template-created commit. Because `init.sh`
     creates fresh project history, it will not automatically reuse that non-empty `origin`
     in **mono-repo-for-now**; if it did, a normal push to the generated trunk branch would fail.
     Use the template path as a download vehicle, then add an empty remote later, delete
     the GitHub repo before using GitHub remote creation, or deliberately replace the
     template-created remote yourself after reviewing the history. In a
     **multi-repo** setup, the root is only a workspace shell, so the template repo is just a
     download vehicle — use `--remotes=yes` or add remotes later for the docs and prompts
     repos. Once setup is done, delete the template repo unless you replace its history with
     your project's: it still holds Throughstone's files, including a CI workflow that runs
     Throughstone's tests, and issue templates that point to Throughstone.

   Everything from here runs *inside* this folder. After setup it is just the shell around your
   repos, or in mono-repo-for-now the one repo itself (see [Layout](#layout)), so its name is
   cosmetic — but matching it to your project keeps things clear.

2. **Run the setup wizard** from inside that folder:
   ```bash
   ./init.sh
   ```
   It asks a few questions (new project or existing codebase, project slug, repo layout,
   **license**, solo or team, optional remotes) and shows your answers for you to confirm. Then
   it detaches this download from the template's git history, renames the `{{PROJECT}}`
   placeholder everywhere but `init.sh` to your slug, stamps your chosen open-source `LICENSE`
   when applicable, and initializes your repo(s). In mono-repo-for-now it reuses an existing root `origin` only when that origin
   appears empty; non-empty template-created origins are left unattached so setup does not lead
   you into a failed or destructive push. See [`init.sh`](init.sh).

   Prefer to script it? Flags answer its questions — run `./init.sh --help` or see
   [What `init.sh` flags are available?](#what-initsh-flags-are-available) for the full list.
   You can pre-answer non-interactively, e.g.:
   ```bash
   ./init.sh --non-interactive --slug=acme --desc="platform for roadrunner catching" \
             --license=mit --holder="Acme Inc." --layout=multi
   ```
   Most flags you omit are still prompted (without `--non-interactive`); with it, a missing
   required value is an error. Add `--dry-run` to see the answers and checks without changing
   anything. `init.sh` first checks that `git` and `perl` are present. When
   it finishes you can delete `init.sh` — it has done its job.

   Repository visibility is separate from licensing, and the two use different words.
   **`private` is about visibility**: when creating GitHub remotes, use `--visibility=private` or
   `--visibility=public`; the default is private. **`proprietary` is about licensing**: it means no
   `LICENSE` file is created and nobody is granted reuse rights. They are independent — a private
   repo can carry MIT, and a public repo can be proprietary. Public visibility with
   `--license=proprietary` publishes the source without granting open-source reuse rights, so the
   wizard warns before creating that combination.

   GitHub remotes can be auto-created with `gh`:
   ```bash
   ./init.sh --slug=acme --desc="..." --layout=multi --remotes=yes \
             --remote-provider=github --owner=your-org
   ```

   For Bitbucket, GitLab, or another Git host, create empty repos first and pass their URLs:
   ```bash
   ./init.sh --slug=acme --desc="..." --layout=multi --remotes=yes \
             --remote-provider=manual \
             --docs-remote=git@bitbucket.org:your-team/acme-docs.git \
             --prompts-remote=git@bitbucket.org:your-team/acme-prompts.git
   ```
   Mono-repo-for-now projects use `--remote-url=...` instead; if the checkout already has an empty
   non-Throughstone `origin`, `--remotes=yes` reuses and pushes it with plain Git.

3. **Start your AI agent in the project folder, and send it one command.** Launch your
   agent however you normally do (Claude Code, Codex, … — start it yourself; this scaffold
   doesn't try to launch it for you), with its working directory set to the project folder
   (the one containing `Code/` and `prompts/`). Then send it this single message:

   > **Read AGENTS.md and follow it.**

   That's the whole handoff — the same command for every project and every agent (no paths
   or project name to fill in). The agent reads the context, sees the project hasn't been
   started yet, and **begins the kickoff on its own**: it greets you, creates your local
   user profile with your experience level and elaboration setting, and helps you write the project brief
   (`Code/{{PROJECT}}-docs/overview.md`) right in the chat. Just describe your idea when it
   asks — you don't have to pre-write anything.

   From there the agent proposes a roadmap and starts the architecture STEP; you work
   through the architecture sessions one at a time
   (*"Run STEP-1.1: System Overview, Requirements & Non-Goals"*), then move into
   building. In any later chat, the same **"Read AGENTS.md and follow it"** resumes where
   you left off (it reads the roadmap in `prompts/STEP-index.md`) rather than re-running the
   kickoff.

   > *Prefer to write the brief yourself first?* You can — fill in
   > `Code/{{PROJECT}}-docs/overview.md` before sending the command.

   > *Adopting an existing codebase?* The same command starts the adoption instead of the
   > kickoff: see [Can I use this with an existing
   > project?](#can-i-use-this-with-an-existing-project).

## Videos

These videos follow a sample project, **AlignedDating**, a fictional dating app built with
Throughstone. Watch them in order to see the setup flow, the early design sessions, the
architecture artifacts Throughstone creates, and how the work gets broken into implementation
STEPs.

1. [Throughstone: Welcome to Throughstone](https://youtu.be/XIpP5yhlFOg) —
   A general overview of what Throughstone does and its benefits.
2. [Throughstone: Initial Setup](https://youtu.be/mSjY8XW9lUM) —
   How to install Throughstone to start your project.
3. [Throughstone: Business Overview Walkthrough](https://youtu.be/JestTGLVMwA) —
   An overview of the first interactive session, describing your project.
4. [Throughstone: Moving to the Next Sessions](https://youtu.be/16jq3MzZPvI) —
   Shows how the system guides you automatically so you can focus on your product, not the
   process.
5. [Throughstone: Conditional Sessions](https://youtu.be/OS0p9Riy_28) —
   An overview of how conditional sessions work (optional architecture sessions based on your
   needs).
6. [Throughstone: Scaling Session Example](https://youtu.be/dNaleBhDKe4) —
   Deep dive into an example session (scaling).
7. [Throughstone: Observability Session Example](https://youtu.be/88a0TXvQAKs) —
   Deep dive into an example session (observability).
8. [Throughstone: Glossary Session Example](https://youtu.be/RbsYeFkOgtQ) —
   The system glossary, what it is and how it helps your project.
9. [Throughstone: Post Architecture Session File Example](https://youtu.be/hcX2-mw7Oj4) —
   Shows what files get created by the architecture sessions.
10. [Throughstone: Creating Steps](https://youtu.be/bDjWrMow_Qk) —
    Shows how the development work gets broken down into smaller feature sets.

---

## Layout

In a multi-repo project, the **workspace root is not a repo** — it's a per-machine shell holding
only pointers/config. Everything durable lives in sibling repos:

```
your-project/                    ← workspace shell (per-machine, not a repo)
├── CLAUDE.md, AGENTS.md         ← per-machine pointers to the canonical context
├── .claude/                     ← per-machine agent config
├── .throughstone/               ← per-machine local user profile
├── init.sh                      ← one-time setup wizard (this download)
├── doctor.sh                    ← small wrapper that runs the status/check/links helpers
├── prompts/                     ← [repo] prompts/STEP-index.md roadmap + archived STEP plans/prompts
├── Upcoming Prompts/            ← scratch for the in-flight STEP (not a repo)
├── worktrees/                   ← git worktrees for STEPs, if you use them (not a repo)
└── Code/
    └── {{PROJECT}}-docs/         ← [repo] the docs hub — almost all durable content:
        ├── AGENTS.md            ← canonical agent context
        ├── METHOD.md            ← the methodology — read this
        ├── BOOTSTRAP-PROMPT.md  ← the kickoff prompt
        ├── overview.md          ← your project brief (the kickoff drafts it with you)
        ├── rules.md             ← the project's standing rules, read every session
        ├── notes.md             ← open work and notes that aren't a STEP, a rule or a risk
        ├── inputs/              ← documents you provide (specs, designs, research) — sessions read these
        ├── templates/           ← architecture docs, sessions, ADRs, STEP plans, READMEs
        ├── architecture/  adr/  coding-standards/  registries/  reports/  runbooks/
        └── scripts/             ← setup-workspace.sh (onboard a new developer's machine)
```

> `{{PROJECT}}` is a placeholder the wizard replaces with your project's slug.

> *If you chose **mono-repo for now** in `init.sh`, the workspace root itself is the single
> repo and `prompts/` / `Code/` are folders inside it — the multi-repo split above is the
> target, to move to when the architecture asks for it. See
> [`Code/{{PROJECT}}-docs/METHOD.md`](Code/{{PROJECT}}-docs/METHOD.md) §7.*

**Start with [`Code/{{PROJECT}}-docs/METHOD.md`](Code/{{PROJECT}}-docs/METHOD.md)** to
understand how the project is organized.

For day-to-day project health checks, `./doctor.sh status` reports the next action,
`./doctor.sh check` runs the read-only structural checks, and `./doctor.sh links` checks durable
docs for stale local Markdown links. It is only a root shortcut for the Bash helpers in
`Code/{{PROJECT}}-docs/scripts/`.

## Updating after setup

Throughstone is copied into your project at bootstrap; later template improvements do not
apply automatically. That is intentional: your architecture docs, ADRs, prompts, generated
repo files, and application code become project-owned state.

If you want to compare a bootstrapped project against a newer Throughstone release, use the
scaffold update guide in the docs hub:
[`Code/{{PROJECT}}-docs/UPDATING-THROUGHSTONE.md`](Code/{{PROJECT}}-docs/UPDATING-THROUGHSTONE.md).
It defines a conservative process: report first, protect project-owned files, review even
script updates, and apply only verified scaffold/process changes.

## Works with any agent

The methodology, prompts, and templates are plain Markdown + a Bash wizard — nothing is
tied to one AI tool. The only tool-specific files are thin pointers (`CLAUDE.md` for Claude
Code, `AGENTS.md` for Codex and others) that both point at the same canonical context. Use
whichever agent you like.

## FAQ

### What kinds of projects is Throughstone best for?

Throughstone is best for software you expect to maintain: a product, internal business tool,
serious open-source project, or anything where architecture, security, tests, and future
changes matter. It is probably too much ceremony for a throwaway demo, quick script, school
assignment, or one-off prototype you do not plan to keep.

### What do I need before I start?

You need an idea and a local AI coding agent. A page or two of notes helps, but it is not
required; the kickoff interview can help you turn a rough idea into the initial project
brief. For setup, you need a POSIX shell, `git`, and `perl` as described in the
[Quickstart](#quickstart).

### Why does Git say the release tag "is not a commit"?

When you clone a release, Git 2.49 and later print a line like this:

```
warning: refs/tags/v2.2.0 eb3af4c50817bb165620083044ac15c367135764 is not a commit!
```

It is harmless: the clone worked, and you have exactly that release's files. A release tag here
is a small record that points to the release's commit. Git warns that the record isn't a commit,
then follows it to the one it names. Carry on with the [Quickstart](#quickstart).

### What `init.sh` flags are available?

`./init.sh` runs interactively by default. Flags pre-answer setup questions; most omitted
answers are still prompted unless you pass `--non-interactive`. Flags take precedence over the
matching environment variables.

| Flag | Env var | Values | Purpose |
|------|---------|--------|---------|
| `--mode=MODE` | `INIT_MODE` | `new`, `existing` | New project, or adopt an existing codebase; `--non-interactive` falls back to `new`. |
| `--slug=SLUG` | `INIT_SLUG` | lowercase kebab-case | Project slug used for generated paths and placeholders. |
| `--desc=TEXT` | `INIT_DESC` | one-line text | Seed project description. |
| `--license=NAME` | `INIT_LICENSE` | `mit`, `bsd-3`, `apache-2.0`, `proprietary` | Project license posture. Not repository visibility — see `--visibility`. |
| `--holder=NAME` | `INIT_HOLDER` | text | Copyright holder for open-source licenses. |
| `--layout=LAYOUT` | `INIT_LAYOUT` | `multi`, `mono` | Repo layout; `--non-interactive` falls back to `multi`. Adopting an existing codebase (`--mode=existing`) is `multi` only, and refuses `mono`. |
| `--registries=yes\|no` | `INIT_REGISTRIES` | `yes`, `no` | **Deprecated and ignored.** `registries/` always ships in both layouts; `no` keeps the directory and prints a deprecation notice. |
| `--collab=MODE` | `INIT_COLLAB` | `solo`, `team` | Collaboration wording and ADR authority defaults; `--non-interactive` falls back to `solo`. |
| `--adr-authority=TEXT` | `INIT_ADR_AUTHORITY` | text | Who accepts ADRs in team mode. |
| `--trunk-branch=NAME` | `INIT_TRUNK_BRANCH` | valid Git branch name | Generated repo trunk branch; default is `main`. |
| `--remotes=yes\|no` | `INIT_REMOTES` | `yes`, `no` | Set up Git remotes during init; default is `no`. |
| `--remote-provider=PROVIDER` | `INIT_REMOTE_PROVIDER` | `github`, `manual` | Use GitHub CLI or existing remote URLs; `--remotes=yes` without a remote URL falls back to `github`. |
| `--owner=OWNER` | `INIT_OWNER` | GitHub user/org | GitHub owner/org for `--remote-provider=github`. |
| `--remote-url=URL` | `INIT_REMOTE_URL` | Git URL | Existing mono-repo remote URL for manual setup. |
| `--docs-remote=URL` | `INIT_DOCS_REMOTE` | Git URL | Existing docs repo remote URL for manual multi-repo setup. |
| `--prompts-remote=URL` | `INIT_PROMPTS_REMOTE` | Git URL | Existing prompts repo remote URL for manual multi-repo setup. |
| `--visibility=VALUE` | `INIT_VISIBILITY` | `private`, `public` | GitHub repo visibility; default is `private`. |
| `-y`, `--yes`, `--non-interactive` | `INIT_NONINTERACTIVE` | none / `1`, `true`, `yes` or `y` | Never prompt; error on missing required values. |
| `--dry-run` | `INIT_DRY_RUN` | none / `1`, `true`, `yes` or `y` | Ask every question and run every check, show the answers, then stop before changing anything. |
| `-h`, `--help` | | none | Show the help text and exit. |

### What documents does Throughstone create?

Good documentation gives the project a memory: what you decided, why you decided it, and
what future work is supposed to respect. That matters especially with AI-assisted coding,
where it is easy to generate a lot of code faster than anyone can reconstruct the reasoning
behind it.

See [Throughstone Artifact Trail](ARTIFACT-TRAIL.md) for a guided tour with representative
snippets. In short, Throughstone creates a project documentation hub under
`Code/{{PROJECT}}-docs/` and a sibling `prompts/` history repo, which in mono-repo-for-now is a
folder of the one repo. The core files include:

- `overview.md` — the project brief.
- `inputs/` — a drop point for documents you already have (product specs, prior
  architecture/design docs, UI mockups, research); the kickoff and architecture sessions read
  and build on them.
- `METHOD.md` and `AGENTS.md` — the process and agent instructions.
- `rules.md` — the project's standing rules, which every session reads and the check-in prunes.
- `notes.md` — open work and notes that aren't a STEP, a rule or a risk.
- `prompts/STEP-index.md` — the roadmap of planned work.
- `architecture/` — living architecture documents.
- `adr/` — architecture decision records.
- `coding-standards/` — stack and style guidance.
- `runbooks/` — repeatable operating procedures.
- `registries/` — repo inventory, accepted risks and technical debt, the input capture log, and
  the security review ledger.
- `reports/` — check-in, security review, incident, and test-result reports.
- `templates/` — reusable templates for future docs, ADRs, plans, and prompts.

The default STEP-1 architecture set covers: system overview, roadmap, component boundaries,
data model, scaling, security, UI/design system, infrastructure, environments,
observability, interface contracts, test strategy, glossary, and a cross-cutting review.

Some architecture documents are conditional because not every project needs the same level of
detail. Throughstone adds native app architecture when the project includes mobile or desktop
clients; identity/auth when the system has users, accounts, permissions, or login; and
privacy/compliance/data governance when the project stores personal, sensitive, regulated, or
retention-sensitive data. Those sessions are included when they affect the design, and skipped
or deferred with an explicit reason when they do not.

### Is this just better vibe-coding prompts?

No. Throughstone is not trying to solve AI coding by adding more rules and guidance. AI
agents still speculate, miss existing patterns, add accidental scope, and make
plausible-looking mistakes. (Eventually you'll need an experienced developer on the project
to handle this.)

Throughstone's approach is to move as much project judgment as possible out of a long chat
and into a durable process. Architecture comes first, decisions are recorded, work is split
into scoped STEPs, each STEP has review criteria, and periodic check-ins reconcile code back
against the docs. The goal is not to make the AI incapable of being wrong; it is to make wrong
turns smaller, easier to see, and less likely to compound into an unmaintainable project.

Not every change has to become a STEP. Tiny, well-understood fixes can stay in the normal
issue, branch, PR, test, and commit trail. STEPs are for work that needs planning, sequencing,
coordination, architecture/doc review, or durable context for the next person or agent.

Throughstone doesn't fix AI coding problems, but it reduces project risk.

### Why does Throughstone do architecture before code?

Because AI agents are fast enough to turn an unclear idea into a lot of code before anyone has
decided what the system is supposed to be. STEP-1 deliberately produces architecture docs and
decision records before application code, so core choices about scope, data, security,
deployment, testing, and interfaces are intentional instead of accidental.

The point is not to freeze the project forever. It is to give the work a clear starting shape
before implementation begins.

### Does this let a non-developer ship production software alone?

Not by magic. A non-developer can use Throughstone to describe the product, make guided
architecture decisions, and work with an AI agent in a much more disciplined way than an
open-ended chat. That can get a project much farther than raw prompting.

But production software still needs judgment: security, data correctness, deployment risk,
access control, payments, compliance, and other high-stakes areas deserve expert review.
Throughstone is meant to make that review cheaper and clearer by leaving behind architecture
docs, ADRs, scoped STEPs, tests, and a roadmap instead of a mystery pile of generated code.

### Can I use this with an existing project?

Yes. Run setup from a fresh download, not from inside your existing repo, and answer
*Existing codebase* to its first question (or pass `--mode=existing`). Then send your agent the
same *"Read AGENTS.md and follow it."* Instead of the kickoff interview, it:

- asks where your repos and documents are, and how deep to read a large system;
- inventories what it finds into a map of your code and documents you confirm, including what
  to leave out;
- runs the architecture sessions by reading your code: it drafts each answer from what the code
  does, confirms it with you, and asks you directly only what code can't show, such as intent
  and what comes next;
- takes in your existing design docs, keeping what's still true and noting where the code has
  moved on;
- finishes STEP-1 as a new project does, so what comes next is the same Phase-1 planning.

Your code is not rewritten. Each repo is registered in the workspace, moved there or left in
place behind a symlink, and gets only a README (or a section in yours) and the Throughstone
notice, in one commit. A part too big to read now can be deferred: it is logged as a risk and
comes back at a check-in, so a large system can come under the method a piece at a time.
Adoption sets up a multi-repo workspace: an existing monorepo comes in as one of its repos,
beside the two setup creates, one for documentation and one for prompts.

### Can I change decisions later?

Yes. Architecture-first does not mean architecture-once. If an assumption changes, rerun the
relevant architecture session, update the architecture doc, and record any significant change
with a new ADR or an amendment to the old one. Throughstone treats documentation as living
project state, not a museum.

### Do I have to keep using Throughstone after setup?

No. The generated project is yours, and the files are plain Markdown and normal repos. But the
value comes from continuing the discipline: working in scoped STEPs, keeping the roadmap
current, recording important decisions, and updating architecture docs when reality changes.

That does not mean every ticket needs a STEP. For small one-off changes, use your normal issue
tracker and PR process. Create or promote to a STEP when the work is large, ambiguous,
cross-repo, architecture-affecting, or important enough that future contributors need the
planning record.

### Can I use my own coding standards, runbooks, and processes?

Yes. The generated `coding-standards/`, `runbooks/`, `templates/`, `METHOD.md`, and agent
instructions are starting points. You can add your own files, replace the defaults, or edit
the Throughstone versions to match your team's existing standards.

For durable changes, put the standards in the repo so future agents and contributors can read
the same source of truth.

### What if I want the Throughstone process to be different?

You can change it. For a one-off exception, tell the AI agent what you want to do differently
for that task.

A standing rule for your agents goes in the docs hub's `rules.md`. For a lasting change to the
process itself, update the Throughstone process files: `METHOD.md`, the docs hub's `AGENTS.md`,
templates, runbooks, coding standards, or related project docs. You can do this by hand or by
telling the agent to modify those files. Once changed, future agents can read and follow the
updated process from disk instead of relying on chat memory.

That flexibility cuts both ways: changing the process can be useful, but it can also weaken
the guardrails that make Throughstone valuable. Treat major process changes like project
decisions: document them, and use an ADR when the change affects how future work should be
done.

### How do I update my project when Throughstone improves?

Throughstone is copied into your project at setup time; template improvements do not apply
automatically. Use the scaffold update guide in
[`Code/{{PROJECT}}-docs/UPDATING-THROUGHSTONE.md`](Code/{{PROJECT}}-docs/UPDATING-THROUGHSTONE.md)
to compare carefully and apply only the updates that make sense for your project.

### Can multiple people or agents work on the same project?

Yes. Throughstone includes collaboration conventions for branch-per-STEP work, STEP-number
reservation, overlap warnings, and ADR-based decisions. Treat that layer as useful but still
evolving, and expect the team to refine it as real projects exercise it.

### Do I need Claude Code or Codex specifically?

No. Use the agent or AI-enabled IDE you already prefer: Claude Code, Codex, Cursor,
Antigravity, or another tool. Throughstone is just files, prompts, scripts, and conventions in
your project folder. As long as your tool can read the workspace, edit files, and follow
`AGENTS.md` or `CLAUDE.md`, it can participate.

If your IDE has its own rule system, keep standing rules for your agents out of it, so that every
tool can read them: the project's go in the docs hub's `rules.md`, and your own in your
`.throughstone/local-user.md`. Treat Throughstone's docs as the project source of truth: the agent
should read the canonical context, follow the STEP plan, and update the architecture docs and ADRs
when decisions change.

### How is Throughstone different from other AI coding projects?

The AI-coding ecosystem is broad, and different GitHub topic pages surface different slices of
it. Many projects are tactical tools: agent runners, desktop workspaces, MCP servers,
code-search systems, memory layers, visual builders, skill registries, or tutorials. Others
are closer to Throughstone: repository harnesses, spec-driven workflows, domain-specific agent
bundles, or DevOps control planes for agent work.

Throughstone sits in that second group, but with a narrower bet: it is an
architecture-first project scaffold and working method for durable software projects. It does
not try to replace your coding agent, editor, model, issue tracker, or deployment stack. It
gives the project a durable shape before implementation begins: architecture docs, ADRs, STEP
plans, runbooks, registries, status scripts, and agent handoff instructions that live in the
repo instead of disappearing into chat history.

The tradeoff is deliberate. Throughstone is less instant than a prompt-to-app tool, and it is
too much process for throwaway experiments. It is aimed at software you expect to maintain:
products, internal business tools, serious prototypes, and open-source projects where future
humans or agents need to understand what was decided and why.

Throughstone should work well alongside other projects in the ecosystem. Use tools like
semantic code search, current-docs MCP servers, worktree-based agent runners, visual builders,
or tracker integrations when they help. Throughstone's job is to keep the project
architecture, decisions, risks, and next steps coherent while those tools do the tactical and
operational work.

## Contributing & community

Throughstone launched as a single-maintainer project and the hope is that it grows — bug
reports, fixes, and ideas are genuinely welcome. A few starting points:

- **[CONTRIBUTING.md](CONTRIBUTING.md)** — how to propose changes (small fixes vs. larger
  method changes).
- **[Code of Conduct](CODE_OF_CONDUCT.md)** — be kind; this is a welcoming community.
- **[Security policy](SECURITY.md)** — how to report a vulnerability privately.

## Contact & support

- **Questions / how do I…?** — open a [Discussion](../../discussions).
- **Bugs and feature ideas** — open an [Issue](../../issues).
- **Security reports** — please use the private channel in [SECURITY.md](SECURITY.md), not a
  public issue.
- **Conduct concerns** — email **hershey@throughstone.org** (see the [Code of Conduct](CODE_OF_CONDUCT.md)).

## License

This Throughstone template is released under the [BSD 3-Clause License](LICENSE) — use
it freely. `init.sh` asks whether **your** project is open source (MIT, BSD-3, or Apache-2.0)
or proprietary. Open-source projects get the selected project `LICENSE`; proprietary
projects get no project license file. The selected license in the docs hub is the canonical copy.
When an application-code repo is added, its license files follow
`Code/{{PROJECT}}-docs/runbooks/register-repo.md` step 3. The durable selection is recorded in
the docs hub's `.throughstone/project-license`, so deleting or losing the canonical `LICENSE`
causes an error instead of silently changing an open-source project to proprietary.
Throughstone-authored scaffold material remains under BSD-3-Clause, so `init.sh` retains that
separate notice as `LICENSE-THROUGHSTONE` in each independently distributed repo that contains
it, including the root of a mono-repo. Generated repos also include `LICENSING.md` to state that
the Throughstone notice does not license proprietary application code. Your application code is
therefore governed by the open-source license you chose or remains proprietary (an existing repo
you bring into the project keeps its own licensing), while retained Throughstone material keeps
its original license.

> **A note on the name.** The BSD-3-Clause license covers the *code*, not the *name*.
> "Throughstone" is a trademark of Mark A. Herschberg — you're welcome to say you *use*
> Throughstone, but please don't name your own fork or product after it. See
> [TRADEMARK.md](TRADEMARK.md).
