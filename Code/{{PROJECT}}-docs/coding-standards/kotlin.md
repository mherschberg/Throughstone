# Kotlin coding standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so code is consistent from
> day one. Change anything that doesn't fit your team. If a rule here encodes a real
> decision (JUnit or Kotest, a logging library, the line length), record the *why* in an ADR and
> link it from this file.
>
> **Kotlin first, Android where it applies.** Most rules hold wherever Kotlin runs: servers
> (Ktor, Spring), Android, libraries, and Kotlin Multiplatform. The sections and bullets marked
> *(Android)* assume an Android app; drop them for a server, a library, or a command-line tool.

**Baseline:** a current Kotlin 2 release, whose K2 compiler is the default since Kotlin 2.0, built
with Gradle's Kotlin DSL. Follow Kotlin's
[coding conventions](https://kotlinlang.org/docs/coding-conventions.html), on Android as well:
put `kotlin.code.style=official` in the root `gradle.properties` and commit it, so IntelliJ IDEA
and Android Studio apply them. Format and lint with **ktlint** and its default `ktlint_official`
code style, set in `.editorconfig` (`ktlint_code_style = ktlint_official` under `[*.{kt,kts}]`).
That style bans wildcard imports and limits lines to 140 columns; set `max_line_length` to change
the limit. ktlint deliberately differs from the IDE's formatter in places, so add the
`.editorconfig` settings from its IntelliJ IDEA page
(`ij_kotlin_code_style_defaults = KOTLIN_OFFICIAL`, and the import settings that stop the IDE
writing wildcard imports). ktlint has
no Gradle plugin of its own: run it through Spotless, ktlint-gradle, or kotlinter, or as the
`ktlint` CLI (`ktlint --format` fixes what it can). Analyze with **detekt**, starting from its
defaults (`buildUponDefaultConfig = true`) with a baseline file for existing code, and run its
type-resolving tasks (`detektMain`, `detektTest`): the plain `detekt` task skips the rules that
need type resolution, which include the null-safety and coroutine rules below. Run ktlint
directly rather than through detekt's formatting rule set, which in detekt's stable 1.x line
wraps a ktlint from before 1.0. *(Android)* Also run Android Lint (`./gradlew lint`), which a
normal build doesn't run. Run all of these in CI so the standard is enforced, not just
documented.

## Naming
- `UpperCamelCase` for classes, interfaces, objects, and type aliases; `lowerCamelCase` for
  functions, properties, parameters, and locals, without underscores. Package names are all
  lowercase without underscores (`org.example.billing`).
- `UPPER_SNAKE_CASE` for `const val`s and for top-level or `object` `val`s without a custom
  getter that hold deeply immutable data (`const val MAX_RETRIES = 3`). A top-level or `object`
  property holding something with behavior or mutable state is `lowerCamelCase`. Enum constants
  may be either, depending on how they're used.
- A private backing property takes an underscore prefix (`private val _items`, exposed as
  `val items`). No other prefixes or suffixes.
- Acronyms: two letters are both capitals (`IOStream`); longer ones capitalize only the first
  letter (`XmlFormatter`, `HttpClient`). Avoid meaningless words like `Manager` and `Wrapper` in
  names, and `Util` in file names.
- A file holding one class or interface is named after it (`Invoice.kt`). Closely related
  declarations may share a file, kept to a few hundred lines; name such a file for what it holds
  (`InvoiceFormatting.kt`). Directories follow the package, omitting the common root package
  (`org.example.billing.tax` lives in `billing/tax/`); in a module that also holds Java, use the
  full package path, as Java does.
- Order a class's contents: properties and initializer blocks, secondary constructors, methods,
  then the companion object. Keep related methods together rather than sorting them
  alphabetically or by visibility.

## Documentation
- **A KDoc comment on every class, interface, object, function, and property — public *and*
  private** (the project rule — see [`README.md`](README.md)). This goes further than both
  style guides: Kotlin's asks for KDoc on a library's public members, Android's on public and
  protected ones. Start with a summary paragraph. As Kotlin's conventions advise, describe
  parameters and the return value in the text, linking names in brackets
  (`/** Returns the total of [invoice] in [currency]. */`), and keep `@param` and `@return` for
  descriptions too long for that. Use `@property` for a primary-constructor property,
  `@throws` for an exception callers should expect, and `@sample` to embed an example.
- KDoc has no `@deprecated` tag: mark old API with the `@Deprecated` annotation and say what to
  use instead. **Dokka** renders KDoc into HTML (`id("org.jetbrains.dokka")`, then
  `./gradlew :dokkaGenerate`).
- Turn on detekt's `UndocumentedPublicClass`, `UndocumentedPublicFunction`, and
  `UndocumentedPublicProperty` rules, which are off by default. They check public declarations,
  and protected ones if you set their `searchProtected…` options; no detekt rule covers private
  ones, so review covers the rest. Leave off the rules that flag KDoc *on* private declarations
  (`CommentOverPrivateFunction`, `CommentOverPrivateProperty`). For a tool check at every
  visibility, Dokka's `reportUndocumented` with `documentedVisibilities` set to all of them and
  `failOnWarning` fails the build, at the cost of private declarations appearing in that output.
- Comment the *why* of non-obvious logic — especially every `@OptIn`, every `@Suppress`, and
  anything a framework does implicitly.

## Project / module layout
- Gradle with the Kotlin DSL (`build.gradle.kts`, `settings.gradle.kts`), the default for new
  Gradle builds and for Android Studio. Keep dependency and plugin versions in a version catalog,
  `gradle/libs.versions.toml`, referenced as `libs.<alias>` and `alias(libs.plugins.<alias>)`.
- Sources in `src/main/kotlin` and tests in `src/test/kotlin`. Split a growing codebase into
  Gradle modules by feature, and use `internal` (visible only inside its module) to keep each
  module's details out of the others. A library turns on explicit API mode
  (`kotlin { explicitApi() }`), which requires an explicit visibility modifier on public
  declarations and an explicit type on public functions and properties.
- Kotlin Multiplatform: shared code in `commonMain` (tests in `commonTest`), platform code in
  source sets such as `jvmMain`, `androidMain`, and `iosMain`. Reach platform code through
  interfaces where they'll do, as Kotlin's docs advise, and through `expect`/`actual` functions
  and properties where they won't (`expect`/`actual` classes are still in Beta). A file of
  top-level declarations in a platform source set takes the platform as a suffix
  (`Platform.jvm.kt`).
- Configuration and secrets come from the environment — never literals in code. *(Android)* An
  APK can be taken apart, so never ship a server secret in it.

## Language idioms
- **`val` over `var`.** Type a collection that isn't changed as a read-only interface (`List`,
  `Set`, `Map`) and build it with `listOf`, `setOf`, or `mapOf`. Expose mutable state as a
  read-only view.
- **No `!!` outside tests.** It throws a `NullPointerException` on `null`. Handle `null` with
  `?.`, `?:` (which can `return` or `throw`), `?.let`, or `as?`; where a `null` can only mean a
  bug, say so with `requireNotNull(x) { "why" }` or `checkNotNull(x) { "why" }`. detekt's
  `UnsafeCallOnNullableType` (on by default, test sources excluded) enforces it.
- `data class` for value carriers, with `val` properties; `copy()` is shallow, so referenced
  objects are shared. A value class wraps a single value to make it type-safe
  (`@JvmInline value class OrderId(val value: String)`); it's boxed when used as a nullable,
  generic, or interface type.
- **`sealed` classes and interfaces** for closed hierarchies, such as states that carry data.
  A `when` over a sealed, enum, or `Boolean` subject has no `else`, so adding a subclass or enum
  constant is a compile error in every `when` that misses it (statements as well as expressions,
  since Kotlin 1.7). In Multiplatform common code, a `when` over an expected sealed class still
  needs an `else`. Use an enum's `entries`, not `values()`.
- Prefer the expression forms of `if`, `when`, and `try`; use `when` for three or more branches.
  Give functions default parameter values rather than overloads. Pass `Boolean` arguments, and
  several arguments of the same primitive type, by name (`resize(keepRatio = true)`) unless the
  meaning is clear from context.
- **Scope functions sparingly**: choose `let`, `run`, `with`, `apply`, or `also` by intent
  (`apply` to configure an object, `also` for a side effect, `?.let` to act on a non-null value),
  avoid nesting them, and take care when chaining them — they make it easy to lose track of what
  `this` and `it` refer to.
- Use extension functions freely, with the narrowest visibility that works. Prefer string
  templates to concatenation, and multiline strings to embedded `\n`, with `trimIndent()`, or
  `trimMargin()` where the text needs its own indentation.
- Never leave debugging `println` calls in committed code.

## Kotlin and Java together
- In a codebase that mixes the two, each file follows its own language's standard: Kotlin files
  this one, Java files [`java.md`](java.md). With the Kotlin Gradle plugin, keep Java sources in
  `src/main/java`; a `.java` file under `src/main/kotlin` isn't compiled.
- Values from Java arrive as **platform types**, whose nullability Kotlin can't check. Give them
  an explicit Kotlin type where they enter your code; a public function that returns one, or a
  property initialized with one, must declare its type. Annotate the Java side's nullability,
  with JSpecify for new code: by default, Kotlin reports mismatches with JSpecify annotations as
  errors.
- Add `@JvmStatic`, `@JvmOverloads`, `@JvmField`, and `@JvmName` where Java callers need them.
  Kotlin has no checked exceptions, so a function Java code calls declares the checked
  exceptions it throws with `@Throws(IOException::class)`; without it, `javac` rejects a
  `catch (IOException e)` around the call.

## Android: architecture and UI  *(Android)*
- Follow Android's architecture guidance: a UI layer and a data layer, with state flowing down
  and events flowing up. A screen-level `ViewModel` exposes its UI state as a `uiState`
  `StateFlow` (separate ones only for unrelated data). Build it with
  `stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), initialState)` when the data
  arrives as a stream; in simpler cases, hold a `private val _uiState = MutableStateFlow(…)`,
  expose `val uiState: StateFlow<…> = _uiState.asStateFlow()`, and change it with
  `_uiState.update { it.copy(…) }`.
- A `ViewModel` doesn't hold a `Context`, `Resources`, or other lifecycle-related types, nor
  usually a `View`. Don't extend `AndroidViewModel`, and don't pass a `ViewModel` to other
  classes or composables: a screen-level composable gets it and passes state and lambdas down.
- Collect flows with the lifecycle: `collectAsStateWithLifecycle()` in Compose,
  `repeatOnLifecycle(Lifecycle.State.STARTED)` with views — not the deprecated `launchWhenX`
  APIs.
- Launch business-logic work from the `ViewModel` in `viewModelScope`, not from the UI, and not
  in the `ViewModel`'s `init` block or constructor (start it lazily, through `stateIn`). Work
  that must outlive the screen runs in a scope injected from a longer-lived class; requests that
  may take 5 seconds or more go to WorkManager rather than `viewModelScope`.
- A `@Composable` function that returns `Unit` is named as a noun in `UpperCamelCase`
  (`OrderSummary`), which Kotlin's conventions allow; tell ktlint with
  `ktlint_function_naming_ignore_when_annotated_with = Composable` in `.editorconfig`. One that
  returns a value is `lowerCamelCase`, and starts with `remember` if it remembers what it
  returns. A composable that emits one UI element takes `modifier: Modifier = Modifier` as its
  first optional parameter. Hoist state to the lowest common ancestor of the composables that
  read and write it.

## Error handling
- Kotlin has no checked exceptions. Throw exceptions for failures, extending `Exception` (a
  sealed or abstract base class per domain lets callers catch by domain); when you wrap one
  exception in another, pass the original as the `cause`. Don't declare an exception as an
  `object`.
- Check preconditions with `require` (bad arguments, throws `IllegalArgumentException`), `check`
  (bad state, throws `IllegalStateException`), and `error("why")` for a case that can't happen.
- For a failure the caller must handle, return a nullable type or a sealed result type of your
  own. Don't use `Result` as a domain error type — its design notes say it isn't meant for that.
  `runCatching` catches every `Throwable`, coroutine cancellation and `Error`s included, so keep
  suspending calls out of it (detekt's `SuspendFunSwallowedCancellation` rule, off by default,
  catches this).
- Catch the most specific type you can handle (`IOException`, not `Exception`). Where a
  coroutine must catch `Exception` or `Throwable`, catch and rethrow `CancellationException`
  first. Never catch to silence an error.
- Don't use exceptions for ordinary control flow. Don't log *and* rethrow the same exception —
  log once, where it's handled.

## Logging
- On a server, log through **SLF4J** with a Logback or Log4j 2 backend, as in
  [`java.md`](java.md): parameterized messages (`log.info("Placed order {}", orderId)`), with an
  exception as the last argument so its stack trace is kept. **kotlin-logging**
  (`io.github.oshai`) wraps SLF4J with lazy messages
  (`logger.info { "Placed order $orderId" }`, `logger.error(e) { "…" }`); if you use it, use it
  everywhere.
- *(Android)* Log with `android.util.Log` and a `TAG` constant per class, or with **Timber**,
  planting a `DebugTree` in debug builds only. Strip `Log`'s verbose, debug, and info calls from
  release builds with an R8 `-assumenosideeffects` rule rather than by hand; that rule doesn't
  reach Timber calls, so a release build plants no tree that logs those levels.
- Levels: `debug` dev detail, `info` lifecycle events, `warn` recoverable surprises, `error`
  failures needing attention. Never log secrets, credentials, or PII.

## Concurrency
- **Structured concurrency**: start coroutines in a scope that owns their lifetime — a
  framework scope (`viewModelScope`, a request's scope), or `coroutineScope { }` inside a
  suspend function, which waits for its children and cancels them if one fails. Use
  `supervisorScope` where children may fail independently, and have each child handle its own
  errors.
- **Avoid `GlobalScope`**, a delicate API that needs `@OptIn(DelicateCoroutinesApi::class)`
  (detekt's `GlobalCoroutineUsage`, off by default, flags it), and don't swap it for a bare
  `CoroutineScope().launch`. Use `runBlocking` only where non-suspending code has no other way to
  call suspending code; `main` can be a `suspend fun`.
- **Inject dispatchers** rather than naming `Dispatchers.IO` or `Dispatchers.Default` at the
  call site, so tests can replace them (detekt's `InjectDispatcher` checks this). Make suspend
  functions main-safe: the class that does blocking work moves it off the main thread with
  `withContext(ioDispatcher)`. Don't use `Dispatchers.Unconfined` in general code.
- **Cancellation is cooperative.** Long loops call `ensureActive()` or `yield()`; blocking JVM
  calls that respond to interruption (`Thread.sleep`, `BlockingQueue.take`) go in
  `runInterruptible`; cleanup goes in `finally`, with suspending cleanup in
  `withContext(NonCancellable)`. Never swallow a `CancellationException`.
- A `CoroutineExceptionHandler` works only on a root `launch` or a direct child of a supervisor.
  An `async` coroutine's exception is thrown from `await()`, and inside an ordinary scope it also
  fails the parent at once.
- Share immutable data. For mutable state, use a `Mutex` (`mutex.withLock { }` suspends rather
  than blocking a thread), an atomic for a single value, or `MutableStateFlow.update`.
- **Flow:** one-shot calls are suspend functions; streams of changes are `Flow`s, returned by
  functions that aren't themselves `suspend` (detekt's `SuspendFunWithFlowReturnType` checks
  this). Never call `withContext` inside a `flow { }` builder; change the upstream context with
  `flowOn`. `catch` handles upstream errors only, so move collector work into `onEach` before
  it. Hold state in a `StateFlow` and expose it read-only; turn a cold flow into one with
  `stateIn`.

## Testing
- **JUnit Jupiter** (JUnit 5 or 6) with **kotlin.test** assertions (`assertEquals`,
  `assertFailsWith`): add `testImplementation(kotlin("test"))`, call `useJUnitPlatform()` in the
  test task (without it, Gradle runs kotlin.test on JUnit 4), and declare the JUnit Platform
  launcher as Gradle's testing guide shows. **MockK** for mocks (`coEvery` and `coVerify` for
  suspend functions), at the boundaries: prefer simple fakes for your own interfaces.
  **Kotest** is the alternative; record the choice in an ADR.
- Test coroutines with **kotlinx-coroutines-test**: one `runTest` per test, which skips
  `delay`s. Inject test dispatchers that share the test's scheduler, and replace
  `Dispatchers.Main` with `Dispatchers.setMain` (reset it with `resetMain`) for code that uses
  it.
- Name tests for the behavior. Backticked names with spaces are allowed in test code
  (``fun `rejects an expired token`()``); *(Android)* instrumented tests support them only from
  API level 30, so use underscores there (`rejects_expiredToken`).
- *(Android)* Android's testing docs and AndroidX Test use JUnit 4: local tests in `src/test`
  (`kotlin("test")` without `useJUnitPlatform()` gives kotlin.test on JUnit 4), instrumented
  tests in `src/androidTest` with `AndroidJUnitRunner`, and Compose UI tests with
  `createComposeRule()`. Prefer plain JVM tests to Robolectric, which Android's docs call a last
  resort for unit tests in most cases.
- Keep the suite fast and deterministic — no sleeps, no shared mutable fixtures. Measure
  coverage with **Kover** (`org.jetbrains.kotlinx.kover`; `koverHtmlReport`, and `koverVerify`
  once you configure rules), which covers JVM and Android local tests — in Multiplatform, JVM
  targets only — and writes JaCoCo-compatible XML (`koverXmlReport`); use JaCoCo if a mixed
  project already reports with it. ~80% coverage from unit tests is a reasonable guide to aim
  for, not a gate.
