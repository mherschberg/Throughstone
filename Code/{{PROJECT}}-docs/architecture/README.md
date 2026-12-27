# Architecture

The living, canonical description of **what {{PROJECT}} is**. These docs are the source of
truth for the current design — kept up to date as the system evolves (unlike ADRs, which
are point-in-time). See `METHOD.md` §3 and §6.

Most of these are produced by the **architecture sessions** during STEP-1
(`templates/architecture-sessions/`). To create or revise one, run its session
(e.g. *"Run STEP-1.5: Scaling & Performance"*).

## Conventions
- Filenames: `NN-kebab-title.md`, numbered in the order the sessions produce them. A gap in the
  numbers is not a missing doc. Each core session holds one number whether or not it writes a
  doc: a session marked `N/A` or `Deferred` writes none (a project with no UI has no UI / Design
  System doc), and the Cross-Cutting Review writes a review doc instead. A conditional session's
  doc takes the next free number above them all.
- Every doc carries: `Version` (major.minor.patch), `Status` (Draft → Current → Deprecated),
  `Audience`, a **Decision Summary**, **Open Questions**, and a **Version Log**. Use
  `templates/architecture-doc-template.md`.

## Index

> Filled in and reconciled by the **Cross-Cutting Review** once the docs exist, and kept
> current at each **check-in** (`runbooks/check-in.md`). Each doc's Version and Status live
> in its own header, not here. During STEP-1, `prompts/STEP-index.md` is the live view of which
> sessions have produced their docs — except while a project is adopting an existing codebase,
> where the index is held at its seed and the in-flight STEP-1 PLAN carries that view instead
> (`RETCON-PROMPT.md`).

| # | Doc |
|---|-----|
| _(filled in by the Cross-Cutting Review)_ | |
