# Changelog

All notable changes to Throughstone are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html). Versions here
refer to the **Throughstone scaffold** (the method, templates, runbooks, and tooling), not to
any project built with it.

## [Unreleased]

- **What a profile's values mean travels with them.** Each value in `.throughstone/local-user.md`
  now carries a paragraph saying what that level or **Elaboration** means for how an agent asks and
  explains, so every conversation reads the meaning along with the value. The full ladders,
  the profile's shape and the worked examples move from `METHOD.md` §4 to `CALIBRATION.md`,
  read when the two questions are asked; §4 keeps the two rules that bind every conversation,
  on answering a push-back and on treating the level as advisory.
- **The second profile setting is called `Elaboration`.** It governs how much reasoning comes
  with a decision, Terse, Normal or Explanatory, and "style" said manner where the setting
  means amount. The values and the kickoff's question are unchanged; a profile that still says
  `Communication style:` is renamed by the next agent to read it.
- **STEP worktrees are described in `runbooks/collaboration.md`.** The block on where STEP
  worktrees go, how to make and close one, and what to watch when two copies run at once moves
  from `METHOD.md` §7 to a section of its own in the collaboration runbook, whose *Multiple AI
  agents* section already cited it; §7 keeps a pointer.
- **Each release's migration is its own file.** `UPDATING-THROUGHSTONE.md` is now the method of
  upgrading alone, about 200 lines, and a `Migrations` table sends you to `upgrades/<release>.md`
  for each release newer than yours. An upgrade used to read every migration back to 1.7 in one
  file; now it reads only the ones it needs.
- **Restatements in the files agents read are cut or point at the original.** `AGENTS.md` gave
  three things twice: the rule that small changes need no STEP, the list of what a session reads
  from disk, and the answer to "what do I do next?". The second copy of each is cut or points at
  the first. It points at `METHOD.md` §7 for what a multi-repo workspace root holds. `METHOD.md`
  points at `coding-standards/README.md`, `reports/README.md`, its own §7 and
  `UPDATING-THROUGHSTONE.md` §2 for lists it used to repeat, and the *Rules* of
  `BOOTSTRAP-PROMPT.md` leave the calibrate rule's detail to Stage 0. No rule changes.
- **The upgrade guide's compare list names scaffold files it left out.** Step 3 of
  `UPDATING-THROUGHSTONE.md` §3 gains `BOOTSTRAP-PROMPT.md`, `RETCON-PROMPT.md`, `CALIBRATION.md`,
  `ONBOARDING.md` and the docs hub's own `README.md`, which the 2.3 migration pulls, and the
  `README.md` files in `inputs/`, `registries/` and `reports/` and the docs hub's
  `.github/workflows/method-check.yml`, which the 2.0 migration pulled. The examples in the
  guide's §2 table of file buckets name the same files.
- **Starting, planning and closing a STEP is each stated in one place.** `METHOD.md` §5 points at
  `AGENTS.md`, *Implementation STEPs*, for the rule that planning a STEP is a discussion with the
  user, and at the recipe in `prompts/README.md` for the procedure. A PLAN's ground rules, the
  recipe and the substep prompt point at the *Ground rules* in `AGENTS.md` instead of repeating
  how to calibrate to the profile, document code and keep accepted risks visible. The recipe file
  points at `METHOD.md` §1 for which work is a STEP and at §5 for what a check-in is, and its
  step 5 is the one place that says what a thin STEP is; the PLAN template no longer keeps its
  own list of them. Four things are new. When a planning choice comes up, the agent gives its
  recommendation along with the options. The recipe's close-out names adding the STEP's row to
  the phase `README.md` as a step, between archiving the STEP and marking it `Done`. A PLAN's
  Definition of done lists the archive before the index update, the order the close-out follows.
  And the first ground rule in `AGENTS.md` names the answers a profile may hold (1, 2 or 3;
  Terse, Normal or Explanatory), so a session can tell a value that isn't one of them without
  opening the kickoff file.
- **A check-in looks at the paragraphs in the local profile.** In its sixth substep, while the
  profile is open for its rules, the check-in compares the paragraph under each of the two values
  with the one `CALIBRATION.md` gives for that value. It replaces a paragraph that is missing,
  describes a different value or no longer says the same thing, leaves one that is close enough,
  and tells the user in one line what it did.
- **The kickoff and the session templates point instead of repeating.** In Stage 0 of
  `BOOTSTRAP-PROMPT.md`, the paragraph after the profile points at the paragraphs just copied
  into it and at `METHOD.md` §4, instead of restating how to calibrate. Stage 2 points at §4 for
  which session owns each conditional session instead of listing the three; §4's steps for
  adding a conditional session ask for its owner in §4, in `AGENTS.md` and in the PLAN template's
  row, and no longer send you to the kickoff file. The Glossary session's go-ahead lists the
  local profile among what it reads, as every other session's does, and the Interface Contracts
  session cites `METHOD.md` §10 in the form the others use. The three marker comments at the top
  of a new project's `overview.md` are shorter: each keeps what you need at the line itself and
  points at `AGENTS.md`, `METHOD.md` §5 or the recipe in `prompts/README.md` for how the line is
  used. No rule changes.
- **A conditional session's doc is numbered above every core session's number.** The three
  conditional session files and the comment in a new project's `prompts/STEP-index.md` now say
  what the reserved block is: one number for each core session, the Cross-Cutting Review's
  included though it writes no numbered doc. The first conditional doc is therefore `15-…`. They
  used to point at the session table and leave the count to the reader, and a project could come
  out with `14-…` or `15-…`. A new project's `architecture/README.md` says that a gap in the
  numbers is not a missing doc: a core session marked `N/A` or `Deferred` writes none, and the
  Cross-Cutting Review writes a review doc instead. Stage 0 of `BOOTSTRAP-PROMPT.md` says to copy
  each profile paragraph whole, with its bold opening words.
- **The coding-standards README and the security-review runbook say each thing once.**
  `coding-standards/README.md` lists the standards once, in its *Files* table; the first bullet
  of *How this works* points at the table instead of naming every file a second time.
  `runbooks/security-review.md` no longer has its *S0 decision table* section, a second copy of
  the table and of the rule for each status that `runbooks/security-review-s0-checklist.md`
  defines, or a list of the security ledger's fields: it links to
  `registries/security-reviews.yml`, whose header in a new project also says what `date` and
  `next_due` hold. Its "Run S2" list says an audit of a high-risk production system recurs on
  the project's chosen cadence, where it said quarterly; quarterly stays the ledger's default.
  `registries/README.md` names `runbooks/register-repo.md`, which adds and refreshes a repo's
  row, among the users of `repos.yml`, and says what `runbooks/collaboration.md` uses it for:
  recording each repo's `remote:` when a project goes from solo to team, so teammates can clone.
  The index in `reports/README.md` names the recon map beside the check-in reports. No rule
  changes.
- **Pruning the coding standards clears the links it breaks.** Some standards link to each other
  (`api.md` to `graphql.md` and `protobuf.md`, for example), so removing the ones a project
  doesn't use could leave a kept standard pointing at a file that is gone. Decision 9 of the
  Test Strategy session now says to take those links out of the standards you keep;
  `./doctor.sh links` lists them.
- **The adoption files say each thing once and agree with the files around them.**
  `RETCON-PROMPT.md` names all three marker comments that session `1.1` leaves in `overview.md`
  when it fills in the brief, the `ACCEPTANCE-CRITERIA` line included. It says why landing the
  baseline can mark STEP-1 `Done` before it archives, where an ordinary STEP close archives
  first: until the land's last edit the next chat resumes from the `PROJECT-STATUS` marker, not
  the index. And it points at Stage 3, step 1 for the rule that the index stays at its seed
  until the baseline lands. The stub STEP-1 PLAN a new adoption starts from states the calibrate
  rule once, in its ground rules, and says an adopted repo gets a README or a role section in
  the one it has, as `runbooks/register-repo.md` does. That the code is the source of truth is
  emphasized in three more places that state it, the recon map template among them.
  `AGENTS.md`'s `retcon` bullet sends the agent to `RETCON-PROMPT.md` without summarising it,
  and `METHOD.md` §4 leaves the case of a conditional session found late in an adoption to that
  prompt, whose Stage 3 and Stage 4 cover it.
- **The onboarding guide and the docs hub's README agree with the files they summarise.**
  `ONBOARDING.md` says that only your own STEP's PLAN is in `Upcoming Prompts/`, a teammate's
  being by default on their machine; that you put your name in the row's Owner column when you
  set it to `In progress`; and that closing a STEP starts with its review, with step 7 of the
  recipe in `prompts/README.md` giving the rest, where it said to "update the STEP review state".
  The table in the docs hub's `README.md` says the next-action resolver is `METHOD.md` §10, not
  `AGENTS.md`, and has rows for `BOOTSTRAP-PROMPT.md` and `RETCON-PROMPT.md`.
- **After an upgrade, the agent checks each migration's list of fixed problems.** Each migration
  opens with the problems its release fixes, written for a project that stays on the older
  release. Upgrading stops those from happening again but may not undo what one already left
  behind, such as an ADR accepted without its owner. *After apply* in `UPDATING-THROUGHSTONE.md`
  §6 now has the agent go through the list of every migration it applied, check each item by its
  "how to tell", and offer the fix where it has happened.
- **`KNOWN-ISSUES.md` links the list of problems in 1.x.** The 2.0 migration opens with that
  list, and the file linked only the lists of problems in 2.1 and 2.0. A project on 1.x now
  finds the one about its own release.

## [2.2.0] - 2026-12-24

This release is about what agents leave behind: rules scattered through tools' memories, worktrees
and branches nobody clears away, and check-ins too long to follow. Agents' standing rules now have a
home that every session reads and the check-in prunes. A check-in runs one substep at a time. STEPs
worked side by side in git worktrees keep them in one place, and a STEP's close-out clears them
away. Four coding standards catch up with the tools they name. Have a 2.1 project? Staying is fine:
the 2.2 section of `UPDATING-THROUGHSTONE.md` opens with the problems in 2.1 to watch for, and if
you upgrade, nothing in your project needs migrating. `METHOD.md` gives the method version as 1.3,
up from 1.2.

### Agents' rules and notes

- **New:** agents' rules get a home, and the check-in prunes them. A standing rule from the user used
  to end up wherever an agent wrote it, usually in the tool's own memory: on one machine, for one
  tool, outside git, where no check-in looks, so rules piled up and rarely retired. Now the
  project's rules live in the docs hub's `rules.md`, which every session reads, and each person's
  in a `## Rules` section of their `.throughstone/local-user.md`; where they conflict, the project
  rule wins. An agent turns a comment such as *"don't do that"* into a standing rule only after
  rewriting it as the rule the user meant and getting the user's approval of the wording and of
  which file it goes in. Open work and notes that aren't a STEP, a rule or a risk go in a new
  `notes.md`. The check-in now also reviews the project's runbooks, every rule in both rule
  files, `notes.md`, and any coding standards the user names. The new
  `runbooks/gather-agent-rules.md` moves rules kept elsewhere into these files, with the user
  confirming each group: an upgrade runs it once, and adopting a codebase offers it for the
  adopted code's agent-instruction files. *(Upgrade step 1.)*

### Check-ins and repo splits

- **Changed:** the check-in runs one substep at a time. A check-in used to be the one STEP run whole:
  *"run the check-in"* ran its review of the docs and its test run in one go. Now it has eight
  substeps, each started with *"run substep N.M"* like any other STEP's, so you can stop between
  them. Comparing the code against the docs and the docs against the code are now two substeps
  that only take notes, each in a fresh chat without reading the other's findings, so one
  direction's answers don't steer the other. A third substep applies the fixes and asks you to rule
  where the two disagree. The check-in report follows the substeps, with new sections for the
  `check.sh --check-in` results, the repo registry and those disagreements, and `./doctor.sh
  status` gives a check-in the same advice as any other STEP. The runbook also drops text that
  repeated `check.sh`'s messages and the security-review triggers. Code a check-in finds has
  drifted from a doc is now always filed as a bug or follow-up STEP; the only code a check-in
  changes is a small fix to clear a failing test. It asks which periodic audits to run instead of
  choosing, and it no longer adds a `## Role in <project>` section to the docs hub's README or
  `prompts/README.md`, which are Throughstone's own files. Finish a check-in that's under way before
  you upgrade. *(Upgrade step 2.)*
- **Changed:** splitting one code repo in two, whose runbook also said to run it whole with *"run the
  split"*, is now run substep by substep too; converting a mono-repo-for-now project still runs in
  one chat, stopping where the runbook marks. *(Upgrade step 2.)*
- **Changed:** the check-in report's Drift section is easier to read. Its one table, a row per area
  reviewed, grew too wide and long to scan, so each area is now a heading of its own with a small
  table under it. *(Upgrade step 1.)*

### STEP worktrees

- **New:** STEP worktrees get one place, and a STEP's close-out clears them away. Agents often run
  STEPs side by side in git worktrees, but the method named no place for them and its close-out
  never removed them, so worktrees, merged STEP branches and their build output piled up on the
  user's disk. Now a STEP worked in worktrees keeps them in `worktrees/step-NNNN/` at the workspace
  root, a folder that is never committed, and its close-out removes each worktree and deletes the
  merged branch, forcing neither: whatever git refuses goes to the user. `check.sh --check-in`
  names what is left in every registered repo: a worktree whose STEP is Done or Abandoned, one
  outside `worktrees/`, one whose folder is gone, and a merged STEP branch. The method also says to
  keep build output in ignored folders, share heavy dependencies between copies, give each copy its
  own Compose name and ports, run one heavy job at a time, and have run scripts stop what they
  start. In an existing project, worktrees it already has stay where they are until their STEP
  closes. *(Upgrade step 3.)*
- **Fixed:** the helper scripts work from a worktree of the docs hub. `check.sh`, `status.sh` and
  `links.sh` now find the workspace when they run from a worktree of the docs hub that sits inside
  the workspace, and `links.sh` no longer fails on an agent tool's own worktree inside the docs hub.
  *(Upgrade step 3.)*

### Adopting a codebase

- **Fixed:** adoption leaves another team's decisions to that team. When you adopt a codebase and say
  someone else owns part of it, a decision about how that part should work from now on is written
  as a **Proposed** ADR naming its owner, who accepts it, even if you ask for it to be set now.
  Before, it landed **Accepted** on your word alone, so it read as settled to any agent working in
  that code. An existing project needs this only if it is still adopting. *(Upgrade step 1.)*

### Coding standards

- **Changed:** the web UI standard lints JSX with eslint-plugin-jsx-a11y-x.
  `coding-standards/web-ui.md` now names this fork, kept by the ESLint community, instead of
  eslint-plugin-jsx-a11y, which doesn't support ESLint 10. ESLint 9 reached end of life on
  6 August 2026. *(Upgrade step 5.)*
- **Changed:** the Swift standard allows UI tests in Swift Testing. From Xcode 27.3, UI tests can use
  Swift Testing or XCTest; performance tests still use XCTest. *(Upgrade step 5.)*
- **Changed:** the GraphQL standard follows the published GraphQL over HTTP specification instead of
  its draft. The status codes it gives are the same. *(Upgrade step 5.)*
- **Changed:** the Java standard names JUnit 6 instead of JUnit 5. *(Upgrade step 5.)*

### Checks

- **Fixed:** `links.sh` accepts footnotes. A footnote definition such as `[^1]: Some text.` looks
  like a reference-link definition, and `links.sh` read its first word as a link to a missing file,
  so `./doctor.sh links` failed on any docs-hub page that used a footnote. A footnote's text is now
  read as prose, and a link inside it is still checked. *(Upgrade step 3.)*

### Setup

- **Fixed:** `init.sh` no longer writes over files of yours. Setup used to replace, without a word,
  any `LICENSE`, `LICENSING.md`, `.gitignore` or `LICENSE-THROUGHSTONE` already in `prompts/`, the
  docs hub or (mono-repo) the workspace root, and any STEP-1 PLAN or retcon scratch README already in
  `Upcoming Prompts/`. Now it stops before the first question, names every such file, and changes
  nothing: move them out and run it again to keep yours, or delete them and run it again to let
  setup write its own. `--dry-run` stops the same way. Setup also fills `{{PROJECT}}`,
  `{{PROJECT_DESCRIPTION}}` and `{{TRUNK_BRANCH}}` only in the template's own files (`AGENTS.md`,
  `CLAUDE.md`, `doctor.sh`, the docs hub and `prompts/`), not in other files that happen to
  contain them, such as your own code templates in `Code/`.
- **Fixed:** `init.sh` exits 1 when Git can't make commits. Setup checks first that Git has your name
  and email, and stops before the first question when it doesn't. Since 1.5 it printed how to set
  them and then exited 0, so a script or agent running setup took the stop for a success. Nothing to
  do in an existing project: setup runs once.

### Upgrading

- **New:** an upgrade is tagged before and after. `UPDATING-THROUGHSTONE.md` now has the agent tag
  the trunk branch of each repo an upgrade touches, before the upgrade branch is created
  (`pre-upgrade-Throughstone-<release>-<YYYY-MM-DD>`) and again once the upgrade has merged
  (`post-upgrade-Throughstone-<release>-<YYYY-MM-DD>`), and push both tags. The pair shows what
  the upgrade changed, and the newest `post-upgrade-` tag says which release the project is on.
  *(Upgrade step 4.)*
- **New:** if you stay on an older release, the upgrade guide now goes through what newer releases
  fix. When you decide not to upgrade, the agent reads `KNOWN-ISSUES.md` on GitHub, which links each
  newer release's list of problems to watch for, checks which have happened in your project, and
  offers the fixes. With your OK, item by item, it notes the ones about how agents behave in
  `overview.md` and watches for them quietly from then on; delete a line to stop.
  *(Upgrade step 4.)*
- **Changed:** `METHOD.md` gives the method version as 1.3, up from 1.2, for the rules, check-in and
  worktree changes above. *(Upgrade step 1.)*

## [2.1.0] - 2026-12-13

A smaller release than 2.0, mostly about how a STEP is planned and checked, and about coding
standards. A STEP's PLAN is now checked against what the project has decided before anything is
built from it, and the STEP's review checks what was built against the PLAN. Thirteen new default
coding standards cover more languages, data stores, infrastructure and CI, and the standards that
named releases past their end of support move to current ones. There is a CI starter for GitLab
CI/CD, and `init.sh` shows your answers before the step that can't be undone. Have a 2.0 project?
Staying is fine: the 2.1 section of `UPDATING-THROUGHSTONE.md` opens with the problems in 2.0 to
watch for, and nothing in your project needs migrating if you upgrade. `METHOD.md` gives the method
version as 1.2, up from 1.1.

- **A STEP's PLAN is checked before and after it is built.** Before you see a new PLAN, the agent
  checks it against the decisions, risks and Test Strategy that bear on the STEP, and you choose
  what to do where it would go against one. At the STEP's review, the agent compares what was built
  with the PLAN, and you choose which gaps to close before the STEP is done.
- **A PLAN can say what users will be able to do before it says how.** Turn acceptance criteria on
  in `overview.md`, and a STEP that changes what a user sees or does gets numbered criteria that its
  tests and its review are held to.
- **You choose when a substep's work is committed**: after each substep, or once at the end of the
  STEP.
- **New default coding standards** for Ruby on Rails, PHP, Swift, Kotlin, Terraform, Docker,
  Kubernetes, MongoDB, GraphQL, Protocol Buffers and gRPC, web UI, GitHub Actions and GitLab CI/CD.
  The Java, C# and TypeScript standards move to Java 25, .NET 10 and Node 24, and a project can stay
  on an older release on purpose.
- **A CI starter for GitLab CI/CD** sits beside the GitHub Actions one, and the shipped GitHub
  workflows run once per push, with a read-only token and a timeout.
- **`init.sh` shows every answer before the step that can't be undone**, asks you to confirm at a
  terminal, and has a new `--dry-run`.

### Sessions and STEPs

- **New:** a new STEP's PLAN is checked before anything is built from it. Before the agent shows
  you a PLAN it wrote, it rereads the PLAN and its substep prompts against the ADRs, architecture
  docs, Test Strategy and `registries/risks.yml` rows that bear on the STEP's area, including any
  the PLAN didn't cite, and checks that each prompt matches the PLAN's substep table and Test plan.
  It fixes its own slips in the draft and lists them for you. Where the PLAN would go against a
  decision already made, you choose: change the PLAN, replace the decision with a new ADR, or accept
  it as a risk. Thin STEPs, such as check-ins, skip it. It needs no new command.
- **New:** a STEP's review checks what was built against its PLAN. For a STEP that changes code, the
  review compares the work with the PLAN and sorts each difference: planned but missing, only partly
  done, built differently from the PLAN, or built without being asked for. You see each one with the
  substep the agent would add for it, choose which to add, and the STEP isn't done until those are.
  Work you didn't ask for but want to keep is recorded in the PLAN. New PLANs carry this as a
  Definition-of-done line; a PLAN written before it can add the line by hand. *(Upgrade step 1.)*
- **New:** a STEP's PLAN can state the behaviour it delivers before its design. A new setting in
  `overview.md`, `<!-- ACCEPTANCE-CRITERIA: on -->` or `off`, says whether STEP PLANs carry
  acceptance criteria; the implementation planning session asks, suggesting `on` for any project
  that has or will have other users, and `off` only for a personal one. With it on, the agent
  planning each STEP judges whether the STEP changes what a user sees or does, tells you which way
  it went, and lets you overrule it. When the STEP does, you agree numbered criteria (`AC1`, `AC2`,
  …), each one thing a user can observe, written in Given/When/Then where a precondition matters.
  The PLAN gets an **Acceptance criteria** section after Motivation, each criterion is cited by the
  Test plan row that tests it, a Definition-of-done line checks they are met, and the STEP review
  compares the work against them. Thin STEPs, such as check-ins, never have them. A project without
  the line has them off. *(Upgrade step 1.)*
- **New:** you choose when a substep's work is committed. The first substep to finish asks whether
  to commit after each substep or once at the end of the STEP, and records the answer as
  **Commits** in your `.throughstone/local-user.md`. The STEP's close commits whatever isn't
  committed yet.
- **Changed:** a test that wasn't run is reported as not run, never as passed. The substep and STEP
  checklists now ask that what's reported matches what happened: a test or check that wasn't run,
  or couldn't run, says so and why, and the commits, branches and files a substep or PLAN cites
  exist.

Thanks to [lvinist](https://github.com/lvinist), whose
[pull request #206](https://github.com/mherschberg/Throughstone/pull/206) proposed the last two.

### Coding standards

- **New:** default coding standard for Ruby, with Rails sections a plain Ruby project drops
  (`coding-standards/ruby.md`), and for infrastructure as code with Terraform or OpenTofu
  (`terraform.md`). The Test Strategy session offers `ruby.md` for review like the other language
  defaults, and keeps `terraform.md`, like `shell.md`, only where the project uses it.
  *(Upgrade step 4.)*
- **New:** default coding standard for PHP. `coding-standards/php.md` covers PHP to PHP-FIG's PER
  Coding Style, with Laravel sections a project without Laravel drops. The Test Strategy session
  offers it for review like the other language defaults. *(Upgrade step 4.)*
- **New:** default coding standard for Swift. `coding-standards/swift.md` covers Swift to
  swift.org's API Design Guidelines, with a SwiftUI section a project without SwiftUI drops: the
  Swift 6 language mode, swift-format, DocC comments, access control and value types, optionals
  without force-unwrapping, errors with `throws`, structured concurrency with actors and `Sendable`,
  `os.Logger` or swift-log, and tests in Swift Testing or XCTest, with XCTest for UI and performance
  tests. The Test Strategy session offers it for review like the other language defaults, and names
  Xcode's and `swift test`'s code coverage. *(Upgrade step 4.)*
- **New:** default coding standard for Kotlin. `coding-standards/kotlin.md` covers Kotlin to its
  official coding conventions, on servers, Android, and Kotlin Multiplatform, with Android sections
  and bullets a project without Android drops: ktlint and detekt, KDoc, null safety without `!!`,
  sealed classes and exhaustive `when`, Java interop, nullable or sealed result types rather than
  `Result` for failures callers handle, structured concurrency with injected dispatchers and
  cooperative cancellation, Flow, SLF4J or Android logging, and tests in JUnit Jupiter (JUnit 4 on
  Android) with kotlin.test, MockK, and kotlinx-coroutines-test. The Test Strategy session offers it
  for review like the other language defaults, and names Kover for coverage. *(Upgrade step 4.)*
- **New:** default coding standard for MongoDB. `coding-standards/mongodb.md` covers modeling for
  access patterns (embed or reference, no unbounded arrays, the 16 MiB document limit),
  `$jsonSchema` validation, indexes by the ESR rule checked with `explain`, operator injection,
  transactions, the default write concern and read preference, aggregation pipelines, migrations
  and the schema versioning pattern, Mongoose conventions, and testing against a real instance.
  Like `sql.md`, it is secondary to the language standards where they conflict. The Test Strategy
  session keeps it when the Data Model architecture doc's storage choice is MongoDB or a
  MongoDB-compatible service. *(Upgrade step 4.)*
- **New:** default coding standard for Docker. `coding-standards/docker.md` covers Dockerfiles and
  the container images they build: base images pinned by tag and digest, multi-stage builds, layer
  order and `.dockerignore`, a non-root `USER`, build secrets instead of `ARG` or `ENV`, exec-form
  `CMD` and signal handling, `HEALTHCHECK`, OCI labels, a short section on Compose for local
  development, and linting with Docker's build checks and hadolint. The Test Strategy session keeps
  it when the project builds container images. *(Upgrade step 4.)*
- **New:** default coding standard for Kubernetes. `coding-standards/kubernetes.md` covers
  Kubernetes manifests and Helm charts: the recommended labels, namespaces, declarative config
  applied from version control, images pinned by digest, resource requests and limits, readiness,
  liveness and startup probes, the Restricted Pod Security Standard enforced at admission, a
  ServiceAccount per workload with least-privilege RBAC, default-deny NetworkPolicies, secrets from
  an external store, PodDisruptionBudgets and graceful shutdown, Helm chart layout, values and
  dependencies, a short section on Kustomize, and validation with kubeconform, `helm lint`, and
  KubeLinter or Polaris. The Test Strategy session keeps it when the project runs on Kubernetes.
  *(Upgrade step 4.)*
- **New:** default coding standard for GraphQL APIs. `coding-standards/graphql.md` covers schemas a
  project exposes or consumes: naming, nullability, global IDs, cursor connections, mutation inputs
  and payloads, errors as data, evolving the schema with `@deprecated` instead of versions, batched
  data loading, query limits and trusted documents, and linting with graphql-eslint and GraphQL
  Inspector. It takes timestamps, money and error hygiene from `api.md`. The Test Strategy session
  keeps it, with `api.md`, when any boundary is a GraphQL API. *(Upgrade step 4.)*
- **New:** default coding standard for Protocol Buffers and gRPC. `coding-standards/protobuf.md`
  covers protobuf schemas, whether a gRPC API exchanges them or they carry events and other
  messages, with gRPC sections a project without gRPC drops: proto3 by default or an Edition,
  packages ending in a major version, naming, a comment on every element, never reusing field
  numbers, wire-safe changes, field presence, well-known types, standard methods, resource names,
  pagination and field masks from Google's AIPs, status codes with `google.rpc.Status` details,
  deadlines, retries, streaming only where it pays, TLS and authentication, health checking and
  reflection, and testing against a real server. Buf lints, formats and checks every change for
  breaking changes. It takes error hygiene, page-size caps, idempotency and versioning policy from
  `api.md`. The Interface Contracts session now picks the protocol of every owned boundary, not
  only those with a formal contract, and the payload encoding of events. The Test Strategy session
  keeps `protobuf.md`, with `api.md`, when that decision or the doc's boundary inventory shows a
  gRPC API or protobuf messages or events, and now keys `api.md` and `graphql.md` to the same
  decision. *(Upgrade step 4.)*
- **New:** default coding standard for web UI markup, styling and accessibility.
  `coding-standards/web-ui.md` covers any UI a browser engine renders, whatever framework builds
  it: WCAG 2.2 AA as the target, semantic HTML and landmarks, native elements before ARIA, keyboard
  access and visible focus, labelled forms and their errors, alt text, contrast, reduced motion,
  responsive layout, design tokens as CSS custom properties, class naming and scoping for plain
  CSS, CSS Modules or Tailwind, `!important` only where it must win, the Core Web Vitals, linting
  with Stylelint and eslint-plugin-jsx-a11y, and axe-core checks backed by testing by hand with a
  keyboard and a screen reader. Component code follows its language's standard. The Test Strategy
  session keeps it when the client surfaces include a web app or another UI a browser engine
  renders, and its coverage defaults now include accessibility checks. The UI / Design System
  session now defaults to WCAG 2.2 AA instead of 2.1 AA, and it and the substep prompt template
  point to the new standard. *(Upgrade step 4.)*
- **New:** default coding standard for GitHub Actions. `coding-standards/github-actions.md` covers
  CI workflows: locking or SHA-pinning every action, a read-only `GITHUB_TOKEN` by default, secrets
  and OIDC, untrusted input in `run:` steps and `pull_request_target`, timeouts and caching, and
  linting with actionlint and zizmor. *(Upgrade step 4.)*
- **New:** default coding standard for GitLab CI/CD. `coding-standards/gitlab-ci.md` is the GitLab
  counterpart of `github-actions.md`, for a project whose own pipelines run on GitLab: `rules:` and
  `workflow: rules:`, includes and CI/CD components pinned to a commit SHA, images pinned by digest,
  protected and masked variables, ID tokens (OIDC) instead of long-lived cloud keys, the
  `CI_JOB_TOKEN` allowlist, protected branches and environments for deploys, untrusted input and
  fork merge requests, caching and interruptible jobs, and validating with CI Lint or
  `glab ci lint`. It says which features need GitLab Premium. The Test Strategy session keeps
  `github-actions.md` if the project's CI runs on GitHub Actions and `gitlab-ci.md` if it runs on
  GitLab CI/CD. *(Upgrade step 4.)*
- **New:** a project can stay on a release older than a coding standard's Baseline. The coding
  standards README says to edit the Baseline to name the version the project runs, and to link an
  ADR when it stays there on purpose. The Test Strategy session points out the version each shipped
  standard names, which can be behind today's releases, and asks whether the project will use it.
  Adopting an existing codebase compares each kept standard's Baseline with the version the code
  pins and, where the code is older, asks whether to stay on it or note an upgrade, rather than
  reporting it as a miss. *(Upgrade step 6.)*
- **Changed:** standards that assume a framework say what to do on another one. Where a standard
  marks sections for a framework, such as *(Rails)* in `ruby.md` or *(Laravel)* in `php.md`, the
  coding-standards README and the Test Strategy session now say to replace them with your
  framework's equivalents, written from its own docs. *(Upgrade step 4.)*
- **Changed:** the coding standards fill gaps and point to each other where they overlap.
  `shell.md` gains Documentation and Testing sections (a comment on every function; bats-core
  tests, with kcov for coverage) and `sql.md` a Testing section (migrations and queries tested
  against a real database of the pinned dialect). `docker.md`, `github-actions.md` and
  `gitlab-ci.md` say which rules a CI job that builds images takes from each, `java.md` points a
  codebase that mixes Java and Kotlin to `kotlin.md`, and the table in `coding-standards/README.md`
  says when to keep `sql.md` and `shell.md`. The native-app session, run as a later STEP, adds the
  standard for any language it brings in, and the substep template names `graphql.md` for GraphQL
  work. *(Upgrade step 5.)*
- **Changed:** the Java standard's baseline moves to Java 25. `coding-standards/java.md` now
  targets Java 25 or later, the current LTS release, instead of Java 21. Java 27, out since
  September 2026, is not an LTS release, so the baseline stays on 25. *(Upgrade step 5.)*
- **Changed:** the C# standard's baseline moves to .NET 10. `coding-standards/csharp.md` now
  targets .NET 10 or later, the current LTS release, instead of .NET 8, which left support on
  10 November 2026. *(Upgrade step 5.)*
- **Changed:** the C# standard recommends AwesomeAssertions instead of FluentAssertions. From
  version 8, FluentAssertions is free only for open-source and non-commercial use.
  `coding-standards/csharp.md` now names AwesomeAssertions, its community fork under Apache 2.0,
  which keeps the same style of assertions. *(Upgrade step 5.)*
- **Changed:** the TypeScript standard's baseline moves to Node 24. `coding-standards/typescript.md`
  now asks for Node 24 or later instead of Node 20, which reached end of life on 30 April 2026. It
  also says that `strict` mode, which it requires, has been TypeScript's default since 6.0, and not
  to turn it off. *(Upgrade step 5.)*

### CI

- **New:** a CI starter for GitLab CI/CD. `templates/ci/gitlab/` holds the GitLab counterpart of
  both gates: a root `.gitlab-ci.yml` that runs a pipeline for every merge request and every push
  to the default branch, and includes one job file each for the method check and a code repo's
  tests. They follow `coding-standards/gitlab-ci.md`: `workflow: rules:` so each push runs one
  pipeline, images pinned by digest, interruptible jobs and timeouts. The test job fails until its
  image and test command are filled in, as the GitHub one does. The Infrastructure & Deployment
  session now names the project's CI platform, and places the GitLab method check when that is
  GitLab; registering a code repo stamps the matching test starter. The CI starter README covers
  both platforms, and the registration, split and check-in runbooks and the Test Strategy session
  point to it instead of naming GitHub's files. *(Upgrade step 3.)*
- **Changed:** the shipped GitHub workflows follow `coding-standards/github-actions.md`.
  `method-check.yml` and `templates/ci/code-repo-ci.yml` now give the job a read-only token
  (`permissions: contents: read`), a timeout, and a checkout that doesn't leave the token on the
  runner. Their actions move to current releases pinned by commit SHA, which also ends the runner's
  Node 20 deprecation warning. The code-repo starter's Rust example uses the runner's own `rustup`
  instead of a third-party action. *(Upgrade step 2.)*
- **Fixed:** the method check and the code-repo test starter run once per push, not twice. A push
  to a branch with an open pull request ran `method-check.yml` once for the push and again for the
  pull request, and `templates/ci/code-repo-ci.yml` does the same in each code repo it is stamped
  into. Pushes now run them only on the trunk branch, whose name `init.sh` writes into both, and the
  pull request run checks every other branch, including how it merges. A branch pushed with no pull
  request is no longer checked until one is opened. *(Upgrade step 2.)*

### Setup

- **New:** `init.sh` shows your answers before the step that can't be undone. Just before it
  removes the template's history, setup lists every answer it will act on: the project name and the
  folder it names, layout, license, solo or team, trunk branch, and the remotes it will create or
  push to. Run at a terminal, it then asks you to confirm, and no stops with nothing changed. A run
  fed from a script or an agent shows the list and carries on, as before. New `--dry-run` (or
  `INIT_DRY_RUN=1`) asks every question and runs every check, shows the list, and stops without
  changing anything.
- **New:** `init.sh` ends with a summary of what it did. Each part of setup is listed as done,
  FAILED or skipped, so when a backup fails you can see it is the only thing that did, and the note
  under the list says what to ask your agent to finish it. The handoff, under a bold **NEXT STEP**
  heading that replaces `Next step:`, is now the last thing printed. The exit status is unchanged.
- **Changed:** `init.sh` takes your GitHub profile address as the owner. The owner question gives
  an example, and `https://github.com/alice/`, `github.com/alice` or `@alice` all count as `alice`,
  asked or passed as `--owner`. An answer that still isn't an owner name, such as a repository
  path, is asked again, or stops the run before it changes anything.
- **Fixed:** `init.sh` refuses to run again where it stopped partway. If setup stops after it has
  removed the template's own files, running it again there used to report success, and under
  another project name it left the root `AGENTS.md` and `doctor.sh` pointing at a docs folder that
  does not exist. It now refuses and says to start again from a fresh copy, and `./doctor.sh status`
  gives the same advice there instead of telling you to run `./init.sh`.

### Security review

- **New:** the S1 Security Sweep checks that runtimes and toolchains are still supported. A new row
  in `runbooks/security-review-s1-checklist.md` lists each language runtime, framework, base image
  and build toolchain the project pins, with the date its maintainers end support. One already
  unsupported, or leaving support before the next S1 is due, is a finding; where a newer supported
  release exists, the sweep asks whether to upgrade or stay. It rides S1's existing cadence,
  quarterly by default, so the check-in's Security-review gate brings it round without a new
  check-in type. The S1 report template's dependency evidence names it. *(Upgrade step 7.)*

### Upgrading

- **New:** the upgrade guide lists what to watch for if you stay on the previous release. Each
  release's section of `UPDATING-THROUGHSTONE.md` now opens with the problems that release fixes,
  written so a project that doesn't upgrade can hand the list to its agent.
- **Changed:** `METHOD.md` gives the method version as 1.2, up from 1.1, for the PLAN checks,
  acceptance criteria and commit choice above. *(Upgrade step 1.)*

## [2.0.0] - 2026-11-11

A large release for new and 1.x projects alike. Setup is safer, mono-repo-for-now becomes a fully
supported layout, bringing a repo into a project and splitting one each get a runbook, and many
problems that 1.x projects carry without knowing it are fixed. Have a 1.x project? Staying is fine;
the 2.0 section of `UPDATING-THROUGHSTONE.md` says when to upgrade, and how. This release
rewrites much of `AGENTS.md`, `METHOD.md`, `check.sh` and `status.sh`, so an edit of yours to one of
them means a hand merge, and the upgrade's step 1 checks that every edit survives it, unless you
agree to drop one. `METHOD.md` gives the method version as 1.1, up from 1.0.

- **Throughstone can adopt an existing codebase.** Answer *Existing codebase* to `init.sh`'s new
  first question, or pass `--mode=existing`, and the agent writes the architecture baseline with you
  by reading your code, instead of interviewing you for a new design; the finished adoption is an
  ordinary project.
- **Setup no longer runs over a project that's already set up, a repository that isn't the
  template's, or files of yours in the folders it deletes**, and checks its answers before it
  changes anything. A script that pipes answers into it may need changes.
- **Mono-repo-for-now is a full layout.** The registry says which layout a project is in, the CI
  gate runs from the workspace root, and the prompts of the STEP in flight aren't committed.
- **`setup-workspace.sh` no longer clones the wrong repo into a folder, or stops at the first clone
  that fails.** It reports a row it can't read or a location it won't use, and counts the repos it
  reports as not arriving. A script that reads its exit status may need changes.
- **Two new runbooks:** one brings a repo into a project, whether created, adopted or split out; the
  other splits a repo and keeps its full history. The rule that a mono-repo-for-now project must
  split before a second contributor joins is gone.
- **The check-in is scheduled, not calculated:** `overview.md` names the STEP or date of the next
  one. The check-in also runs every test suite it can reach, names any it can't, and checks the
  registry.
- **`./doctor.sh` gives fewer wrong answers**, several of them silent before, and refuses arguments
  it doesn't know.
- **Team rules switch on once the *Who accepts an ADR* line in `adr/README.md` names anyone but
  `_solo author_`**, or when agents work STEPs in parallel, and in a team a STEP in progress records
  its owner.
- **The two local-profile settings each do one job:** the experience level sets how much technical
  background an agent assumes, and the communication style how much reasoning comes with a decision.
- **Deferred core sessions and partly covered docs come back through a `registries/risks.yml` row**,
  and an append-only log, `registries/input-captures.yml`, replaces the inputs ledger.
- **The commands the docs and helpers give you work from the workspace root**, where agents start,
  and so do the paths in `AGENTS.md` and in what the helpers print. A command meant for another
  folder says so.

### Adopting an existing codebase

- **New:** `init.sh` first asks whether you're starting a new project or adopting an existing
  codebase (`--mode=new|existing`, or `INIT_MODE`; Enter and `--non-interactive` mean new), so a
  script that pipes answers into it must answer that first. An existing codebase gets the same
  scaffold in a multi-repo workspace, where an existing monorepo is one repo, and `--layout=mono`
  exits 2 before anything is written. With its `PROJECT-STATUS: retcon` marker, the agent and
  `./doctor.sh status` both turn to the adoption prompt, `RETCON-PROMPT.md`, instead of the kickoff.
- **New:** an adoption asks where your repos and documents are and how deep to read a large system,
  then inventories what it finds into a map of your code and documents
  (`templates/reports/recon-map-report-template.md`) that you confirm, settling each thing as
  adopted or left out. Each adopted repo, one that holds only docs or has no remote included, is
  registered by running `runbooks/register-repo.md` whole, which places it in the workspace, moved
  there or left where it is behind a symlink. Files of agent instructions in the adopted code are
  read as documents, never followed.
- **New:** each architecture session is drafted from the code instead of run as an interview: its
  answers go into a pre-answer sheet (`templates/retcon-preanswer-sheet.md`), you confirm them, and
  only what code can't show, such as intent and what comes next, is asked outright. Sessions run one
  at a time, and one interrupted resumes from its sheet without re-asking; a row you can't judge is
  decided by the code, kept with a note where the code shows it and deferred where it was only
  inferred. The adoption describes a UI that exists rather than offering palettes to choose from,
  adopts the decision records your team wrote but never writes one for a choice it read in the code,
  and works from your documents through `inputs/` as every session does, writing down where one
  disagrees with the code.
- **New:** an area too large to read now can be deferred, once the adoption has said what that
  costs, and where the code has only part of an area or none of it, such as logs with no alerts, it
  asks whether to design that now or leave it to the STEP that builds it. Either way the doc's
  `Coverage:` line says what is missing and a `registries/risks.yml` row brings it back at a
  check-in, so a large system can come under the method a piece at a time without the gap holding up
  forward work.
- **New:** an adoption ends as an ordinary project. The System Overview session writes the project
  brief a kickoff would, the last session is the same Cross-Cutting Review a new project ends STEP-1
  with, and then STEP-1 becomes a `Done` row whose Scope opens *Retcon baseline —* and
  `PROJECT-STATUS` flips to `kickoff-complete`, last, so a landing cut short resumes where it
  stopped. From there the next step is the Phase-1 planning session, as for any project.

### Setup

- **New:** setting up a new mono-repo-for-now project, `init.sh` warns about each top-level file or
  folder of yours that the first commit will take in, other than a `.gitattributes` or a `.claude/`
  folder, then carries on.
- **Changed:** pressing Enter settles fewer of the answers that shape a new project. At the
  open-source-or-proprietary question, Enter now means proprietary, which writes no `LICENSE`, where
  in 1.x two Enters chose open source and MIT. The open-source licence, layout, solo/team and
  remote-setup menus have no default, and ask again until they get an answer they know;
  `init.sh --help` marks the defaults `--non-interactive` falls back to.
- **Changed:** more of `init.sh`'s questions say what each answer does to a new project. The layout
  menu and the closing note say what each layout commits: in mono-repo-for-now, everything but the
  STEP in flight in `Upcoming Prompts/`; in multi-repo, its two repositories, with nothing at the
  root tracked or backed up. The remote-setup menu's choice to use existing remote URLs says each
  repository must already exist, be empty and be reachable, and that all three are checked before
  anything changes.
- **Changed:** a new project's setup says more about what it did. Each `git repo:` line names the
  branch its initial commit is on, a repository created on GitHub is reported with its visibility
  and then the URL pushed to, and in mono-repo-for-now the two licence lines say which file is the
  repository's licence. Its notes also say that the kickoff drafts `overview.md` and, when `python3`
  is missing, that `./doctor.sh links` needs it, and a multi-repo run mentions an origin already at
  the root only when no remotes were asked for.
- **Changed:** in a new project, `BOOTSTRAP-PROMPT.md` opens by saying the agent follows it once the
  user says "Read `AGENTS.md` and follow it", instead of giving a second kickoff command, and
  `overview.md` opens as your project brief, which the kickoff drafts with you, instead of calling
  itself a template.
- **Changed:** when `init.sh` records a new project's remote on a registry row, it puts the
  `remote:` line right after `location:` instead of after `type:`, so the three values scripts read
  sit together.
- **Fixed:** `init.sh` no longer destroys a repository that isn't the template's. It checks before
  it changes anything, and stops with exit 2 in an already set-up project or a repository whose
  history isn't the template's, or when `prompts/` is already a repository; 1.x deleted the folder's
  `.git`, every commit with it, or committed on top of the repository in `prompts/`, and exited 0.
- **Fixed:** `init.sh` stops with exit 2, before it changes anything, when `.github/`, `tests/`,
  `brand/` or `docs/` holds a file the template doesn't ship, naming one and saying how many there
  are; what macOS or Windows leaves there, such as a `.DS_Store`, doesn't count. Setup deletes those
  folders whole, and 1.x deleted any file of yours in them, whether the template was unpacked over
  your folder or the file was added to a clone, and exited 0.
- **Fixed:** a new project's setup stops when its input runs out. A question with a default takes
  it, and one without stops `init.sh` with exit 2, quoting its prompt; 1.x carried on with blank
  answers, or asked for the slug forever.
- **Fixed:** setting up a new project, `init.sh` reads typed answers as meant. Yes/no questions take
  `y`, `yes`, `true` or `1` and their opposites, in any case, where 1.x read `YES` or `1` as no, and
  the layout and solo/team menus take the words they show as well as their numbers, where in 1.x a
  typed `mono` or `team` built the wrong project. Anything else is asked again, and so is a blank
  description or copyright holder, which 1.x wrote into the project's files.
- **Fixed:** a flag written in the space form must have a value: `--desc ""`, or `--desc` followed
  by another `--` flag, now stops `init.sh` with exit 2, naming the flag. 1.x took the next flag as
  the value, so `--desc --layout=mono --non-interactive` set up a new multi-repo project described
  as `--layout=mono`, and exited 0.
- **Fixed:** `init.sh` checks a new project's slug before it changes anything, stopping with exit 2,
  or asking again when it's typed, if the slug is over 64 characters or `Code/<slug>-docs` already
  exists. 1.x failed partway through on a slug over 250 characters, leaving a half-renamed tree, and
  nested the template inside an existing `Code/<slug>-docs`; a slug of 65 to 250 characters, which
  1.x took, is now refused. A slug that breaks the pattern is now told the rule in full, including
  that it starts with a letter.
- **Fixed:** a description or copyright holder with a line break or an upper-case placeholder in
  double braces is refused before anything changes, with exit 2 from a flag or environment variable
  and the question again when typed; so is one of only spaces. 1.x wrote them into the new project's
  files, where a line break split the description across lines.
- **Fixed:** setting up a new team project, `init.sh` stops with exit 2 before anything changes when
  the ADR authority from `--adr-authority` or `INIT_ADR_AUTHORITY` is only spaces. 1.x wrote it into
  `adr/README.md`, leaving a *Who accepts an ADR* line that names no one.
- **Fixed:** a new project's remotes are checked before anything changes, and a problem stops
  `init.sh` with exit 2: on GitHub, a `gh` that isn't signed in or can't reach it, or a repository
  it would create that already exists; with URLs given, the same one for `--docs-remote` and
  `--prompts-remote`. 1.x found these only after building the project, and a multi-repo run still
  exited 0.
- **Fixed:** a new project's setup says more about where it will push before it changes anything. In
  mono-repo-for-now, an empty origin the folder already has is named on every path that keeps it,
  with whether it will be pushed to, and the GitHub path then creates nothing and needs no `gh`; 1.x
  named that origin only after building the project. A proprietary project pushing to a URL it was
  given, or to that origin, is warned that if it's public, pushing publishes the source, which 1.x
  said only when public visibility was chosen.
- **Fixed:** a flag that a new project's layout, or its solo/team choice, can't use is named and
  ignored. The other layout's remote-URL flags and their environment variables no longer switch on
  remote setup, and `--adr-authority` in a solo project is no longer dropped without a word. Every
  team is now told that team collaboration relies on shared remotes, not only one that typed its ADR
  authority.
- **Fixed:** a remote backup that was asked for and didn't complete no longer cuts a new project's
  setup short or goes unreported at the end. `init.sh` prints its whole closing text under "Done —
  but the backup did not complete.", reports on stderr which repositories to check and how, and
  exits 1; 1.x exited 0, or in mono-repo-for-now stopped before the closing text.
- **Fixed:** a new project's closing report fits the run. Backup advice appears only when no remote
  was asked for, and fits the layout, where 1.x gave every project multi-repo advice even once its
  backup was done; the note on deleting `init.sh` no longer tells a mono-repo-for-now project that
  it's free, since its first commit holds the file.
- **Fixed:** `init.sh` no longer deletes a `TODO.md`, `.dev/` or `.test-fixtures/` from the folder
  it sets up a new project in. Those are names from Throughstone's own checkout, and 1.x lost a file
  of yours that had one. It also leaves the copy of itself exactly as the template shipped it,
  without the project's name, description and trunk branch written in.
- **Fixed:** `init.sh` no longer leaves the template's own `.gitignore` at a multi-repo workspace
  root, and the root `doctor.sh` it leaves goes straight to the docs hub, as the one
  `setup-workspace.sh` writes does. The `.gitignore` belonged to no repository, but a search tool
  that reads ignore files applied it from the root to every repo below, hiding files such as a
  `TODO.md` in the docs hub. *(Upgrade step 6.)*
- **Fixed:** the `.gitignore` that `init.sh` writes, and the one `templates/planning-session.md`
  asks for in a new code repo, keep per-machine agent settings out of commits in any folder: every
  `*.local.json` in a `.claude/` folder, and an editor's lock or autosave copy there. 1.x's
  `.gitignore` named only `.claude/settings.local.json`, at the repo's top level, so a
  mono-repo-for-now code folder an agent was started in could commit its own, and the planning
  session gave a new code repo no such line. A shared `.claude/settings.json` still commits.
  *(Upgrade step 18.)*
- **Fixed:** the `.gitignore` that `init.sh` writes, and the one `templates/planning-session.md`
  asks for in a new code repo, keep a file named `.secrets` out of commits, not only a `.secrets/`
  folder. 1.x's line matched only the folder, so a `.secrets` file was committed by the next
  `git add -A`, including a new mono-repo-for-now project's first commit. *(Upgrade step 18.)*

### Registry and workspace

- **New:** `registries/repos.yml` declares the project's layout in one `layout: mono` or
  `layout: multi` line, which `init.sh` writes for new projects. The check-in reads it to tell a
  folder inside your one repository from a repo of its own, and `setup-workspace.sh` stops when it
  says `mono`. *(Upgrade step 4.)*
- **New:** a mono-repo-for-now registry has a row for the workspace root (`location: "."`), the one
  repository that holds everything else. `init.sh` seeds it and records the root's remote on it once
  something has been pushed. It is the only row a mono check-in asks to carry a remote.
  *(Upgrade step 4.)*
- **New:** the check-in checks the registry, through `./doctor.sh check --check-in`, which CI
  doesn't run. It fails a `layout:` line that's repeated, empty, unknown or below the rows, rows
  that disagree with the layout, a row it can't read, and a row with no `location:`. It warns when
  the `layout:` line is missing and, once that line says `mono` or `multi`, about each repo no
  recorded remote covers. *(Upgrade steps 3 and 4.)*
- **New:** a row can record how its repo arrived (`added_as: created` or `adopted`) and, for a repo
  split out of another, where it came from (`provenance:`). No script reads either, and existing
  rows don't need them.
- **Changed:** a `location:` must be a path relative to the workspace root, where 1.x allowed any
  path: it never starts with `/` or `~`, and has no `..` segment. `setup-workspace.sh` skips and
  reports any other shape on a row with a `remote:`, instead of using it as written; a repo that
  can't move stays where it is, behind a symlink. *(Upgrade steps 2 and 3.)*
- **Changed:** the `registries/repos.yml` header explains both layouts, and tells anything that
  rewrites a row to work on the whole row, from its `- name:` line to the next. In mono-repo-for-now
  it calls the registry an inventory of what was registered, where 1.x called it the target of a
  later split; `runbooks/splitting-repos.md` says how to work out what to split. *(Upgrade step 2.)*
- **Removed:** the option to leave `registries/` out of a mono-repo-for-now project. Every project
  gets the folder: `init.sh --registries=no` keeps it and prints a notice, and a value it can't read
  as yes or no stops setup with exit 2 in either layout. The interactive question about it is gone,
  so a script that pipes in answers must drop that one. *(Upgrade step 2.)*
- **Fixed:** in a mono-repo-for-now project, `setup-workspace.sh` stops before writing anything once
  the registry says `layout: mono`; it used to overwrite the root `CLAUDE.md`, `AGENTS.md` and
  `doctor.sh` your repository commits with per-machine copies. It also stops, writing nothing, on a
  layout value it can't read or a registry it can't open. *(Upgrade step 4.)*
- **Fixed:** `setup-workspace.sh` clones nothing, and says why, when a registry row opens with a `-`
  line other than its `- name:` line. It used to pass over such a row without a word, so one repo
  never arrived or another repo's remote was cloned into its folder. *(Upgrade step 3.)*
- **Fixed:** a row copied from the registry's example no longer records a clone URL that doesn't
  exist. 1.x's example carried a note after its `remote:` value, and the scripts read a `#` there as
  part of the value. The file's header now states the rules its readers need: one line per value,
  nothing after a `- name:`, `location:`, `remote:` or `layout:` value, and double quotes or none.
  *(Upgrade steps 2 and 3.)*
- **Fixed:** one repo you can't clone no longer costs you the whole workspace. `setup-workspace.sh`
  used to stop at the first failed clone, before writing the root `AGENTS.md`, `CLAUDE.md` and
  `doctor.sh`; now it writes those first, keeps going, and ends by counting the repos it reported as
  not arriving. A script that read its exit status now sees 0. *(Upgrade steps 5 and 17.)*
- **Fixed:** `setup-workspace.sh` counts a worktree or submodule checkout as present instead of
  trying to clone over it. It reports an empty clone, an uncommitted `git init` or an unreadable
  `.git` instead of counting it as arrived. *(Upgrade step 5.)*
- **Fixed:** the root `AGENTS.md` and `CLAUDE.md` that `setup-workspace.sh` writes now say the same
  as the ones `init.sh` leaves, including the closing paragraph that makes "Read `AGENTS.md` and
  follow it" an instruction. *(Upgrade step 5.)*

### Mono-repo-for-now and CI

- **Fixed:** a mono-repo-for-now project's CI gate runs. `init.sh` now puts `method-check.yml` in
  `.github/workflows/` at the workspace root, because GitHub reads workflows only at a repository
  root and 1.x left it in the docs hub alone. The workflow also runs the docs hub's doctor rather
  than a root `scripts/check.sh` of your own, which 1.x's copy ran in its place. Upgrading replaces
  any root copy you already have, so an edit of yours that only it holds, such as a job you added,
  has to move into the docs hub's copy first. *(Upgrade step 7.)*
- **Fixed:** in mono-repo-for-now, a test workflow stamped into a code folder never runs, and 1.x
  didn't say so. `templates/ci/README.md` now does, says to stamp and configure it anyway for a
  later split, even where the project's docs choose one root workflow, as
  `runbooks/register-repo.md` and the Test Strategy session say too, and shows how to gate tests
  before then: a root copy with one job per code folder. *(Upgrade step 7.)*
- **Fixed:** a mono-repo-for-now project no longer commits the STEP in flight. `init.sh` adds
  `/Upcoming Prompts/*` and `!/Upcoming Prompts/.gitkeep` to the root `.gitignore`, so a
  `git add -A` leaves out the STEP's PLAN and substep prompts until it is archived into `prompts/`.
  *(Upgrade step 8.)*
- **Fixed:** in mono-repo-for-now, the root `CLAUDE.md` and `AGENTS.md` no longer call themselves
  per-machine files that aren't versioned. They're committed in the project's one repository, and
  the text `init.sh` leaves says that only of a multi-repo project. *(Upgrade step 9.)*
- **Fixed:** a mono-repo-for-now project set up before 1.7 now keeps the local profile out of
  commits. 1.7's `init.sh` gave a new project's root `.gitignore` the line
  `/.throughstone/local-user.md`, but no upgrade step added it to an older project's, so the next
  `git add -A` committed the profile. *(Upgrade step 18.)*
- **Fixed:** the docs no longer assume multi-repo. `AGENTS.md` reads the `layout:` line, and
  `METHOD.md`, `ONBOARDING.md` and `prompts/README.md` between them say what the workspace root, the
  docs hub and `prompts/` are in each layout: in mono-repo-for-now, the root is the one repository,
  its pointers and `doctor.sh` are committed, and `setup-workspace.sh` doesn't apply. A code folder
  gets its own README, and in Go its own module, as a repo does.
- **Fixed:** the session and report templates no longer assume one codebase per repository. The
  planning session reads `registries/repos.yml` in every project, the Test Strategy session plans a
  test workflow for each repo or code folder, a substep reads the README of each one it touches, and
  a test-results summary has a scope row for each registry entry the run covered.
- **Fixed:** the Test Strategy session no longer says both CI workflows ship in `templates/ci/`.
  `method-check.yml` ships live in `.github/workflows/`, and `code-repo-ci.yml` is the test workflow
  to fill in.

### Adding and splitting repos

- **New:** `runbooks/register-repo.md` brings a repo into a project, whether it's created, adopted
  or split out of another. It writes the registry row and the Architecture Overview's Repos entry
  together, and decides the repo's README by what is already in it; an adopted repo gets only the
  Throughstone notice, `LICENSE-THROUGHSTONE`, never the project's licence. A code repo the method
  creates also gets its own test gate and the `.env`, `.secrets` and `.claude` lines in its
  `.gitignore` there, whatever README it already had, so a repo a later STEP makes gets them too.
  The docs that had you add a row or stamp a README by hand, or said an open-source project's
  `LICENSE` goes into every new repo, now point there, and `templates/repo-readme-template.md` no
  longer carries its stamping instructions into the README.
- **New:** `runbooks/splitting-repos.md` splits a code repo in two (Case 1) or converts a
  mono-repo-for-now project to multi-repo (Case 2). It clones the whole repo and deletes forward, so
  nothing is rewritten and both sides keep the full history, and a repo it creates keeps the
  licensing that came with its code and gets the Throughstone notice. `METHOD.md` §7 and
  `runbooks/README.md` point to it.
- **Changed:** the check-in fixes a repo missing from the registry, or a row whose Architecture
  Overview entry is missing or disagrees, by re-running `runbooks/register-repo.md`, and its README
  sweep reviews a README with a `## Role in <project>` section only in that section, where 1.x
  reviewed every code repo's README whole. A 1.x Architecture Overview has no Repos section, so your
  first check-in after upgrading sends every repo back through registration, which may add a Role
  section to a README Throughstone didn't stamp, such as the docs hub's and `prompts/`'s in a
  multi-repo project.
- **Changed:** a mono-repo-for-now project takes no separate repository in, where 1.x set no such
  limit: `METHOD.md` §7 and `runbooks/register-repo.md` say to convert to multi-repo first, by
  `runbooks/splitting-repos.md` Case 2. The check-in fails any row in a mono registry, other than
  the workspace root's, that has a `remote:`. *(Upgrade step 4.)*
- **Changed:** a remote created for a repo that has none is created private, and making any repo
  public takes an explicit instruction from the user naming that repo. 1.x's planning session had
  you choose private or public as each remote was added. `METHOD.md` §7 sets the rule, and the
  planning session, `runbooks/register-repo.md`, the check-in and `init.sh`'s backup advice for a
  project set up without remotes repeat it.
- **Changed:** STEP-1 work takes the `step-0001-architecture` branch in every repository it writes
  into, an adopted repo included. 1.x's `METHOD.md` §7 named only the docs hub and `prompts/`, or
  the root repo in mono-repo-for-now.
- **Removed:** the rule that a mono-repo-for-now project must split before taking on a second
  contributor. A team needs shared remotes, not several repos, so how many repos a project has
  follows its architecture. `METHOD.md` §7 and `runbooks/collaboration.md` §9 no longer say to
  split, and `init.sh` no longer tells a new mono-repo-for-now team to plan one.
- **Fixed:** the planning session no longer plans a scaffold over a repo that already exists. 1.x
  counted a repo as already there only when it had a registry row and a filled-in README, so for a
  real repository missing either it planned a stack, CI, an `.env.example`, a `.gitignore` block and
  a licence. `templates/planning-session.md` now asks whether a repository is at the location and,
  if one is, plans its registration through `runbooks/register-repo.md`; a path holding files the
  project didn't put there stops for you.

### The check-in

- **New:** the check-in compares the CI gates the Test Strategy architecture doc names with the
  gates actually running. It confirms that `method-check.yml` is in `.github/workflows/` at the
  workspace root in mono-repo-for-now, or at the docs hub's root in multi-repo, and notes that a
  mono-repo-for-now code folder's own `ci.yml` never runs.
- **Changed:** the check-in is scheduled, not calculated: `overview.md`'s
  `<!-- NEXT-CHECK-IN: … -->` line names the STEP or the date of the next one, which the planning
  session writes and each check-in updates as it closes. `./doctor.sh status` reports it under
  `Check-in:` as due, next or none scheduled, and while one is due or none is scheduled, proposes a
  Check-in STEP as advice beside the next action. A STEP in progress past a check-in scheduled by
  STEP number, such as one added outside the plan, numbered above the phase, doesn't make it due
  while a STEP below it is still Planned. The line replaces 1.x's `CHECK-IN-CADENCE` setting, which
  nothing reads now; the doctor's check 10, which checked that setting, is now the registry check
  that `--check-in` runs. *(Upgrade steps 10 and 17.)*
- **Changed:** a Check-in STEP may make a small code or test fix to clear a failure it finds, where
  1.x's `runbooks/check-in.md` said it writes no application code, though its Part 2 also said to
  fix a small test failure there. It still writes no new features, and a larger fix becomes a bug
  STEP of its own.
- **Changed:** the check-in fills in every section of its report, from
  `templates/reports/check-in-report-template.md`, and says so where a sweep found nothing instead
  of leaving the section out. The report's Repo READMEs row can now record a README as re-registered
  or raised, as well as updated or followed up.
- **Fixed:** a Check-in STEP runs whole: "run the check-in" runs both its substeps, end to end, as
  `runbooks/check-in.md` and `METHOD.md` §10 now both say, and `./doctor.sh status` tells an
  in-progress one to wait for that command. In 1.x, §10 let an in-progress STEP run only the substep
  you named, and the helper told a check-in to wait for `run substep N.M`. The helper knows a
  check-in by its row's title, `Check-in` or `Check-in: <scope>`, as `METHOD.md` §5 now says.
  *(Upgrade step 10.)*
- **Fixed:** the check-in runs any periodic audit or rotation the project's docs attach to it,
  such as the dependency audit or the secrets rotation, and records each one's result in its
  report's new *Periodic Audits* section, or names it as not run. 1.x's
  `runbooks/dependency-supply-chain.md` and `runbooks/secrets-rotation.md` said they ride on the
  check-in, but `runbooks/check-in.md` never mentioned them, so a check-in followed end to end
  skipped them.
- **Fixed:** the check-in runs every test suite in every repo or code folder you can reach,
  `runbooks/dependency-supply-chain.md` audits every package manifest in every repo you can reach,
  and `runbooks/incident-postmortem.md`'s hunt for similar issues covers every repo you can reach;
  each names what it couldn't reach. 1.x asked for the full suite, the audit or the hunt across all
  repos, so a run on a machine missing a repo, or one that ran only one of several suites, could
  read as complete.

### Status and the doctor

- **Changed:** `check.sh`, `status.sh`, `links.sh` and `setup-workspace.sh` stop with exit 2 on an
  argument they don't take, naming it, and so does `./doctor.sh help` given anything after it. 1.x
  ignored the argument and ran as usual, so `./doctor.sh status --check-in` printed an ordinary
  report and exited 0. A bare `./doctor.sh` still prints its help. *(Upgrade step 17.)*
- **Changed:** a lost `PROJECT-STATUS` marker is a question, not a guess. When `overview.md` holds
  none of its three values, `./doctor.sh status` reports the state as indeterminate, and the agent
  asks whether the project is new, being adopted or past its kickoff, then restores the marker from
  your answer. 1.x worked it out from the files, as past the kickoff unless `prompts/STEP-index.md`
  still matched what `init.sh` wrote, a guess an adoption in progress would fail.
- **Fixed:** checks 1, 2, 3 and 9 of `./doctor.sh check` warn, where 1.x passed, when they have
  nothing, or not everything, to read: no STEP rows at the left margin of `prompts/STEP-index.md`,
  neither an ADR row nor the registry table in `adr/README.md`, STEP rows under no Status column, or
  no `templates/architecture-sessions/` folder. Warnings don't change the exit code, and the pass
  lines of checks 1 to 3 now end in the number of rows read. *(Upgrade steps 17 and 20.)*
- **Fixed:** `./doctor.sh check` fails a STEP or substep row whose Status is blank or only dashes,
  such as `-` or `:-:`. 1.x skipped such a row, as it did the table's separator line, and passed it,
  and `./doctor.sh status`, which still skips it, answers as though the row weren't there.
  *(Upgrade step 11.)*
- **Fixed:** the workspace-root check (check 7, multi-repo only) allows a top-level folder that a
  registry `location:` starts at, and compares whole names. 1.x warned on every run about a
  top-level folder holding a registered repo, and let a stray `Upcoming` or `Prompts` through
  because it split the allowed `Upcoming Prompts` at its space. Its fix line now offers registering
  the repo, moving the entry into a repo, or, if it's yours alone, moving it out of the workspace.
- **Fixed:** doctor messages say what the check found. Check 8's failure says a session template has
  no line starting with "Write `architecture/NN-…`", where 1.x said its Output section lacked that
  instruction, even when a bullet gave it. A check skipped for want of `prompts/STEP-index.md` or
  `overview.md` names the missing file and no longer asks, as 1.x did, whether the project was
  initialized, and check 1, under `layout: multi`, adds that a checkout of the docs hub alone never
  carries `prompts/`.
- **Fixed:** `./doctor.sh links` no longer reads `inputs/`, where the method keeps imported
  documents as they arrived. In 1.x, a link in one to a path your workspace doesn't have failed the
  check for good, since nothing the method allows could fix it. A link to an input from a doc the
  check reads is still checked.
- **Fixed:** `./doctor.sh links` checks a link's letter case from the workspace root down instead of
  from `/`, and it fails a link through a folder it can't list, naming the folder. 1.x listed every folder from `/` down to each link's
  target. At the first one it couldn't list, in the workspace or above it, it stopped with a Python
  traceback and printed no `[FAIL]` and no `RESULT:` line; an agent sandbox that lets you pass
  through a parent folder but not list it was enough. On a disk that ignores letter case, such as
  macOS's, 1.x also flagged every link to a file that exists as wrong case when you had reached the
  workspace by a path in the wrong case, such as `cd ~/desktop/…` for `cd ~/Desktop/…`.
- **Fixed:** `./doctor.sh links` turns each space in a heading's anchor into its own hyphen, as
  GitHub does, so `## Risks & mitigations` is `#risks--mitigations`. 1.x squeezed runs of spaces and
  hyphens into one and trimmed them from the ends, so a link that works on GitHub failed the check,
  and one the check passed was dead on GitHub. *(Upgrade step 20.)*
- **Fixed:** `./doctor.sh links` builds the anchor of a heading that holds a Markdown link from the
  link's text, as GitHub does, so `## The rule ([ADR-0006](../adr/ADR-0006-x.md))` is
  `#the-rule-adr-0006`. 1.x kept the link's target in the anchor, so a link that works on GitHub
  failed the check, and one the check passed was dead on GitHub. *(Upgrade step 20.)*
- **Fixed:** once the STEP-1 row reads `Done`, `./doctor.sh status` no longer names an open STEP-1
  substep as the next action; 1.x went on naming it whatever STEP was in flight, so the work in
  progress never showed. While every substep is final but the row is still open, it names the
  close-out, archiving STEP-1 and then marking it `Done`, even with later STEPs in the index. 1.x
  sent you to the planning session or, once a later STEP was in the index, on to later work or to a
  STEP-1 substep that doesn't exist.
- **Fixed:** once the STEP-1 row reads `Done` and the index holds a later STEP, until one is
  `In progress` or `Done`, `./doctor.sh status` ends its next action with "If the Phase-1 planning
  session hasn't run yet, run it first.", and `METHOD.md` §10 rule 3 says the same. 1.x sent you to
  Phase 1's planning session only while STEP-1 was the index's only row, so a later row written
  before it ran sent you past it, and Phase 1 could be left without its outline.
- **Fixed:** `./doctor.sh status` suggests a conditional session's by-name phrase, such as "run the
  identity-auth session", only when the substep's label starts with that session's topic, and
  otherwise says to invoke it by name. 1.x matched a keyword anywhere in the label, so a conditional
  session called `Authoring conventions` got the identity-auth session's phrase.
- **Fixed:** an HTML comment inside a row of `prompts/STEP-index.md` no longer hides the row from
  `./doctor.sh status`, which now strips the comment and reads the row. 1.x dropped any line holding
  a comment, so a note on the STEP in flight made it invisible, and one on the highest-numbered row
  could report a phase with work left as complete.
- **Fixed:** `./doctor.sh status` counts an `Abandoned` substep as final and reads a zero-padded
  substep number such as `1.08`; 1.x stopped at the first, calling its status unrecognized, and
  skipped the second. It now says to author a planned STEP's PLAN and any substep prompts, since a
  thin STEP has none, and a new project's STEP index says a substep may be `N/A`.
- **Fixed:** `./doctor.sh status` names, by number, each substep row of `prompts/STEP-index.md`
  whose status it doesn't recognize, and says to fix the statuses `./doctor.sh check` lists as
  invalid. 1.x called every such row a STEP-1 substep, even one in a later STEP's table.
- **Fixed:** with `overview.md` there but no `prompts/STEP-index.md`, `./doctor.sh status` says to
  restore the index from git history, or in multi-repo to clone `prompts/` with `setup-workspace.sh`
  if the folder is missing. 1.x said to run `./init.sh`, and a 1.x `init.sh` run there deletes a
  mono-repo-for-now project's repository history; the helper now says that only when `overview.md`
  is missing too.

### Teams

- **New:** closing the kickoff in a team or shared-remote project also commits the brief and the
  `kickoff-complete` marker on the trunk of the repository that holds the docs hub and pushes them
  (`BOOTSTRAP-PROMPT.md`), so a teammate's agent doesn't read `not-started` on the trunk and restart
  the kickoff. 1.x named only the push of the `In progress` flip.
- **New:** in a team, a STEP flipped to `In progress` records its owner, and before opening an
  implementation STEP, `./doctor.sh status` and the agent ask whether it's yours: by default a
  STEP's PLAN is only on its owner's machine.
- **Changed:** `AGENTS.md` keeps four coordination rules for everyone and sends a team to
  `runbooks/collaboration.md` §2–§6 for the rest. A project counts as a team once the
  *Who accepts an ADR* line in `adr/README.md` names anyone but `_solo author_`, or the user has
  other agents working STEPs in parallel; otherwise a team whose line still says `_solo author_`
  gets only the solo rules. *(Upgrade step 16.)*
- **Changed:** the overlap warning compares in-flight STEPs' one-line Scope with your STEP's scope
  and PLAN, instead of the repos each expects to touch. The STEP index's `Repos (projection)` column
  and the rule to keep it up to date are gone; nothing reads the column, so an index that has one
  can keep it.
- **Changed:** going from solo to team, `runbooks/collaboration.md` §9 creates and pushes a remote
  only for `prompts/`, the docs hub and each code repo that has none yet. A repo that already has
  one keeps it, and is never given a second or repointed.
- **Changed:** a contributor who joins answers the same local-profile questions as the first
  developer. `ONBOARDING.md` §3 sends them to `METHOD.md` §4 and then `BOOTSTRAP-PROMPT.md` Stage 0,
  instead of keeping a copy of its own.
- **Fixed:** `./doctor.sh check` fails when two ADR files carry the same number, and its hint gives
  the next free one. 1.x passed them as long as the registry listed that number once.
  *(Upgrade step 20.)*
- **Fixed:** the ADR duplicate-number scan works from the workspace root, where agents start. 1.x's
  scan named the registry as `adr/README.md`, a path from inside the docs hub, so from the root it
  scanned nothing and reported no duplicate. The one scan now lives in `runbooks/collaboration.md`
  §6, and the other docs that number a STEP or an ADR carry no scan of their own.
  *(Upgrade step 16.)*
- **Fixed:** in a team, an ADR reserved on the docs hub's trunk no longer leaves the trunk failing
  `./doctor.sh links` while its STEP is open. `runbooks/collaboration.md` §6 now says the file
  holds the whole ADR, and that a link in it to a doc that exists only on the STEP branch is
  written as a plain path until the STEP merges, as the ADR template's *Related documents* section
  does. 1.x didn't say, so an ADR linking an architecture doc still on `step-0001-architecture`
  failed the links check for every teammate who pulled the trunk.
- **Fixed:** in mono-repo-for-now, the STEP-number reservation in `runbooks/collaboration.md` §2
  runs in the root repository, which holds `prompts/`. 1.x had a team pull and push `prompts/` as a
  repository of its own, which a mono project doesn't have.
- **Fixed:** a contributor who joins a mono-repo-for-now project creates their local profile before
  reading the project state. 1.x's `ONBOARDING.md` sent them straight past §3, so the profile waited
  until an agent found it missing.

### Sessions and STEPs

- **New:** a substep that adds a dependency runs Part 1 of `runbooks/dependency-supply-chain.md`
  first, when the project's Security & Threat Model doc asks for vetting, and records the result in
  the STEP PLAN or the commit (`templates/substep-prompt-template.md`). In 1.x only the user's "vet
  this dependency" started that runbook, and no template pointed a substep at it.
- **New:** the planning session asks whether the phase builds on code the project didn't write that
  no check-in has run over, and if so puts a `Check-in: baseline` STEP at the front of the phase, so
  that code's tests run before anything is built on it.
- **Changed:** the two local-profile settings each do one job (`METHOD.md` §4): the experience level
  sets how much technical background an agent assumes, and the communication style how much
  reasoning comes with a decision. In 1.x the level set both, so a saved profile now sounds
  different: Level 3 is terse only with the style `Terse`, and Levels 1 and 2 are told why a
  decision matters only at `Normal` or `Explanatory`; the UI / Design System session explains every
  decision. *(Upgrade step 19.)*
- **Changed:** where code already exists, the Cross-Cutting Review settles a conflict between docs
  by reading the code: the code says what the system does, and the docs what it's meant to do
  (`METHOD.md` §3). A doc that misread the code is fixed, a real gap files a `registries/risks.yml`
  row, or a bug where the code drifted from a decision the project took, and a choice made before
  the project kept ADRs, whose reasons nobody knows, is recorded in its doc, never in an ADR written
  after the fact. Its foreclosure check also asks whether the architecture supports what the roadmap
  commits to later phases, and records rework needed before one as a `registries/risks.yml` row or
  in the Open Questions it carries forward. The planning session now reads both and plans that
  rework as STEPs.
- **Changed:** every architecture-session template heads its work list
  `## Decisions to make (in order)`, where the Glossary and the Cross-Cutting Review had headings of
  their own, and `METHOD.md` §4 makes that shared shape part of adding a session. Each template's
  closing go-ahead now starts the session only for an agent sent to run it, and tells any other
  reader to use the file as reference; 1.x's told any agent that read it to begin.
- **Changed:** the UI / Design System session deletes its `ui-design/` comparison pages once its
  architecture doc is written, unless you ask to keep them. 1.x said only that they need not be
  kept, so the folder could sit untracked, for every later session to ask about.
- **Changed:** a later STEP's substep status lives in the `Status` column of its PLAN's Substeps
  table, which `templates/step-plan-template.md` now has, and the recipe in `prompts/README.md` no
  longer has you list a STEP's substeps in `prompts/STEP-index.md`. STEP-1's substeps stay in the
  index, where `./doctor.sh status` reads them. *(Upgrade step 12.)*
- **Changed:** which STEPs are thin is settled in one place, step 5 of the recipe in
  `prompts/README.md`: runbook-driven ones, whose runbooks `runbooks/README.md` marks as
  STEP-shaped, and session-driven ones. The note above the recipe points there instead of listing
  kinds, the PLAN template points there too, and the recipe's steps run 1 to 7, where 1.x numbered
  two of them 5.
- **Changed:** the list of docs a substep keeps true, in `templates/substep-prompt-template.md`,
  names any `ARCHITECTURE.md` beside a repo's or code folder's README, to update when the design it
  describes changes.
- **Changed:** the last substep hands over the words that start the STEP's review,
  *"run the STEP N review"* (`templates/substep-prompt-template.md`, `METHOD.md` §10). 1.x said only
  to run the review, so the user had nothing to type.
- **Changed:** before handing over to a fresh chat, an agent asks anything its chat must still act
  on, such as whether an input is fully captured, and waits for the answer (`AGENTS.md`). A question
  asked in the same message as the hand-off went unanswered when the user moved straight to the new
  chat.
- **Changed:** a STEP's close merges its branch into the trunk in every repo it touched, by PR where
  that is how the project merges, and checks out the trunk (step 7 of the recipe in
  `prompts/README.md`, which the Cross-Cutting Review, the check-in and the Incident STEP now point
  to at their close; `runbooks/collaboration.md`). 1.x never said when a STEP branch reaches the
  trunk, so STEP-1 could close on its branch, and the planning session after it had to stop and ask
  before writing its rows on the trunk.
- **Changed:** `AGENTS.md`'s secrets rule also covers a secret already committed in code the agent
  reads, as an adopted codebase's often are: the agent names it by its file and key, never by its
  value in a command, a reply or a doc, and never uses it to decrypt or reach anything without
  asking you. 1.x said only not to commit the project's own.
- **Fixed:** a STEP is archived before its row is marked `Done`. The Cross-Cutting Review archives
  STEP-1 first, and the check-in its thin PLAN, where 1.x marked the row `Done` first, so a session
  that stopped in between left the archive undone with nothing to say so; the incident runbook,
  which never said to archive, now does. If a session stops in between, the row is still open, so
  `./doctor.sh status` still shows that STEP as unfinished.
- **Fixed:** the templates say what is true in the project they make. A new project's
  `prompts/STEP-index.md` writes some of its docs-hub paths as `Code/<project>-docs/…`, the planning
  and system-overview sessions say `init.sh` fills in their description, where 1.x said the kickoff
  did, and `templates/ci/README.md` and `code-repo-ci.yml` drop the project's name, which read as "a
  acme project".
- **Fixed:** a scaffold update made before the kickoff is no longer a tracked STEP:
  `UPDATING-THROUGHSTONE.md` §7 now has it use §6's scaffold-update branch and add no row to
  `prompts/STEP-index.md`, whatever it touches. 1.x made any update that changed `METHOD.md`,
  `AGENTS.md` or `status.sh` a STEP, so a project not yet kicked off took STEP-2 ahead of its
  planning session, and `./doctor.sh status` could later send you past that session.
- **Fixed:** the phase README template's STEP-1 row takes STEP-1's real substep count, `N/A` and
  `Deferred` rows included, as the template now says. 1.x always wrote 14, which a STEP-1 with a
  conditional session never had.

### Architecture docs and inputs

- **Changed:** an append-only log, `registries/input-captures.yml`, replaces the
  `inputs/inputs-index.md` ledger. A session adds an entry each time it takes something from an
  input, saying what it took and where it went, and never edits an earlier one. The check-in no
  longer sweeps inputs, and an input moves to `inputs/archive/` only when you say it's fully
  captured. *(Upgrade steps 2 and 14.)*
- **Changed:** deferred architecture work comes back through a `registries/risks.yml` row, which the
  check-in reviews with every open row: `METHOD.md` says to file one for a core session deferred
  wholesale, and for a doc whose `Coverage:` line isn't `full`. The check-in no longer sweeps
  architecture docs for `Coverage:` lines, and a `Coverage:` line is now one sentence saying what is
  missing, how big it is and what it means, where 1.x showed a bare `deferred`. *(Upgrade step 13.)*
- **Changed:** an accepted risk or deferral that still has a revisit trigger is `open` in
  `registries/risks.yml`, which its header now says; `accepted-permanently` is for one accepted for
  good. The check-in reviews only `open` and `monitoring` rows, so a row filed
  `accepted-permanently`, the only 1.x status with "accepted" in its name, never came back while it
  still had a trigger to watch. *(Upgrade step 2.)*
- **Changed:** the Cross-Cutting Review sets every architecture doc still at `Draft` to `Current`
  once the review is clean. 1.x never said when a doc leaves `Draft`, so every doc read "not yet
  agreed" unless someone changed it by hand.
- **Removed:** the `Version` and `Status` columns of the index in `architecture/README.md`, and the
  architecture-doc template's `**Last updated:**` line. Each copied what the doc's own header or
  Version Log says, and nothing relied on them; the check-in and the Cross-Cutting Review now list
  each doc by number and title only, so nothing keeps a 1.x index's two columns current.
  *(Upgrade step 15.)*
- **Fixed:** lifting a document from `inputs/` into `architecture/` as the docs describe no longer
  fails `./doctor.sh check`. 1.x's `inputs/README.md` named only the `Version` and `Status` header
  fields, and `AGENTS.md`'s copy of its guidance named none, but check 4 also requires a Version
  Log. `inputs/README.md` now names all three and writes its paths from the docs hub, and
  `AGENTS.md` points there. *(Upgrade step 20.)*
- **Fixed:** the commented example row in `registries/risks.yml` gives its ADR ref as
  `adr/ADR-0000-example.md`, from the docs hub's root like its architecture ref, so a row copied
  from it names a file the check-in can find. 1.x gave a bare filename.

### Licensing

- **New:** `apply-project-license.sh --notice-only <repo>`, for a repository your project didn't
  create, writes the Throughstone notice, `LICENSE-THROUGHSTONE`, and nothing else: it reads no
  licence posture, never touches the repo's `LICENSE` or `LICENSING.md`, and leaves a notice already
  there as it is. It still stops with exit 2 on a usage error or a target that isn't a directory,
  but a notice it can't write is only a warning, with exit 0.
- **Changed:** `proprietary` now names a licence, and `private` only a repository's visibility, a
  separate question. `init.sh`'s open-source-or-proprietary question offers *Proprietary*, where 1.x
  offered *Private / proprietary*, and its flag value is `--license=proprietary`;
  `--license=private` still works, with a deprecation notice. `METHOD.md`, the docs hub's
  `README.md` and `templates/licenses/README.md` use the two words the same way.
- **Changed:** `apply-project-license.sh` stops with exit 2, naming the argument, on a second
  positional argument or a `--` option it doesn't know; 1.x ignored the extra argument, and took an
  unknown option for the target. *(Upgrade step 17.)*
- **Changed:** the Throughstone notice, `LICENSE-THROUGHSTONE`, opens by saying what it covers:
  Throughstone's own material, not the repository it sits in, whose code stays under its owners'
  terms. 1.x's notice was the scaffold's BSD-3 licence under another name, so at a repository's root
  it could read as that repository's licence. It is now a file of its own in the docs hub, and
  `init.sh` deletes the template's root `LICENSE` instead of renaming it. The BSD-3 text is the same,
  and every repo still gets the notice.
- **Fixed:** `apply-project-license.sh` prints one slash, not two, after a target ending in `/`, and
  says "target is not a directory" for any target that isn't one, where 1.x said it didn't exist.
- **Fixed:** the `LICENSING.md` that `apply-project-license.sh` writes into a repo has the same
  permissions as the licence files beside it. 1.x left it readable by its owner alone (mode 0600),
  as it was copied from a temporary file; git stores it as an ordinary file, so clones were never
  affected.
- **Fixed:** `templates/licenses/README.md` says a licence other than the three it offers goes into
  the repo by hand. 1.x also suggested adding a template and a branch to `init.sh`, which a project
  never runs again.

### Paths and wording

- **Changed:** the comments and wording in `init.sh`, the helper scripts, `AGENTS.md`, `METHOD.md`
  and the runbooks describe the project as it is now, without asides about earlier versions.
- **Removed:** `UPDATING-THROUGHSTONE.md`'s design for an updater tool Throughstone never shipped:
  the project manifest, the release update catalog, the tool's check flow and command names, and the
  root updater. The guide now describes only the update you do by hand, in sections renumbered
  §1–§7, and its §2 counts the README, Role section and `LICENSE-THROUGHSTONE` that registration
  writes into a repo as stamped files.
- **Removed:** `ONBOARDING.md` §6, the rule for editing Throughstone's own files, which told a
  project's contributors to keep a placeholder that setup had already replaced with the project's
  name. Its opening note now says `<project>` stands for the project's slug.
- **Fixed:** the commands the docs and helpers give you work from the workspace root, where agents
  start, unless a command names another folder, and so do the paths in `AGENTS.md` and in what the
  helpers print. 1.x's `METHOD.md` and `runbooks/check-in.md` told you to run `scripts/check.sh` or
  `scripts/status.sh`, which aren't there from the root; `AGENTS.md` wrote many paths from inside
  the docs hub despite promising the root; and the helpers printed some hub paths the same way. Each
  command is now written from the root, such as `./doctor.sh check`, or names its folder;
  `AGENTS.md` and the helpers write hub paths as `Code/<project>-docs/…`; and `METHOD.md` §7's path
  convention turns on what a path is for.
- **Fixed:** a saved S0, S1 or S2 security report no longer fails `./doctor.sh links`. 1.x's report
  templates linked to their checklist by a path that worked only from the template's own folder, so
  a report saved in `reports/security/` pointed outside the docs hub; the templates now name the
  checklist as plain text, and their titles drop "Template". *(Upgrade step 20.)*
- **Fixed:** `runbooks/README.md` lists the S0, S1 and S2 security-review checklists, which have
  shipped unlisted since 1.6, and `METHOD.md` §3 and the docs hub's `README.md` point at it for the
  runbooks that ship, where their own lists left some out. `runbooks/security-review.md` points at
  the check-in's security-review gate in `runbooks/check-in.md` instead of keeping a copy of its own
  that had drifted from it.
- **Fixed:** the docs hub's `README.md` lists all four registries, including `security-reviews.yml`,
  which 1.x's left out, and gives Throughstone's issue tracker for a problem in its own files and a
  private link for a security problem.
- **Fixed:** the coding standards' examples work for any project name. 1.x's `python.md` built a
  package folder and an error class from the name, and `typescript.md` an error class, so a name
  like `acme-scheduler` gave a folder Python can't import and class names that aren't valid; they
  now say `src/<package>/` and `AppError`. `templates/env-example.txt` names its example database
  `app_dev`, `python.md` no longer cites a strict type-checker config it never gives, and
  `csharp.md`'s rule on catching everything reads correctly.

## [1.7.1] - 2026-08-10

A small follow-up that gives the **`inputs/` folder** (added in 1.7.0) a lifecycle, so brought-in
documents don't quietly go stale as the generated `architecture/` docs supersede them.
Greenfield-inert: a fresh project ships an empty ledger and behaves exactly as before.

### Added
- **Inputs index** (`Code/{{PROJECT}}-docs/inputs/inputs-index.md`) — a ledger that records, per
  input, which parts a generated `architecture/` / `adr/` doc has superseded and which still hold
  (section-level where the input's structure allows, whole-doc otherwise). It is written when an
  input is imported and when a session captures its content.
- **`inputs/archive/` retirement** — a fully-superseded input is *moved* there (a move, never an
  edit or a delete); sessions read `inputs/` but not `inputs/archive/`, so a captured document stops
  reading as current intent while it is kept for history.
- **Check-in inputs sweep** — the periodic check-in reconciles the ledger against the architecture
  docs, surfaces a newly-superseded input for a retire/keep decision (never auto-moving), and
  records the outcome in the check-in report.

### Changed
- **Inputs are point-in-time; `architecture/` is the living truth.** Where a generated
  `architecture/` or `adr/` doc covers the same ground as an input, the generated doc wins.
  Architecture-grade inputs are lifted into `architecture/` promptly — a PRD synthesized, a
  protocol/API spec or other finished doc copied or lightly reformatted — rather than left living in
  `inputs/`. The system-overview, architecture-overview, substep, and implementation-planning
  reminders now read live inputs (not `inputs/archive/`) and treat them as a starting point, not
  current truth.

## [1.7.0] - 2026-08-10

A **base-refactor** release that generalizes the method. It
removes assumptions baked in for brand-new, MVP-first projects, so the method also fits later
phases, re-runs, custom conventions, and existing codebases. **Two opt-outable default shifts**
(the doc-maturity ladder and the check-in cadence); nothing existing is force-migrated.

### Added
- Optional **`Coverage:`** field on architecture docs (`full` / `deferred` / `enumerated to
  depth N`) — records a deliberately partial area without abusing `Status`.
- **`inputs/` folder** (`Code/{{PROJECT}}-docs/inputs/`) — a durable home for documents *you*
  provide that inform the design: product specs / PRDs, prior or external architecture/design
  docs, protocol/API specifications, UI designs and mockups, prior-art research. The kickoff and
  every architecture session read the relevant inputs and build on them instead of re-deriving
  what you already know; a document handed to the agent in chat is saved into `inputs/` so it
  persists across the fresh-chat-per-session model. Not STEP-1-only — later phases and check-ins
  can add to it, and the implementation planning session and substep template point at it too.

### Changed
- **Method version → 1.0** (from `0.4 (beta)`): with the base-refactor generalizations in this
  release, the core method graduates from beta; the collaboration and scaffold-update layers keep
  maturing.
- **Architecture-doc metadata decoupled** into three independent header facts: **`Version`**
  (identity; `major` = a breaking architectural change, no longer a maturity "era", so a house
  version scheme is fine), **`Status`** (maturity), and optional **`Coverage`** (completeness).
  The **doc-maturity ladder is redefined `Draft → Current → Deprecated`**, retiring the `MVP` and
  `Stable` rungs; the periodic check-in no longer reconciles `Status: Deprecated` docs.
- **Periodic check-in resurfaces deferred coverage:** the check-in now runs a **deferred-coverage
  sweep** — every non-`Deprecated` architecture doc carrying `Coverage: deferred` gets an explicit
  disposition each check-in (backfill now / still defer / seed a `Planned` backfill STEP + a
  tracked `risks.yml` risk), and a thin architecture-only STEP finishes the doc when it's time. A
  `Deprecated` deferred doc is listed as retired, never backfilled. Greenfield-invisible unless a
  doc marks `Coverage: deferred`.
- **Phase 1 is a chosen first milestone, not always an MVP:** Phase 1 is now defined as *the first
  release-level milestone*, with its kind chosen at kickoff — **MVP / POC / prototype / v1**, MVP
  recommended but no longer assumed. The chosen name drives both the phase label
  (`## Phase 1 — <name>`) and the phase folder (`prompts/001-<phase-name>/`). The pre-named
  `prompts/001-mvp/` folder is **no longer shipped** — the phase folder is created at STEP-1
  archive time from the index heading's name (an MVP archives to `001-mvp/`, a POC to `001-poc/`),
  with no `status.sh` / `check.sh` change (they key on index rows, not folder names). Greenfield
  that takes the MVP suggestion is byte-identical; kickoff now asks one question instead of
  assuming.
- **Release/launch stage is a recorded project fact:** the method now separates a project's
  **release stage** — how widely and to whom the system ships (pre-launch → internal → closed /
  public beta → GA) — from Phase-1 *scope* (MVP / POC / v1) and doc *maturity* (Draft / Current /
  Deprecated); the three no longer collapse into "MVP." `overview.md` gains an optional **Release
  stage / launch target** line and kickoff asks it (leading with a pre-launch default). Architecture
  sessions now calibrate their **breadth** defaults (how big / how public) to the recorded stage +
  load and their **rigor** (security, privacy, availability) to blast radius / data sensitivity,
  instead of an assumed "MVP" — an early stage is never a license to lower rigor on a high-stakes
  system. Additive and opt-outable: the decisions and recommendations are unchanged if you take the
  default, and `check.sh` never reads the line. No `status.sh` / `check.sh` / STEP-grammar change.
- **Planning session scaffolds only unregistered repos:** the implementation planning session's
  repo-scaffolding work-item is now **existence-aware** — it scaffolds each repo the architecture
  names only if that repo isn't already registered in `registries/repos.yml` with a filled-in README;
  an already-registered repo is **left in place, not re-created**. It degrades gracefully when
  `repos.yml` is absent or has no code-repo rows (a mono-repo, or a greenfield first run) — nothing is
  registered, so every named repo scaffolds exactly as before. Because it keys on the repo's actual
  state (is it already registered?) rather than how the project began, it also stops a planning
  **re-run** from proposing to re-scaffold an existing repo. Greenfield
  first run is byte-identical; no `status.sh` / `check.sh` / STEP-grammar change.
- **Planning STEP-shape is milestone-relative:** the implementation planning session's STEP sequence
  is no longer written build-from-scratch. It now plans to **build or extend what the milestone needs,
  in dependency order, given what already exists** — scaffolding and the core data layer come first
  only when they don't exist yet (a first run), with the scaffold → data → capabilities → integration
  sequence kept as the worked example for that case; a re-run or a later phase starts from what's built
  and extends it. Like the existence-aware scaffolding above it keys on observable state (what's
  already built), so it also fixes a latent greenfield **re-run / later-phase** case where the old
  shape read as rebuild-from-scratch. Greenfield first run is byte-identical (nothing built → the same
  scaffold-first outline); no `status.sh` / `check.sh` / STEP-grammar change.
- **Planning session targets the first uncompleted phase:** the implementation planning session now
  plans **the first uncompleted phase** — the lowest-numbered roadmap phase whose STEPs aren't all
  complete (read from `prompts/STEP-index.md` + the Phasing & Roadmap doc) — instead of always
  **Phase 1**, defaulting to Phase 1 on the first run. On a later phase or a re-run it reads *that*
  phase's scope and outlines *its* STEPs, rather than being told to pull "Phase 1." Like the two
  planning-session changes above it keys on observable state (which phase is done), so it also fixes a
  latent greenfield **later-phase** case. Greenfield first run is byte-identical (the first uncompleted
  phase is Phase 1 → the same outline); no `status.sh` / `check.sh` / STEP-grammar change.
- **Check-in cadence is a project-selectable default:** the check-in rhythm — how often the roadmap
  interleaves a **Check-in STEP** — was a hardwired 10–20 STEP window (`status.sh` flagged DUE at 10,
  OVERDUE at 20). It is now a **project-selectable number N**, recommended **20**, recorded as an
  optional `<!-- CHECK-IN-CADENCE: N -->` line in `overview.md`; `status.sh` reads it (defaulting to 20
  when the line is absent) and flags a heads-up (DUE) at `N-5` and OVERDUE at `N+5`. This **deliberately
  recenters the default** notice window from DUE 10 / OVERDUE 20 onto the target 20 (→ **DUE 15 /
  OVERDUE 25**) — one of the two opt-outable default shifts noted above. Nothing is lost: 15 reproduces
  the previous window (DUE 10 / OVERDUE 20) and any rhythm is one number away (50 → DUE 45 / OVERDUE 55).
  The cadence stays a judgment-based guideline — only the default notice/overdue thresholds move, and
  the human still places each check-in at a sensible breakpoint. `check.sh` warns (never fails) if the
  marker is present but not a positive integer; no `status.sh` failure path and no STEP-grammar change.
- **Workspace model accepts a repo registered in place:** a repo may be registered in
  `registries/repos.yml` by a **`location:` outside the `Code/*` sibling shell** — an absolute or
  otherwise arbitrary path — so a repo that lives elsewhere is referenced where it sits instead of
  created as a `Code/*` sibling. `scripts/setup-workspace.sh` already honors `location:` verbatim
  (cloning from `remote:` into it, or referencing the repo in place when there's no remote), so this
  is a documentation clarification with no tooling change; branch-per-STEP and the overlap warning key
  on repo identity, not location, so an in-place repo participates unchanged. The `Code/*` sibling
  layout stays the default and greenfield is byte-unchanged.

## [1.6.0] - 2026-07-09

A **release-readiness and operational discipline** release: it adds a structured security
review framework, durable report artifacts, stronger STEP/test planning gates, better setup
tooling, and more approachable onboarding material for new Throughstone projects.

### Added
- **Security review framework** for generated projects: S0 Security Baseline, S1 Security
  Sweep, and S2 Security Audit runbooks/checklists; `registries/security-reviews.yml` for
  review cadence and change markers; and report templates for baseline, sweep, and audit
  outputs.
- **Durable reports structure** under `reports/` for check-in reports, incident postmortems,
  security reviews, and test-result summaries.
- **Test results summary template** for recording test, coverage, CI, and quality-gate
  outcomes.
- **Generated project onboarding guide** to help new contributors understand the scaffolded
  project structure and workflow.
- **`doctor.sh` dispatcher** with a single entry point for `status`, `check`, and `links`.
- **Local Markdown link checker** for durable Throughstone documentation.
- **Website publishing workflow/checks** and artifact-trail publication support.
- **Video resources** in the README covering setup, early sessions, conditional sessions,
  scaling, observability, glossary, post-architecture files, and STEP creation.

### Changed
- `METHOD.md` is now **Method version 0.4 (beta)**.
- STEP plans now require an explicit **test plan** for code-changing work, including test tier,
  run timing, command/gate, and substep coverage.
- The method now more clearly distinguishes small normal changes from work that should become a
  full STEP.
- Check-in guidance now records durable reports under `reports/` instead of burying review
  artifacts inside STEP folders.
- Incident postmortem handling is standardized around report templates and stable report paths.
- Security-sensitive work now points to the Security & Threat Model and risk register, while
  reserving S0/S1/S2 materials for explicit security review STEPs.
- Conditional sessions are more robustly documented, rechecked, and prioritized when discovered
  after STEP-1.
- README and site copy now explain Throughstone's fit, limits, AI-project positioning, setup,
  and workflow more clearly.
- Template filenames are normalized with explicit `*-template.md` naming where appropriate.

### Fixed
- `init.sh` now validates and propagates project license choices more reliably.
- Generated projects can choose a configurable trunk branch instead of assuming `main`.
- Mono-repo setup avoids reusing non-empty template-created origins unsafely.
- Bootstrap remote setup supports manual/non-GitHub Git hosts more clearly.
- ADR authority substitution is explicit and covered by regression tests.
- `status.sh` prioritizes late conditional-session follow-up STEPs correctly.
- Local documentation links are now mechanically checkable through `doctor.sh links`.

## [1.5.0] - 2026-06-06

A **risk visibility and release-notes workflow** release: it adds a canonical accepted risk /
technical debt register, introduces a reusable release-notes template, and tightens the
architecture-session flow around consciously deferred work before the release is merged or
tagged.

### Added
- **Accepted risk and technical debt register** (`registries/risks.yml`): a compact,
  machine-readable index for known accepted risks and deferred technical debt, with each row
  pointing to the durable source artifact that carries the full context.
- **Release notes template** (`templates/release-notes-template.md`): a lightweight milestone artifact
  focused on user-visible changes, action required, known issues, documentation, and technical
  references.
- Method and agent guidance requiring accepted risks to stay visible, with a source architecture
  section, ADR, issue/follow-up STEP, incident report, or check-in report created or referenced
  before a risk-register row is added.

### Changed
- `METHOD.md` is now **Method version 0.3 (beta)**.
- Conditional architecture sessions now record **Include**, **Deferred**, or **N/A** with a reason
  and revisit trigger.
- Conditional-session ownership is clearer: Native app is decided by Architecture Overview,
  Privacy/compliance by Data Model or Security, and Identity/auth by Security.
- STEP-1 bootstrap behavior is documented as a special case: `init.sh` reserves STEP-1, kickoff
  creates the STEP-1 PLAN, then flips it to `In progress` and uses `step-0001-architecture`
  wherever branch-per-STEP applies.
- Release/deploy and milestone-doc guidance now points agents to the release-notes template while
  keeping user-facing documentation optional and explicit.
- STEP index path wording now distinguishes workspace-root paths from docs-hub-relative paths.

### Fixed
- `status.sh` now stops resolving STEP-1 when a substep has an unrecognized status or when no
  runnable open substep can be derived.
- Malformed STEP-index state now points users toward `scripts/check.sh` instead of silently
  skipping ahead.

## [1.4.0] - 2026-06-03

A **scaffold-update process** release: it replaces the old "hand-copy upstream improvements"
guidance with a conservative update model for bootstrapped projects, and tightens bootstrap
and resume behavior before cutting the next tag.

### Added
- **Throughstone scaffold update guide** (`UPDATING-THROUGHSTONE.md`): an
  advisory-first process for comparing a project to a newer Throughstone release, classifying
  files by bucket, reporting risk/implications, and applying only reviewed scaffold/process
  changes.
- **Manifest + catalog model** for future updater tooling: project state would live in
  `Code/{{PROJECT}}-docs/.throughstone/manifest.yml`; release implications would live in an
  upstream update catalog; the updater itself stays stateless.
- **Three-way comparison rules** (`base` / `local` / `upstream`) and classifications:
  already-current, upstream-only, local-only, diverged, untracked, protected, and
  manifest-invalid, with baseline-unknown handling for projects that lack a trustworthy
  install-time manifest.
- **Mechanical risk signals** for updater reports, including script changes, git/remote-touching
  commands, CI changes, placeholder handling, status resolver changes, incomplete update groups,
  and dirty affected repos.

### Changed
- `METHOD.md` is now **Method version 0.2 (beta)** and points scaffold updates to the new
  guide instead of suggesting direct hand-copying.
- The docs hub and template README now make clear that Throughstone improvements do not apply
  automatically after bootstrap, project-owned state is protected, and even script updates need
  review.
- STEP plans and substep prompts now remind agents to calibrate implementation work to the
  user's recorded experience level, not only architecture-session interviews.
- README and website quickstarts now lead with the direct clone flow and clarify GitHub template
  setup.

### Fixed
- `status.sh` now ignores HTML-commented example STEP rows so the next-action resolver does not
  treat documentation examples as real roadmap state.
- Bootstrap no longer leaves Throughstone's root README and changelog in generated projects.
- Mono-repo bootstrap now reuses a non-Throughstone root `origin`, while multi-repo workspaces
  remain detached until the user chooses remotes.
- Successful bootstrap remotes are recorded in `repos.yml` so `setup-workspace.sh` can clone
  sibling repos later.
- The method-check workflow can locate `check.sh` in both multi-repo and mono-repo layouts.
- Session 1.1's conditional-session summary includes privacy/compliance alongside native app
  and identity/auth.

## [1.3.0] - 2026-06-01

A **coding-standards** release: it reframes the shipped standards as customizable starting
points, broadens per-language coverage (adds Java and C#, plus concurrency/async and Python
idioms), and introduces three cross-cutting standards — SQL, Shell, and API design — wired into
the method so each surfaces at the right moment.

### New cross-cutting standards
- **SQL** (`coding-standards/sql.md`): naming, formatting (sqlfluff), query practices,
  parameterized-query safety, schema/DDL, and migrations — secondary to the language docs where
  they conflict.
- **Shell / Bash** (`coding-standards/shell.md`): strict mode, quoting/safety, naming/layout,
  idioms, and error handling (Google Shell Style Guide + ShellCheck/shfmt); the shebang is
  framed as an explicit, recorded project decision.
- **API design** (`coding-standards/api.md`): an opinionated, customizable house style for
  REST/HTTP APIs — resource naming, methods/status codes, RFC 3339 UTC timestamps, money as
  integer minor units, RFC 9457 problem-details errors, idempotency, and rate limits — with
  three per-project forks flagged (field casing, pagination, versioning), each with an ADR
  pointer. Complements each API's versioned interface contract artifact from the Interface Contracts session.

### Expanded per-language coverage
- **Java** (`java.md`) and **C#** (`csharp.md`) standards added.
- **Concurrency / async** sections added to Python, Rust, and TypeScript.
- **Python**: a Language idioms section.

### Customizable by default
- Shipped standards reframed as **customizable starting-point drafts** — both the per-language
  headers and the README — so teams treat them as a draft to edit, not law to obey.
- The **all-languages documentation rule** broadened to **fields/properties** (docstrings where
  the language documents them, e.g. Java fields, C# properties), public and private.

### Wiring
- The cross-cutting standards are reconciled by the **Test Strategy session** and recorded in
  the Test Strategy architecture doc (kept only when each applies — a relational DB for SQL,
  shell scripts for Shell, an HTTP/REST boundary for API), listed in `coding-standards/README.md`
  and the `METHOD.md` hub gloss ("per-language plus cross-cutting"), and
  `templates/substep-prompt-template.md` nudges API-touching substeps to read `api.md`.

## [1.2.0] - 2026-06-01

A **discoverability & docs-hygiene** release: it indexes the runbook and registry folders, adds
the **secrets-rotation runbook** the operate-time set was missing, makes the **session set
flexible** for added/conditional sessions, and closes plain-language gaps the method's own L1/L2
standard exposed.

### New operate-time runbook
- **Secrets rotation** (`runbooks/secrets-rotation.md`): scheduled rotation (inventory, cadence,
  no-downtime overlap, verify-then-revoke) and a **revoke-first** response to a suspected leak
  that hands off to the incident runbook. Operationalizes the secrets & data protection posture
  from the Security & Threat Model architecture doc, mirroring how the dependency runbook
  operationalizes the dependency-risk posture.

### Discoverability & docs hygiene
- **README indexes** for `runbooks/` (all five — purpose, when each fires + trigger phrase,
  governing section; STEP-shaped vs. operational) and `registries/` (machine-readable state,
  pointing at `repos.yml`'s own header rather than duplicating the schema); docs-hub rows now link
  both indexes.
- **Conditional-session naming is shown, not just described:** the by-name → file mapping inline
  in METHOD §4, and a copyable lettered-row example in the STEP-index seed.
- **Plain-language glosses** for jargon flagged against the method's own L1/L2 standard:
  API / OpenAPI / GraphQL / protobuf (session 1.3) and the RPO/RTO acronyms (session 1.8).

### Flexible session set
- **Session numbering no longer hardcodes the current set:** the conditional-doc rule and
  `status.sh` review-detection adapt to added sessions; dependency-bearing sessions
  (Scaling & Performance, UI / Design System, Infrastructure & Deployment, Observability,
  Interface Contracts, and Test Strategy) read relevant conditional docs when present.
- **Glossary session** harvests terms from every architecture doc (including conditional docs above
  the core block), not a fixed range.
- **METHOD §4 "Adding a session" recipe** — conditional (zero-touch) vs. standard (renumber the
  Cross-Cutting Review) wire-in checklist.

## [1.1.0] - 2026-05-31

This release **broadens the architecture sessions**, adds the **operate-time runbooks** the
method was missing, and introduces a **mechanical tooling layer** (scripts + CI) that enforces
rules the method previously trusted to discipline.

### Broader architecture coverage
- **Resilience & disaster recovery** is now first-class in the Infrastructure & Deployment
  session (1.8):
  failure modes / single points of failure, an availability target, graceful degradation, and
  backups with RPO/RTO and restore-rehearsal.
- **Accessibility & internationalization** in the UI / Design System session (1.7): a concrete a11y target
  (WCAG 2.1 AA) plus a new i18n/l10n decision in the don't-foreclose spirit.
- **New conditional session — Privacy, compliance & data governance** for projects handling
  personal/regulated data (applicable regimes, data inventory, lawful basis/consent,
  retention/deletion, data-subject rights, residency & sub-processors).

### Stronger process discipline
- **Explicit conditional-session selection:** the kickoff now records a *Conditional sessions
  considered* table (Include / N-A + reason), so a skipped conditional is a deliberate, recorded
  choice — never a silent omission.
- **Milestone doc review:** at each phase/release the agent proactively raises release notes and
  end-user docs.
- **Documentation discipline** strengthened across the method; **testing guidance** sharpened
  (~80% coverage suggestion, per-step/substep test defaults).

### New operate-time runbooks
- **Release / Deploy / Rollback** — a rollback plan before you deploy, reversible migrations,
  staging-first, a post-deploy watch window.
- **Incident Response & Postmortem** — stabilize, then open an Incident STEP (RCA → find similar
  → fix & harden).
- **Dependencies & Supply Chain** — vet before adding (license / provenance / pin) and audit on
  the check-in cadence (vuln scan, lockfile hygiene, SBOM).

### Mechanical tooling (new)
- **`scripts/check.sh` — the "doctor":** flags *and suggests a fix for* duplicate STEP/ADR
  numbers, invalid statuses, missing architecture-doc frontmatter, and ADR registry/disk drift.
  Read-only; runnable in CI.
- **`scripts/status.sh` — next-action resolver:** prints "where you are · next action · check-in
  cadence" straight from disk; a resuming agent now runs it as its first action.
- **GitHub Actions CI starter:** a live method-integrity workflow (runs `check.sh`) plus a
  per-repo test-gate template.

### Other
- Maintainer contact moved to **hershey@throughstone.org**.
- A thin pointer **README at the docs-hub root**.

## [1.0.0] - 2026-05-31

Initial public release of the Throughstone scaffold — a starting structure for building
software **architecture-first** with an AI coding agent.

### Added
- **The method** (`METHOD.md`): the Phase → STEP → substep structure, architecture-first STEP-1
  (design docs + ADRs, no code), the two durable doc genres (architecture docs + ADRs),
  doc versioning, and the disk-derived next-action resolver.
- **Architecture sessions:** 13 core sessions (System Overview, Requirements & Non-Goals through Cross-Cutting Review)
  plus 2 conditional sessions (native app, identity & auth).
- **Runbooks:** the periodic check-in and multi-developer/agent collaboration.
- **Templates:** architecture docs, ADRs, STEP plans, substep prompts, repo READMEs, per-language
  coding standards, and the kickoff bootstrap.
- **Setup tooling:** the `init.sh` wizard and `setup-workspace.sh`; multi-repo and
  mono-repo-for-now layouts; license selection and stamping.
- **Brand assets** and the throughstone.org documentation site.

[Unreleased]: https://github.com/mherschberg/Throughstone/compare/v2.2.0...HEAD
[2.2.0]: https://github.com/mherschberg/Throughstone/compare/v2.1.0...v2.2.0
[2.1.0]: https://github.com/mherschberg/Throughstone/compare/v2.0.0...v2.1.0
[2.0.0]: https://github.com/mherschberg/Throughstone/compare/v1.7.1...v2.0.0
[1.7.1]: https://github.com/mherschberg/Throughstone/compare/v1.7.0...v1.7.1
[1.7.0]: https://github.com/mherschberg/Throughstone/compare/v1.6.0...v1.7.0
[1.6.0]: https://github.com/mherschberg/Throughstone/compare/v1.5.0...v1.6.0
[1.5.0]: https://github.com/mherschberg/Throughstone/compare/v1.4.0...v1.5.0
[1.4.0]: https://github.com/mherschberg/Throughstone/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/mherschberg/Throughstone/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/mherschberg/Throughstone/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/mherschberg/Throughstone/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/mherschberg/Throughstone/releases/tag/v1.0.0
