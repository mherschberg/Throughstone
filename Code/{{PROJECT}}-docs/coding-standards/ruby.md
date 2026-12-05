# Ruby / Ruby on Rails coding standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so code is consistent from
> day one. Change anything that doesn't fit your team. If a rule here encodes a real
> decision (Minitest or RSpec, a job backend), record the *why* in an ADR and link it from
> this file.
>
> **Ruby first, Rails where it applies.** The sections marked *(Rails)* assume a Rails app; drop
> them for a plain Ruby gem or script.

**Baseline:** a supported Ruby 3.x release pinned in `.ruby-version`, and a supported Rails
release. Follow the community [Ruby Style Guide](https://rubystyle.guide/) and
[Rails Style Guide](https://rails.rubystyle.guide/). Lint and format with **RuboCop** plus the
`rubocop-rails`, `rubocop-performance`, and `rubocop-rspec` or `rubocop-minitest` plugins (new
Rails apps ship `rubocop-rails-omakase`; **Standard** is a zero-config alternative). Scan with
**Brakeman** (Rails security) and **bundler-audit** (vulnerable gems). Pin all of these in the
`Gemfile` and run them in CI so the standard is enforced, not just documented.

## Naming
- `snake_case` for methods, variables, symbols, and file names; `CamelCase` for classes and
  modules; `SCREAMING_SNAKE_CASE` for other constants.
- **File name matches the constant it defines** (`app/models/user_account.rb` defines
  `UserAccount`). Rails' autoloader (Zeitwerk) depends on it; a mismatch is a load error.
- Predicate methods end in `?` (`active?`) and return a boolean. A `!` method is the
  "dangerous" twin of a safe method of the same name (`save` / `save!`) — don't add `!` when there
  is no safe counterpart. No `get_` / `set_` prefixes; use `name` and `name=`.
- *(Rails)* Models singular (`Order`), tables plural (`orders`), controllers plural
  (`OrdersController`). Follow the conventions rather than configuring around them.

## Documentation
- **A YARD comment on every class, module, and method — public *and* private** (the project
  rule — see [`README.md`](README.md)): a summary line, then `@param`, `@return`, and `@raise`
  where they add what the signature doesn't. RuboCop's `Style/Documentation` checks classes and
  modules; enable `Style/DocumentationMethod` for methods. `yard stats --list-undoc` lists gaps.
- Comment the *why* of non-obvious logic — especially callbacks, metaprogramming, and anything
  Rails does implicitly.

## Project / module layout
- *(Rails)* Keep the standard `app/` layout (`models`, `controllers`, `views`, `jobs`,
  `mailers`). **Thin controllers**: parse params, call the domain, render. Put logic that spans
  models or talks to outside services in plain Ruby objects (a common convention is
  `app/services/`); use concerns only for behavior that is genuinely shared.
- A gem: `lib/<gem_name>.rb` plus `lib/<gem_name>/`, a `.gemspec`, tests in `test/` or `spec/`.
- Commit `Gemfile.lock` for apps (a gem's lockfile is optional). Group dev/test-only gems.
- Configuration and secrets come from Rails credentials or the environment — never literals in
  code.

## Language idioms
- Start each file with `# frozen_string_literal: true` (RuboCop enforces it); call `.dup` or
  `+""` when you really need a mutable string.
- Use **`Enumerable`** (`map`, `select`, `each_with_object`, `sum`) rather than building results
  with `each` and an accumulator. Don't use `for … in` unless you know exactly why.
- **Keyword arguments** for optional parameters, booleans, and anything past two positional
  arguments. Return early with guard clauses instead of nesting.
- `Data.define` (read-only) or `Struct` for small value objects instead of hand-written
  `initialize`/`==`. In a gem or library, don't reopen or monkey-patch core classes; use a refinement
  instead.

## Rails: data and requests  *(Rails)*
- **Avoid N+1 queries** — `includes` / `preload` the associations a view or serializer touches.
  Consider `strict_loading` on models or in development to catch them.
- Validations in the model **and** constraints in the database (`NOT NULL`, unique indexes,
  foreign keys) — the database is the backstop when two requests race. Raw SQL follows
  [`sql.md`](sql.md); never interpolate input into a SQL string — use hash conditions or bound
  placeholders.
- **Strong parameters** at every controller boundary (`params.expect`, or `require`/`permit` on
  older Rails). An HTTP API follows [`api.md`](api.md).
- **Callbacks sparingly**: keep them to the record's own state. Side effects (email, outside
  APIs) belong in a job or service, enqueued from `after_commit`, never `after_save` — the
  transaction may still roll back. As the Active Job guide recommends, also have jobs wait for
  the transaction to commit: `self.enqueue_after_transaction_commit = true` in `ApplicationJob`
  on Rails 8.0 and later, `= :always` on Rails 7.2.
- Migrations are reversible (`change`, or `up`/`down`), don't use your model classes (define a
  minimal one inside the migration if you need it), and come with `db/schema.rb` or
  `structure.sql` committed.
- Background jobs (Active Job) are **idempotent and retry-safe**; pass records (Rails sends a
  reference, not the data) or small values, not large objects.

## Error handling
- Raise specific exceptions derived from `StandardError` — never `Exception`. Define a small
  hierarchy (`class AppError < StandardError`) so callers can rescue by domain.
- Rescue the narrowest class you can handle, by name — no bare `rescue`, never
  `rescue Exception`. Raising inside a `rescue` keeps the original as `cause`.
- *(Rails)* Use the bang methods (`save!`, `create!`, `find`) when failure is exceptional, and
  check the return value of `save` when it is an expected outcome (form validation). Map
  exceptions to HTTP responses once, with `rescue_from`.
- Don't use exceptions for ordinary control flow; validate input at boundaries and trust
  internal callers.

## Logging
- `Rails.logger` (or a `Logger` passed in, for a gem) — never `puts` / `p` for diagnostics.
- Log events with stable messages and key/value context; for machine-readable output use a
  structured formatter (e.g. `lograge` or `semantic_logger`). Pass a block for expensive
  messages (`logger.debug { … }`).
- Levels: `debug` dev detail, `info` lifecycle events, `warn` recoverable surprises, `error`
  failures needing attention. Never log secrets or PII — extend `config.filter_parameters` for
  any sensitive field Rails doesn't already filter.

## Concurrency
- *(Rails)* Puma serves requests on multiple threads, so code must be thread-safe: no mutable
  class-level state or class variables (`@@x`); per-request state goes in
  `ActiveSupport::CurrentAttributes`. Size the database pool as the Rails configuring guide
  says: Puma's threads, plus any async-query threads, plus one.
- Move slow work (email, outside APIs, reports) to background jobs rather than threads in the
  request. A thread you do start inside Rails runs its work in
  `Rails.application.executor.wrap { … }`.

## Testing
- Pick one framework and record it: **Minitest** (Rails' default) or **RSpec**. Tests in
  `test/` or `spec/`, mirroring `app/` and `lib/`.
- One behavior per test, named for the behavior (`rejects an expired token`). Build data with
  fixtures (Rails' default) or `factory_bot` — one approach per project.
- *(Rails)* Prefer model, request/integration, and job tests; keep system tests (Capybara) to the
  critical user flows, since they are slow. Stub outside HTTP at the boundary (`WebMock`, `VCR`).
- Keep the suite fast and deterministic; use `parallelize` / parallel runners. Measure coverage
  with **SimpleCov** — ~80% unit-test coverage is a reasonable guide to aim for, not a gate.
