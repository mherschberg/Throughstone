# {{PROJECT}} — Documentation Hub

The durable home for **what {{PROJECT}} is and why** — architecture, decisions, standards,
and the method that governs how it's built. This hub is *state* (the system as it is now);
`prompts/` at the workspace root is *history* (how it was built, STEP by STEP).

> This is a pointer. The substance lives in the files below — don't duplicate them here.

## Start here
- **Humans:** read [`METHOD.md`](METHOD.md) once — how this project is structured (Phase ▸
  STEP ▸ substep, architecture-first, the durable doc genres). The project brief is
  `overview.md` (written during kickoff).
- **New contributors:** read [`ONBOARDING.md`](ONBOARDING.md) for the first end-to-end path:
  set up an existing project workspace, read state from disk, and start your first
  contribution STEP.
- **AI agents:** [`AGENTS.md`](AGENTS.md) is your canonical context — start there. The
  workspace-root `CLAUDE.md` / `AGENTS.md` just point to it. New project? It routes you to
  [`BOOTSTRAP-PROMPT.md`](BOOTSTRAP-PROMPT.md) for kickoff.

## What's here
| Path | What |
|------|------|
| [`METHOD.md`](METHOD.md) | The method — read once before working here. Its §10 is the next-action resolver. |
| [`AGENTS.md`](AGENTS.md) | Canonical agent context — where every chat starts. |
| [`BOOTSTRAP-PROMPT.md`](BOOTSTRAP-PROMPT.md) | The kickoff prompt for a new project. |
| [`RETCON-PROMPT.md`](RETCON-PROMPT.md) | The prompt for adopting an existing codebase. |
| [`ONBOARDING.md`](ONBOARDING.md) | New contributor setup guide for joining an existing project and starting the contributor's first STEP. |
| [`CALIBRATION.md`](CALIBRATION.md) | What each experience level and elaboration setting means for how an agent asks and explains, the paragraph to write under each value in the profile, and worked examples. |
| [`rules.md`](rules.md) | The project's standing rules for agents and people. Every session reads it; the check-in prunes it. |
| [`notes.md`](notes.md) | Open work and notes that aren't a STEP, a rule or a risk. |
| [`UPDATING-THROUGHSTONE.md`](UPDATING-THROUGHSTONE.md) | How to compare and selectively adopt newer Throughstone scaffold/process changes after bootstrap. |
| [`upgrades/`](upgrades/) | What an existing project does to take each Throughstone release, one file per release. |
| [`inputs/`](inputs/README.md) | Documents *you* bring that inform the design — specs, prior docs, UI designs, research. The architecture sessions read from here. |
| [`architecture/`](architecture/README.md) | *What* the system is — living, versioned design docs (indexed). |
| [`adr/`](adr/README.md) | *Why* it's that way — point-in-time decision records (indexed). |
| [`coding-standards/`](coding-standards/README.md) | Per-language engineering standards (indexed). |
| [`runbooks/`](runbooks/README.md) | Repeatable procedures (indexed). |
| [`registries/`](registries/README.md) | Machine-readable inventories — repo map (`repos.yml`), accepted risk / tech-debt index (`risks.yml`), input capture log (`input-captures.yml`), and security review ledger (`security-reviews.yml`) (indexed). |
| [`reports/`](reports/README.md) | Durable review and operational reports, including check-in, incident, security review, and test-result reports. |
| [`templates/`](templates/) | The session, STEP, and doc templates the method runs from. |
| [`scripts/`](scripts/) | Setup and doctor helpers — status, structural checks, stale-link checks, workspace setup, and project-license propagation. |

> Built with **Throughstone**. The scaffold files (`METHOD.md`, `templates/`, `runbooks/`,
> `scripts/`) are © 2026 Mark A. Herschberg under BSD-3-Clause — full text in
> `LICENSE-THROUGHSTONE`, which opens by saying it covers only Throughstone's own material and is
> not the license of the repository it sits in. Your application code and project docs are yours,
> by default under the open-source license you chose at setup or kept proprietary. When an
> application-code repo is added, its licence files follow `runbooks/register-repo.md` step 3.
> Report a problem in Throughstone's own files at
> <https://github.com/mherschberg/Throughstone/issues>, and a security problem privately at
> <https://github.com/mherschberg/Throughstone/security/advisories/new>.
