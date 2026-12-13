# Protocol Buffers and gRPC standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so every `.proto` file and
> gRPC service looks the same from day one. Change anything that doesn't fit your team — one
> choice below is flagged as a genuine fork to settle per project.
>
> **Cross-cutting, and a companion to [`api.md`](api.md).** `api.md` is the house style for
> REST/HTTP APIs; this file is the house style for Protocol Buffers schemas — the messages a gRPC
> API exchanges, and protobuf used without gRPC for events or other messages. The sections whose
> titles say *gRPC* apply only to gRPC services; drop them if the project uses protobuf only for
> messages. The conventions that aren't about REST — error hygiene, page-size caps, idempotency,
> versioning policy, authentication — come from `api.md` and aren't repeated here, so keep
> `api.md` alongside this file. The Interface Contracts architecture doc decides which boundaries
> are gRPC or protobuf, where the `.proto` files live, and their compatibility rules; this file
> pins how every schema and service is written. Where a rule here conflicts with an **external**
> API you consume, the external API wins. Record real decisions (the syntax fork, the gRPC
> library) in an ADR and link it from this file.

**Baseline:** protobuf.dev's [Style Guide](https://protobuf.dev/programming-guides/style/),
[Proto Best Practices](https://protobuf.dev/best-practices/dos-donts/), and
[language guide](https://protobuf.dev/programming-guides/proto3/); grpc.io's
[guides](https://grpc.io/docs/guides/) for services; and, for API design, the core of Google's
[API Improvement Proposals](https://google.aip.dev/) (AIPs) — resource names, standard methods,
pagination, field masks, and errors. For anything else the AIPs cover (long-running operations,
HTTP transcoding, field-behavior annotations), read them as advice, not rules. Lint, format, and
check every schema change for breaking changes with **[Buf](https://buf.build/docs/)**, pinned
in CI so the standard is enforced, not just documented.

## Syntax
- **proto3 or Editions — fork; pick one.** **Default: `syntax = "proto3";`** — every code
  generator and tool supports it, and protoc has no concrete plans to drop it. **Alternative: an
  Edition** (`edition = "2024";` or later), the successor to proto2 and proto3 — switch if every
  code generator the project uses supports that edition; in Edition 2024, set
  `option features.default_symbol_visibility = STRICT;` on new files (from Edition 2026 it's the
  default). Record the choice in an ADR and use it in every file.
- The rest of this file is written for proto3; under an Edition, take the same rules through
  its features (fields have explicit presence by default, so the `optional` rule below is
  already met).

## Files & packages
- **One proto root per repository** (e.g. `proto/`), holding only `.proto` files, not inside any
  one language's source tree. Under that root, the directory path matches the package:
  `acme.orders.v1` lives in `proto/acme/orders/v1/`. Choose the package for what the API is,
  never derive it from where the root happens to sit in the repo.
- **Packages** are lowercase, dot-separated, short, and unique to the project (`acme.orders.v1`),
  and **end in a major version** — `v1`, or `v1alpha`/`v1beta` before it's stable. Don't use
  Java-style packages (`com.acme.orders`); set `java_package = "com.acme.orders.v1"` instead, and
  set `go_package` and any other language's options the same way in every file of the package —
  or set them all in `buf.gen.yaml`'s managed mode instead.
- **File names** are `lower_snake_case.proto`, named for what they define (`order.proto`,
  `order_service.proto`) — never `v1.proto`.
- Inside a file, in this order: license header, file overview comment, `syntax` (or `edition`),
  `package`, imports (sorted), file options, then everything else. Indent 2 spaces, keep lines to
  80 characters, and prefer double quotes. `buf format` fixes the indentation and the order of
  the header; the line length and quotes are up to you.
- **Keep files small:** one service with its own request and response messages, or one message
  or enum that other files import. A message or enum that more than one file uses gets a file of
  its own, so importing it doesn't pull in everything beside it.

## Naming
- **PascalCase** for messages, enums, services, and RPCs; **lower_snake_case** for fields and
  oneofs; **UPPER_SNAKE_CASE** for enum values. Treat abbreviations as words: `GetDnsRequest`,
  `dns_name`. A digit never follows an underscore: `XYZ_V2`, not `XYZ_2`.
- Services end in `Service` (`OrderService`). RPCs start with a verb: `GetOrder`, `ListOrders`,
  `CancelOrder`. Every RPC has its own `<Rpc>Request` and `<Rpc>Response` messages (see API
  design).
- Repeated fields are plural (`repeated LineItem line_items`); other fields are singular nouns.
  Booleans drop the `is_` prefix (`active`, not `is_active`) unless the bare word is a language
  keyword. Spell words out, except abbreviations everyone knows (`id`, `config`, `info`,
  `spec`, `stats`); write American English; and leave out prepositions (`error_reason`, not
  `reason_for_error`).
- Timestamps end in `_time`, with the verb not in the past tense (`create_time`, not
  `created_time`); dates end in `_date`. Standard codes are strings named for their standard:
  `currency_code` (ISO 4217), `language_code` (BCP 47), `region_code` (CLDR), `time_zone` (IANA).
- Avoid names that collide with generated code: `has_`, `get_`, `set_`, or `clear_` prefixes, a
  `_value` suffix, `descriptor`, language keywords, and C macro names (`NULL`, `NAN`, `DOMAIN`)
  as enum values.

## Documentation
- **Every message, field, enum, enum value, oneof, service, and RPC has a comment** — the
  project rule (see [`README.md`](README.md)) applied to the schema, whose comments become the
  generated code's docs. Write leading `//` comments in full sentences, directly above what they
  describe; Buf reads only leading comments.
- Proto3 has no required fields: write `// Required.` in the comment of a field the server
  rejects when it's unset, and say what an unset value means where it isn't obvious.
- Mark a field, enum value, or RPC on its way out with `[deprecated = true]` and start its
  comment with `Deprecated:`, naming what replaces it or, if nothing does, why it's going.

## Field numbers & evolving the schema
- **Never change or reuse a field number.** The number identifies the field on the wire;
  renumbering for tidiness is deleting every field involved and adding new ones. Numbers run
  from 1 to 536,870,911, except 19,000–19,999, which protobuf keeps for itself. Give 1–15, which
  take one byte, to the most frequently set fields.
- **Additive changes are safe:** adding a field or an enum value. Even these can break code — an
  exhaustive `switch` over an enum, for one — so clients must handle values they don't recognize.
- **Retire a field in steps.** Mark it deprecated, and delete it only once no client uses it. A
  deletion is safe on the wire but breaks generated code that still uses the field, so Buf's
  check flags it (see below). Then reserve it: `reserved 4; reserved "legacy_note";` — the number
  so nobody reuses it, and the name because JSON and text format encode fields by name. Retire
  enum values the same way.
- **Breaking changes:** changing a field's number or type; moving a field into or out of a
  `oneof`; going from repeated to singular; renaming a field or enum value (JSON and text format
  use the names); and renaming, moving, or deleting a message, enum, service, or RPC (generated
  code and gRPC's method paths use them). Pairs such as `int32`/`int64` are wire-compatible, but
  reading a large value with the old schema silently truncates it, so treat them as breaking
  too.
- **Breaking-change check in CI:** run `buf breaking --against '.git#branch=main'` (your trunk
  branch) on every change, with Buf's default `FILE` rules, which also protect generated code.
  A change it flags merges only as a deliberate, reviewed exception — buf-action skips the check
  for a pull request labeled `buf skip breaking`.
- **Versioning** follows `api.md`: additive changes ship in the same major version, and a
  breaking change gets a new package (`acme.orders.v2`) served beside the old one until its
  clients move off it, under the Interface Contracts architecture doc's compatibility rules.
  Don't put minor or patch versions in a package.

## Types
- **Field presence:** mark scalar fields `optional` by default, so code can tell "unset" from
  zero, `""`, or `false`. Leave it off only where the zero value can't mean anything different
  from unset. Message fields always have presence. Don't use the wrapper types
  (`google.protobuf.Int32Value` and friends); `optional` replaced them. Adding or removing
  `optional` later changes the generated code, so treat it as breaking.
- **Well-known and common types** instead of home-made ones: `google.protobuf.Timestamp` and
  `Duration`, never `int64 timeout_millis`; `google.protobuf.FieldMask`; and from googleapis'
  `google.type`, `Date`, `TimeOfDay`, `LatLng`, `PostalAddress`, and `Money`. The common
  `google.type` types aren't bundled with protoc — add the googleapis dependency (in Buf,
  `buf.build/googleapis/googleapis`).
- **Money** is `google.type.Money` — exact integer `units` plus `nanos` and a `currency_code`,
  meeting `api.md`'s rule that money is never a float.
- **Enums:** the first value is `<ENUM_NAME>_UNSPECIFIED = 0` and means only "not set". Prefix
  every value with the enum's name in UPPER_SNAKE_CASE (`ORDER_STATUS_SHIPPED`), so values of two
  enums in one package can't collide; what follows the prefix must itself be a valid name
  (`DEVICE_TIER_TIER1`, not `DEVICE_TIER_1`). Number values densely, and avoid negatives. Prefer
  an enum to a `bool` for anything that might one day have a third state.
- **`oneof`** for fields where exactly one may be set. Use `google.protobuf.Struct` only for
  data with no fixed shape, and prefer a `oneof` of known messages to `google.protobuf.Any`.
- **Separate messages for the API and for storage**, even if they start out the same, so the
  stored format can change without touching clients. Keep messages to a reasonable size: tens of
  fields, not hundreds.

## API design (gRPC)
- **Resources, not procedures.** Model the API as resources and give each one a `string name`
  field holding its resource name — `orders/123`, `customers/42/addresses/7` — with plural,
  camelCase collection names. Requests refer to a resource by `name`, and to a collection by
  `parent`.
- **Standard methods first:** `GetOrder`, `ListOrders`, `CreateOrder`, `UpdateOrder`,
  `DeleteOrder`. Add a custom method (`CancelOrder`, verb then noun) only for an action a standard
  method can't express. Each RPC takes a `GetOrderRequest` and returns a `GetOrderResponse` that
  wraps the resource (`Order order = 1;`) — so the response can gain a field later without a new
  RPC. An RPC with nothing to return still gets its own empty response message, not
  `google.protobuf.Empty`. Create takes the `parent`, the resource, and — where clients choose
  IDs — an `order_id`; a duplicate fails with `ALREADY_EXISTS`.
- **Pagination:** every List takes `int32 page_size` and `string page_token` and returns
  `string next_page_token`. A page may hold fewer results than asked for, even none; an empty
  `next_page_token` is the only sign of the last page. Unset or `0` means a documented default;
  cap the size as `api.md` caps `limit`, lowering larger values rather than failing, and reject
  negatives with `INVALID_ARGUMENT`. Tokens are opaque and tied to the other request fields: a
  token sent with changed filters fails with `INVALID_ARGUMENT`, though a new `page_size` is
  honored. Adding pagination to a List later is breaking, so every List has it from the start.
- **Partial updates:** Update takes the resource plus `google.protobuf.FieldMask update_mask`,
  and changes only the fields the mask names. With no mask, it changes the fields that are set;
  `*` replaces the whole resource. Field-mask paths are relative to the resource.
- **Idempotency:** an RPC that creates something or moves money takes an optional
  `string request_id` — a client-generated UUID, `api.md`'s `Idempotency-Key` as a field — and a
  repeated ID returns the earlier successful response without acting twice.

## Errors (gRPC)
- **Return a status code that tells the client what to do:**
  - `INVALID_ARGUMENT` for a request that's wrong whatever the system's state; `OUT_OF_RANGE`
    where a value might be valid later (reading past the end).
  - `NOT_FOUND`, `ALREADY_EXISTS`; `PERMISSION_DENIED` when the caller is known but not allowed,
    and `UNAUTHENTICATED` when the caller can't be identified. Check permission before
    existence, so a caller can't probe for resources they may not see.
  - `FAILED_PRECONDITION` when the client shouldn't retry until the state is fixed; `ABORTED`
    when it should retry a larger sequence (a concurrency conflict); `UNAVAILABLE` when it can
    retry the same call.
  - `RESOURCE_EXHAUSTED` for quotas and rate limits, where `api.md` returns `429`.
  - `INTERNAL` only for a broken invariant, and never `UNKNOWN` on purpose.
- **Error details:** return a `google.rpc.Status` whose details carry a `google.rpc.ErrorInfo`
  with a stable `reason` (`UPPER_SNAKE_CASE`, such as `ORDER_ALREADY_SHIPPED`) and the service's
  `domain`, plus `BadRequest` field violations for invalid input. Clients branch on the code and
  on `reason` with `domain`, never on the message, which is for developers. Not every gRPC
  library supports these details — grpc.io notes open requests for them in Node.js and gRPC-Web
  — so the code and message must make sense alone.
- Never leak internals (`api.md`): log an unexpected error's detail with the request ID, and
  return a generic message — `UNAVAILABLE` if a dependency is down, `INTERNAL` otherwise.

## Deadlines, cancellation & retries (gRPC)
- **Every client call sets a deadline.** gRPC sets none by default, so a hung server holds the
  caller forever. Pick it from the latency the caller can wait, and pass it on: a server that
  calls other services propagates the incoming deadline rather than starting a fresh one.
- Servers stop work when a call is cancelled or its deadline passes — check the call's context in
  long-running handlers. Cancellation doesn't roll back work already done, and
  `DEADLINE_EXCEEDED` can arrive after a change succeeded, which is why creates take a
  `request_id`.
- **Retries:** gRPC has no default retry policy; it retries on its own only a call the server
  never received. Set a retry policy per method in the service config — a few attempts with
  exponential backoff — and retry only `UNAVAILABLE`. Retry only idempotent RPCs, or ones that
  take a `request_id`.
- Reuse channels and stubs: create one channel per target and keep it for the life of the
  process, rather than one per call.

## Streaming (gRPC)
- **Unary by default.** Use a streaming RPC only for a long-lived flow of data — a feed of
  updates, a large upload or download in chunks — where it brings a real gain in performance or
  simplicity. A stream can't be load-balanced once it starts.

## Security (gRPC)
- **TLS on every channel**, including inside the cluster unless the Security & Threat Model
  architecture doc decides otherwise; mutual TLS where services authenticate each other.
  Credentials go only over TLS — most gRPC libraries refuse to send call credentials without it.
- **Authenticate in a server interceptor**; clients send tokens as call credentials, which
  travel in metadata (`authorization: Bearer …`). **Authorize in the business logic layer** the
  handlers call, so gRPC, REST, and background jobs all enforce the same rule. Pass that layer
  the authenticated user, not a raw token.
- Custom metadata keys never start with `grpc-`, which is reserved; binary values use a key
  ending in `-bin`. Propagate the request ID in metadata (ties to the Observability architecture
  doc).

## Health & reflection (gRPC)
- **Serve the standard health service** (`grpc.health.v1.Health`). Report the whole server
  under the empty service name `""`, tell it when shutdown starts so it reports `NOT_SERVING`,
  and point load balancers and probes at it (see [`kubernetes.md`](kubernetes.md) for probes).
- **Shut down gracefully:** stop accepting new calls, let in-flight ones finish, and force the
  shutdown after a timeout.
- **Server reflection** lets tools like `grpcurl` call the service without its `.proto` files.
  Turn it on in development. On an API the public can reach, leave it off, or record in an ADR
  why it's on.

## Messages & events
- Serialize with protobuf's binary format for data other systems read. ProtoJSON is for a
  consumer that needs JSON, and once JSON is in use, renaming a field or enum value is breaking
  — so never loosen `buf breaking` below its `WIRE_JSON` rules.
- Never rely on serialized bytes being stable across builds or binaries — don't use them as
  cache keys.
- An event's messages follow every rule above, and its consumers must accept fields and enum
  values they don't know: old and new messages share the queue, and stored events outlive the
  code that wrote them. ProtoJSON parsers reject unknown fields by default, so a JSON consumer
  turns on its parser's option to ignore them, where it has one. The Interface Contracts
  architecture doc decides topics, envelopes, and how events are versioned.

## Consuming a gRPC API
- Generate clients from the `.proto` files rather than writing them by hand; pin the generator
  versions so regenerating doesn't churn the code.
- Set a deadline on every call, handle each status code the RPC documents, and don't use
  deprecated fields in new code.

## Testing
- **Lint and format in CI:** `buf lint` with Buf's `STANDARD` rules plus its `COMMENTS` rules,
  which enforce the comments above, and `buf format -d --exit-code`:

  ```yaml
  # buf.yaml
  version: v2
  modules:
    - path: proto
  deps:
    - buf.build/googleapis/googleapis   # for google.type and google.rpc; then run buf dep update
  lint:
    use: [STANDARD, COMMENTS]
  breaking:
    use: [FILE]
  ```

  On GitHub Actions, `bufbuild/buf-action` runs build, lint, format, and breaking checks on
  each pull request; set `push: false` unless the project publishes to the Buf Schema Registry.
- **Breaking-change check** on every schema change (see Field numbers & evolving the schema).
- If generated code is committed, CI regenerates it and fails if it's stale.
- **Business logic and handlers:** unit tests with the server language's tools. Most rules live
  in the business logic layer, so most tests target it directly.
- **RPCs:** integration tests start a real server — in-process or on a local port — and call it
  through the generated client, asserting on responses and on status codes and error details:
  authorization, invalid input, pagination, deadlines, and the health service.
- There's no line coverage for a schema: the server language's coverage tool measures the
  handlers, and every RPC gets at least one test call.
