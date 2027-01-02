# Updating Throughstone

Use this when you want to compare a bootstrapped project against a newer Throughstone
template release and decide whether to bring over scaffold improvements.

Trigger phrases:
- "check for Throughstone updates"
- "update the scaffold"
- "compare this project to the latest Throughstone template"
- "what should we watch for if we don't upgrade?"

This is **scaffold/method maintenance**, not a created-project runbook. Runbooks cover the
project you are building; this file covers the Throughstone machinery copied into that
project. If an update changes method rules, agent behavior, collaboration rules, CI, or
multiple repos, turn it into a tracked STEP before applying it, once the kickoff has run (§7).

## 1. Principles

- **Default to advisory.** The first action is always a report, not a write.
- **Do not treat unchanged-local as safe.** It only means the file can be replaced without a
  text merge; the behavioral risk may still be high.
- **Project state is protected.** Never automatically update architecture docs, ADRs,
  project overview, STEP history, application code, or stamped/generated repo files.
- **Make rollback boring.** Apply updates only when every affected repo has a clean working
  tree and index, tag each repo before and after the upgrade (§6), use the branch required by
  this guide, and keep the report with the change.

## 2. File Buckets

| Bucket | Examples | Update policy |
|--------|----------|---------------|
| **Tools / scripts** | `scripts/status.sh`, `scripts/check.sh`, `scripts/setup-workspace.sh`, the docs hub's `.github/workflows/method-check.yml` | Review required. May be replaced when local still matches the installed baseline, but still report behavioral implications. |
| **Process docs** | `METHOD.md`, `AGENTS.md`, `BOOTSTRAP-PROMPT.md`, `RETCON-PROMPT.md`, `CALIBRATION.md`, `ONBOARDING.md`, the docs hub's own `README.md`, the `README.md` files in `inputs/`, `registries/`, `reports/` and its subfolders, `UPDATING-THROUGHSTONE.md`, `prompts/README.md`, `runbooks/*.md`, `upgrades/*.md`, `coding-standards/*.md` | Review required. Changes may alter how contributors or agents work. Apply as a coherent group when files reference each other. |
| **Templates for future use** | `templates/*.md`, `templates/architecture-sessions/*.md`, `templates/ci/*.yml`, `templates/ci/gitlab/*.yml` | Future-only by default. Updating them affects newly generated docs/sessions/repos; it does not rewrite existing generated outputs. |
| **Stamped/generated files** | a repo `README.md` Throughstone stamped, the `## Role in <project>` section it adds to a README the repo already had, `LICENSE-THROUGHSTONE`, copied CI workflows, `.env.example`, STEP plans | Project-owned after creation. Never auto-update; provide advisory diffs only if explicitly requested. |
| **Project state** | `overview.md`, `rules.md`, `notes.md`, `architecture/`, `adr/`, `prompts/STEP-index.md`, `prompts/<phase>/`, application code repos | Never auto-update from upstream Throughstone. Changes happen through the normal method: sessions, ADRs, STEPs, and check-ins. |

`prompts/README.md` is the exception inside `prompts/`: it is scaffold/process guidance for
future STEP authoring, not project history. Review it like other process docs. The STEP index,
phase folders, archived PLANs, and archived substep prompts remain protected project state.

## Migrations

One file per release, in `upgrades/`, newest first. Each says only what an existing project does
to take that release; what changed, and why, is in `CHANGELOG.md`. Read the files for every
release newer than the one your project is on, and apply them one release at a time, oldest
first: each file starts from the release before it.

| Release | File |
|---|---|
| 2.3 | [`upgrades/2.3.md`](upgrades/2.3.md) |
| 2.2 | [`upgrades/2.2.md`](upgrades/2.2.md) |
| 2.1 | [`upgrades/2.1.md`](upgrades/2.1.md) |
| 2.0 | [`upgrades/2.0.md`](upgrades/2.0.md), with the legacy local-user-profile migration |
| 1.7.1 | [`upgrades/1.7.1.md`](upgrades/1.7.1.md) |
| 1.7 | [`upgrades/1.7.md`](upgrades/1.7.md) |

## 3. Manual Mode

Throughstone ships no updater tool, so an update is done by hand:

1. Pick the target Throughstone release or commit from
   `https://github.com/mherschberg/Throughstone`.
2. Read the target release notes / `CHANGELOG.md` and identify the scaffold/process changes
   you may want.
3. Compare only scaffold/process material: `METHOD.md`, `AGENTS.md`, `BOOTSTRAP-PROMPT.md`,
   `RETCON-PROMPT.md`, `CALIBRATION.md`, `ONBOARDING.md`, the docs hub's own `README.md`, the
   `README.md` files in `inputs/`, `registries/`, `reports/` and its subfolders, the docs hub's
   `.github/workflows/method-check.yml`, `UPDATING-THROUGHSTONE.md`, `prompts/README.md`,
   `templates/`, `runbooks/`, `upgrades/`, `coding-standards/`, and `scripts/`.
4. Treat the file buckets in §2 as the authority. Never manually copy protected project state
   from upstream.
5. For each candidate change, write a short report: target release/ref, files reviewed,
   implication/risk, recommendation, and whether it needs a tracked STEP.
6. Apply only the reviewed changes the user explicitly approves, following the apply and STEP
   rules in §6 and §7, then run `./doctor.sh check`.
7. If the user decides not to upgrade, offer to go through what the newer releases fix. Read
   `https://github.com/mherschberg/Throughstone/blob/main/KNOWN-ISSUES.md`. It links each
   release's list of the problems it fixed in the release before it. Read every list newer than
   this project's release, newest first. This project's release is in its newest
   `post-upgrade-Throughstone-` tag; with no such tag, it is the newest release with a file in
   `upgrades/`; if neither settles it, ask the user. If the lists are long, say so and ask
   whether to upgrade instead. For each item, use its "how to tell" to check whether it has
   happened here, and offer its fix if it has. An item about how agents behave can't be fixed
   once: ask, item by item, whether to keep watching for it, and add each one the user wants to
   `overview.md` under `## Watch for (staying on <release>)`, with this line under the heading:
   "Watch for these quietly; raise one only when you see it happen." To stop watching for one,
   delete its line; delete the heading when none is left.

## 4. Compare Model

For every scaffold-managed file, compare three versions:

| Version | Meaning |
|---------|---------|
| **base** | the file as your project received it, in the Throughstone release it was built from |
| **local** | the file currently in this project |
| **upstream** | the file in the target Throughstone release |

Classify the result:

| Classification | Meaning | Default action |
|----------------|---------|----------------|
| **already-current** | `local == upstream` | Report only. |
| **upstream-only** | `local == base`, upstream changed | Candidate for apply, still review risk. |
| **local-only** | local changed, upstream unchanged | Keep local; no update needed. |
| **diverged** | local changed and upstream changed | Manual review or merge; do not auto-apply. |
| **baseline-unknown** | the base cannot be found or verified | Report only; require manual review before any baseline is adopted or update is applied. |
| **protected** | file is project-owned or generated | Never auto-apply. |

Use precise wording: **"unchanged locally"** is acceptable; **"safe to apply"** is not.
Do not treat today's local file as the base. Mark a file `baseline-unknown` unless it can be
checked against the release your project was built from, with your project's name in place of
the placeholder, or the user explicitly adopts a reviewed file as the new baseline.

## 5. Mechanical Risk Signals

Flag at least these in the report:

- executable bit changed
- shell script changed
- file contains or changes `git`, `gh`, `ssh`, `curl`, `wget`, `rm`, `mv`, `cp`, `chmod`,
  `chown`, `sudo`, `aws`, `kubectl`, or remote URLs
- status resolver or agent context changed (`status.sh`, `AGENTS.md`, `METHOD.md`)
- collaboration or numbering rules changed
- CI workflow changed
- file deletion or rename
- placeholder handling changed (the Throughstone project-placeholder token, generated project
  slug, repo paths)
- update group is incomplete
- affected repo has uncommitted changes

Any one of them makes the change review-required, whatever the release notes say.

## 6. Apply Rules

Only apply when all of these are true:

- user explicitly requested apply
- every affected repo has a clean working tree and index before any branch is created or switched
  and before any file is written. Untracked files the update won't commit don't count, such as a
  STEP's PLAN and substep prompts in `Upcoming Prompts/`, or the root `.throughstone/local-user.md`.
  Leave them where they are, and stage the update's files by path, not with `git add -A`, which
  would commit them.
- the upstream release or ref was chosen
- file is not protected
- file is either `upstream-only` with a verified baseline or the user selected a manual merge
  result
- all files in the required update group are included

Reserve, tag, then branch. If §7 makes the upgrade a STEP, reserve its number on the trunk first.
Then, before the upgrade branch is created, tag the trunk branch in each affected repo, with the
release you are upgrading to and today's date, and push the tag when you push the branch:

```bash
git tag -a pre-upgrade-Throughstone-<release>-<YYYY-MM-DD> -m "Before the Throughstone <release> upgrade" <trunk>
```

For example, `pre-upgrade-Throughstone-2.2-2026-12-15`. If a tag of that name already exists, ask
the user what to do. Never move or replace an upgrade tag.

Branch rule:

- If the update meets the STEP threshold in §7, reserve a STEP and use the normal
  `step-NNNN-short-name` branch.
- If the update does not meet that threshold, use a dedicated scaffold-update branch so the
  change is still reviewable and easy to roll back.

After apply:

1. Run the docs hub checks (`./doctor.sh check`).
2. Preserve the update report in the branch or commit message.
3. Tell the user what changed, what was skipped, and which manual review items remain.
4. Once the upgrade has merged, tag the trunk branch in each affected repo the same way, dated the
   day of the merge, and push the tag. If the user merges it, give them the commands.

   ```bash
   git tag -a post-upgrade-Throughstone-<release>-<YYYY-MM-DD> -m "After the Throughstone <release> upgrade" <trunk>
   ```

   The newest `post-upgrade-Throughstone-` tag says which release the project is on, and comparing
   it with its `pre-upgrade-` tag shows what the upgrade changed.
5. Where a migration you applied opens with a list of the problems its release fixes, under
   "Staying on … is fine", go through the list. Upgrading may not undo what a problem already
   left behind. For each item, use its "how to tell" to check whether it has happened here, and
   offer its fix if it has. The 2.0 migration's list is the exception: it says who should upgrade
   and has nothing to check.
6. If `overview.md` has a `## Watch for (staying on …)` section, delete each item that a release
   up to the one you upgraded to fixes, and the heading when none is left.

## 7. When To Make It A STEP

Make a tracked STEP when the update:

- changes `METHOD.md`, `AGENTS.md`, `status.sh`, collaboration rules, or STEP/ADR numbering
- touches more than one repo
- changes CI behavior
- requires manual merge decisions
- changes how future architecture sessions or planning sessions behave
- would affect an active team

Before the kickoff, while `overview.md`'s `PROJECT-STATUS` marker says `not-started`, make no STEP,
whatever the update touches. Use §6's scaffold-update branch and add no row to
`prompts/STEP-index.md`: the kickoff leaves STEP-1 as the index's only row, and the planning session
adds the STEPs after it.

The STEP's PLAN can be thin: point to this guide, list the update groups under review, and
define done as "report reviewed, selected updates applied, checks passed, skipped/protected files
recorded, and the post-upgrade tags made."
