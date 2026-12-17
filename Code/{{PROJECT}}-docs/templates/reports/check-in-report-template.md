# {{PROJECT}} — STEP-{{NNNN}} Check-In Report

**Date:** {{YYYY-MM-DD}}
**Check-in STEP:** STEP-{{N}}
**Report path:** `reports/{{YYYY-MM-DD}}-step-{{NNNN}}-check-in-report.md`
**Reviewed commit(s):** {{repo@sha list}}
**Runbook:** `runbooks/check-in.md`

## Drift

<!-- N.1 and N.2 fill in Reviewed and Finding only; N.3 fills in Action. -->

### Code vs. still-correct docs

| Reviewed | Finding | Action |
|----------|---------|--------|
| {{docs/repos}} | {{none / summary}} | {{bug STEP filed / fixed here}} |

### Mechanical pass

| Check | Result | Action |
|-------|--------|--------|
| {{check.sh --check-in check}} | {{FAIL / WARN: message}} | {{fixed / decision and why}} |

### Architecture docs vs. code

| Reviewed | Finding | Action |
|----------|---------|--------|
| {{docs/repos}} | {{none / summary}} | {{doc fixed / ADR written / bug STEP filed}} |

### Repo registry

| Reviewed | Finding | Action |
|----------|---------|--------|
| {{registries/repos.yml}} | {{none / summary}} | {{row fixed / re-registered / remote created / local-only kept}} |

### Repo READMEs

| Reviewed | Finding | Action |
|----------|---------|--------|
| {{repos}} | {{none / summary}} | {{updated / re-registered / raised / follow-up}} |

### Interface contracts

| Reviewed | Finding | Action |
|----------|---------|--------|
| {{artifacts}} | {{none / summary}} | {{updated / follow-up}} |

### Docstrings

| Reviewed | Finding | Action |
|----------|---------|--------|
| {{areas}} | {{none / summary}} | {{updated / follow-up}} |

### Disagreements

| Mismatch | N.1 said | N.2 said | User's ruling | Action |
|----------|----------|----------|---------------|--------|
| {{what differs}} | {{code drifted}} | {{doc is stale}} | {{which side is right}} | {{doc fixed / ADR written / bug STEP filed}} |

## Conditional Coverage

| Conditional session | Current disposition | Evidence | Follow-up |
|---------------------|---------------------|----------|-----------|
| {{templates/architecture-sessions/conditional-*.md}} | {{Included / Deferred / N/A / Needs follow-up}} | {{doc/STEP/report}} | {{STEP-N / None}} |

## Security Review Gate

| Level | Current status | Due? | Action |
|-------|----------------|------|--------|
| S0 Security Baseline | {{latest / none}} | {{yes/no}} | {{STEP-N / none}} |
| S1 Security Sweep | {{latest / none}} | {{yes/no}} | {{STEP-N / none}} |
| S2 Security Audit | {{latest / none}} | {{yes/no}} | {{STEP-N / none}} |

## Risks And Debt

| Risk/debt item | Status before | Decision | Action |
|----------------|---------------|----------|--------|
| {{RISK-0000 / description}} | {{open / monitoring / ...}} | {{still valid / close / promote}} | {{registry update / follow-up STEP / none}} |

## Working Docs

### Runbooks

| Reviewed | Finding | Action |
|----------|---------|--------|
| {{runbooks}} | {{none / summary}} | {{updated / follow-up}} |

### Rules for agents

| Reviewed | Finding | Action |
|----------|---------|--------|
| {{rules.md, local-user.md, changed scaffold files, the user's answer on rules kept elsewhere}} | {{none / summary}} | {{kept / changed / moved / removed, on the user's yes}} |

### Coding standards

| Reviewed | Finding | Action |
|----------|---------|--------|
| {{the ones the user named / none}} | {{none / summary}} | {{updated / follow-up}} |

### Notes

| Reviewed | Finding | Action |
|----------|---------|--------|
| {{notes.md}} | {{none / summary}} | {{removed / made a STEP / kept}} |

## Tests

| Repo / suite | Command | Result | Notes |
|--------------|---------|--------|-------|
| {{repo}} | `{{command}}` | {{passed/failed/skipped}} | {{counts, coverage, failures}} |

## Periodic Audits

| Audit or rotation | Runbook | Result | Action |
|-------------------|---------|--------|--------|
| {{dependency audit / secrets rotation / none attached}} | {{runbooks/...}} | {{clean / findings / not run: why}} | {{patched / risks.yml row / follow-up STEP / none}} |

## Carry-Forward

| Item | Type | Owner | Next action |
|------|------|-------|-------------|
| {{STEP-N / issue / risk}} | {{bug / conditional / risk / docs}} | {{owner}} | {{what happens next}} |

## Summary

{{Brief statement of project health, material changes made during the check-in, and the STEP or
date written into overview.md's NEXT-CHECK-IN line for the next one, or "not scheduled yet".}}
