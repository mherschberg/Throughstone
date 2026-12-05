# GraphQL API standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so every GraphQL schema
> looks the same from day one. Change anything that doesn't fit your team — one choice below is
> flagged as a genuine fork to settle per project.
>
> **Cross-cutting, and a companion to [`api.md`](api.md).** `api.md` is the house style for
> REST/HTTP APIs; this file is the house style for GraphQL APIs the project exposes or consumes.
> The conventions that aren't about REST — timestamps, money, booleans, error hygiene, page-size
> caps, idempotency, rate limits — come from `api.md` and aren't repeated here, so keep `api.md`
> alongside this file. The Interface Contracts architecture doc decides which boundaries are
> GraphQL, where each schema lives, and its compatibility rules; this file pins how every schema
> is written. Where a rule here conflicts with an **external** GraphQL API you consume, the
> external API wins. Record real decisions (schema-first or code-first, the error-model fork, the
> server library) in an ADR and link it from this file.

**Baseline:** the [GraphQL specification](https://spec.graphql.org/) and graphql.org's
[Learn pages](https://graphql.org/learn/) — in particular
[Schema Design](https://graphql.org/learn/schema-design/),
[Naming Conventions](https://graphql.org/learn/naming-design/),
[Error Handling](https://graphql.org/learn/error-handling/), and
[Security](https://graphql.org/learn/security/). Lint the schema and client operations with
**[graphql-eslint](https://the-guild.dev/graphql/eslint/docs)**, and check every schema change
for breaking changes with **[GraphQL Inspector](https://the-guild.dev/graphql/inspector/docs)**.
Pin both in CI so the standard is enforced, not just documented.

## Schema source
- **Schema-first or code-first — either.** Schema-first writes the SDL (`schema.graphql`) by
  hand and the resolvers implement it; code-first generates the schema from types in the server
  language. The Interface Contracts architecture doc names which one is the authoring source.
- **Commit the SDL either way.** A code-first project prints its schema to a checked-in
  `schema.graphql`, and CI fails if the file is stale — so schema changes show in review, and the
  linter and the breaking-change check have a file to read.
- **Design for clients, not tables.** Shape types around what clients do, one scenario at a time.
  Don't generate the schema from database tables: it exposes operations nobody asked for, and
  every table change becomes a client-facing change.

## Naming
- **camelCase** for fields, arguments, and directives; **PascalCase** for types, interfaces,
  unions, enums, scalars, and input types; **SCREAMING_SNAKE_CASE** for enum values. This holds
  whatever casing `api.md` picked for REST JSON.
- Query fields are nouns, not verbs: `products` and `product(id:)`, not `getProducts`. Booleans
  read as predicates (`isActive`); list fields are plural.
- Mutations start with a verb: `createOrder`, `cancelOrder` — not `orderCreate`. Prefer a
  purpose-built mutation (`updateOrderShippingAddress`) to one `updateOrder` that takes
  everything.
- Input types end in `Input` (`CreateOrderInput`); a mutation's return type ends in `Payload`
  (`CreateOrderPayload`); connections and edges are `<Type>Connection` and `<Type>Edge`.
- Spell words out rather than abbreviating. Prefix custom directives with a namespace and an
  underscore (`@acme_auth`, not `@auth`): the spec promises future built-in directives won't
  contain `_`, so they can't collide. Names starting with `__` are reserved for introspection.

## Documentation
- **Every type, field, argument, and enum value has a description** — the project rule (see
  [`README.md`](README.md)) applied to the schema, whose descriptions are its docstrings. Write
  them as `"""…"""` strings, not `#` comments: comments aren't part of the schema and never reach
  clients. graphql-eslint's `no-hashtag-description` enforces that, and its `require-description`
  rule enforces the descriptions once you turn on `FieldDefinition`, `InputValueDefinition`, and
  `EnumValueDefinition` — the recommended config checks only types and root fields.
- Where `null` is a valid answer, the description says what it means.

## Types & nullability
- **Fields are nullable by default; add `!` only where null can't happen.** When a nullable field
  fails, it returns `null` with an error and the rest of the response survives; when a non-null
  field fails, the null spreads to its nearest nullable parent. Making a field non-null later is
  safe for clients, but making a non-null field nullable breaks them — so start nullable.
- Non-null by default for `id`, for lists (`[Item!]!` — an empty list, not `null`, means none),
  and for fields the type can't exist without. A field backed by another service or a per-field
  authorization check stays nullable.
- Required arguments are non-null. Prefer separate fields with required arguments
  (`orderById(id: ID!)`, `orderByNumber(number: String!)`) to one field with several optional
  ones.
- **IDs:** every type with identity has `id: ID!`, globally unique across types and opaque —
  clients cache on it and never parse it. Implement the `Node` interface and the `node(id:)` root
  field only when a client uses Relay, which needs them to refetch objects.
- **Custom scalars** for well-known formats: `DateTime` (RFC 3339 in UTC, per `api.md`), `Date`,
  `URL`, `UUID`. Use a `JSON` scalar only where the data truly has no fixed shape; it opts the
  field out of the type system.
- **Money** follows `api.md`, as a `Money` object type. GraphQL's `Int` is a signed 32-bit
  integer — about 21 million in a two-decimal currency — so if amounts can be larger, give the
  amount a custom scalar or a string.
- Clients must handle enum values and union members they don't recognize: the server adds them
  without a version.

## Pagination
- **A list that can grow is a cursor connection**, per the
  [Relay Cursor Connections spec](https://relay.dev/graphql/connections.htm):
  `orders(first: Int, after: String): OrderConnection!`, with `edges { cursor node }` and
  `pageInfo { hasNextPage hasPreviousPage startCursor endCursor }`. Add `last`/`before` where
  clients page backwards. Cursors are opaque strings. Don't offer offset pagination.
- Default and cap `first` and `last` as `api.md` caps `limit`. Add `totalCount` only where it's
  cheap.
- A short list with a natural bound (an order's line items) can be a plain `[Item!]!`.

## Mutations
- One `input` argument and one payload type per mutation:
  `createOrder(input: CreateOrderInput!): CreateOrderPayload!`. Adding an optional input field or
  a payload field is then never breaking.
- The payload returns what changed (the created or updated object), so clients can update their
  cache without refetching, plus the mutation's expected errors (see Errors).
- A mutation that creates something or moves money takes an idempotency key in its input —
  `api.md`'s `Idempotency-Key`, as a field — so a retry after a timeout doesn't act twice.
- Only mutations change state; query fields never have side effects. Mutations in one request
  run in order but aren't a transaction: if a business action must succeed or fail as a whole,
  make it one mutation.

## Errors
- **The top-level `errors` array is for exceptional failures** — an invalid query, missing
  authentication, a resolver crash, a dependency that's down. Put a
  stable, machine-readable code in `extensions.code` (e.g. `UNAUTHENTICATED`,
  `INTERNAL_SERVER_ERROR`) and the request ID in `extensions`; the spec says not to add other
  keys to an error entry. Mask the message of an unexpected error and log the detail (`api.md`:
  never leak internals), and turn off "Did you mean…?" field suggestions outside development.
- **Expected business errors are data — fork; pick one.** **Default: a `userErrors` field on the
  payload** — `userErrors: [UserError!]!`, where `UserError` has a `message`, the `field` (input
  path) it concerns, and a `code` enum. A new code is a new enum value, which clients must
  handle (see Types & nullability), but a client that only checks whether the list is empty keeps
  working. **Alternative: a union result** —
  `union CreateOrderResult = CreateOrderSuccess | OutOfStockError | InvalidAddressError`, with
  the error types sharing an interface — more precise types, but every new member is a case each
  client must handle. Record the choice in an ADR and use it on every mutation.
- A response with both data and errors is normal: clients show what arrived.

## Evolving the schema
- **No versions.** The schema evolves in place: add types and fields freely, and never change or
  remove one a client still uses.
- To replace something, add the new field, mark the old one
  `@deprecated(reason: "Use newField instead.")` naming its replacement, tell its consumers, and
  remove it once usage shows they've moved off it — no remaining use at all for anything
  critical. `@deprecated` applies to fields, arguments, input fields, enum values, and
  directives; an argument or input field must be optional before it can be deprecated.
  graphql-eslint's `require-deprecation-reason` requires the reason.
- **Breaking-change check in CI:** compare each change's schema with the trunk's using
  `graphql-inspector diff`, which fails on a breaking change. Removing a deprecated field counts
  as breaking too, so turn on its `suppressRemovalOfDeprecatedField` rule, which reports that as
  dangerous instead, and check usage at review. A schema registry (GraphQL Hive, Apollo GraphOS)
  can check against real client traffic instead, so a change no client is affected by passes. A
  breaking change ships only under the Interface Contracts architecture doc's compatibility
  rules.
- Breaking: removing or renaming a field, type, argument, or enum value; changing the type of a
  field or argument; making an output field nullable; adding a required argument or input field,
  or making an optional one required. Adding an enum value or union member is *dangerous* —
  valid for the schema, but it can break a client that expects only the values it knows.

## Performance
- **Batch data loading** so a list of N items doesn't make N + 1 calls to the database: one
  DataLoader (or the server library's equivalent) per request and data source. Never share a
  loader's cache between requests — it holds one user's data.
- Compress responses (gzip), and trace resolvers (e.g. OpenTelemetry) so slow fields show up.

## Security & limits
- **Authenticate before GraphQL** (HTTP middleware); **authorize in the business logic layer**
  that resolvers call, not in the resolvers themselves — so GraphQL, REST, and background jobs all
  enforce the same rule. Pass that layer the authenticated user, not a raw token.
- **Bound every query before it runs:** a maximum depth, with a smaller one for nested lists; a
  maximum number of aliases and root fields; a cost limit that weights fields by what they cost
  to resolve; a cap on operations in a batched request; and a request timeout. Rate-limit by
  cost, not only by request count, with `api.md`'s `429` and `Retry-After`.
- **Trusted documents for first-party clients:** each client registers its operations at build
  time, and the server runs only registered operations, by hash. It stops expensive or probing
  queries far better than hiding the schema does, but it can't serve a public API whose users
  write their own queries. Automatic persisted queries (APQ) only shrink requests; they restrict
  nothing.
- **Introspection:** keep it on in development. An API that serves only first-party clients may
  turn it off elsewhere, but that hides the schema rather than protecting it — trusted documents
  and authorization are the defence.
- Validate and bound arguments in the business logic layer, like any other input.

## Serving over HTTP
- One endpoint, usually `/graphql`, over TLS. Accept `POST` for queries and mutations, and `GET`
  for queries only — never mutations. `GET` makes queries cacheable, but long documents overflow
  the URL, so send a document's hash instead: trusted documents, or APQ for a public API.
- Clients send `Accept: application/graphql-response+json`. A response whose `data` isn't null
  gets a `2xx`, even with errors; a request that fails before execution gets a `4xx` — the draft
  below uses `400` for a parse error and `422` for a validation error. Follow the
  [GraphQL over HTTP](https://graphql.github.io/graphql-over-http/draft/) draft for the rest.

## Consuming a GraphQL API
- Name every operation (`query OrderSummary`), select only the fields you use, and share
  selections with fragments. Select `id` on objects so the client cache can normalize them.
- Generate the client's types from the schema and its operations rather than writing them by
  hand.
- Handle partial responses and unknown enum values; don't use deprecated fields in new code.

## Testing
- **Lint in CI:** graphql-eslint's `flat/schema-recommended` config on the schema (add
  `flat/schema-relay` for connections), and `flat/operations-recommended` on client operations.
  The recommended config already enforces the casing above and bans `get` on query fields. Tune
  three rules: widen `require-description` (see Documentation); give `strict-id-in-types`
  exceptions for types without identity (the `Payload`, `Connection`, and `Edge` suffixes,
  `PageInfo`, `UserError`, `Money`); and let `naming-convention` accept the underscore in
  prefixed directives.
- **Breaking-change check** on every schema change (see Evolving the schema).
- **Business logic and resolvers:** unit tests with the server language's tools. Most rules live
  in the business logic layer, so most tests target it directly.
- **Operations:** integration tests run real operations against the schema with a test database
  and assert on both `data` and `errors` — including authorization (a field the user may not see),
  the query limits, and the number of database calls on hot lists.
- There's no line coverage for a schema: the server language's coverage tool measures the
  resolvers, and every root field and mutation gets at least one test operation.
