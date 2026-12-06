# PHP / Laravel coding standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so code is consistent from
> day one. Change anything that doesn't fit your team. If a rule here encodes a real
> decision (PHPUnit or Pest, PHPStan or Psalm), record the *why* in an ADR and link it from
> this file.
>
> **PHP first, Laravel where it applies.** The sections marked *(Laravel)* assume a Laravel app;
> drop them for a library or script. WordPress and Drupal have their own coding standards,
> which differ from PER Coding Style throughout: follow the platform's standard in place of the
> formatting rules here.

**Baseline:** a [supported PHP 8 release](https://www.php.net/supported-versions.php), declared
as `"php"` in `composer.json`'s `require`. Follow PHP-FIG's
[PER Coding Style](https://www.php-fig.org/per/coding-style/), which replaces PSR-12 and builds
on [PSR-1](https://www.php-fig.org/psr/psr-1/), and autoload with
[PSR-4](https://www.php-fig.org/psr/psr-4/). Format with **PHP-CS-Fixer** and its `@PER-CS`
rule set (or a pinned revision such as `@PER-CS3x0`, so upgrading the fixer doesn't reformat
the code); a Laravel app uses **Laravel Pint**, which new Laravel apps ship, with its default
`laravel` preset (`pint --test` in CI). Analyze with **PHPStan** (with **Larastan** for Laravel)
or **Psalm**, at a level set in its config file and made stricter over time, with a baseline
file for existing code. Check dependencies with `composer audit`. Pin all of these as
`require-dev` packages and run them in CI so the standard is enforced, not just documented.

## Naming
- `PascalCase` for classes, interfaces, traits, and enums; `camelCase` for methods;
  `UPPER_SNAKE_CASE` for class constants (PSR-1, which PER Coding Style extends to enums).
  Enum cases are `PascalCase` (PER). PSR-1 leaves properties and variables open: use
  `camelCase`, as Laravel and Symfony do.
- **One class, interface, trait, or enum per file** (PSR-1), named after it with matching case,
  in a directory matching its namespace (PSR-4): with `App\` mapped to `src/`,
  `src/Billing/Invoice.php` defines `App\Billing\Invoice`.
- No leading underscore to signal visibility (PER Coding Style); use `private` or `protected`
  (`private` in an enum, which can't be extended). Booleans read as predicates (`isActive`,
  `hasAccess`). Pick one rule for interface names (an `Interface` suffix, as Symfony does, or
  none, as Laravel's contracts do) and keep it.
- *(Laravel)* Models singular (`Order`), tables plural (`orders`), controllers singular with a
  `Controller` suffix (`OrderController`). Follow the conventions rather than configuring around
  them.

## Documentation
- **A PHPDoc block on every class, method, function, and property — public *and* private**
  (the project rule — see [`README.md`](README.md)): a summary line, then `@param`, `@return`,
  and `@throws` where they add what the native types don't — array shapes such as
  `list<User>` or `array<string, int>`, which PHPStan and Psalm read and check.
  PHP_CodeSniffer reports missing ones with `Squiz.Commenting.ClassComment.Missing`,
  `Squiz.Commenting.FunctionComment.Missing`, and `Squiz.Commenting.VariableComment.Missing`;
  enable just those codes, since the full sniffs also demand every tag.
- Comment the *why* of non-obvious logic — especially container bindings, events, and anything
  Laravel does implicitly.

## Project / module layout
- A library or plain app: classes under `src/`, mapped to a vendor namespace in `composer.json`'s
  `autoload.psr-4`; tests under `tests/`, mapped in `autoload-dev`. Executable scripts in `bin/`.
- *(Laravel)* Keep the standard layout (`app/Models`, `app/Http/Controllers`, `routes/`,
  `database/migrations`, `config/`). **Thin controllers**: validate with a form request, call the
  domain, return a response. Put logic that spans models or talks to outside services in plain
  classes resolved from the container (a common convention is `app/Actions/` or
  `app/Services/`).
- Commit `composer.lock`, for libraries as well as apps (a library's lockfile doesn't affect
  projects that depend on it). Development-only packages go in `require-dev`.
- Configuration and secrets come from the environment — never literals in code. Commit
  `.env.example`, never `.env`. *(Laravel)* Call `env()` only inside `config/` files and read
  values elsewhere with `config()`: once the configuration is cached, `.env` isn't loaded, so
  `env()` sees only the server's real environment variables.

## Language idioms
- Start each file with `declare(strict_types=1);`, so calls made from that file throw a
  `TypeError` instead of coercing scalar types. *(Laravel)* Laravel's generated files leave it
  out: publish the stubs (`php artisan stub:publish`) and add it there.
- **Type everything**: parameters, return values, and properties, with `?Type` or union types
  where needed, `void` and `never` for returns, and `mixed` only when you mean it.
- Compare with `===` and `!==`. Use `match` rather than `switch`: it compares strictly, doesn't
  fall through, and throws when nothing matches.
- **Enums** for fixed sets of values instead of class constants. Constructor property promotion
  and `readonly` properties or classes for value objects. Named arguments for boolean flags and
  optional parameters.
- No `eval`, `extract`, `global`, or `@` error suppression. Never leave `var_dump`, `print_r`,
  `dd()`, or `dump()` in committed code.

## Input, output, and data
- **Never interpolate input into SQL.** Use prepared statements (PDO with bound parameters) or
  the framework's query builder; raw SQL follows [`sql.md`](sql.md).
- Escape output for its context: `htmlspecialchars()` for HTML, or a template engine that
  escapes by default (Blade's `{{ }}`, Twig). An HTTP API follows [`api.md`](api.md).
- Passwords with `password_hash()` and `password_verify()` — never a plain hash function.

## Laravel: data and requests  *(Laravel)*
- **Avoid N+1 queries** — eager-load the relationships a view or resource touches (`with()`,
  `load()`). Call `Model::preventLazyLoading(! $this->app->isProduction())` in
  `AppServiceProvider::boot()` to catch them outside production.
- **Validate at the boundary** with form requests and pass `$request->validated()` to the model
  — never `$request->all()`. Declare the fillable attributes on every model
  (`#[Fillable([...])]`, or the `$fillable` property); don't unguard a model.
- Authorize with policies and gates, not ad hoc checks in controllers.
- Validation in the app **and** constraints in the database (`NOT NULL`, unique indexes,
  foreign keys) — the database is the backstop when two requests race. Raw methods
  (`whereRaw`, `selectRaw`, `havingRaw`) take a bindings array
  (`whereRaw('price > ?', [$min])`); never put input inside `DB::raw()`.
- Migrations follow [`sql.md`](sql.md), with a `down()` that reverses `up()`.
- **Queued jobs are idempotent and retry-safe.** Pass models (Laravel serializes only their
  identifiers) or small values. To make a job dispatched inside a transaction wait for the
  commit, set `after_commit` on the queue connection or chain `->afterCommit()`.

## Error handling
- Throw specific exceptions. Define a small hierarchy (`class AppException extends
  \RuntimeException`) so callers can catch by domain; when you rethrow, pass the original as
  `previous`.
- Catch the narrowest type you can handle. Catch `\Throwable` only at a top-level boundary that
  logs and reports — and never to silence an error.
- Report every error in development (`error_reporting = E_ALL`); in production log errors and
  never display them (`display_errors = Off`, `log_errors = On`). *(Laravel)* `APP_DEBUG` is
  `false` in production.
- *(Laravel)* Use `findOrFail` and `abort()` when failure is exceptional. Map exceptions to HTTP
  responses once, in the `withExceptions` callback in `bootstrap/app.php`, or with an
  exception's own `report()` and `render()` methods.
- Don't use exceptions for ordinary control flow; validate input at boundaries and trust
  internal callers.

## Logging
- Log through a PSR-3 `LoggerInterface` (Monolog is the common implementation; Laravel's `Log`
  facade wraps it) — never `echo` or `error_log` for diagnostics.
- Stable messages with key/value context (`$logger->info('Order placed', ['order' => $id])`)
  rather than interpolated strings; pass an exception in the context's `exception` key, as
  PSR-3 says. For machine-readable output use a JSON formatter.
- Levels: `debug` dev detail, `info` lifecycle events, `warning` recoverable surprises, `error`
  failures needing attention. Never log secrets or PII; mark sensitive parameters with
  `#[\SensitiveParameter]` so they are redacted from stack traces.

## Concurrency
- Under PHP-FPM each request starts fresh, but long-running processes — queue workers, Laravel
  Octane, FrankenPHP's worker mode — keep state between requests and jobs. Keep request state
  out of static properties and singletons.
- Move slow work (email, outside APIs, reports) to queued jobs rather than the request.
  *(Laravel)* Restart long-running processes on every deploy (`php artisan reload`, or
  `php artisan queue:restart` for workers alone) — a running worker doesn't load new code.
- *(Laravel)* Guard work that must not run twice at once with an atomic lock
  (`Cache::lock()`) or a unique job (`ShouldBeUnique`), and rows with `lockForUpdate()` inside
  a transaction.

## Testing
- Pick one framework and record it: **PHPUnit** (the standard) or **Pest** (built on PHPUnit;
  the Laravel installer's default). Tests in `tests/`, mirroring `src/` or `app/`; Laravel
  splits them into `tests/Unit` and `tests/Feature`.
- One behavior per test, named for the behavior (`test_rejects_an_expired_token`). PHPUnit 12
  removed docblock annotations: use its attributes (`#[DataProvider]`, `#[Test]` for a method
  without the `test` prefix).
- *(Laravel)* Make most tests feature tests, as Laravel's testing guide advises: through HTTP
  (`$this->postJson(…)`) with `RefreshDatabase` and model factories. Fake outside services at
  the boundary (`Http::fake()`, `Queue::fake()`, `Mail::fake()`), and call
  `Http::preventStrayRequests()` so an HTTP client request with no fake throws.
- Keep the suite fast and deterministic; run it in parallel with ParaTest (Laravel's
  `php artisan test --parallel` uses it). Measure coverage with **PCOV** (fast, line coverage
  only) or **Xdebug** (also branch and path coverage) — ~80% coverage from the whole suite,
  feature tests included, is a reasonable guide to aim for, not a gate.
