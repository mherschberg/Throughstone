# MongoDB coding standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so code is consistent from
> day one. Change anything that doesn't fit your team.
>
> **Secondary to the language standards.** MongoDB is cross-cutting — you write its queries,
> pipelines, and validators in application code, in migration scripts, and in the shell. Where
> any rule here conflicts with a language standard or its driver/ODM conventions (a field named
> to match a mapped property, how a query is built in host code), **the language doc wins.**
> Record real decisions (the server version or MongoDB-compatible service, the ODM, the migration
> tool) in an ADR and link it from this file.

**Baseline:** there is no PEP 8 or official formatter for MongoDB — follow the manual's
[data modeling best practices](https://www.mongodb.com/docs/manual/data-modeling/best-practices/),
[indexing strategies](https://www.mongodb.com/docs/manual/applications/indexes/), and
[security checklist](https://www.mongodb.com/docs/manual/administration/security-checklist/),
and let the language's own linter and formatter handle query code. If you run on a service that
implements MongoDB's API (Amazon DocumentDB, Azure DocumentDB, Azure Cosmos DB for MongoDB),
check its compatibility list before relying on a feature named here — several lack schema
validation, partial or hidden indexes, or `$indexStats` — and record the gaps in the ADR, the way
`sql.md` pins a dialect.

## Naming
- Pick **one** field-naming convention and apply it everywhere. The manual sets none; `camelCase`
  is common, since documents map to JSON and JavaScript objects. When the language or ODM maps
  fields to properties, its convention wins (see the header).
- Pick **one** collection-naming convention — plural (`orders`, `lineItems`) is the usual one —
  and apply it everywhere. Begin with a letter or underscore; never use `$` or a `system.` prefix.
  Don't rely on case alone to tell two databases or collections apart.
- Don't put `.` or `$` in field names. The server stores them, but such a field can't be indexed,
  checked by `$jsonSchema`, or part of a shard key; queries and updates reach it only through
  `$getField` / `$setField`; and `mongoimport` / `mongoexport` may mishandle it.
- Keep the default `_id` (an `ObjectId`) unless a natural key is unique and never changes —
  `_id` can't be changed after insert. Use meaningful suffixes (`customerId` for a reference,
  `createdAt` for a time).

## Data modeling
- **Model for the access patterns.** List the application's reads and writes before designing
  documents; data that is accessed together is stored together.
- **Embed** what is read and updated together and belongs to the parent. **Reference** (store the
  other document's `_id`) when the related data is large, grows without bound, is written
  independently, or exists on its own.
- **No unbounded arrays.** An array that grows without limit (comments, events, log entries)
  strains resources, degrades index performance, and can hit the **16 MiB document limit**.
  Embed a bounded subset (e.g. the latest 10) and keep the rest in their own collection, or
  reference them. Store files over the limit in GridFS or object storage.
- Duplicate data only where you can say how the copies stay correct. Values that never change,
  or that record a moment (the shipping address on an order), are safe to copy; data that changes
  often is better referenced.
- A write to one document is atomic, so a model that keeps an invariant inside one document needs
  no transaction (see *Transactions & consistency*).
- No collection per tenant, per day, or per anything else that grows — each one carries its own
  `_id` index and overhead. Put the distinguishing value in a field and index it.

## Schema validation
- Once a collection's shape is settled, give it a **`$jsonSchema` validator** (on
  `createCollection`, or `collMod` for an existing collection), kept in versioned code with the
  migrations: required fields, `bsonType`s, and enums for status fields. It need not cover every
  field. MongoDB's `$jsonSchema` is JSON Schema draft 4 with an extension (`bsonType`) and
  omissions, among them `$ref`, `format`, `default`, and the `integer` type (use
  `bsonType: "int"` or `"long"`).
- Keep the defaults, `validationLevel: "strict"` and `validationAction: "error"`. Use
  `"moderate"` or `"warn"` only while bringing existing documents into line, then switch back.
- **Enforce integrity in the database** — the validator and unique indexes — not only in
  application code; validate input in the application as well.
- `bypassDocumentValidation` is for restores and one-off repairs, never application code.

## Indexes
- Index for the queries the application actually runs — map them out first. Every index costs on
  every write and uses memory; don't index every field.
- Order compound index fields by the **ESR rule**: Equality fields first, then Sort, then Range.
  When the range filter is very selective, putting it before the sort fields can be faster.
- For a hot query that returns a few fields, make the index **cover** it: every filtered and
  returned field in the index, `_id: 0` in the projection unless the index includes `_id`, no
  filter on equality to `null`, and no array field of a multikey index.
- Verify non-trivial queries with **`explain("executionStats")`**: a `COLLSCAN` on a large
  collection, or `totalKeysExamined` / `totalDocsExamined` far above `nReturned`, means the index
  is missing or wrong.
- Enforce uniqueness with a **unique index**, not a find-then-insert. A missing field counts as
  `null`, so a unique index on an optional field also needs a partial filter. Use **TTL indexes**
  for data that expires; deletion runs about once a minute, so expired documents can linger.
- Find unused indexes with `$indexStats`, hide one with `hideIndex()` to test the effect, then drop
  it. Build indexes in migrations, not on application start-up.

## Query practices
- **Project only the fields you need** rather than returning whole documents.
- Update with operators (`$set`, `$inc`, `$push`) rather than reading a document, changing it in
  code, and replacing it. Where an update depends on the current value, put that value in the
  filter so a concurrent change makes the update match nothing instead of overwriting it.
- Create **one client per application process** and reuse it — a client is a connection pool.

## Safety
- **Never put client input into a filter or update without checking its type. Never pass a
  request body or query string through as a filter.** A field the client controls can carry an
  operator object instead of a value — `{ "$ne": null }` matches every document where that field
  is set, every user if it's the password field — so a string
  must be a string before it reaches the query. This is operator injection, and it's a hard rule,
  not a preference; see OWASP's
  [NoSQL Security Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/NoSQL_Security_Cheat_Sheet.html).
- No server-side JavaScript (`$where`, `$function`, `$accumulator`, and `mapReduce`, which is
  deprecated); turn it off on the server (`security.javascriptEnabled: false`) unless you need
  it.
- Run the application as a **least-privilege** database user with only the roles it needs, never
  an admin. Require authentication and TLS on every deployment beyond a developer's own machine.

## Transactions & consistency
- Use multi-document transactions only when an invariant really spans documents. They cost more
  than single-document writes and are no substitute for modeling. They need a replica set or
  sharded cluster, and by default are aborted after a minute — keep them short.
- Use the driver's callback API (`withTransaction` in Node.js), which retries on
  `TransientTransactionError` and `UnknownTransactionCommitResult`; with the core API you write
  those retries yourself.
- Keep the defaults unless an ADR says otherwise: write concern `w: "majority"`, retryable writes
  and reads on, and read preference `primary`. A replica set with an arbiter (primary, secondary,
  arbiter) defaults to `w: 1` instead, so set `w: "majority"` explicitly there. Reads from
  secondaries can be stale; use them only where that's acceptable. To read your own writes across
  operations, use a causally consistent session with majority read and write concerns.

## Aggregation
- Put `$match` first so it can use an index, and filter before `$lookup`, `$unwind`, and `$group`.
  The optimizer moves some stages, but write the pipeline as if it didn't.
- Index the `foreignField` of every `$lookup`. If a common read needs a `$lookup` every time,
  consider embedding instead.
- A stage that needs more than 100 MB of memory spills to disk or fails; watch large `$group` and
  `$sort` stages. Each result document is limited to 16 MiB.
- `$out` replaces its target collection; use `$merge` to write into an existing one.

## Migrations
- Every change to document shape, indexes, or validators ships as a **versioned, code-reviewed
  migration** (migrate-mongo, your framework's migration tool, … — choose per project and record
  it in an ADR). No ad-hoc
  changes against a live database. **Never edit a migration once it has been applied** anywhere
  shared — add a new one.
- Prefer **backward-compatible** changes (expand/contract) so deploys don't need downtime: add
  the new field, write both, backfill, switch reads, then remove the old one.
- When rewriting every document at once is too costly, use the **schema versioning pattern**: a
  `schemaVersion` field on each document, new writes at the new version, and queries and updates
  that handle every version still in the collection.

## ODM conventions
- If you use an ODM, define every collection's schema in it and keep the database validator in
  step with it.
- With **Mongoose**: keep `strict` on (the default). Set `sanitizeFilter: true`, which wraps any
  filter value whose keys start with `$` in `$eq` — mark the application's own operator objects
  with `mongoose.trusted()` — as a backstop to the type checks in *Safety*, not a replacement. Set
  `autoIndex: false` in production and build indexes through migrations. Use `.lean()` for
  read-only queries that need no getters or virtuals, and `timestamps: true` for `createdAt` /
  `updatedAt`. With another ODM (Spring Data MongoDB, Beanie, MongoEngine, …), apply
  its equivalents, written from its own docs.

## Testing
- Test against a **real MongoDB** of the version you run in production — mongodb-memory-server
  (which downloads a real `mongod`) or a Testcontainers container — never a mock of the driver.
  Use a replica set when the code uses transactions or change streams (with
  mongodb-memory-server, `MongoMemoryReplSet` on the `wiredTiger` storage engine).
- Seed each test's data and test that the validator rejects bad documents. Run each migration
  against a copy of realistic data before it runs in production.
- There is no line coverage for queries: cover each data-access function and pipeline with a test
  against a real instance rather than aiming for a percentage.
