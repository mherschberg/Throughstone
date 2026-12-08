# Docker coding standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so code is consistent from
> day one. Change anything that doesn't fit your team.
>
> **Cross-cutting.** A Dockerfile packages the project into an image whatever language it is
> written in, and that image is what runs in production. Record real decisions (the base image
> family, the registry, how images are tagged and promoted) in an ADR and link it from this file.

**Baseline:** Dockerfiles built with BuildKit, Docker's default builder, each starting with the
`# syntax=docker/dockerfile:1` directive so it gets the current stable Dockerfile syntax. Follow
Docker's [building best practices](https://docs.docker.com/build/building/best-practices/) and
the [Dockerfile reference](https://docs.docker.com/reference/dockerfile/). Lint with Docker's
[**build checks**](https://docs.docker.com/build/checks/) (`docker build --check`, Buildx 0.15
or later; add `# check=error=true` below the syntax line so a violation fails the build) and
**[hadolint](https://github.com/hadolint/hadolint)** (which also runs ShellCheck on `RUN`
scripts). hadolint misreads some heredoc `RUN` steps; skip a false positive with an inline
`# hadolint ignore=<rule>` comment that says why. Pin hadolint to a version and run both in CI so
the standard is enforced, not just documented. Shell in `RUN` steps and entrypoint scripts
follows [`shell.md`](shell.md); a CI job that builds or pushes images follows this file for the
image and [`github-actions.md`](github-actions.md) or [`gitlab-ci.md`](gitlab-ci.md) for the job
itself, whichever the project's CI runs on.

## Naming
- `Dockerfile` at the root of what it builds. A repo with several images names the others for
  their purpose (`worker.Dockerfile`), each with its own ignore file if it needs one
  (`worker.Dockerfile.dockerignore`).
- Instructions in upper case (`FROM`, `RUN`), stage names in lower case (`FROM node:24 AS build`).
  Name every stage you copy from or target; don't refer to stages by number.
- Tag each image you build with something that never moves — the commit SHA or the release
  version — and deploy by that tag or the image digest, never `latest`.

## Documentation
- Comment the *why* of anything surprising: a pinned system package, a switch back to
  `USER root`, a skipped check.
- Label every image you ship with the
  [OCI annotation keys](https://github.com/opencontainers/image-spec/blob/main/annotations.md):
  at least `org.opencontainers.image.source` (the repository URL), `.revision` (the commit),
  `.version`, `.created` (RFC 3339), and `.licenses` (an SPDX expression). Pass the build-time
  values in as build arguments rather than editing the Dockerfile.
- `EXPOSE` the ports the service listens on. It documents them; it publishes nothing.

## Project / module layout
- **One concern per container.** A web app, its worker, and its database are three containers,
  even if one image serves both the app and the worker with different commands.
- **Multi-stage builds:** compile and install in a `build` stage that has the toolchain, and copy
  only the output into a small final stage (`COPY --from=build`). A `test` or `dev` stage is built
  with `--target`; BuildKit skips the stages the target doesn't need.
- A **`.dockerignore`** sits beside every build context. Exclude `.git`, dependency folders
  (`node_modules/`), build output, local `.env` files, and anything secret; an allowlist (`*`,
  then `!src/` and the like) is safest. A smaller context builds faster and can't leak what it
  doesn't hold.
- `WORKDIR` with an absolute path rather than `RUN cd … && …`.
- Keep `RUN` steps short. A step with real logic, and every entrypoint script, is a script file
  that follows [`shell.md`](shell.md). The default `RUN` shell is `/bin/sh -c`, which ignores a
  failure early in a pipeline: put `set -o pipefail &&` in front of a `RUN` with a pipe where the
  image's `/bin/sh` supports it, or set `SHELL ["/bin/bash", "-o", "pipefail", "-c"]` once.

## Base images & dependencies
- **Base images are dependencies.** Start from a trusted source — Docker Official Images, a
  Verified Publisher, or your organization's own — and vet a new one as
  `runbooks/dependency-supply-chain.md` Part 1 says.
- Use the smallest base that runs the app: a `-slim` variant, Alpine (which uses musl, so check
  your language's native packages work on it), distroless, or `scratch` for a static binary.
  Install only what the app needs at run time.
- **Pin every `FROM` by tag and digest** (`FROM python:3.13-slim@sha256:<digest>`). The tag is
  for readers; the digest is what gets built, and it can't be moved to new content. A digest
  pin no longer picks up fixes by itself, so let Dependabot (`package-ecosystem: docker`)
  propose updates to both.
- Rebuild images regularly, and whenever the base image updates, so they pick up its security
  patches even when your code hasn't changed (`docker build --pull`).
- System packages: run `apt-get update` and `apt-get install` in the same `RUN`, with
  `--no-install-recommends`, pinned versions where you need reproducible builds, and
  `rm -rf /var/lib/apt/lists/*` at the end. On Alpine, `apk add --no-cache`.
- Language packages install from the committed lockfile (`npm ci`, `go mod download`), as each
  language's standard says.
- **`COPY`, not `ADD`,** for files from the build context and between stages. To fetch a public
  remote file or Git repository, use `ADD` with `--checksum` so a changed file fails the build.
  `ADD` can't authenticate, so a private download is a `RUN` with a secret mount.

## Build cache & size
- Order steps from least to most often changed: base and system packages, then the dependency
  manifest and lockfile and their install, then the source. A source change then reuses the
  dependency layers.
- Give package managers a cache mount (`RUN --mount=type=cache,target=/root/.npm npm ci`), so
  rebuilds reuse what they downloaded last time.
- Clean up in the same `RUN` that made the mess. A file deleted in a later step is still in the
  earlier layer: the image is no smaller, and the file still ships inside it.

## Security
- **Run as a non-root user.** Create one with a fixed UID and GID and switch to it with `USER`
  before the final `CMD`. Don't install `sudo`; a step that needs root goes before the `USER`
  switch.
- **No secrets in the image.** Not in the Dockerfile, not in `ARG` or `ENV` (both persist in the
  image), and not in a copied file, even one a later step deletes. Pass build-time
  secrets with a secret mount (`RUN --mount=type=secret,id=npm_token …`, built with
  `--secret id=npm_token,env=NPM_TOKEN`) and private Git access with `--mount=type=ssh`. Runtime
  secrets come from the platform at run time, as the Infrastructure & Deployment architecture
  doc's production-secrets decision says.
- Scan every image you ship and rebuild when a fix lands, as the S0 checklist's *Artifacts* rows
  (`runbooks/security-review-s0-checklist.md`) and the periodic audit in
  `runbooks/dependency-supply-chain.md` Part 2 say. Attach an SBOM and full provenance to every
  image you push (`docker buildx build --push --sbom=true --provenance=mode=max`), so the audit
  can answer "are we affected?" from the image itself.
- Run containers with the least the platform allows: a read-only root filesystem, no added
  capabilities, `no-new-privileges`, and never `--privileged`. These live in the deploy
  configuration, not the Dockerfile, but an image built for them writes only to the volumes or
  `tmpfs` mounts the deploy configuration declares.

## Running
- **Exec form for `CMD` and `ENTRYPOINT`** (`CMD ["node", "server.js"]`). The shell form runs the
  command under `/bin/sh -c`, so the shell is PID 1 and the app never gets the stop signal. Use
  `ENTRYPOINT` for the executable and `CMD` for its default arguments; an entrypoint script ends
  with `exec "$@"` so the app replaces it as PID 1.
- **Handle `SIGTERM`.** `docker stop` sends it, waits (ten seconds by default on Linux), then
  kills the process. The app finishes or hands back in-flight work and exits within that time.
  A process that doesn't handle signals or reap its children runs under an init
  (`docker run --init`, `init: true` in Compose, or `tini` in the image).
- Give a long-running service a **`HEALTHCHECK`** that asks the app itself whether it can serve
  (a health endpoint), with a `--start-period` that covers its startup. The check's command must
  exist in the image — a distroless image has no shell or `curl`. Under an orchestrator, set its
  own health check too: Kubernetes uses its probes, and Amazon ECS ignores an image's
  `HEALTHCHECK` unless the task definition sets one.
- Log to stdout and stderr; the platform collects them.
- Configure the container with environment variables at run time, so the image that passed the
  tests is the one that ships to every environment.

## Compose (local development)
- `compose.yaml` at the repo root, with no top-level `version:` (Compose warns that it is
  obsolete). It is for running the project locally; production is defined by the
  Infrastructure & Deployment architecture doc, not by this file, unless an ADR says otherwise.
- Pin third-party service images to the version production runs (`postgres:17.2`), so local
  matches what ships.
- Give each dependency a `healthcheck:` and start dependants with
  `depends_on: { db: { condition: service_healthy } }`; plain `depends_on` waits only for the
  container to start, not for it to be ready.
- Put optional services behind `profiles:` so `docker compose up` starts only what everyone
  needs.
- Local values come from an uncommitted `.env` file; commit a `.env.example` beside it. Mark
  required ones `${DB_PASSWORD:?set it in .env}` so a missing value fails at startup. These are
  throwaway local values: a real credential (a shared or production key) never goes in a Compose
  file or `.env`; pass it through Compose `secrets:` instead.
- CI runs `docker compose config --quiet` so a broken file fails the build.

## Testing
- Every Dockerfile change passes the build checks (with `error=true`) and hadolint, and the image
  builds in CI on each pull request.
- Smoke-test every image you ship: start the built image in CI and check it becomes healthy or
  answers its health endpoint. Run the project's tests against the image, or in a `test` stage
  built with `--target test`, rather than only on the runner.
- There is no line coverage for Dockerfiles: aim for a smoke test on every image you ship.
