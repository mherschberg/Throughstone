# GitLab CI/CD coding standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so code is consistent from
> day one. Change anything that doesn't fit your team.
>
> **Cross-cutting.** Pipelines build, test, and deploy the project whatever language it is
> written in, and they hold its most powerful credentials. Record real decisions (who may
> deploy, which cloud trusts the pipeline, any include you exempt from pinning) in an ADR and
> link it from this file.

**Baseline:** the project's `.gitlab-ci.yml` and the files it includes. The workflows
Throughstone ships (`templates/ci/`) are GitHub Actions only; this file doesn't port them. It is
the standard for the pipelines you write. Follow GitLab's
[CI/CD YAML syntax reference](https://docs.gitlab.com/ci/yaml/) and
[pipeline security](https://docs.gitlab.com/ci/pipeline_security/) page. Validate config with
GitLab's **CI Lint** (the pipeline editor's Validate tab) or **`glab ci lint`**. No linter covers
this file's security rules, so review each pipeline change against it. Features marked
*(Premium)* need GitLab Premium or Ultimate. The S0 security baseline's *CI hygiene* rows
(`runbooks/security-review-s0-checklist.md`) check the same ground at review time. A job that
builds or pushes a container image also follows [`docker.md`](docker.md) for the image: how it is
tagged, its SBOM and provenance, and its smoke test.

## Naming
- The pipeline starts at `.gitlab-ci.yml` in the repository root. Files it includes live in
  `.gitlab/ci/`, in kebab-case, named for what they do (`test.yml`, `release.yml`).
- Job names in kebab-case. Template jobs that only exist to be extended are hidden: their names
  start with a dot (`.node-setup`), so GitLab never runs them. Renaming a job breaks anything
  that finds it by name from outside the file, such as an artifact download link.
- Keep the default stages (`build`, `test`, `deploy`) unless the pipeline needs others; a job
  with no `stage:` runs in `test`.

## Documentation
- A comment at the top of `.gitlab-ci.yml` and of each included file says which pipelines it
  runs in, what it gates or ships, and anything a reader would otherwise have to work out.
- Comment the *why* of every rule that lets a job reach protected variables or a deploy, every
  `when: manual`, and every departure from this file.

## Project / module layout
- `.gitlab-ci.yml` holds `workflow:`, `stages:`, `default:`, and `include: local:` for one file
  per concern — tests, release, scheduled jobs — rather than one file that does everything.
- Use `rules:`, never `only:`/`except:`: they are deprecated, and mixing the two in one pipeline
  can cause duplicate pipelines. Set `image:`, `before_script:`, `cache:` and the like under
  `default:`; the global forms are deprecated too.
- Share configuration within the project with hidden jobs and `extends:` (no more than three
  levels deep) or `!reference`; YAML anchors don't work across included files. Share whole jobs
  between projects as a **CI/CD component**, with `spec: inputs:` instead of variables, so a
  missing input fails the pipeline instead of running with an empty value.
- Keep `script:` blocks short. Once a script has logic worth testing, move it to a file under
  `scripts/` that follows [`shell.md`](shell.md), so it runs, and is tested, the same way on a
  laptop.
- A `script:` line with a pipeline runs `set -o pipefail` first, or lives in a script that
  sets it: GitLab doesn't document `pipefail` for the runner's shell.

## Pinning & dependencies
- An include or component is code you run with the job's token and variables, so vet a new one
  as `runbooks/dependency-supply-chain.md` Part 1 says.
- **Pin every `include: project:`** with `ref:` set to a full-length commit SHA, or to a fully
  qualified tag (`refs/tags/v1.2.0`) if you trust the maintainer. Without `ref:` it follows the
  other project's HEAD; a branch or tag can be moved to new code, a SHA can't.
- **Pin every `include: component:`** the same way (`…/secret-detection@<40-char-sha>`, with the
  version in a comment), or to a full release version you trust; never `~latest`, a partial
  version (`1.2`), or a branch. Components can only come from your own GitLab instance.
- Don't use `include: remote:`: save the file in the repository instead. If you must, give it
  an `integrity:` hash, so a changed file fails the pipeline.
- Pin `image:` and `services:` by digest (`node:22@sha256:…`), and never build an image
  reference from a variable, which someone can point at a malicious image. On Docker-based
  runners, GitLab.com's included, the image is the job's environment, so pinning it also pins
  the tools.
- Dependabot doesn't run on GitLab. Let **Renovate** propose updates: it pins and bumps image
  digests (with `pinDigests`) and bumps component versions. Bump SHA pins and `include: project:`
  refs by hand, in the periodic audit (runbook Part 2).

## Permissions & secrets
- **Least privilege for `CI_JOB_TOKEN`:** keep its allowlist (on by default for new projects)
  to the projects that need it, and leave **Allow Git push requests to the repository** off
  unless a job pushes. Send it to the API in the `JOB-TOKEN` header, not a query string.
- Store secrets as CI/CD variables in the project settings, never in `.gitlab-ci.yml`
  `variables:`, which anyone who can read the repository can see. Make each one **protected**
  (only pipelines on protected branches and tags get it), **masked and hidden**, and scoped to
  the environments that use it. Masking matches a value only as stored, and only one line of 8
  or more characters with no spaces; it isn't a guarantee. Use a **file** variable for a tool
  that reads a file. If a secret ever shows in a log, erase the job's log and artifacts and
  rotate the secret.
- Keep the most sensitive secrets in a secrets manager read with `secrets:` (Vault, AWS
  Secrets Manager, Google Cloud Secret Manager, Azure Key Vault, or GitLab Secrets Manager)
  *(Premium)*.
- Never set `CI_DEBUG_TRACE` in a job that has secrets: the log then shows every variable.
- Set **Minimum role to use pipeline variables** to *No one allowed*, and take run-time
  parameters as `spec: inputs:` instead.
- Deploy only from protected branches (the default branch is protected by default; set
  **Allowed to push and merge** to *No one*) and protect release tags. Make deploy targets
  **protected environments** with an **Allowed to deploy** list and, where a person should sign
  off, **deployment approvals** (both *Premium*). Without them, any Developer can deploy to an
  environment, so keep deploy credentials in protected variables, which only protected branches
  and tags get.
- **Prefer OIDC to long-lived cloud keys:** give the deploy job an `id_tokens:` entry with the
  cloud's `aud`, and match the cloud's trust policy on `project_id` and the branch or
  environment (`sub`, `ref_protected`), not on the project path alone. Rotate any key you can't
  replace as `runbooks/secrets-rotation.md` says.
- Put `.gitlab-ci.yml` and `.gitlab/ci/` under `CODEOWNERS` and require Code Owner approval on
  the default branch *(Premium)*. Without it, limit **Allowed to merge** on the default branch to
  Maintainers.

## Untrusted input
- **Treat these as untrusted:** merge request titles and descriptions, commit messages and
  titles, branch names, and author names (`CI_MERGE_REQUEST_TITLE`, `CI_COMMIT_MESSAGE`,
  `CI_COMMIT_REF_NAME`, `CI_COMMIT_AUTHOR`, and the like). The runner's shell expands `$VAR` in
  `script:` when it runs, so quote it (`"$CI_COMMIT_REF_NAME"`) and never pass it to `eval`,
  `sh -c`, or another interpreter as code.
- **Inputs are pasted into the config** when the pipeline is created, so `$[[ inputs.x ]]` in a
  `script:` can inject commands. Use only inputs limited by `type: number` or `boolean`,
  `options:`, or `regex:` there; `posix_escape` isn't a security control.
- A fork's merge request pipeline runs in the fork, with the fork's variables and runners.
  Running it in this project gives the fork's code this project's variables and runners: never
  do it before reviewing every change to the pipeline config, and turn it off
  (`ci_allow_fork_pipelines_to_run_in_parent_project`) if you never need it.
- A self-managed runner runs whatever any Developer pushes. Don't run untrusted code on the
  shell executor or in privileged Docker, prefer ephemeral runners, and mark the runners that
  deploy **protected**, so they take jobs only from protected branches and tags.

## Reliability & cost
- Set the project's job timeout to what its slowest job needs (the default is 60 minutes), and
  a `timeout:` on any job that should fail sooner.
- Choose one pipeline per push: with merge request pipelines, use the `workflow: rules:` that
  run a merge request pipeline when one is open and a branch pipeline otherwise
  (`$CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS` → `when: never`), plus a rule for
  `$CI_COMMIT_TAG` if tags release; GitLab's example runs no tag pipelines. Running both kinds
  can duplicate every pipeline.
- Mark build and test jobs `interruptible: true`, so a new push cancels the pipeline it
  replaces. A deploy stays non-interruptible, takes a `resource_group:` so only one runs at a
  time, and runs with **Prevent outdated deployment jobs** on.
- Cache downloaded dependencies with `cache: key: files:` on the lockfile; pass build outputs to
  later jobs as `artifacts:` with an `expire_in:`. Never cache secrets, and never set
  `cache: unprotect: true`: protected branches keep their own cache, which pipelines on other
  branches can't write unless a Maintainer or Owner started them.
- Order jobs with `stages:`, and add `needs:` where a job can start before its stage finishes.
- Turn on **Pipelines must succeed** for merge requests, and leave **Skipped pipelines are
  considered successful** off unless a skip-CI commit should be able to merge. A merge request
  with no pipeline can't merge, so `workflow: rules:` must create one for every merge request.

## Testing
- Every config change is validated before it merges: GitLab rejects an invalid config when it
  creates the pipeline, and the pipeline editor's simulation or `glab ci lint --dry-run` also
  checks `needs:` and `rules:` against a default-branch push.
- Test what the scripts do by running them locally; a pipeline's own logic is checked by its
  first run on a branch. There is no coverage measure for pipelines.
