# GitHub Actions coding standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so code is consistent from
> day one. Change anything that doesn't fit your team.
>
> **Cross-cutting.** Workflows build, test, and deploy the project whatever language it is
> written in, and they hold its most powerful credentials. Record real decisions (who may
> deploy, which cloud trusts the pipeline, any action you exempt from pinning) in an ADR and link
> it from this file.

**Baseline:** the workflows under `.github/workflows/`, starting with the two Throughstone ships
(`templates/ci/README.md`). Follow GitHub's
[workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)
and [secure use reference](https://docs.github.com/en/actions/reference/security/secure-use).
Lint with **actionlint** (syntax, expressions, script injection, and ShellCheck on `run:`
scripts) and audit with **zizmor** (injection, permissions, pinning, dangerous triggers, cache
poisoning). Pin both to a version and run them in CI so the standard is enforced, not just
documented; run zizmor so findings fail the job (`zizmor-action`'s default code-scanning mode
doesn't), and at v1.32.0 or later if the repository has a lockfile, since earlier versions don't
read it. The S0 security baseline's *CI hygiene* rows
(`runbooks/security-review-s0-checklist.md`) check the same ground at review time. A job that
builds or pushes a container image also follows [`docker.md`](docker.md) for the image: how it is
tagged, its SBOM and provenance, and its smoke test.

## Naming
- Workflow files in kebab-case, named for what they do (`ci.yml`, `release.yml`,
  `method-check.yml`). Give every workflow a `name:`.
- Job IDs in kebab-case. A job that is a **required status check** keeps its check name (its
  `name:`, or its ID if it has none), unique across all workflows: renaming it leaves the branch
  rule waiting for a check that never reports.
- Give a step a `name:` when its command doesn't say what it does at a glance.

## Documentation
- A comment at the top of each workflow says what triggers it, what it gates or ships, and
  anything a reader would otherwise have to work out (see the shipped templates).
- Comment the *why* of every write permission, every `if:` that guards a secret or a deploy,
  and every departure from this file.

## Project / module layout
- Workflows live directly in `.github/workflows/`; GitHub doesn't read subfolders. One workflow
  per concern — tests, release, scheduled jobs — rather than one file that does everything.
- Share steps with a **composite action** (`.github/actions/<name>/action.yml`, used as
  `uses: $/.github/actions/<name>`, which needs no checkout first; GitHub Enterprise Server
  uses `./`) and whole jobs with a **reusable workflow** (`on: workflow_call`, called as
  `uses: $/.github/workflows/<file>`). Pass a reusable workflow the secrets it needs by name
  rather than `secrets: inherit`.
- Keep `run:` blocks short. Once a script has logic worth testing, move it to a file under
  `scripts/` that follows [`shell.md`](shell.md), so it runs, and is tested, the same way on a
  laptop.
- A `run:` step with a pipeline sets `shell: bash` (on the step or under `defaults: run:`): an
  explicit `bash` adds `-o pipefail`, which the implicit default leaves out.

## Pinning & dependencies
- An action is code you run with the job's token and secrets, so vet a new one as
  `runbooks/dependency-supply-chain.md` Part 1 says.
- **Lock workflow dependencies** with a lockfile (`.github/workflows/actions.lock`, generated
  by the `gh actions-lock` CLI extension; never edited by hand). It pins every action an
  onboarded workflow uses, transitive ones included, so `uses:` lines can keep readable tags.
  Onboard every workflow, reference your own actions with `$/` (a `./` action isn't locked),
  and run `gh actions-lock --verify` on pull requests so a stale lockfile fails. It doesn't lock
  calls to reusable workflows in other repositories: pin those to a full-length commit SHA.
- Without a lockfile, **pin every action to a full-length commit SHA**, GitHub's own included,
  with the version in a comment (`uses: actions/checkout@<40-char-sha> # v7.0.1`). A tag can be
  moved to new code; a SHA can't. Check the SHA comes from the action's own repository, not a
  fork.
- Let **Dependabot** (`package-ecosystem: github-actions`) propose updates; it bumps SHA pins
  and the version comment on the same line, or the lockfile entry for an onboarded workflow. It
  raises no security alerts for SHA-pinned actions, so the periodic audit (runbook Part 2)
  covers them.
- Pin `docker://` images by digest and bump them by hand; Dependabot doesn't update them.
  Runner labels like `ubuntu-latest` move to new images; name a version (`ubuntu-24.04`) where a
  moving image would break the build.

## Permissions & secrets
- **Least privilege for `GITHUB_TOKEN`:** set `permissions: contents: read` at the top of every
  workflow, and grant a write scope only on the job that needs it. Any scope a `permissions:`
  block doesn't list is `none`, and a job's block replaces the workflow's for that job. Set the
  repository's default token permission to read-only too, as a backstop.
- Check out with `persist-credentials: false` unless a later step runs an authenticated git
  command (a push, a private fetch), so the token isn't left on the runner for every later step
  to read.
- Read secrets as `${{ secrets.NAME }}`, pass them to steps through `env:` rather than on a
  command line, and never print them. Redaction matches a secret's exact value: register a
  value derived from one with `::add-mask::`, and give each sensitive value its own secret
  rather than storing structured data (JSON, YAML) as one. If a secret ever shows in a log,
  delete the log and rotate the secret.
- Put deploy credentials in an **environment** with protection rules (required reviewers,
  deployment branches), so a job gets them only once the rules pass. Turn off the
  administrators' bypass if no one should skip them. On GitHub's Free, Pro, and Team plans,
  required reviewers work only in public repositories.
- **Prefer OIDC to long-lived cloud keys:** grant `id-token: write` to the deploy job only, and
  scope the cloud's trust policy to this repository and its branch or environment. Rotate any
  key you can't replace as `runbooks/secrets-rotation.md` says.
- Put `.github/workflows/` (and the lockfile) under `CODEOWNERS`, and leave Actions unable to
  create or approve pull requests unless a workflow needs it.

## Untrusted input
- **No `${{ }}` expressions inside `run:` (or `actions/github-script`'s `script:`)** for values
  someone outside the team can set — issue and pull request titles and bodies, comments, labels,
  branch names, commit messages, author names and emails. The expression is pasted into the
  script before it runs, so it can inject commands; pass the value through `env:` and use it as
  a quoted shell variable (`"$TITLE"`).
- Use `pull_request` for checks on contributions. Avoid **`pull_request_target`** and
  **`issue_comment`** workflows that act on a contribution: they run with the base repository's
  secrets and a write-capable token. When a contribution needs a privileged step (a comment, a
  label), split it: a `pull_request` workflow does the untrusted work and uploads its result,
  and a **`workflow_run`** workflow acts on it, treating the artifact as untrusted data. In any
  privileged workflow, comment why it needs the privilege, never check out or run the pull
  request's code, and never set `actions/checkout`'s `allow-unsafe-pr-checkout`.
- Don't use self-hosted runners for a public repository: a fork's pull request can run code on
  them. Be cautious in private repositories too, where anyone who can fork can do the same.

## Reliability & cost
- Set `timeout-minutes` on every job — the default is six hours.
- Where runs pile up, use `concurrency` so a new push cancels the run it replaces on the same
  branch (`group: ${{ github.workflow }}-${{ github.ref }}`, `cancel-in-progress: true`). A
  deploy keeps `cancel-in-progress: false`, so a running release finishes; a newer one still
  replaces any that is waiting, unless you set `queue: max`.
- Cache dependencies with the setup action's `cache:` input, or `actions/cache` keyed on the
  lockfile hash (`hashFiles('**/package-lock.json')`). Never cache secrets, and give a release
  or publish job `cache-mode: none` — a poisoned cache would ship.
- A required check must not sit in a workflow that a `paths:` or `branches:` filter or a
  skip-CI commit message can skip: the check then stays pending and the pull request can't
  merge. A required job that `needs:` another runs with `if: always()` and checks the result
  itself, since a job skipped after its dependency fails may not block merging.

## Testing
- Every workflow change passes actionlint, zizmor, and (with a lockfile)
  `gh actions-lock --verify` in CI. A composite action needs a workflow that uses it, since
  actionlint checks an action only where it is used.
- Test what the scripts do by running them locally; a workflow's own logic is checked by its
  first run on a branch. There is no coverage measure for workflows.
