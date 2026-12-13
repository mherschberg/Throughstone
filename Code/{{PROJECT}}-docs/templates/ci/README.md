# CI starter

Two gates so the project has continuous integration **from day one**: the method checks and
the test gate the Test Strategy architecture doc calls for (`architecture/*-test-strategy.md`,
"CI gates"). Both ship for **GitHub Actions** and **GitLab CI/CD**. The Infrastructure &
Deployment architecture doc's build & deploy pipeline decision names the project's CI platform;
if it names none, ask. On another CI the *shape* ports: check every pull request and every push
to the trunk branch, and fail on red.

| Gate | GitHub Actions | GitLab CI/CD |
|------|----------------|--------------|
| Method integrity (§1) | `.github/workflows/method-check.yml`, live in the docs hub | `gitlab/gitlab-ci.yml` → `.gitlab-ci.yml`, `gitlab/method-check.yml` → `.gitlab/ci/method-check.yml` |
| Code-repo tests (§2) | `code-repo-ci.yml` → `.github/workflows/ci.yml` | `gitlab/gitlab-ci.yml` → `.gitlab-ci.yml`, `gitlab/test.yml` → `.gitlab/ci/test.yml` |

GitLab reads one file per repository, the root `.gitlab-ci.yml`. It decides when pipelines run
and includes a file for each job, so keep only the `include:` lines for the job files the
repository has.

## 1. Method integrity  *(ships live on GitHub; placed on GitLab)*

Runs the project "doctor" (`scripts/check.sh` in the docs hub): duplicate STEP/ADR numbers,
invalid statuses, architecture-doc frontmatter, ADR registry vs. files on disk,
numbered-session/seed alignment, the conditional-session template contract required by
the Cross-Cutting Review and periodic check-in. Both platforms run the same doctor; only the
wrapper differs.

- **GitHub Actions:** already installed in the docs hub at
  `Code/{{PROJECT}}-docs/.github/workflows/method-check.yml`, so in a **multi-repo** project (the
  hub is its own repo) it's active the moment you push the hub — nothing to place.
- **GitLab CI/CD:** place it when the build & deploy pipeline decision picks GitLab: copy
  `gitlab/gitlab-ci.yml` to the hub's root as `.gitlab-ci.yml`, keeping its method-check
  `include:`, and `gitlab/method-check.yml` to `.gitlab/ci/method-check.yml`. The GitHub copy
  stays where it is; GitLab ignores `.github/`.
- In a multi-repo hub the doctor validates the hub's content (ADRs + architecture docs); the
  `STEP-index` lives in the `prompts/` repo, so those checks skip here and run in full when the
  whole workspace is checked out (locally and at each check-in).
- **Mono-repo-for-now:** the workspace root is the single repo, and CI config nested under
  `Code/<project>-docs/` does **not** run there, so the method check also belongs at the
  **root**. On GitHub, `init.sh` puts `method-check.yml` in the root's `.github/workflows/`; on
  GitLab, place both files at the root instead of in the hub. The job auto-detects
  `Code/<project>-docs/scripts/check.sh`; from the root, that script sees `prompts/` too, so the
  STEP-index checks run as well.

## 2. Code-repo tests  *(template; stamp per codebase)*

The test gate for a code repo. When you scaffold a code repo (stamping its README from
`templates/repo-readme-template.md`), also stamp the platform's test starter from the table
above into it, and fill in the toolchain + test command for its stack — examples for
Node / Python / Go / Rust are inlined. On GitLab, the repo's `.gitlab-ci.yml` keeps only the
test `include:`.

It **fails until configured** on purpose: an unconfigured gate that silently passes is worse than
none. Replace the `Configure me` step (GitHub) or the `test` job's image and script (GitLab),
which `exit 1`, with your real setup + test command.

- **Mono-repo-for-now:** a code repo is still a folder in the single root repo, and both
  platforms read CI config only at a repository root, so a starter stamped there never runs and
  the `exit 1` above goes unseen. Stamp it anyway and configure it: it starts gating the moment a
  split makes that folder a repository root (`runbooks/splitting-repos.md`). Until then the
  root's method check (§1) is the only gate that runs by default, and it checks the method, not
  your tests. To gate tests before a split:
  - **GitHub Actions:** also put a copy in the root's `.github/workflows/` with one job per code
    folder, each setting `defaults.run.working-directory` to that folder. That reaches only `run:`
    steps: leave `actions/checkout` as it is, and point a setup action at the folder's files
    itself, such as with `cache-dependency-path`.
  - **GitLab CI/CD:** add a `.gitlab/ci/test.yml` at the root with one job per code folder, each
    starting its `script:` with `cd` into that folder and keying any `cache:` on the folder's
    lockfile, and keep the root `.gitlab-ci.yml`'s test `include:`.

## Validating the GitLab files

Validate a change with **`glab ci lint`** or the pipeline editor's Validate tab, as
`coding-standards/gitlab-ci.md` says. GitLab also rejects an invalid config when it creates the
pipeline, so a branch's first pipeline shows any error.

## Keeping it honest

CI enforces what the method otherwise trusts to discipline. Pair it with the local tools:
`scripts/status.sh` (where am I / what's next) and `scripts/check.sh` in the docs hub (the same
checks CI runs, on your machine before you push). The periodic check-in (`runbooks/check-in.md`)
already runs `check.sh` as its mechanical first pass.
