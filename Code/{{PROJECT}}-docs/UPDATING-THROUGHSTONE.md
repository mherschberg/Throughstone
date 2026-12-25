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
| **Tools / scripts** | `scripts/status.sh`, `scripts/check.sh`, `scripts/setup-workspace.sh` | Review required. May be replaced when local still matches the installed baseline, but still report behavioral implications. |
| **Process docs** | `METHOD.md`, `AGENTS.md`, `UPDATING-THROUGHSTONE.md`, `prompts/README.md`, `runbooks/*.md`, `coding-standards/*.md` | Review required. Changes may alter how contributors or agents work. Apply as a coherent group when files reference each other. |
| **Templates for future use** | `templates/*.md`, `templates/architecture-sessions/*.md`, `templates/ci/*.yml`, `templates/ci/gitlab/*.yml` | Future-only by default. Updating them affects newly generated docs/sessions/repos; it does not rewrite existing generated outputs. |
| **Stamped/generated files** | a repo `README.md` Throughstone stamped, the `## Role in <project>` section it adds to a README the repo already had, `LICENSE-THROUGHSTONE`, copied CI workflows, `.env.example`, STEP plans | Project-owned after creation. Never auto-update; provide advisory diffs only if explicitly requested. |
| **Project state** | `overview.md`, `rules.md`, `notes.md`, `architecture/`, `adr/`, `prompts/STEP-index.md`, `prompts/<phase>/`, application code repos | Never auto-update from upstream Throughstone. Changes happen through the normal method: sessions, ADRs, STEPs, and check-ins. |

`prompts/README.md` is the exception inside `prompts/`: it is scaffold/process guidance for
future STEP authoring, not project history. Review it like other process docs. The STEP index,
phase folders, archived PLANs, and archived substep prompts remain protected project state.

### Legacy local user profile fields

Older Throughstone projects stored the first user's communication preferences in
`overview.md` under **Your experience level** and **Planning communication style**. Newer
projects store those personal preferences in root `.throughstone/local-user.md`, because each
contributor has their own local profile.

When reviewing or applying this migration, compare the related files as a coherent group. It is
not just a `METHOD.md` change:

- `BOOTSTRAP-PROMPT.md` defines the two local-profile questions and file shape.
- `AGENTS.md`, `METHOD.md`, and `ONBOARDING.md` define when agents and additional contributors
  create or read the local profile.
- `scripts/check.sh` reports legacy `overview.md` preference sections.
- `templates/overview-template.md`, `templates/planning-session.md`,
  `templates/step-plan-template.md`, `templates/substep-prompt-template.md`, and
  `templates/architecture-sessions/*.md` keep future sessions from reading project-level
  preference fields.
- `prompts/README.md` carries the STEP-planning behavior for both local-profile values.
- `runbooks/collaboration.md` explains the multi-contributor local-profile expectation.

During an update, treat those old `overview.md` sections as legacy project-state drift:

1. Create or update root `.throughstone/local-user.md` for the active user, optionally using
   the old `overview.md` values as a starting point if they actually describe that user.
2. Remove the old personal-preference sections from `overview.md` only after confirming they
   are not project facts.
3. Do **not** migrate them automatically, by a script or by `doctor`: in a team, the old
   values may describe the original maintainer, not the active contributor.

`scripts/check.sh` warns when it sees these legacy sections. The warning is advisory and does
not fail the check.

### 2.3 migration

This release is a cleanup of the method's own text. Agents read the scaffold's files every
session, and text that only one situation needs — asking the two profile questions, working a
STEP in a worktree, upgrading — had gathered in the files every session reads. 2.3 moves such
text into a file loaded for that situation and leaves a pointer where it was, so a session
carries less and each rule has one home. Nothing about how a project is run changes. For an
existing project the upgrade is copying the new files in and pulling the files they came from;
the steps below say which. What changed in detail is in this release's section of
Throughstone's `CHANGELOG.md`. It starts from 2.2.

If you upgrade, nothing in your project needs migrating. Take the steps below together, because
their files point at each other.

1. **What a profile's values mean travels with them.** Copy `CALIBRATION.md` from the scaffold
   into your docs hub, and pull `METHOD.md`, `AGENTS.md`, `BOOTSTRAP-PROMPT.md` and `README.md`
   as one review-required group.

   What then happens on each contributor's machine, and why. Until 2.3 an agent learned what the
   two values in root `.throughstone/local-user.md` meant by reading all of `METHOD.md` §4 every
   session. That text now lives in `CALIBRATION.md`, which a conversation does not read, so the
   meaning sits beside the value, in the one file every conversation does read: under each value
   line, a paragraph saying what that level or style means and where it ends. The first agent to
   read a profile without those paragraphs adds them, and tells the user in one line that it did.
   The agent may do exactly this and no more: copy the paragraph `CALIBRATION.md` gives for the
   value as written, indented two spaces under the value's line; change no value; add nothing
   else; leave the `Commits` line and any `## Rules` section as they are; do it once. A value
   that is not one of the listed answers is not guessed at: the agent asks the two questions, as
   `AGENTS.md` says, and writes the file fresh. A release that later rewords a ladder leaves the
   saved paragraphs as they were; update them from `CALIBRATION.md` when you notice the change.

2. **The second profile setting is called `Elaboration`.** It was `Communication style`, and it
   still means how much reasoning comes with a decision: `Terse`, `Normal` or `Explanatory`. Step
   1 already pulls five of the files that name it; pull `ONBOARDING.md`, `RETCON-PROMPT.md`,
   `prompts/README.md`, `runbooks/collaboration.md`, `templates/planning-session.md`,
   `templates/step-plan-template.md`, `templates/substep-prompt-template.md`,
   `templates/retcon-step-1-plan-stub.md` and every `templates/architecture-sessions/*.md` in
   the same review-required group. On each contributor's machine the profile still says
   `Communication style:`; the agent that adds the paragraphs (step 1) changes that word to
   `Elaboration`, keeps the value, changes nothing else, and says so in the same line.

3. **STEP worktrees are described in the collaboration runbook.** Steps 1 and 2 already pull
   `METHOD.md`, `AGENTS.md`, `ONBOARDING.md`, `runbooks/collaboration.md` and `prompts/README.md`;
   pull `runbooks/README.md`, `runbooks/check-in.md`, `templates/worktrees-readme.md` and
   `scripts/check.sh` (three of its comments name the runbook) in the same review-required group.
   A `worktrees/README.md` you already have points at `METHOD.md` §7, which still leads to the
   runbook; update it if you like.

### 2.2 migration

This section says only what to do. What changed, and why, is in this release's section of
Throughstone's `CHANGELOG.md`. It starts from 2.1.

**Staying on 2.1 is fine.** This release fixes the problems below. If you stay, hand the list to
your agent and ask it to keep an eye out for them:

- **While you adopt a codebase, a decision about another team's code can be recorded as settled
  without that team.** Look for an ADR marked `Accepted` about a part you said someone else owns.
  Unless its owner agreed to it, set it to `Proposed` and name the owner in its Context as the one
  who accepts it.
- **Finished STEPs leave their git worktrees and branches behind.** A STEP's close-out merges its
  branch but never deletes the branch or removes a worktree made for it, so both pile up, build
  output included. In each repo, run `git worktree list` and `git branch --merged <trunk>`, with
  your trunk's name in place of `<trunk>`. For each STEP that is `Done`, run `git worktree remove`
  on its worktree, then `git branch -d` on its branch. Don't force either: git refuses when work
  could be lost. Removing a worktree also deletes its ignored files without asking, so first save
  any you need, such as a `.env`.
- **In a multi-repo project, the helper scripts can misread the project when run from a git
  worktree of the docs hub.** `status.sh` says there is no roadmap and to restore or clone
  `prompts/`, and `check.sh` skips its STEP checks and still says OK. The first line of the output
  names a folder that isn't your workspace. Ignore that advice, and run `./doctor.sh` from the
  workspace root instead.
- **`./doctor.sh links` fails on a worktree an agent tool keeps inside the docs hub.** The failures
  name paths under `.claude/worktrees/`. Nothing is wrong with your docs: ignore those lines, or
  have the tool remove the worktree once its work is merged.
- **`./doctor.sh links` fails on a docs page that has a footnote.** It reads the first word of a
  footnote such as `[^1]: Some text.` as a link, and reports `links to missing file: Some`. Ignore
  that line, or move the footnote's text into the page.
- **In a multi-repo project, a check-in can add a `## Role in <project>` section to the docs hub's
  `README.md` or to `prompts/README.md`.** Both are Throughstone's own files and need no such
  section. Look for that heading in each, and delete the section.
- **The web UI standard names a lint plugin that holds a React project on ESLint 9, which reached
  end of life on 6 August 2026.** Look for `eslint-plugin-jsx-a11y` in a `package.json`: it doesn't
  support ESLint 10, so installing the two together gives you ESLint 9. Move to ESLint 10 with
  `eslint-plugin-jsx-a11y-x`, the ESLint community's fork of that plugin. In your ESLint config,
  change the import, change `jsx-a11y` to `jsx-a11y-x` in rule names and under `settings`, and
  change `flatConfigs` to `configs`. Change both mentions in your `coding-standards/web-ui.md` too.

If you upgrade, nothing in your project needs migrating, but a check-in that's under way has to
finish first (step 2). Take steps 1 to 4 together, because their files point at each other. Step 5
is separate: take it for the coding standards you kept.

In every file you copy or merge in from the scaffold, fill in the placeholders setup filled in
when your project was made: `PROJECT`, `PROJECT_DESCRIPTION` and `TRUNK_BRANCH`, each written in
double braces, become your project's slug, its one-line description and its trunk branch. Your
current copies show the values. `./doctor.sh check` doesn't catch one left in.

1. **Where agent rules and notes live.** To give your agents' standing rules a home that every
   session reads and the check-in prunes, and loose work and notes a home of their own:
   - Copy `rules.md` and `notes.md` from the scaffold into your docs hub.
   - Pull these as one review-required group: `AGENTS.md`, `METHOD.md`, `BOOTSTRAP-PROMPT.md`,
     `ONBOARDING.md`, `README.md`, `RETCON-PROMPT.md`, `runbooks/README.md`,
     `runbooks/check-in.md`, `runbooks/gather-agent-rules.md` and
     `templates/reports/check-in-report-template.md`. `METHOD.md` then gives the method version
     as 1.3.
   - Then have your agent follow `runbooks/gather-agent-rules.md` once. It asks where your agents'
     rules live today, sorts what it finds, and moves only what you confirm. Until you run it,
     rules your agents keep elsewhere still work, but no check-in sees them.

2. **The check-in runs one substep at a time.** It now has eight substeps, each started by its own
   substep command, in place of two run together by *"run the check-in"*:
   - If a Check-in STEP is `In progress`, finish it before you upgrade: its PLAN names the old two
     substeps, which this release's runbook no longer has. Any other STEP in progress doesn't
     block the upgrade: ask the user whether it waits, and leave its PLAN and prompts as they are.
   - Step 1 already pulls `runbooks/check-in.md`, `runbooks/README.md`, `METHOD.md`, `AGENTS.md`
     and the check-in report template. Pull `scripts/status.sh`, `prompts/README.md`,
     `runbooks/register-repo.md`, `templates/step-plan-template.md`, `templates/planning-session.md`
     and `templates/overview-template.md` in the same review-required group.
   - If a Check-in STEP is `Planned` and its PLAN is already written in `Upcoming Prompts/`,
     rewrite its substep table from the list at the top of the new `runbooks/check-in.md`.
   - Pull `runbooks/splitting-repos.md` too: splitting a code repo in two is now run substep by
     substep the same way.

3. **STEP worktrees.** To give STEP worktrees one place and have each STEP's close-out clear them:
   - Pull `scripts/check.sh`, `scripts/status.sh`, `scripts/links.sh` and
     `scripts/setup-workspace.sh`, and copy the new `templates/worktrees-readme.md`.
   - Pull these as one review-required group: `METHOD.md`, `AGENTS.md`,
     `runbooks/collaboration.md`, `runbooks/check-in.md`, `coding-standards/shell.md` if you kept
     it, and `prompts/README.md`. Steps 1 and 2 already pull some of them; take this step's
     changes in the same review.
   - Leave the worktrees you already have where they are. Each goes when its STEP closes, and
     `check.sh --check-in` names any left behind, wherever it sits. One whose STEP is already
     `Done` can go now, as the new `prompts/README.md` recipe step 7 says, or wait for the next
     check-in.
   - To clear STEP branches already merged, run this in each repo's main checkout, on the trunk
     or on this upgrade's branch, putting your trunk's name in place of `<trunk>`.
     `git branch --merged` lists only the branches whose commits the trunk holds. Git still
     refuses one a worktree has checked out, or whose remote branch lacks a commit; leave those
     to the next check-in:
     ```bash
     for b in $(git branch --merged <trunk> --format='%(refname:short)' | grep '^step-'); do git branch -d "$b"; done
     ```

4. **This guide.** Take the new `UPDATING-THROUGHSTONE.md` too. It holds the tags to make before
   and after an upgrade, and what to do if you skip a later release.

5. **Changes to the coding standards you kept.** For the new JSX accessibility plugin in
   `web-ui.md`, UI tests in Swift Testing in `swift.md`, the published GraphQL over HTTP
   specification in `graphql.md`, and JUnit 6 in `java.md`, merge the scaffold's change into each of
   those files you kept rather than copying it over, since your copy may hold your own edits. If
   your project lints JSX with `eslint-plugin-jsx-a11y`, the list above says how to move it to the
   new plugin. A project on JUnit 5 can stay there: say so in your `java.md`.

### 2.1 migration

This section says only what to do. What changed, and why, is in this release's section of
Throughstone's `CHANGELOG.md`. It starts from 2.0.

**Staying on 2.0 is fine.** This release fixes the problems below. If you stay, hand the list to
your agent and ask it to keep an eye out for them:

- **An agent may report a test or check as passed that never ran.** A substep's report says the
  tests pass but shows no output from the run, or cites a commit, branch or file that doesn't
  exist. Ask the agent to run the test again and show you its output, and check what it cites
  before you accept the substep.
- **Each push to a branch with an open pull request runs the method check twice**, and so does
  a code repo's `ci.yml` made from Throughstone's starter. The Actions tab shows two runs for one
  push. The second costs runner minutes and checks nothing more. The paragraph below on the
  method check says what to change.
- **Those workflows ask for more access than they need, and have no time limit.** With no
  `permissions:` block, the job gets the repository's default token, which some repository
  settings let write; the checkout leaves that token on the runner; and a stuck job runs for
  GitHub's six-hour default. Their actions also print a Node 20 deprecation warning. Check each
  workflow for a top-level `permissions:` block and a `timeout-minutes:`; the same paragraph
  says what to add.
- **A code repo's `ci.yml` filled in from the starter's Node or Go example sets up Node 20 or
  Go 1.22, both past end of life.** Look for `node-version: '20'` or `go-version: '1.22'`, and
  move to Node 24, or to the Go version in `go.mod` with `go-version-file: 'go.mod'`.
- **The TypeScript standard asks for Node 20, which reached end of life on 30 April 2026.**
  Watch for an agent choosing Node 20 for a service, an image or a CI job. Use Node 24 or the
  current LTS, and change the Baseline in your `coding-standards/typescript.md`.
- **The C# standard targets .NET 8, which left support on 10 November 2026.** Watch for an agent
  targeting `net8.0`. Use .NET 10, and change the Baseline in your `coding-standards/csharp.md`.
- **The C# standard recommends FluentAssertions, whose version 8 and later need a paid licence
  for commercial use.** Watch for a `FluentAssertions` package reference at version 8 or later
  in a commercial project. Switch to AwesomeAssertions, its fork under Apache 2.0 with the same
  style of assertions, or stay below version 8.
- **Adopting an existing codebase records an older runtime as a gap.** Where the code pins a
  release older than a coding standard's Baseline, the adoption reports it as a miss. Ask the
  agent to ask you instead whether to stay on that release or note an upgrade, and to edit the
  Baseline to name the version the project runs.

If you upgrade, nothing in your project needs migrating. Each step below brings over one part of
this release; skip a step whose part you don't want. In each file you copy or merge, fill in the
placeholders setup filled in when your project was made, as the 2.0 section's step 1 says:
`PROJECT`, `PROJECT_DESCRIPTION` and `TRUNK_BRANCH`, each written in double braces, become your
project's slug, its one-line description and its trunk branch. `./doctor.sh check` doesn't catch
one left in.

1. **The method and STEP guidance.** To get the new checklists, the choice of when a substep's
   work is committed, the check of a new STEP's PLAN before it is built, the gap check in a STEP's
   review, and acceptance criteria in a STEP's PLAN, pull these as one review-required group:
   `BOOTSTRAP-PROMPT.md`, `METHOD.md`, `prompts/README.md`, `templates/substep-prompt-template.md`,
   `templates/step-plan-template.md` and `templates/planning-session.md`. `METHOD.md` then gives
   the method version as 1.2. Leave your `.throughstone/local-user.md` alone: the first substep
   written from the new template asks for the **Commits** value and adds it. A PLAN already written
   keeps its own Definition of done; to have the gap check for that STEP, copy its line from the
   new PLAN template into it. Acceptance criteria stay off until you add
   `<!-- ACCEPTANCE-CRITERIA: on -->` to your `overview.md`, below its `NEXT-CHECK-IN` line; the
   PLANs of STEPs you plan after that can have them.

2. **The GitHub workflows.** To have the method check run once, not twice, for each push to a
   branch with a pull request, and with a read-only token, a timeout and a pinned current checkout,
   copy `.github/workflows/method-check.yml` from the scaffold over yours and put your trunk
   branch's name in its `push:` `branches:` list, in place of the placeholder there. In a
   mono-repo-for-now project, copy the result over the workspace root's
   `.github/workflows/method-check.yml` too. A branch you push with no pull request then gets no
   check until you open one. For a code repo's tests, make the same changes by hand in its
   `.github/workflows/ci.yml`: under `push:`, add a `branches:` list holding that repo's trunk
   branch; add the top-level `permissions:` block; give the job `timeout-minutes`; and give its
   checkout the template's SHA pin and `persist-credentials: false`, as
   `templates/ci/code-repo-ci.yml` now shows. Edit it rather than copying the template over it,
   since your copy holds the repo's own test command. Do copy `templates/ci/code-repo-ci.yml` itself
   over yours in the docs hub, so a code repo you register later starts from the new starter.

3. **The GitLab CI/CD starter.** Copy the scaffold's `templates/ci/README.md` and
   `templates/ci/gitlab/` into yours, and take `runbooks/register-repo.md`,
   `runbooks/splitting-repos.md` and `runbooks/check-in.md`, so they point at the starter for the
   project's CI platform. If your project's CI runs on GitLab, place the method check as that
   README's §1 says, and stamp the test starter into each code repo as its §2 says, with the repo's
   test command filled in; a repo that already has a `.gitlab-ci.yml` keeps it, and you add the
   `test` job to it by hand. If you haven't run the Infrastructure & Deployment session yet, also
   take `templates/architecture-sessions/08-infrastructure-deployment.md`, so it names the CI
   platform; if you haven't run the Test Strategy session, take
   `templates/architecture-sessions/12-test-strategy.md` too.

4. **The new coding standards.** To get the new Ruby on Rails, PHP, Swift, Kotlin, Terraform,
   GitHub Actions, GitLab CI/CD, GraphQL, gRPC and Protocol Buffers, Docker, Kubernetes, MongoDB
   or web UI coding standard, copy `coding-standards/ruby.md`, `coding-standards/php.md`,
   `coding-standards/swift.md`, `coding-standards/kotlin.md`, `coding-standards/terraform.md`,
   `coding-standards/github-actions.md`, `coding-standards/gitlab-ci.md`,
   `coding-standards/graphql.md`, `coding-standards/protobuf.md`, `coding-standards/docker.md`,
   `coding-standards/kubernetes.md`, `coding-standards/mongodb.md` or `coding-standards/web-ui.md`
   from the scaffold into yours if your project uses that stack, and add its row to the table in
   your `coding-standards/README.md`. For `ruby.md`, `php.md`, `swift.md` or `kotlin.md`, also copy
   that README's new bullet on sections marked for a framework. `graphql.md` and `protobuf.md` take
   their shared conventions from `api.md`, so keep `api.md` too, and take the scaffold's change to
   its **Scope** paragraph, which points GraphQL APIs at `graphql.md` and gRPC APIs and protobuf
   schemas at `protobuf.md`. If you haven't run the Test Strategy session yet, also take
   `templates/architecture-sessions/12-test-strategy.md` and `METHOD.md`, so the session offers
   them. If you haven't run the Interface Contracts session yet, take
   `templates/architecture-sessions/11-interface-contracts.md` too, so it asks for every boundary's
   protocol and every event's payload encoding. If you haven't run the UI / Design System session
   yet, take `templates/architecture-sessions/07-ui-design-system.md` too, so it defaults to
   WCAG 2.2 AA and points to `web-ui.md`; if you have, `web-ui.md` follows the accessibility target
   your UI / Design System doc records. Substeps name `web-ui.md` for UI work once you take
   `templates/substep-prompt-template.md` (in step 1).

5. **Changes to the coding standards you kept.** For the new **Documentation** and **Testing**
   sections in `shell.md`, the new **Testing** section in `sql.md`, the new cross-links in
   `docker.md`, `github-actions.md`, `gitlab-ci.md` and `java.md`, the Java 25 baseline in
   `java.md`, the .NET 10 baseline and AwesomeAssertions in `csharp.md`, and the Node 24 baseline
   in `typescript.md`, merge the scaffold's change into each of those files you kept rather than
   copying it over, since your copy may hold your own edits. So that a native-app session run as a
   later STEP adds a standard for any language it brings in, take
   `templates/architecture-sessions/conditional-native-app.md`.

6. **Staying on an older release than a standard's Baseline.** To keep that on record, merge the
   new bullet from the scaffold's `coding-standards/README.md` into yours. If you haven't run the
   Test Strategy session yet, take `templates/architecture-sessions/12-test-strategy.md`, so it
   asks about each standard's version; if you are adopting an existing codebase and haven't landed
   the baseline, take `RETCON-PROMPT.md` too.

7. **The S1 Security Sweep's runtime check.** So that each S1 Security Sweep checks whether the
   project's runtimes and toolchains are still supported, merge the new row in the scaffold's
   `runbooks/security-review-s1-checklist.md` into yours, and take
   `templates/reports/security/s1-security-sweep-report-template.md`. An S1 report already written
   stays as it is.

### 2.0 migration

This section says only what to do. What changed, and why, is in this release's section of
Throughstone's `CHANGELOG.md`.

**Staying on 1.x is fine. Upgrade if any of these apply:**

- **Your project is mono-repo-for-now.** Running `setup-workspace.sh` overwrites the root
  `CLAUDE.md`, `AGENTS.md` and `doctor.sh` your repository commits, and your CI gate may never have
  run.
- **You or a teammate run `setup-workspace.sh` in a multi-repo project.** It can clone a repo into
  the wrong place, or the wrong repo into a folder, and report success.
- **More than one person works on it.** Two ADRs can share a number without anyone being told.
- **Anyone keeps something in a file named `.secrets`**, not a `.secrets/` folder. 1.x's
  `.gitignore` ignores only the folder, so `git add -A` commits the file.
- **A planning session will name a repo that already exists.** It can plan a scaffold over that
  repo's existing work.
- **`prompts/STEP-index.md` might go missing on a machine.** The status helper then says to run
  `./init.sh`, which deletes a mono project's repository history.
- **You deferred architecture work**, such as a core session left `Deferred` or a `Coverage:` line
  other than `full` or `deferred`. It can drop out of every check-in.
- **Your check-ins run on a machine without every repo, or your project has several test suites.** A
  check-in can report a green suite, or a clean dependency audit, when some of it never ran.
- **Your STEP index has an unusual row**: a blank or dashed Status, an HTML comment, a title
  containing "check-in" or "checking" that isn't one, or STEP-1 `Done` with a substep still open.
  The status helper can name the wrong next STEP, or count a check-in that never ran.

This section starts from 1.7.1. On an older release, do the earlier sections first, oldest first,
and skip any step they mark as superseded.

1. **Every project: bring over the files this release changes.** Copy each file below from the
   scaffold over yours, or merge it by hand where you've edited yours. Paths are from the docs hub,
   except `prompts/README.md`.
   - Work as §6 says: from clean working trees, on a branch. This release changes `METHOD.md`,
     `AGENTS.md` and `status.sh`, so §7 makes the upgrade a tracked STEP if the kickoff has run.
   - Multi-repo: merge the upgrade branches of `prompts/` and the code repos before the docs hub's,
     or together with it. Where steps 11 or 17 change those repos, the docs hub's new helpers fail
     their trunks until those changes land.
   - Scripts: `scripts/apply-project-license.sh`, `check.sh`, `doctor.sh`, `links.sh`,
     `setup-workspace.sh` and `status.sh`.
   - CI workflow: `.github/workflows/method-check.yml`.
   - Process docs: `AGENTS.md`, `BOOTSTRAP-PROMPT.md`, `METHOD.md`, `ONBOARDING.md`, `README.md`
     (the docs hub's own), `RETCON-PROMPT.md` (new) and `UPDATING-THROUGHSTONE.md`;
     `coding-standards/csharp.md`, `go.md`, `python.md` and `typescript.md`, where you kept them;
     `inputs/README.md`; `registries/README.md`; `reports/README.md` and
     `reports/test-results/README.md`; `runbooks/README.md`, `check-in.md`, `collaboration.md`,
     `dependency-supply-chain.md`, `incident-postmortem.md`, `register-repo.md` (new),
     `release-deploy.md`, `secrets-rotation.md`, `security-review.md`,
     `security-review-s0-checklist.md`, `security-review-s1-checklist.md`,
     `security-review-s2-checklist.md` and `splitting-repos.md` (new); and `prompts/README.md`, at
     the workspace root.
   - Templates: `templates/architecture-doc-template.md`; all seventeen files in
     `templates/architecture-sessions/`; `templates/ci/README.md` and `code-repo-ci.yml`;
     `templates/env-example.txt`; `templates/licenses/README.md`; `templates/overview-template.md`;
     `templates/phase-readme-template.md`; `templates/planning-session.md`;
     `templates/repo-readme-template.md`; `templates/reports/check-in-report-template.md`;
     `templates/reports/recon-map-report-template.md` (new);
     `templates/reports/security/s0-security-baseline-report-template.md`,
     `s1-security-sweep-report-template.md` and `s2-security-audit-report-template.md`;
     `templates/reports/test-results/test-results-summary-template.md`;
     `templates/retcon-preanswer-sheet.md` (new); `templates/retcon-step-1-plan-stub.md` (new);
     `templates/step-index-seed.md`; `templates/step-plan-template.md`; and
     `templates/substep-prompt-template.md`.
   - The Throughstone notice: `LICENSE-THROUGHSTONE`. Its copies in `prompts/`, in each code repo
     and, in mono-repo-for-now, at the workspace root are the same file. Replacing those too is
     optional.
   - Bring the whole list. These files point at each other, so a partial set sends agents to text
     that isn't there.
   - Fill in the placeholders setup filled in when your project was made: `PROJECT`,
     `PROJECT_DESCRIPTION` and `TRUNK_BRANCH`, each written in double braces, become your project's
     slug, its one-line description and its trunk branch. Your current copies show the values, so
     read them before you copy over them. Leave every other placeholder as it is:
     `templates/licenses/README.md` keeps `YEAR` and `HOLDER` on purpose.
   - Copy a file over yours only where yours still matches its *base* (the release copy it came
     from, or one the user adopted as the base), placeholders filled in. §4 calls that
     *upstream-only*, and a file you've edited *diverged*.
   - Gotcha: the six scripts must stay executable. If one isn't after the copy, `chmod +x` it.
   - Check: each file on the list matches the scaffold's apart from the placeholders and any edits
     of yours you merged (a coding standard you pruned stays absent); every way your copy differed
     from its base before this step is still in it, unless the user agreed to drop it; and
     `./doctor.sh help` mentions `--check-in`.

2. **Every project: add `registries/input-captures.yml`, replace the comments in
   `registries/repos.yml` with the scaffold's, and add a line to the header of
   `registries/risks.yml`; a mono-repo-for-now project with no `registries/repos.yml` copies in the
   scaffold's whole `registries/` folder.**
   - Copy in the scaffold's `registries/input-captures.yml`, which holds no captures yet. Sessions
     add to it from now on; if you have `inputs/inputs-index.md`, step 14 carries its `Superseded`
     rows for inputs still in `inputs/` into it.
   - In `registries/repos.yml`, replace two comment blocks with the scaffold's: the header above
     `repos:`, and the block holding the commented example row, which starts
     `# Service / app / library repos get added here`. Leave every row as it is, wherever that block
     sits among them; steps 3 and 4 edit the rows.
   - In `registries/risks.yml`, add the scaffold's new line under `status:` in the header: an
     accepted risk or deferral that still has a revisit trigger is `open`. Then set to `open` any
     row that is `accepted-permanently` but still has a revisit trigger to watch. The check-in
     reviews only `open` and `monitoring` rows, so such a row never comes back.
   - Mono-repo-for-now with no `registries/repos.yml`: 1.x let a mono project leave `registries/`
     out. Copy in the scaffold's whole `registries/` folder, and keep both seeded rows: the docs hub
     and `prompts/` are folders inside your one repository, and the registry lists them anyway.
     Delete a row only if it names something your project doesn't have. Step 4 adds the third row,
     for the workspace root.
   - Each `.yml` file you copy, and each comment block you replace, holds the `PROJECT` placeholder
     (in double braces): fill it in as step 1 says.
   - Gotcha: the replacement also deletes any text of your own in those two blocks, such as a note
     about one of your repos or a line you reworded. Copy it out first and keep it in the scaffold's
     blocks, so it survives.
   - Gotcha: a comment at the end of a row's line, like the one after the docs hub's `type:`, is
     part of that row. Leave it.
   - Check: run from the docs hub, `git diff registries/repos.yml` changes only comment and blank
     lines (where you copied the folder in, `git status` shows it as new instead), nothing in
     `registries/` still holds the `PROJECT` placeholder, and no `accepted-permanently` row in
     `registries/risks.yml` still has a revisit trigger to watch.

3. **Every project: check each row of `registries/repos.yml`.**
   - Each row starts with its `- name:` line, and every value is on one line: no lists.
   - Nothing follows a `- name:`, `location:` or `remote:` value, because a `#` there is read as
     part of the value. A row copied from 1.x's commented example has `# team mode: …` after its
     `remote:`; move that note onto a line of its own, or delete it.
   - Values are in double quotes or none.
   - Each `location:` is a path relative to the workspace root: it never starts with `/` or `~`, and
     has no `..` segment. Move a repo that breaks this into the workspace and update its row. If it
     can't move, leave it where it is, put a symlink at a workspace-relative path pointing at it,
     and register the symlink's path. If the user says the repo isn't on this machine, only on its
     remote, point its row at a workspace-relative path. Then clone it there from the workspace
     root: `git clone <remote> <location>`, using the row's `remote:` and `location:`.
   - Gotcha: values are taken literally, so `~/lib` and `$HOME/lib` are folder names, not paths into
     a home directory.
   - Check: `./doctor.sh check --check-in` reports no row it couldn't read and no row without a
     `location:`, and each row, read against the rules above, breaks none of them.

4. **Every project: declare the layout in `registries/repos.yml`, and, mono-repo-for-now only, add a
   row for the workspace root.**
   - Add `layout: mono` or `layout: multi` at the left margin, above `repos:`, with a blank line
     between. One line only, and never below the rows.
   - Mono-repo-for-now: add this as the first row under `repos:`, leaving out the `remote:` line if
     the repository has no remote yet:
     ```yaml
       - name: "<your-project>"
         location: "."
         remote: "git@example.com:TEAM/<your-project>.git"
         type: mono
         added_as: created
         description: "The workspace root: the one repository this project lives in until it is split."
     ```
   - Gotcha (mono): with the line but not the row, the check-in fails, so make both edits together.
   - Gotcha (mono): only the workspace root's row may carry a `remote:`. `mono` fails any other row
     that has one and points you to `runbooks/splitting-repos.md` Case 2, which converts the whole
     project to multi-repo and fits only a separate repository. For each such row, ask the user
     whose URL it is rather than guess. If it's the root repository's, move it to the root row. If
     the row's folder is part of the root repository and also published on its own at that URL, move
     the URL into that row's `description:`. If it's a separate repository's, the project isn't
     mono-repo-for-now in practice: ask the user which layout it's in before declaring one.
   - Gotcha: once the line is there, the check-in warns about each repo no recorded remote covers,
     and a 1.x registry often has rows without one. For each, record the URL; or create a private
     remote, push to it, then record it; or decide local-only is fine. Nothing records that
     decision, so the warning comes back at every check-in.
   - Check: `./doctor.sh check --check-in` no longer warns that the registry declares no layout, and
     shows no registry `[FAIL]`.

5. **Multi-repo only: on each machine `setup-workspace.sh` set up, run it again** from the workspace
   root: `Code/<project>-docs/scripts/setup-workspace.sh`.
   - It rewrites the root `AGENTS.md`, `CLAUDE.md` and `doctor.sh` (the older pair lacks the
     paragraph that makes "Read `AGENTS.md` and follow it" an instruction), leaves repos already
     cloned alone, and clones any that are missing.
   - Gotcha: a location holding a `.git` and nothing else is an empty clone, now reported. Fix the
     branch on that remote, delete the empty directory, and run again. A location where someone ran
     `git init` and never committed is reported too: move it aside, because the files in it are
     theirs.
   - Check: the run ends with "Done.", no `skipped:` or `Not cloning:` line, and no count of repos
     that didn't arrive. The root `AGENTS.md` has the paragraph that begins `**Agents:**`.

6. **Multi-repo only: delete the `.gitignore` at the workspace root, on any machine that has one.**
   - It's the template's own, which 1.x's `init.sh` left there. The workspace root is in no
     repository, so git never reads the file, and each repo keeps its own `.gitignore`. But a search
     tool that reads ignore files applies it from the root to every repo below, so files such as a
     `TODO.md` in the docs hub don't show up.
   - Usually only the machine the project was set up on has one: `setup-workspace.sh` doesn't write
     it.
   - Gotcha: anything you added to it never applied to git. Copy any line a repo needs into that
     repo's own `.gitignore` before you delete the file.
   - Check: from the workspace root, `ls -a` lists no `.gitignore`.

7. **Mono-repo-for-now only: copy `method-check.yml` to `.github/workflows/` at the workspace root,
   and commit it.**
   - Copy the docs hub's `.github/workflows/method-check.yml`, which step 1 brought up to date, over
     any copy already at the root. GitHub reads workflows only at a repository root, and in this
     layout the docs hub is a folder, so unless someone copied the file to the root by hand, your CI
     gate has never run.
   - If you already have a root copy, replace it: 1.x's runs a root `scripts/check.sh` of your own,
     where there is one, in place of the doctor. The new copy needs no edit: it runs the docs hub's
     doctor, and from the root it reaches `prompts/` too, so the STEP-index checks run as well.
   - Leave the docs hub's copy where it is. It gives the docs hub CI of its own if the project is
     ever split.
   - Gotcha: replacing the root copy also deletes any edit of yours that only it holds, such as a
     job, a trigger, a permissions block or a pinned action. Carry each into the docs hub's copy
     first, so it survives and the two still match as the Check says.
   - Gotcha: the first run checks work no gate has seen before, so it may fail. It runs the same
     checks as `./doctor.sh check`, so push once that ends with `RESULT: OK` in step 20.
   - Gotcha: the test workflows your code folders were stamped with, from
     `templates/ci/code-repo-ci.yml`, never run in this layout either, and the root gate runs the
     method checks, not your tests. Leave them stamped and configured for a split. To gate tests
     before then, add a root copy with one job per code folder, as `templates/ci/README.md` §2 says.
   - Check: from the workspace root, `git ls-files .github/workflows` lists `method-check.yml`, and
     it matches the docs hub's copy; once you push to GitHub, the commit shows a `method-check` run.

8. **Mono-repo-for-now only: add two lines to the `.gitignore` at the workspace root, and commit
   it.**
   - Add them at the end of the file, in this order, so the second keeps the folder's `.gitkeep`:
     ```gitignore
     /Upcoming Prompts/*
     !/Upcoming Prompts/.gitkeep
     ```
   - In this layout the workspace root is the repository, so without them a `git add -A` commits the
     PLAN and substep prompts of the STEP in flight, which stay on the machine of whoever runs the
     STEP until it's archived into `prompts/`.
   - Gotcha: the lines untrack nothing. From the workspace root, `git ls-files "Upcoming Prompts"`
     lists what's still tracked. To untrack a sheet, `git rm --cached` it and commit: your copy
     stays on disk until you check out a branch that still tracks it (see step 18's second gotcha),
     and a teammate who pulls that commit loses their copy if they haven't edited it, so leave each
     sheet to whoever owns its STEP.
   - Check: `git ls-files "Upcoming Prompts"` lists only `.gitkeep` and any sheet you've left to its
     owner, and a new file in `Upcoming Prompts/` doesn't show in `git status`.

9. **Mono-repo-for-now only: bring the root `CLAUDE.md` and `AGENTS.md` up to date, and commit
   them.**
   - In each, replace everything from the line starting `The canonical agent context` to the end
     with the same text from the scaffold's root file of the same name, and fill in the `PROJECT`
     placeholder (in double braces) as step 1 says.
   - In this layout both files are committed in your one repository, but 1.x's text calls the docs
     hub a repo and says they're per-machine and not versioned. The new text says that only of a
     multi-repo project, where step 5 rewrites them instead.
   - Gotcha: copy nothing from above that line. The scaffold's root files open with a block for
     Throughstone's own authors, between `THROUGHSTONE-TEMPLATE-GUARD` markers, which setup removes
     from every project.
   - Gotcha: the replacement also deletes anything added below that line since setup, such as notes
     for your agent. Move such text above that line first, so it survives and the file still ends as
     the Check says.
   - Check: each file says that in mono-repo-for-now it is committed in the root repo, and ends with
     *"Read AGENTS.md and follow it."*; neither still holds the `PROJECT` placeholder; and
     `git status` lists neither file.

10. **Every project: put a `NEXT-CHECK-IN` line in `overview.md`, in place of any `CHECK-IN-CADENCE`
    line.**
    - `overview.md` is your project's own file, so step 1 doesn't replace it. 1.x worked out when a
      check-in was due from its `<!-- CHECK-IN-CADENCE: N -->` line, or 20 without one, counted from
      the last STEP titled like a check-in. Nothing reads that line now: `./doctor.sh status` reads
      one that says when the next check-in is, as a STEP or a date, and without it reports none
      scheduled and proposes a check-in on every run.
    - Ask the user when the next check-in should be, as a STEP number or a date; don't pick one for
      them. If they have no view, suggest the first `Planned` check-in row in
      `prompts/STEP-index.md`; with none, the last check-in's STEP number plus the cadence the old
      line set (20 if there was none), which is about when 1.x's `METHOD.md` said to propose one;
      and with no check-in run yet, the cadence alone, such as `STEP-20`.
    - In the docs hub's `overview.md`, replace the `CHECK-IN-CADENCE` line and the comment under it
      that starts `<!-- ^ Check-in cadence`, or whichever of the two is there, with the
      `NEXT-CHECK-IN` line and its comment from `templates/overview-template.md`, and write the
      answer into the line: `<!-- NEXT-CHECK-IN: STEP-50 -->` or
      `<!-- NEXT-CHECK-IN: 2026-11-15 -->`. With neither, put them below the `PROJECT-STATUS`
      marker's comment, where a new project has them. Move any note of your own out of the old
      comment first.
    - Gotcha: write the value in exactly one of those two shapes. Anything else, such as `step-50`
      or `15 Nov`, reads as none scheduled.
    - Gotcha: a Check-in STEP, one that runs `runbooks/check-in.md`, now needs its row in
      `prompts/STEP-index.md` titled `Check-in` or `Check-in: <scope>`. Under any other title, when
      `./doctor.sh status` reports it `In progress`, the helper says to wait for a substep command,
      not *"run the check-in"*. Retitle each such row that isn't `Done` or `Abandoned`, keeping its
      words as the scope: `Check-in before launch` becomes `Check-in: before launch`.
    - Check: `overview.md` has neither a `CHECK-IN-CADENCE` line nor a comment starting
      `<!-- ^ Check-in cadence`, and, unless `./doctor.sh status` says the kickoff is not started,
      under `Check-in:` it names a STEP or a date, not "none scheduled". Each Check-in STEP's index
      row that isn't `Done` or `Abandoned` is titled `Check-in` or `Check-in: <scope>`.

11. **If a row of `prompts/STEP-index.md` has a Status that's blank or only dashes: write its real
    status.**
    - `./doctor.sh check` now fails such a row: check 3 lists it with the status it read, as in
      `STEP-7 -> "-"`. 1.x's doctor skipped a STEP or substep row whose Status was blank or only
      dashes, such as `-`, `--` or `:-:`, as it did the table's separator line. `./doctor.sh status`
      still skips it, so until it's fixed the helper answers as if the row weren't in the index, and
      can name a later STEP as next or pass over a substep.
    - For each row listed that way, write its real status: `Planned`, `In progress`, `Done`,
      `Deferred` or `Abandoned`, or for a substep also `N/A`. A blank says nothing about where the
      work stands, so ask the user, or in a team the STEP's owner, rather than guess.
    - Gotcha: leave each table's separator line, the one under its header, as it is. Its first cell
      is dashes too, which is how the doctor tells it apart.
    - Check: under check 3, `./doctor.sh check` lists no row whose status shows as `""` or only
      dashes.

12. **If `prompts/STEP-index.md` lists the substeps of an in-flight STEP other than STEP-1: move
    that list into the STEP's PLAN.**
    - 1.x's recipe in `prompts/README.md` had you list a STEP's substeps in the index. A later
      STEP's substep status now lives in the `Status` column of its PLAN's Substeps table, as
      `templates/step-plan-template.md` shows, and only STEP-1's substeps stay in the index. While
      STEP-1's row is still open, `./doctor.sh status` reads every substep table in the index as
      STEP-1's, so another STEP's open substep can come out as the next architecture session.
    - A substep's number is its row's first cell: `7.1`, `7.2` and so on for STEP-7. For each STEP
      other than STEP-1 whose row isn't `Done`, `Deferred` or `Abandoned` and whose substeps the
      index lists, open its PLAN in `Upcoming Prompts/`. If its Substeps table has no `Status`
      column, add one after `Title`, as the template has it. Copy each substep's status into that
      column, with anything else its index row records that the PLAN doesn't, then delete those
      substeps from the index.
    - Leave the list of a STEP that's `Done`, `Deferred` or `Abandoned` where it is. A `Done` STEP's
      PLAN is archived in `prompts/`, and an archived STEP folder is write-once
      (`prompts/README.md`).
    - Gotcha: in a team, a STEP's PLAN is by default only on its owner's machine, so its owner makes
      the move, on that machine.
    - Check: apart from STEPs whose PLAN is on another machine, `prompts/STEP-index.md` lists
      substeps only for STEP-1 and for STEPs that are `Done`, `Deferred` or `Abandoned`, and each
      PLAN you moved a list into has a `Status` column holding it.

13. **If you deferred architecture work: make sure a `registries/risks.yml` row covers each
    deferral.**
    - The check-in no longer sweeps architecture docs for a `Coverage:` line, and a core session
      deferred wholesale writes no doc for any sweep to find. What brings a deferral back now is a
      risk row: the check-in reviews every open one.
    - Core sessions: look in `prompts/STEP-index.md` for a numbered STEP-1 substep, `1.1` to `1.14`,
      whose Status is `Deferred`: most often 1.6 Security, sometimes 1.7 UI. If no row in
      `registries/risks.yml` covers it, add one with an owner, a severity and a revisit trigger,
      which is whatever was said at the time, such as *"before we accept real user data"*; ask
      rather than guess any of them. Its `refs:` can point at the STEP-1 PLAN that recorded the
      decision. A lettered substep, such as `1.3a`, is a conditional session, which the check-in
      reviews anyway.
    - `Coverage:` lines: from the workspace root, run
      `grep -n "Coverage:" Code/<project>-docs/architecture/*.md`. For each doc that isn't
      `Deprecated` and whose `Coverage:` header field says anything but `full`, check that a risk
      row covers it, with a revisit trigger saying what would end the deferral, and add one if not,
      asking for its owner, severity and trigger rather than guessing them.
    - If such a line is a bare word or phrase, such as `deferred` or `enumerated to depth 2`, expand
      it into one sentence whether or not a row covers it: what is missing, how big it is, and what
      it means for someone building on the doc, as `METHOD.md` §6 shows. Ask whoever deferred the
      area if you don't know. Then record the edit in the doc's Version Log, as for any
      clarification.
    - Gotcha: the grep also finds the field's description in a template comment some docs keep, and
      any prose that happens to say "Coverage:". Only the header field near the top counts.
    - Gotcha: the first row replaces the `[]` after `risks:`. Copy the field names from the
      commented example below it.
    - Check: each numbered STEP-1 substep left `Deferred`, and each doc that isn't `Deprecated`
      whose `Coverage:` header field says anything but `full`, has a `registries/risks.yml` row with
      a revisit trigger, and none of those fields is a bare word or phrase.

14. **If you have `inputs/inputs-index.md`: carry its `Superseded` rows into
    `registries/input-captures.yml`, then archive or delete it.**
    - 1.7.1's ledger gave each part of each input a status, `Live` or `Superseded`, and the check-in
      reconciled it. Nothing reads or keeps it now: `registries/input-captures.yml`, which step 2
      copied in, is an append-only log of what sessions took from each input.
    - Work from the docs hub. For each `Superseded` row of an input still in `inputs/`, not
      `inputs/archive/`, add one entry to the log: `date` today's, `step` `"from inputs-index.md"`,
      `input` the row's Input with `inputs/` in front, `taken` the row's Part (`whole file` for
      `(whole)`), and `went_to` the doc its *Covered by / note* column names, as a path from the
      docs hub. A `Live` row needs nothing: whatever no entry names is still only in the input.
    - An input `Superseded` in every row was ready to archive, and no check-in will offer that now.
      Ask whether it's fully captured, and only on a yes move it to `inputs/archive/` and add the
      closing entry the log's header describes.
    - Then move `inputs/inputs-index.md` itself into `inputs/archive/`, as a record, or delete it.
      Left in `inputs/`, a session may follow its out-of-date instructions.
    - Gotcha: the first entry replaces the `[]` after `captures:`, as the log's header says. Copy
      the entry shape from its commented example.
    - Gotcha: the ledger isn't an input, so moving it gets no entry.
    - Check: `inputs/inputs-index.md` is gone, and the log has an entry for each `Superseded` row of
      each input still in `inputs/`, not `inputs/archive/`.

15. **Every project: delete the `Version` and `Status` columns from the index in
    `architecture/README.md`.**
    - `architecture/README.md` is your project's own file, so step 1 doesn't replace it. Its index
      copied each doc's version and status from the doc's own header, and the check-in and the
      Cross-Cutting Review that step 1 brought no longer keep those copies current.
    - Delete the two columns from the index's header row, the separator row below it, and every row.
      In the same edit, take `Last updated` out of the Conventions list above the index: the
      architecture-doc template no longer has that line.
    - Gotcha: delete only those two columns. A column you added yourself stays.
    - Gotcha: a doc's own `**Last updated:**` line is harmless. Keep it or delete it.
    - Check: the index's header row in `architecture/README.md` names neither `Version` nor
      `Status`, and its Conventions list doesn't mention `Last updated`.

16. **Every project: update the ADR-number scan in `adr/README.md`, and, in a team, check its
    *Who accepts an ADR* line.**
    - `adr/README.md` is your project's own file, so step 1 doesn't replace it. Its 1.x scan names
      the file as `adr/README.md`, a path from inside the docs hub, so run from the workspace root,
      where agents start, it scans nothing and reports no duplicate.
    - Replace two parts with the scaffold's: the bullet under `## Conventions` that starts
      *Reserve the number*, which now sends a team to `runbooks/collaboration.md` §6, where the scan
      runs from the workspace root; and the note under `## Registry`, which pointed at the old scan.
      Neither holds a placeholder.
    - In a team, check the *Who accepts an ADR* line. `AGENTS.md` now gives an agent the team rules
      only when that line names someone other than `_solo author_`, or the user has other agents
      working STEPs in parallel. If more than one person works on the project and the line still
      reads `_solo author_`, record your rule there, as `runbooks/collaboration.md` §9 step 3 says.
    - Gotcha: if you've reworded that bullet, keep your wording and fix only its command, naming the
      file as `Code/<project>-docs/adr/README.md`, as `runbooks/collaboration.md` §6 does.
    - Check: the bullet in `adr/README.md` points at `runbooks/collaboration.md` §6 with no scan
      command of its own or, where you kept your own wording, its scan command names
      `Code/<project>-docs/adr/README.md`; in a team, the *Who accepts an ADR* line names your rule.

17. **If a script or CI job of yours runs a Throughstone helper: check the arguments it passes and
    the output it reads.**
    - Arguments: each helper now stops with exit 2, naming what it didn't take. `check.sh` takes
      only `--check-in`, and `status.sh`, `links.sh`, `setup-workspace.sh` and `./doctor.sh help`
      take nothing, where 1.x ignored anything passed and ran as usual. `apply-project-license.sh`
      takes `--notice-only` and one target, and stops on a second target or any other option, where
      1.x ignored a second argument and took an unknown option for the target. Drop anything else a
      call passes: `./doctor.sh status --check-in`, for one, now fails, since `--check-in` belongs
      to `check`.
    - Exit status, multi-repo only: `setup-workspace.sh` no longer stops at the first clone that
      fails. It writes the root `AGENTS.md`, `CLAUDE.md` and `doctor.sh`, carries on, and ends with
      exit 0, adding a line that counts any repos with both a `location:` and a `remote:` that
      didn't arrive, `<N> repo(s) above did not arrive.` 1.x stopped with git's exit status. To tell
      whether every such repo arrived, look for that line, a `Not cloning:` line and a
      `skipping clone step` line, not at the exit status.
    - Output: check 10 of `./doctor.sh check` is now the repo registry, which runs only with
      `--check-in` and otherwise passes as skipped, where 1.x's check 10 checked the
      `CHECK-IN-CADENCE` line. The pass lines of checks 1 to 3 end in a row count, as in
      `all statuses valid (12 STEP row(s), 14 substep row(s))`, and checks 1, 2, 3 and 9 can warn
      where 1.x passed. `./doctor.sh status` heads its last section `Check-in:`, not
      `Check-in cadence:`.
    - Gotcha: this release rewords many of the helpers' messages. From `check` and `links`, match on
      `[PASS]`, `[WARN]` and `[FAIL]`, the closing `RESULT:` line and the exit status, not on a
      message's words: both still exit 1 on a `[FAIL]`, and a warning never fails a run.
    - Check: each such script or job runs to the end with no `unknown option`, `unknown command` or
      `unexpected extra argument` from a helper, finds what it reads in the helper's output, and
      none takes a `setup-workspace.sh` exit 0 to mean every repo arrived.

18. **Every project: fix the `.secrets` line in each repo's `.gitignore`, and optionally widen the
    `.claude` line.**
    - Replace the line `.secrets/` with `.secrets`, and leave the other lines as they are, apart
      from the changes below. The old line ignores only a folder of that name, so a file named
      `.secrets` is committed by the next `git add -A`; the new one ignores the file and the folder.
    - Optional: replace the line `.claude/settings.local.json` with the three lines a new project
      gets:
      ```gitignore
      **/.claude/*.local.json
      **/.claude/#*#
      **/.claude/*~
      ```
    - The old `.claude` line ignores that one file at the repo's top level. The new ones also ignore
      an editor's lock or autosave copy of it, and any of these in a subfolder: in
      mono-repo-for-now, an agent started inside a code folder writes its own `.claude/` there. A
      shared `.claude/settings.json` still commits.
    - In multi-repo, do this in the docs hub's, `prompts/`'s and each code repo's `.gitignore`; in
      mono-repo-for-now, only in the one at the workspace root, whose lines cover every folder below
      it. Leave a repo the project took in that already existed: its `.gitignore` is its own.
    - Mono-repo-for-now: if the root `.gitignore` lacks the line `/.throughstone/local-user.md`, add
      it. The local profile is per-machine and never committed, but without that line the next
      `git add -A` commits it. If `git ls-files .throughstone/local-user.md` already lists it,
      `git rm --cached` it and commit.
    - Then, from the top of each repo you changed, run
      `git ls-files -- ':(glob)**/.secrets' ':(glob)**/.secrets/**'`, and where you widened the
      `.claude` line, `git ls-files -- ':(glob)**/.claude/*.local.json'` too. Ask the user which of
      the `.secrets` files these list, if any, they keep tracked on purpose, such as a template that
      holds only placeholders, and leave those tracked; don't choose for them. In a team, first have
      the user tell their teammates about each of the other files (see the second gotcha below).
      Then `git rm --cached` each one and commit. Ask the user whether any of the `.secrets` files
      ever held real values. `git rm --cached` leaves a file in the repository's history, so if one
      did and that history has been pushed, or will be, treat those values as leaked: revoke and
      rotate them, as `runbooks/secrets-rotation.md` Part 2 says.
    - Gotcha: a code repo a 1.x planning session made usually has no `.claude` line to replace, and
      may have no `.secrets` line either. Add `.secrets` anyway, and if you're widening the
      `.claude` line, the three `.claude` lines too.
    - Gotcha: the lines untrack nothing. A file already committed, such as a `.secrets` file or a
      code folder's `.claude/settings.local.json` in mono-repo-for-now, stays tracked until you
      `git rm --cached` it and commit. That leaves your copy on disk. But checking out a branch that
      still tracks the file, such as your trunk branch before the upgrade merges or another STEP's
      branch, silently writes the committed copy over yours. Switching back, or merging or pulling
      the untracking commit into that branch, then deletes it. Keep a copy outside the repository,
      and put it back once you're on a branch that no longer tracks the file. A teammate who pulls
      that commit loses theirs if they haven't edited it, so tell them first.
    - Check: from the top of each repo you changed,
      `git ls-files -- ':(glob)**/.secrets' ':(glob)**/.secrets/**'` prints nothing but the files
      the user keeps tracked on purpose, and `git check-ignore -v .secrets` prints the `.secrets`
      line. Where you widened the `.claude` line,
      `git ls-files -- ':(glob)**/.claude/*.local.json'` prints nothing too, and
      `git check-ignore -v sub/.claude/settings.local.json` prints the `**/.claude/*.local.json`
      line. In mono-repo-for-now, `git check-ignore -v .throughstone/local-user.md` prints the
      `/.throughstone/local-user.md` line. The paths given to `check-ignore` needn't exist.

19. **Optional, each contributor: check the communication style in your root
    `.throughstone/local-user.md`.**
    - The file's two settings now do one job each: the experience level sets how much technical
      background an agent assumes, and the communication style how much reasoning comes with a
      decision. In 1.x the level set both, Level 3 meaning terse and Levels 1 and 2 an explanation
      of why, whatever the style said, so the same file now sounds different.
    - Ask the contributor how much reasoning they want with each decision, and set
      `Communication style:` to `Terse`, `Normal` or `Explanatory`; don't choose for them. To keep
      how 1.x sounded, that's `Terse` at Level 3 and at least `Normal` at Level 1 or 2. Other 1.x
      combinations have no exact match.
    - Nothing else needs changing: both values are still valid. The words after the level's number
      may be 1.x's label, such as `no coding experience`; keep them, or write the new label from
      `BOOTSTRAP-PROMPT.md` Stage 0.
    - Gotcha: the file is per-machine and never committed, so each contributor checks their own, on
      each machine they work on. Where there's none, there's nothing to do: the next session asks
      both questions and writes it.
    - Check: where the file exists, its `Communication style:` is `Terse`, `Normal` or
      `Explanatory`, as its owner chose, and its `Experience level:` is still 1, 2 or 3.

20. **Every project: run the checks** from the workspace root: `./doctor.sh check`,
    `./doctor.sh check --check-in`, `./doctor.sh links` and `./doctor.sh status`.
    - A `[FAIL]` from check 5 because two ADR files share a number: do what its hint says,
      renumbering the file added later and giving it its own row in `adr/README.md`.
    - A `[FAIL]` from check 4 naming a doc you lifted from `inputs/`: add the header field or the
      Version Log table it lacks.
    - A `[WARN]` from check 1, 2, 3 or 9 that says it had nothing, or not everything, to read: no
      STEP rows, no ADR registry table, STEP rows under no Status column, or no session-template
      folder. That was already wrong. If check 1 says it found no STEP rows at the left margin and
      the table is there but indented, move its rows to the left margin; otherwise restore the
      missing rows, file, folder or table header from git history.
    - `--check-in` adds check 10, the registry. Its warnings about repos no recorded remote covers
      are the ones step 4 describes; a `[FAIL]` there goes back to step 3 or 4.
    - A `[FAIL]` from `links` on a saved S0, S1 or S2 security report: its link to its checklist
      came from a 1.x template. Write the checklist's path as plain text instead, as the new
      templates do. `links` no longer reads `inputs/`, so a link inside an input no longer fails it.
    - A `[FAIL]` from `links` naming a missing anchor to a heading with a symbol beside a space,
      such as ` & `, ` — ` or a closing emoji: write the anchor as GitHub does, one hyphen for each
      space, so `## Risks & mitigations` is `#risks--mitigations`. The old check wanted one hyphen
      there, and none at either end.
    - A `[FAIL]` from `links` naming a missing anchor to a heading that holds a Markdown link: write
      the anchor from the link's text alone, so `## The rule ([ADR-0006](../adr/ADR-0006-x.md))` is
      `#the-rule-adr-0006`. The old check wanted the link's target in the anchor too.
    - Check: `check`, `check --check-in` and `links` each end with `RESULT: OK`, checks 1, 2, 3 and
      9 show no `[WARN]`, and, unless `status` says the kickoff is not started, the line under
      `Check-in:` from `status` names a STEP or a date, not "none scheduled".

That's the whole upgrade.

### 1.7 migration

**Upgrading from 1.6? Start here.** This release rewrites no project files. Only two defaults
shift, and only once you pull the new tooling/templates: the doc-maturity ladder and the check-in
cadence. Fast path:

1. Pull the process docs + tooling as one review-required group (`METHOD.md`,
   `runbooks/check-in.md`, `templates/planning-session.md`, `scripts/status.sh`, `scripts/check.sh`).
2. Want the old check-in window (DUE 10 / OVERDUE 20)? Add `<!-- CHECK-IN-CADENCE: 15 -->` to
   `overview.md`; otherwise omit it to take the new default of 20 (DUE 15 / OVERDUE 25).
   **Superseded in 2.0** — the cadence setting is gone and `overview.md` records
   when the next check-in is due instead. Going straight to 2.0? Skip this step and
   follow the 2.0 section.
3. Optionally reinterpret old `Status: MVP` / `Status: Stable` architecture docs as
   `Status: Current` (no forced change; `check.sh` keeps passing either way).
4. Create `inputs/` and copy its `README.md` if you want the bring-your-own-docs drop point.
5. Everything else is future-only or purely behavioral — the per-area detail below covers each.

The **1.7 base refactors** generalize the method — flexible Phase-1 naming, decoupled
doc metadata, a deferred-coverage check-in sweep, a recorded release stage, and existence-aware
repo scaffolding — so it also fits later phases, re-runs, custom conventions, and existing
codebases. Overall this is **low-friction: nothing is auto-rewritten**, and the §2 file-bucket
rules apply unchanged.
There are **two opt-outable default shifts** (the doc-maturity ladder and the check-in cadence);
apply each area as a coherent review-required group, as with the legacy migration above.

**Doc metadata & maturity ladder.**

- *Templates for future use* (`templates/architecture-doc-template.md`): new architecture docs get
  the `Draft → Current → Deprecated` comment and the optional `Coverage:` field; existing generated
  docs are not rewritten.
- *Process docs* (`METHOD.md` §6, `runbooks/check-in.md`): adopt the new Version / Status / Coverage
  semantics and the "check-in skips `Status: Deprecated`" rule.
- *Project state* (existing `architecture/*.md`): never auto-updated. A doc still carrying
  `Status: MVP` or `Status: Stable` keeps passing `check.sh` (it validates the field's presence,
  not its value), but those rungs are retired. Recommended one-time, manual reinterpretation:
  `Status: MVP → Current`, `Status: Stable → Current`. Adopt `Deprecated` / `Coverage` where useful.
  No forced change.

**Deferred-coverage check-in sweep.** *(Superseded in 2.0, which retires the sweep
and brings a deferred area back through a `registries/risks.yml` row — read the 2.0 section
instead if you are upgrading past 1.7.)*

- *Process docs* (`runbooks/check-in.md`): the periodic check-in gains a deferred-coverage sweep. It
  reads the `Coverage:` field above, so it only acts on docs marked `Coverage: deferred`; a project
  that never defers coverage sees no change. No `status.sh` change.
- *Project state* (existing `architecture/*.md`): never auto-updated. If a doc carries
  `Coverage: deferred`, the next check-in surfaces it with a disposition (backfill / still defer /
  seed a `Planned` STEP + `risks.yml` risk); a `Status: Deprecated` deferred doc is listed as
  retired, never backfilled.

**Flexible Phase-1 naming.**

- *Templates for future use* (`templates/step-index-seed.md`, `templates/step-plan-template.md`,
  `templates/phase-readme-template.md`, `templates/architecture-sessions/02-phasing-roadmap.md`,
  `BOOTSTRAP-PROMPT.md`): new projects get the `{{PHASE_1_NAME}}` heading placeholder, the kickoff
  milestone-kind question, and the milestone-general wording; existing generated files are not
  rewritten.
- *Process docs* (`METHOD.md` §1, `templates/architecture-sessions/14-cross-cutting-review.md`,
  `runbooks/collaboration.md`, `prompts/README.md`): adopt the create-at-archive convention — the
  Phase-1 folder is created from the `## Phase 1 — <name>` heading when STEP-1 is archived, not
  shipped pre-named — and the reworded "Phase-1 shortcut" foreclosure phrase (also in
  `templates/architecture-sessions/05-scaling-performance.md`).
- *Project state* (an existing project's `prompts/001-mvp/` folder and its `## Phase 1 — MVP`
  heading): never auto-updated. A project already on `001-mvp/` keeps it — the archive folder that
  exists is the one STEP-1 landed in, and nothing renames it. New phases (Phase 2+) already create
  their own folders. No forced change; `status.sh` / `check.sh` are unaffected (they key on index
  rows, not folder names).

**Release stage as a recorded fact.**

- *Templates for future use* (`templates/overview-template.md`, `BOOTSTRAP-PROMPT.md`): new projects
  get the optional **Release stage / launch target** line and a Stage-1 kickoff question (leading
  with a pre-launch default); existing generated `overview.md` files are not rewritten.
- *Process docs* (`METHOD.md` §4, `templates/architecture-sessions/03`, `04`, `05`, `06`, `07`, `08`,
  `09`, `10`, `conditional-identity-auth.md`, `conditional-privacy-compliance.md`,
  `registries/risks.yml`): sessions now calibrate their *breadth* defaults (how big / how public) to
  the recorded release stage + load, and their *rigor* (security, privacy, availability) to blast
  radius / data sensitivity — replacing the old "for an MVP" shorthand. The decisions reached and
  docs produced are unchanged; only the framing moves off an assumed "MVP."
- *Project state* (an existing project's `overview.md`): never auto-updated. Add the optional Release
  stage line if it's useful — nothing requires it, and `check.sh` never reads it. The release stage
  stays independent of the Phase-1 scope name and of doc `Status`; the three axes don't collide.

**Existence-aware repo scaffolding.**

- *Process docs* (`templates/planning-session.md`): the implementation planning session's
  repo-scaffolding work-item now scaffolds a repo only if it isn't already registered in
  `registries/repos.yml` with a filled-in README; an already-registered repo is left in place, not
  re-created. Adopt the reworded work-item. No `status.sh` / `check.sh` change.
- *Project state* (existing `registries/repos.yml` and existing repos): never auto-updated. Nothing is
  rewritten. The change is behavioral — a planning re-run (or a planning pass over a project that
  already has these repos) no longer proposes re-scaffolding a repo that's already registered; a first
  run with no code-repo rows scaffolds everything exactly as before.

**Milestone-relative planning STEP-shape.**

- *Process docs* (`templates/planning-session.md`): the implementation planning session's STEP
  sequence work-item, plus the repo-scaffolding work-item's "first STEP is scaffold" line, is now milestone-relative —
  build or extend what the milestone needs, in dependency order, given what already exists, with the
  scaffold → data → capabilities → integration shape kept as the worked example for a first run. Adopt
  the reworded work-items. No `status.sh` / `check.sh` change.
- *Project state* (an existing project's roadmap in `prompts/STEP-index.md`): never auto-updated.
  Nothing is rewritten. The change is behavioral — a planning re-run or a later-phase plan now reads as
  *extend what's built* rather than *rebuild from scratch*; a first run with nothing built produces the
  same scaffold-first outline as before.

**Target the first uncompleted phase in planning.**

- *Process docs* (`templates/planning-session.md`): the implementation planning session now targets
  **the first uncompleted phase** — the lowest-numbered roadmap phase whose STEPs aren't all complete —
  instead of hardcoding **Phase 1** throughout; it defaults to Phase 1 on the first run. Adopt the
  reworded references (nine "Phase 1" mentions → "the target phase") and the new bullet deriving the
  phase from the roadmap. No `status.sh` / `check.sh` change.
- *Project state* (an existing project's roadmap in `prompts/STEP-index.md`): never auto-updated.
  Nothing is rewritten. The change is behavioral — once Phase 1 is complete, a planning re-run reads the
  next phase's scope and outlines its STEPs instead of being pointed back at Phase 1; a first run still
  targets Phase 1 with the same outline as before.

**Project-selectable check-in cadence.** *(Superseded in 2.0, which replaces the
setting with a recorded `NEXT-CHECK-IN` line — read the 2.0 section instead if you are
upgrading past 1.7.)*

- *Templates for future use* (`templates/overview-template.md`): new projects get the optional,
  documented `<!-- CHECK-IN-CADENCE: 20 -->` marker beside `PROJECT-STATUS`; existing generated
  `overview.md` files are not rewritten.
- *Process docs / tooling* (`scripts/status.sh`, `scripts/check.sh`, `METHOD.md` §5 + §10.7,
  `AGENTS.md`, `templates/planning-session.md`, `runbooks/check-in.md`, `runbooks/README.md`,
  `runbooks/secrets-rotation.md`, `runbooks/dependency-supply-chain.md`, `prompts/README.md`): the
  check-in rhythm is reframed as "about every 20 STEPs (the project's cadence, adjustable)", and the
  updated `status.sh` reads a `CHECK-IN-CADENCE` marker from `overview.md` (default 20), flagging a
  heads-up (DUE) at `N-5` and OVERDUE at `N+5`. **This is a deliberate, opt-outable default shift:**
  once you pull the new `status.sh`, its check-in nagging recenters from today's DUE 10 / OVERDUE 20 to
  **DUE 15 / OVERDUE 25**. `check.sh` gains an optional warning (never a failure) if the marker is
  present but not a positive integer.
- *Project state* (an existing project's `overview.md`): never auto-updated, and no line is required.
  To keep the **exact previous window** (DUE 10 / OVERDUE 20), add `<!-- CHECK-IN-CADENCE: 15 -->`; for
  any other rhythm use that number (e.g. `50` → DUE 45 / OVERDUE 55); omit the line to take the new
  default of 20. The cadence stays a judgment-based guideline — you still place each check-in at a
  sensible breakpoint.

**Workspace model accepts in-place repos.** *(Superseded in 2.0, where a `location:`
is always a path relative to the workspace root — read the 2.0 section instead if you are
upgrading past 1.7.)*

- *Process docs* (`METHOD.md` §7, `registries/repos.yml` header): newly documented convention — a repo
  may be registered by a `location:` **outside the `Code/*` shell** (an absolute or otherwise arbitrary
  path), referenced in place, in addition to the created-as-sibling default. `scripts/setup-workspace.sh`
  already honors `location:` verbatim (clones from `remote:` into it, or references the repo in place
  when there's no remote), so there is **no tooling change** to pull. Keep `location:` and `remote:`
  distinct — a clone URL belongs in `remote:`, never folded into `location:`.
- *Project state* (existing `registries/repos.yml` and existing repos): never auto-updated. Nothing
  changes and no line is required — the `Code/*` sibling layout stays the default and existing rows are
  kept exactly as they are. Point a `location:` outside `Code/*` only if you want a repo referenced
  where it already lives. No `status.sh` / `check.sh` change.

**Bring-your-own inputs (`inputs/` folder).**

- *New scaffold folder* (`Code/{{PROJECT}}-docs/inputs/` + its `README.md`): a durable drop point
  for documents you already have (product specs, prior architecture/protocol docs, UI designs,
  research). To adopt in an existing project, create the folder and copy `inputs/README.md` from
  the newer scaffold; `init.sh` seeds it for new projects.
- *Process docs* (`METHOD.md` §4, `AGENTS.md`, `BOOTSTRAP-PROMPT.md`, `README.md`,
  `templates/overview-template.md`, all `templates/architecture-sessions/*`,
  `templates/planning-session.md`, `templates/substep-prompt-template.md`): sessions now read
  relevant `inputs/` documents alongside `overview.md`; the kickoff tells the user up front they
  can bring documents; a doc provided in chat is saved into `inputs/`. Adopt the reworded
  read-lists and the kickoff note. No `status.sh` / `check.sh` change.
- *Project state* (your `inputs/` contents): entirely yours — nothing is auto-created or
  rewritten. The folder is optional; a session reads what's there and ignores an empty folder.

### 1.7.1 migration

**Upgrading from 1.7.0?** A small follow-up that gives the `inputs/` folder a lifecycle. It rewrites
no project files and is greenfield-inert — the new ledger simply starts empty. Fast path:

1. Pull the process docs as one review-required group (`AGENTS.md`, `METHOD.md` §4,
   `runbooks/check-in.md`, `templates/architecture-sessions/01-system-overview.md` and
   `03-architecture-overview.md`, `templates/substep-prompt-template.md`,
   `templates/planning-session.md`, `templates/reports/check-in-report-template.md`).
2. Add the ledger: copy the scaffold's empty `inputs/inputs-index.md` (and the updated
   `inputs/README.md` guidance with it), then list any inputs you already have as `Live`.
   **Superseded in 2.0** — the ledger is replaced by `registries/input-captures.yml`
   and the check-in's inputs sweep is gone. Going straight to 2.0? Skip this step and
   follow the 2.0 section.
3. Nothing else now. `inputs/archive/` is created only when you first retire an input, and the next
   check-in's inputs sweep is what surfaces a superseded input for a retire/keep decision.

The change establishes that **inputs are point-in-time** and `architecture/` is the living truth:
where a generated `architecture/` / `adr/` doc covers the same ground as an input, the generated doc
wins, and architecture-grade inputs are lifted into `architecture/` (a spec often a whole-file copy
or a light reformat). This is **low-friction: nothing is auto-rewritten**, and the §2 file-bucket
rules apply unchanged.

**Inputs lifecycle.** *(Superseded in 2.0, which replaces the ledger with a capture
log and retires the check-in's inputs sweep — read the 2.0 section instead if you are
upgrading past 1.7.1.)*

- *New project-state file* (`inputs/inputs-index.md`): copy the scaffold's empty ledger in; from
  then on it is yours to maintain, like a registry (`registries/*.yml`). Record each existing input
  as `Live`, and mark parts `Superseded` as an `architecture/` doc captures them. A fresh project
  ships it empty, so a first run reads all of `inputs/` exactly as before.
- *Process docs* (`AGENTS.md` ground rules, `METHOD.md` §4, `runbooks/check-in.md`, the
  system-overview / architecture-overview session templates, `templates/substep-prompt-template.md`,
  `templates/planning-session.md`, `templates/reports/check-in-report-template.md`): adopt the
  point-in-time authority rule, the `inputs/archive/` read-exclusion, and the check-in inputs sweep.
  Apply them as a coherent review-required group. No `status.sh` / `check.sh` change.
- *Project state* (your `inputs/` contents): never auto-updated. Your existing input files are not
  touched or moved; they simply start `Live` in the ledger, and any retirement to `inputs/archive/`
  happens only when you decide it at a check-in.

## 3. Manual Mode

Throughstone ships no updater tool, so an update is done by hand:

1. Pick the target Throughstone release or commit from
   `https://github.com/mherschberg/Throughstone`.
2. Read the target release notes / `CHANGELOG.md` and identify the scaffold/process changes
   you may want.
3. Compare only scaffold/process material: `METHOD.md`, `AGENTS.md`,
   `UPDATING-THROUGHSTONE.md`, `prompts/README.md`, `templates/`, `runbooks/`,
   `coding-standards/`, and `scripts/`.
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
   `post-upgrade-Throughstone-` tag; with no such tag, it is the newest `### X migration` heading
   in this file; if neither settles it, ask the user. If the lists are long, say so and ask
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
5. If `overview.md` has a `## Watch for (staying on …)` section, delete each item that a release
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
