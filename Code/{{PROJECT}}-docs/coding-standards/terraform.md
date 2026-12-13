# Terraform coding standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so code is consistent from
> day one. Change anything that doesn't fit your team.
>
> **Cross-cutting.** Terraform describes the infrastructure the project runs on, alongside
> whatever language the application is written in. Record real decisions (Terraform or
> OpenTofu, the state backend, how environments are split) in an ADR and link it from this file.

**Baseline:** Terraform 1.x, or its open-source fork **OpenTofu** — pick one per project; the
`tofu` equivalents of the commands below apply. Follow HashiCorp's
[Terraform style guide](https://developer.hashicorp.com/terraform/language/style). Format with
**`terraform fmt`** (CI runs `terraform fmt -check -recursive`), check with
**`terraform validate`**, lint with **TFLint** and its ruleset for your cloud, and scan for
misconfiguration with **Trivy** (formerly tfsec) or **Checkov**. Pin the tool versions in CI so
the standard is enforced, not just documented.

## Naming
- `snake_case` for resource names, data sources, variables, outputs, and locals — never
  hyphens.
- Don't repeat the resource type in its name: `aws_instance.web`, not
  `aws_instance.web_instance` — the address already includes the type.
- Name for purpose, with units where they matter (`disk_size_gb`, `retention_days`). Booleans
  read positively (`enable_backups`, not `disable_backups`).

## Documentation
- **Every variable and output has a `description`, and every variable a `type`** — the
  project rule (see [`README.md`](README.md)) applied to Terraform's interface. TFLint's
  `terraform_documented_variables` / `terraform_documented_outputs` rules enforce it.
- **Every module has a `README.md`** saying what it creates and how to call it; generate the
  inputs and outputs tables with **terraform-docs** so they can't drift.
- Comment with `#` (not `//` or `/* */`). Explain the *why* of anything surprising — a
  `lifecycle` rule, a `depends_on`, a hardcoded value a provider forces on you.

## Project / module layout
- Standard module files: `main.tf`, `variables.tf`, `outputs.tf`, `terraform.tf` for `required_version` and `required_providers`, and `providers.tf`,
  `locals.tf`, `backend.tf` where needed. Split `main.tf` by area once it grows.
- Reusable modules under `modules/<name>/`. Give each environment its own state: a directory
  per environment (e.g. `environments/<env>/`) that calls the shared modules, or with HCP
  Terraform a workspace per environment. Split further where one mistake shouldn't reach
  everything (network vs. app).
- **Pin versions:** `required_version` for Terraform. Provider versions in
  `required_providers`: a `~>` constraint in root modules, only a minimum (`>=`) in reusable
  modules. A `version` (registry) or `?ref=<tag>` (git) on every module source. Commit
  `.terraform.lock.hcl`.
- Never commit `.terraform/`, state files (`*.tfstate*`), saved plan files, or `.tfvars` files
  that hold secrets.

## State
- **Remote backend with locking and encryption** (an S3 bucket with `use_lockfile`, GCS, Azure
  Storage, or HCP Terraform). Local state is for experiments only.
- State holds resource attributes, secrets included, in plain text — restrict who can read the
  backend.
- Refactor with `moved`, `import`, and `removed` blocks so the change is reviewed like code,
  rather than `terraform state mv` / `rm` by hand. A `removed` block destroys the real resource
  unless it sets `lifecycle { destroy = false }`. Never edit state files directly.

## Language idioms
- **`count` for nearly identical resources, `for_each` when each needs values an index can't
  give it**, and both sparingly. `count` also makes a resource optional
  (`count = var.enable_x ? 1 : 0`).
- Use `for_each` when items may be removed from the middle of the list. Removing one from a
  `count` list renumbers every resource after it, and Terraform destroys and recreates each of
  them; `for_each` keys each instance by name, so the rest are untouched.
- Name repeated or complex expressions with `locals`; prefer a clear expression to a clever one.
- Look things up with data sources rather than hardcoding IDs and ARNs.
- Give optional variables a sensible default. Add `validation` blocks only where a variable
  has unusually strict requirements (a naming pattern, a fixed set of values).
- Let Terraform infer dependencies from references; use `depends_on` only as a last resort,
  for a dependency it can't see, with a comment. Exhaust the alternatives before using
  provisioners.
- Apply common tags in one place (e.g. the AWS provider's `default_tags`).

## Change safety
- **Review the plan before every apply.** CI runs `terraform plan` on each pull request and
  shows it to the reviewer; apply from the trunk through the pipeline, using the reviewed saved
  plan (`plan -out`), not from a laptop.
- Read every *destroy* and *replace* in a plan. Protect stateful resources (databases, buckets)
  with `lifecycle { prevent_destroy = true }` and the provider's own deletion protection.
  `prevent_destroy` stops nothing once the resource block itself is deleted, so the provider's
  protection is the real backstop.
- Detect drift on a schedule (a plan that should show no changes) and fix it in code, not the
  console.

## Secrets & security
- No secrets in `.tf` or committed `.tfvars` files. Read them from a secret manager or the
  pipeline's environment, and mark secret variables and outputs `sensitive = true`.
- Give the pipeline's credentials the least privilege it needs, with short-lived credentials
  (e.g. OIDC from CI) rather than long-lived keys.
- Treat `TF_LOG` output as sensitive — debug logs can include secrets; never commit or share
  them.

## Testing
- Every change passes `fmt -check`, `validate`, TFLint, and the security scan in CI.
- Test reusable modules with **`terraform test`** (`*.tftest.hcl` files): `command = plan` runs
  fast checks without creating anything; `command = apply` creates real resources in a
  sandbox account and destroys them after. Mock providers keep plan-level tests offline.
  **Terratest** (Go) is the alternative for larger end-to-end tests.
- There is no line coverage for Terraform: aim for a test on every reusable module and its
  important variable combinations rather than a percentage.
