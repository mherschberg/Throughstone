# Coding Standards

Per-language engineering standards for {{PROJECT}}: naming, layout, error handling,
logging, documentation, and testing conventions. Code substeps should reference the relevant
standard so the codebase stays consistent regardless of who (or which agent) writes it.

## How this works
- Default standards for common languages ship with Throughstone (e.g. `python.md`,
  `typescript.md`, `go.md`, `rust.md`, `dart.md`, `java.md`, `csharp.md`, `ruby.md`,
  `php.md`, `swift.md`, `kotlin.md`), plus
  cross-cutting `sql.md` (SQL in migrations, queries, and embedded in app code), `mongodb.md`
  (MongoDB document models, queries, and indexes), `shell.md`
  (Bash scripts — CI glue, dev scripts, entrypoints), `terraform.md` (infrastructure as code
  with Terraform or OpenTofu), `github-actions.md` (CI/CD workflows on GitHub Actions),
  `gitlab-ci.md` (CI/CD pipelines on GitLab),
  `docker.md` (Dockerfiles, the container images they build, and Compose for local development),
  `kubernetes.md` (Kubernetes manifests and Helm charts),
  `api.md` (the house style for REST/HTTP APIs — timestamps,
  pagination, errors, versioning), `graphql.md` (the house style for GraphQL APIs — naming,
  nullability, connections, errors, schema evolution, query limits), and `protobuf.md` (the house
  style for Protocol Buffers schemas and gRPC services — naming, field numbers, compatible changes,
  standard methods, status codes, deadlines), and `web-ui.md` (markup, styling, and accessibility
  for any UI a browser engine renders — semantic HTML, keyboard and focus, contrast, CSS tokens and
  scoping, Core Web Vitals). **These are starting points — review and
  customize them** to match your stack, tooling, and team conventions. Nothing here is
  fixed law; treat the shipped contents as a draft to edit, not a rule to obey.
- You only need the file(s) for the language(s) you actually use. The **Test Strategy session**
  reconciles this directory to the languages chosen in the Architecture Overview architecture doc and records
  the result in the Test Strategy architecture doc: for each language it either has you *review*
  the standard that ships, or *create* a new one from an existing file's pattern if there's no
  default — then prunes the rest. (See the "Coding standards per language" decision in that
  session.)
- Some standards assume a framework in sections marked with its name (*(Rails)* in `ruby.md`,
  *(Laravel)* in `php.md`, *(SwiftUI)* in `swift.md`, *(Android)* in `kotlin.md`). If your
  project uses a different framework, replace those sections
  with that framework's equivalents, written from its own docs.
- If a standard reflects a decision (e.g. "we use X error-handling pattern because…"),
  link the ADR that records why.
- If the project runs a release older than a standard's **Baseline**, edit that Baseline to
  name the version it runs, and link the ADR when it stays there on purpose.

## Documentation & comments  (all languages)
A project-wide rule; each language file shows the idiomatic *form* and the lint that
enforces it.
- **Docstrings are required on every class, method, and function** — and on fields/properties
  where the language documents them (e.g. Java fields, C# properties) — public *and* private.
  Say what it does, its parameters and return, and anything non-obvious about its contract.
  Describe what the code **actually does**, not what you set out to write — a docstring that
  drifts from the behavior misleads worse than silence. This is a gate: code without them
  isn't done.
- **Comment for the next reader.** As a guideline, expect roughly a comment every ~10 lines
  of non-trivial code — a readability *suggestion*, not a counted requirement. Explain the
  *why*; don't restate what the code already says. Cut narration (`// increment i`): it's
  noise, and it goes stale.
- **Keep comments and docstrings true** as the code changes — a stale one is worse than none.

## Files
Defaults that ship with Throughstone. Keep the file(s) for the language(s) you use, prune
the rest, and customize the contents to match your team.

| Language | File | Status |
|----------|------|--------|
| Python | [`python.md`](python.md) | Default — customize |
| TypeScript | [`typescript.md`](typescript.md) | Default — customize |
| Go | [`go.md`](go.md) | Default — customize |
| Rust | [`rust.md`](rust.md) | Default — customize |
| Dart / Flutter | [`dart.md`](dart.md) | Default — customize |
| Java | [`java.md`](java.md) | Default — customize |
| C# | [`csharp.md`](csharp.md) | Default — customize |
| Ruby / Ruby on Rails | [`ruby.md`](ruby.md) | Default — customize; drop the *(Rails)* sections if not using Rails |
| PHP / Laravel | [`php.md`](php.md) | Default — customize; drop the *(Laravel)* sections if not using Laravel |
| Swift / SwiftUI | [`swift.md`](swift.md) | Default — customize; drop the *(SwiftUI)* section if not using SwiftUI |
| Kotlin / Android | [`kotlin.md`](kotlin.md) | Default — customize; drop the *(Android)* sections if not building for Android |
| SQL (cross-cutting) | [`sql.md`](sql.md) | Default — customize; keep only if the project uses a relational database; secondary to the language docs |
| MongoDB (cross-cutting) | [`mongodb.md`](mongodb.md) | Default — customize; keep only if the project stores data in MongoDB or a MongoDB-compatible service; secondary to the language docs |
| Shell / Bash (cross-cutting) | [`shell.md`](shell.md) | Default — customize; keep only if the project ships shell scripts |
| Terraform / OpenTofu (cross-cutting) | [`terraform.md`](terraform.md) | Default — customize; keep only if the project manages infrastructure with it |
| GitHub Actions (cross-cutting) | [`github-actions.md`](github-actions.md) | Default — customize; keep only if the project's CI runs on GitHub Actions |
| GitLab CI/CD (cross-cutting) | [`gitlab-ci.md`](gitlab-ci.md) | Default — customize; keep only if the project's CI runs on GitLab CI/CD |
| Docker / container images (cross-cutting) | [`docker.md`](docker.md) | Default — customize; keep only if the project builds container images |
| Kubernetes / Helm (cross-cutting) | [`kubernetes.md`](kubernetes.md) | Default — customize; keep only if the project runs on Kubernetes |
| API design (cross-cutting) | [`api.md`](api.md) | Default — customize; keep only if the project exposes/consumes an HTTP API |
| GraphQL API design (cross-cutting) | [`graphql.md`](graphql.md) | Default — customize; keep only if the project exposes/consumes a GraphQL API, and keep `api.md` with it |
| gRPC / Protocol Buffers (cross-cutting) | [`protobuf.md`](protobuf.md) | Default — customize; keep only if the project exposes/consumes a gRPC API or uses protobuf for messages or events, and keep `api.md` with it |
| Web UI: HTML, CSS, accessibility (cross-cutting) | [`web-ui.md`](web-ui.md) | Default — customize; keep only if the project has a UI a browser engine renders (a web app or site, Electron or Tauri, a webview) |
