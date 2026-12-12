# {{PROJECT}} — STEP-{{N.M}}: {{SUBSTEP TITLE}}

> **How to run:** Tell your agent *"run substep {{N.M}}"* (or *"read and run this file"*).
> A substep is self-contained — it must be executable cold in a fresh chat. Write it so
> nothing depends on the conversation that produced it.
>
> *(For the architecture STEP-1, use the interview-style session format instead — see
> `templates/architecture-sessions/01-system-overview.md`. This template is for normal
> implementation substeps.)*

## Context
<!-- Where this sits: the STEP it belongs to (link the PLAN), what came before, what this
     substep is responsible for. Enough that a fresh agent understands without history. -->

## Read these first
<!-- Start from the main docs this substep depends on, then follow the indexes to find
     anything else relevant — don't try to read everything. The indexes point the way:
       - root .throughstone/local-user.md — experience level (how much technical
                                      background you can assume) and communication style
                                      (how much reasoning comes with a decision); if
                                      missing, or either value isn't one of the listed
                                      answers, ask the two local-profile questions from
                                      `BOOTSTRAP-PROMPT.md` Stage 0, write it, and
                                      calibrate to both
       - overview.md                — project brief
       - inputs/                    — point-in-time specs & prior docs you provided (e.g. a
                                      protocol spec to build against); read the live ones, not
                                      inputs/archive/, and prefer an architecture/ doc where it
                                      already covers the same ground (registries/input-captures.yml
                                      logs what earlier sessions took from each)
       - architecture/README.md     — the architecture docs (what the system is)
       - adr/README.md              — the decision records (why it's that way)
       - coding-standards/README.md — the per-language standards
       - registries/repos.yml       — the repo inventory; each repo's or code folder's own README
                                      is its "about"
       - registries/risks.yml       — accepted risks/debt with owners and revisit triggers
     List the specific files this substep depends on below — including the README of each
     repo or code folder this substep touches, read before you work in it. For any substep
     that adds or changes an API/interface surface (an endpoint, request/response shape, event,
     webhook, CLI contract, library public API, or import/export format), include
     the Interface Contracts architecture doc (`architecture/*-interface-contracts.md`) and any
     interface contract artifact it names; include
     coding-standards/api.md for HTTP/REST endpoints (and graphql.md with it for GraphQL, or
     protobuf.md with it for gRPC or protobuf) so the
     house style — timestamps, pagination, errors, versioning — stays consistent across endpoints.
     For any substep that builds or changes a UI a browser engine renders, include the UI / Design
     System architecture doc (`architecture/*-ui-design-system.md`) and
     coding-standards/web-ui.md. For security-sensitive
     work — auth/AuthZ, secrets, sensitive data, public attack surface, dependency/security
     controls, or accepted security risk — include the Security & Threat Model architecture doc
     (`architecture/*-security-threat-model.md`) and relevant `registries/risks.yml` rows.
     For any substep that adds a dependency, when that doc asks for vetting, include
     `runbooks/dependency-supply-chain.md`: the substep runs its Part 1 before adding the
     dependency and records the result in the STEP PLAN or the commit.
     For any substep that writes or changes code, include the Test Strategy architecture doc
     (`architecture/*-test-strategy.md`) so the Verification section uses the project's chosen
     test tiers, tools, coverage policy, and CI gates.
     Do not include `runbooks/security-review.md`, S0/S1/S2 checklists, or security report
     templates in normal implementation substeps; those belong only to explicit Security
     Baseline, Security Review, or Security Audit STEPs. -->
- overview.md
- architecture/NN-…
- ADR-XXXX-…
- coding-standards/…  (include coding-standards/api.md for HTTP/REST API-touching substeps, and graphql.md with it for GraphQL, or protobuf.md with it for gRPC or protobuf; web-ui.md for UI work)
- <repo>/README.md  (for each repo or code folder this substep touches)

## Scope
<!-- What this substep owns, and — just as important — what it does NOT touch. -->

## Your task
<!-- The concrete work, broken into clear deliverables with expected outputs. -->

## Verification
<!-- How to prove it's done and correct: tests to write/run, commands, checks. -->
- **If this substep writes or changes code, write the tests that cover it** — not just the
  happy path. (Default; override only for a genuinely code-free substep, e.g. docs/config,
  and say why.)
- Choose the applicable tiers from the STEP test plan and Test Strategy architecture doc:
  unit, integration, API/contract, end-to-end, security/authorization, migration/data,
  performance, or project-specific tests. Prune what does not apply; do not silently skip a
  tier that protects behavior this substep changes.
- Name the test files/suites to create or update, and the exact command(s) or CI job(s) to run.
  If this STEP intentionally batches execution into a final verification substep, name that
  substep and the command/gate it will run instead of requiring this substep to run them now.
<!-- Kinds of cases to consider — cover the ones that apply, prune the rest:
     - Happy path — the expected, valid case.
     - Empty / zero / null / missing input — empty collections & strings, 0, null/None,
       absent optional fields.
     - Boundary values — min/max, first/last, off-by-one, size/length limits, overflow.
     - Invalid / malformed input — wrong type, bad format, out-of-range — rejected cleanly.
     - Error paths — failures surface correctly (right exception / error code / message);
       partial work rolls back.
     - Edge cases in logic — unusual-but-valid combinations, ordering, duplicates, conflicts.
     - State & side effects — data persisted/updated correctly, no unintended mutation,
       cleanup on failure.
     - Concurrency & idempotency (where relevant) — repeated / parallel / out-of-order calls.
     - External-dependency failure (where relevant) — timeouts / unavailable deps handled
       (mock at the boundary).
     - Security / authorization (where relevant) — unauthenticated / unauthorized access denied.
     - Regression — when fixing a bug, add a test that reproduces it so it can't return. -->
- **Run timing:** either run the relevant tests before marking this substep done, or confirm
  that the STEP PLAN assigns them to a later final verification substep. Tests that are deferred
  this way still must pass before the STEP is Done.

## Keeping the docs true  (always)
<!-- The architecture docs are the source of truth for the design. Implementation drifts
     from them unless you actively reconcile. -->
If your work **changes an architecture decision** (the data model, a boundary, a chosen
technology, a scaling/security assumption, anything an `architecture/*` doc states), don't
just change the code:
- **Small/clarifying change:** update the affected `architecture/NN-*.md` and **bump its
  Version Log** (see `METHOD.md` §6).
- **Significant or contested change:** write an **ADR** (`templates/adr-template.md`) and update the
  doc to match. If it overturns a settled assumption, consider **re-running** the relevant
  architecture session (`METHOD.md` §4).
- **New code, even when it overturns nothing:** adding a component, repo, or public surface,
  or coining a domain term, can outdate a doc that's still "correct." Update whatever's now
  stale: the Architecture Overview architecture doc (`architecture/*-architecture-overview.md`)
  for a new component — a new **repo** is registered instead (`runbooks/register-repo.md`),
  which maintains that entry and its inventory row together; the **interface contract artifact**
  named in the Interface Contracts architecture doc
  (`architecture/*-interface-contracts.md`) when you add or
  change an endpoint, event, webhook, CLI contract, library public API, or import/export format;
  the **README** of the repo or code folder when setup/run/test changes, and any
  `ARCHITECTURE.md` beside it when the design it describes changes; the Glossary architecture
  doc (`architecture/*-glossary.md`) for new domain terms.
- **Accepted risk or debt:** if this substep consciously defers a security control,
  dependency fix, incident follow-up, operational weakness, or other tech debt, add or update
  `registries/risks.yml` with severity, owner, and revisit trigger. The register is an index:
  reference the architecture decision/section, ADR, issue/follow-up STEP, incident report under
  `reports/incidents/`, or check-in report under `reports/` that carries the details. If no such
  source exists, create it first, then add the register row.
- **Secrets** stay out of the repo — local values live in the gitignored `.env` /
  `.secrets/` (see `architecture/*-security-threat-model.md` and the Environments
  architecture doc, `architecture/*-environments.md`); commit only `.env.example`.

Leaving the doc stale is a defect, not a follow-up.

## Definition of done
- [ ]
- [ ]
- [ ] Code this substep wrote or changed is covered by the relevant tests named above, and
      those tests either pass now or are assigned to the STEP's final verification substep.
      <!-- default; drop only for a genuinely code-free substep -->
- [ ] What this substep reports is what happened: a test or check that wasn't run, or couldn't
      run, is reported as not run, with the reason, never as passed, and every commit and file it
      cites exists.
- [ ] New/changed classes, functions, and methods carry docstrings (see
      `coding-standards/README.md`).
- [ ] Any architecture decision this substep changed is reflected in the docs (Version Log
      bumped) or recorded in an ADR — any new component or domain term in the relevant doc
      (overview / Glossary architecture doc), and any new repo **registered**
      (`runbooks/register-repo.md`).
- [ ] Any accepted risk or deferred technical debt created or changed by this substep is
      recorded in `registries/risks.yml` or explicitly marked not applicable.

## Next
When this substep is done, update its status in the STEP PLAN. Then follow the **Commits** value
in root `.throughstone/local-user.md`: **After each substep** means commit this substep's work on
the STEP branch in each repo it touched; **At the end of the STEP** means leave it for the STEP's
close. If the value is missing or isn't one of those two, ask the user which they want, add the
line to the file, and act on it. Then tell the user the next action: the next open substep —
*"run substep N.M"*, in a **fresh chat** — or, if this was the last substep, the STEP's review:
*"run the STEP N review"*. (`METHOD.md` §10.)
