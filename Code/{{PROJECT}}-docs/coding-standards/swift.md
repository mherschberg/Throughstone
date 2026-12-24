# Swift / SwiftUI coding standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so code is consistent from
> day one. Change anything that doesn't fit your team. If a rule here encodes a real
> decision (Swift Testing or XCTest, adding SwiftLint, the oldest OS release you support), record
> the *why* in an ADR and link it from this file.
>
> **Swift first, Apple platforms where they apply.** Most rules hold wherever Swift runs: Apple
> platforms, Linux, and servers. The section marked *(SwiftUI)* assumes a SwiftUI interface;
> drop it for a library, a server, or a command-line tool. Where a rule names an Apple-only
> API, it says what to use elsewhere.

**Baseline:** a current Swift 6 toolchain (on a Mac, the one in a current Xcode) and the
**Swift 6 language mode**, which reports possible data races as compile errors. A package gets
it from `// swift-tools-version: 6.0` or later at the top of `Package.swift`; an Xcode project
sets the Swift Language Version build setting to Swift 6. Follow swift.org's
[API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/). Format and
lint with the Swift project's **swift-format**, which ships with the toolchain as
`swift format`: commit a `.swift-format` configuration file (start from
`swift format dump-configuration > .swift-format`) and run
`swift format lint --strict --recursive .` in CI. Its defaults indent with 2 spaces and wrap at
100 columns; set Xcode's indentation to match, or change the file. A team that wants rules
swift-format doesn't have can add **SwiftLint** beside it. Run these in CI so the standard is
enforced, not just documented.

## Naming
- `UpperCamelCase` for types and protocols; `lowerCamelCase` for everything else, constants
  and enum cases included. Acronyms normally written in capitals are all one case
  (`utf8Bytes`, `userSMTPServer`); other acronyms are ordinary words (`radarDetector`).
- **Clarity at the point of use** comes first, and clarity beats brevity. Name a value by its
  role, not its type (`greeting`, not `string`), and omit words that only repeat type
  information (`remove(_ member:)`, not `removeElement(_:)`).
- **Argument labels make a call read as a phrase**: `x.insert(y, at: z)`. Omit all labels when
  the arguments can't be usefully told apart (`min(x, y)`). Omit the first label when the
  argument completes a grammatical phrase with the base name (`addSubview(y)`) or the
  initializer is a value-preserving conversion (`Int64(someUInt32)`). Label every other
  argument, and always label one with a default value. Prefer default parameter values to
  families of overloads.
- Methods with side effects read as imperative verbs (`sort()`, `append(_:)`); methods without
  them read as noun phrases (`distance(to:)`). A mutating verb's non-mutating partner adds "ed"
  or "ing" (`sort` / `sorted`, `append` / `appending`); a non-mutating noun's mutating partner
  adds "form" (`union` / `formUnion`). Factory methods begin with `make`. Non-mutating Boolean
  properties and methods read as assertions (`isEmpty`, `line1.intersects(line2)`).
- Protocols that describe what something *is* read as nouns (`Collection`); protocols for a
  capability end in `able`, `ible`, or `ing` (`Equatable`, `ProgressReporting`).
- One primary type per file, named after it (`Invoice.swift`). A common convention puts an
  extension that adds a conformance in `Invoice+Codable.swift`.

## Documentation
- **A `///` documentation comment on every declaration — types, protocols, properties,
  functions, initializers, subscripts, and enum cases, public *and* private** (the project rule
  — see [`README.md`](README.md); the API Design Guidelines also ask for one on every
  declaration). Start with a one-line summary: a sentence fragment ending in a period
  (`/// Returns the invoice's total.`). Document parameters with `- Parameter name:` for one or
  `- Parameters:` for several; once a comment documents any, it documents all of them, plus
  `- Returns:` for a non-`Void` result and `- Throws:` for a throwing function.
- DocC builds these comments into documentation (Xcode's Product > Build Documentation, or
  `swift package generate-documentation` once the package depends on the Swift-DocC plugin)
  and links a symbol written in double backticks (``` ``Invoice`` ```). By default it publishes
  a library's public symbols only; private comments still show in Xcode's Quick Help.
- Enable swift-format's `AllPublicDeclarationsHaveDocumentation`,
  `BeginDocumentationCommentWithOneLineSummary`, and `ValidateDocumentationComments` rules
  (all off by default). They check public declarations and the comments that exist, so review
  covers the rest; a team that adds SwiftLint can check every access level with its
  `missing_docs` rule.
- Comment the *why* of non-obvious logic — especially every `@unchecked Sendable` and
  `nonisolated(unsafe)`, and anything the framework does implicitly. Document the complexity of
  a computed property that isn't O(1).

## Project / module layout
- A package: `Package.swift`, sources in `Sources/<Target>/`, tests in `Tests/<Target>Tests/`,
  as `swift package init` creates them. Split an app into modules — local packages or
  framework targets — by feature or layer, so access control enforces the boundaries between
  them.
- Depend on packages by version range (`from: "1.2.0"`, which allows minor and patch updates).
  Commit `Package.resolved` for an app or any other top-level package (an Xcode project keeps
  it inside the `.xcodeproj`); packages that depend on a library ignore its copy.
- Configuration comes from the environment or build settings (`.xcconfig` files) — never
  literals in code. An app binary can be taken apart, so never ship a server secret in it; keep
  users' credentials and tokens in the Keychain, never in `UserDefaults` or plain files.

## Language idioms
- **Value types by default**: `struct` and `enum`, with `class` only where identity or shared
  mutable state is the point, and `actor` where that state is shared across tasks. Mark
  classes `final` unless they're designed to be subclassed.
- **`let` over `var`**, for locals and properties alike. Expose state that only the type
  changes as `private(set) var`.
- **The narrowest access level that works**: `private` for a type's own details, `fileprivate`
  only where other code in the same file needs them, `internal` (the default) within a module,
  `package` across a package's modules, `public` for a library's API, and `open` only for a
  class or member you mean other modules to subclass or override.
- **No force-unwrapping (`!`), `try!`, or `as!` outside tests.** Unwrap with `if let`,
  `guard let … else`, or `??`. Where a `nil` can only mean a bug, say so with
  `guard let … else { fatalError("why") }`. Tests unwrap with `try #require(…)` or
  `try XCTUnwrap(…)`, which fail the test instead of crashing the run.
- Switch over an enum you own without a `default:` case, so adding a case shows every place
  to update. Use enums with associated values for states that carry data, rather than several
  optionals that must agree.
- Capture `[weak self]` in an escaping closure that `self` keeps, such as a stored callback, to
  avoid a retain cycle.
- Decode outside data into `Codable` types at the boundary, rather than passing dictionaries
  inward. Never leave debugging `print` or `dump` calls in committed code.

## SwiftUI: views and state  *(SwiftUI)*
- Keep `body` fast and free of side effects, since SwiftUI calls it often. Split views so each
  depends only on the data it reads. Compute cheap derived values instead of storing copies of
  them; cache expensive ones in the model.
- **Every piece of state has one owner.** `@State private var` holds state a view owns,
  including an `@Observable` model it creates. Pass a model down as a plain property (SwiftUI
  tracks the properties a view reads), with `@Bindable` to bind to its properties, and
  `@Environment` for models much of the app shares; a `@Binding` lets a child change a value its
  parent owns. When the oldest OS release you support has the Observation framework (iOS 17,
  macOS 14, and the matching releases of the other platforms), use `@Observable` instead of
  `ObservableObject`.
- Start a view's async work with the `.task` modifier, which SwiftUI cancels when the view
  disappears, rather than a `Task` started in `onAppear`.
- Give views a `#Preview` with sample data. Give meaningful images and icon-only controls
  accessibility labels, and create decorative images with `Image(decorative:)`.
- UIKit code keeps UIKit's conventions and meets SwiftUI through `UIViewRepresentable`,
  `UIViewControllerRepresentable`, or `UIHostingController` (the `NS` equivalents on macOS).

## Error handling
- Model errors as types that conform to `Error` — usually an enum per domain
  (`enum PaymentError: Error { case declined, expired }`) — and `throw` them. Callers handle
  them with `do` / `catch` or pass them on with `try`.
- Use plain `throws` by default. Typed throws (`throws(PaymentError)`) are for the special
  cases The Swift Programming Language lists: errors that are an implementation detail of a
  unit of code such as a library, always handled inside it; code that only passes on errors
  from a generic parameter, such as a closure argument; and embedded systems without dynamic
  memory allocation.
- `Result` only where an outcome must be stored or passed along, such as to a completion
  handler you can't yet replace with `async`; otherwise throw.
- Catch the most specific error you can handle, and never catch to silence one. Use `try?` only
  where failure really means "no value".
- `precondition`, `assert`, and `fatalError` are for programmer errors; bad input and failed
  I/O throw.
- Don't use errors for ordinary control flow; validate input at boundaries and trust internal
  callers.

## Logging
- On Apple platforms, log with the unified logging system's `Logger` (`import os`), one per
  subsystem and category: `Logger(subsystem: "com.example.app", category: "payments")`.
  Elsewhere, use **swift-log**: the app creates loggers with `Logger(label:)` and picks the
  backend with `LoggingSystem.bootstrap`; a library takes a `Logger` from its caller instead of
  creating one. Use a logger, not `print` or `NSLog`, for diagnostics.
- Interpolate values into the message (`logger.info("Placed order \(orderID)")`): the unified
  log stores the values in a compact binary form and formats them only when the log is read,
  so logging is cheap, and debug messages nobody is collecting cost almost nothing. It redacts
  dynamic strings and objects unless marked, but numbers are public by default: add
  `privacy: .public` only to values that are safe to show, and `privacy: .private` to a
  sensitive number. With swift-log, put context in metadata.
- `Logger` levels: `debug` dev detail, `info` helpful but not essential, `notice` (the default)
  essential for troubleshooting, `error` failures, `fault` bugs in your own code; its `trace`,
  `warning`, and `critical` are aliases for `debug`, `error`, and `fault`. swift-log's levels
  are `trace`, `debug`, `info`, `notice`, `warning`, `error`, and `critical`. Never log secrets
  or PII.

## Concurrency
- New code uses **async/await and structured concurrency** rather than completion handlers:
  `async let` and task groups for parallel work, so child tasks are awaited and cancelled with
  their parent. Use an unstructured `Task` where work must start from synchronous code, such as
  an event handler, or outlive the current scope, and keep its handle if you may cancel it.
  Mark an async function `@concurrent` to run it off the caller's actor rather than reaching
  for `Task.detached`. Existing locks and queues that already protect state can stay.
- The Swift 6 language mode checks data-race safety at compile time; fix its errors rather than
  silencing them. **Protect shared mutable state with an actor**, or keep it on the main actor;
  mark UI types `@MainActor`. Types whose values are shared across isolation boundaries are
  `Sendable`. Use `@unchecked Sendable` or `nonisolated(unsafe)` only with a comment saying what
  makes it safe, and `@preconcurrency import` only with a comment saying what upstream change
  will let you remove it.
- An app target, or a module focused on UI, can make the main actor its default isolation
  (Xcode's Default Actor Isolation build setting, or `.defaultIsolation(MainActor.self)` in a
  package target with `// swift-tools-version: 6.2` or later). Its unannotated code is then
  inferred `@MainActor`; opt a declaration out with `nonisolated`. Libraries keep the default,
  nonisolated.
- Long-running work checks for cancellation (`try Task.checkCancellation()`, or
  `Task.isCancelled` to stop early and return partial results).
- Move existing code to the Swift 6 language mode one module at a time. The Swift 6 migration
  guide suggests a strategy: in the Swift 5 mode, turn on complete concurrency checking (Xcode's
  Strict Concurrency Checking set to Complete, or `.enableUpcomingFeature("StrictConcurrency")`
  in a package), address the warnings, then switch that module to Swift 6.

## Testing
- Pick one framework for unit and integration tests and record it: **Swift Testing**
  (`import Testing`: `@Test` functions, `#expect` for checks, and `#require` for conditions the
  rest of the test depends on) or **XCTest** (`XCTestCase` subclasses and `XCTAssert`
  functions). UI tests (`XCUIApplication`) can use either from Xcode 27.3 on, and need XCTest
  before that; performance tests (`measure`) use XCTest either way. Don't mix the two frameworks'
  APIs in one test.
- A test target per module (`Tests/<Target>Tests/`), mirroring the source layout. One behavior
  per test, named for it (`@Test("Rejects an expired token")` in Swift Testing,
  `testRejectsAnExpiredToken()` in XCTest). In Swift Testing, any type holding tests is a suite
  (add `@Suite` for a display name or traits), and parameterized tests (`@Test(arguments:)`)
  replace loops over cases.
- Keep tests independent of each other and of shared state. Swift Testing runs them in
  parallel by default; mark a suite `.serialized` only when it can't be.
- Inject dependencies through protocols or closures, so tests replace networking, clocks, and
  storage at the boundary. Keep UI tests to the critical user flows, since they're slow.
- Measure coverage with Xcode's code coverage (`xcodebuild test -enableCodeCoverage YES`, read
  with `xcrun xccov view --report`) or `swift test --enable-code-coverage` — ~80% from unit and
  integration tests, UI tests excluded, is a reasonable guide to aim for, not a gate.
