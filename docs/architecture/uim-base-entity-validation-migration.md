# Base entity validation and tracking disposition

Source: [Base entities at 8ac97beb1ffd88886f2afb9b337d7cfd2685ac96](https://github.com/UIMSolutions/uim-base/tree/8ac97beb1ffd88886f2afb9b337d7cfd2685ac96/entities/source/uim/entities).
Foundation owner: `uim.foundation.emf` and canonical Foundation identifiers/validation.
Framework owner: existing typed service repositories, JSON conversion and
[Framework integration PR #37](https://github.com/UIMSolutions/uim-framework/pull/37).
This matrix maps behavior, not identical class or import compatibility.

| Base symbol / module | Replacement and disposition |
|---|---|
| EntityAttribute(name, required), Entity(tableName) | EMF Entity(modelName), FieldName and Required on explicitly modeled struct fields. Model/external field names are not database mapping or a table-name promise. Persistence mapping stays with adapters. |
| Required, RequiredRule | EMF Required + validateEntity; nonempty strings, assigned typed IDs and reference/container presence. Value fields may be zero/false. |
| MinLength, MaxLength, corresponding rules | EntityMinLength/EntityMaxLength reuse unicodeScalarLength; intentional improvement from UTF-8 bytes to Unicode scalar values. Invalid UTF-8 throws rather than silently counting bytes. |
| Range(min,max) | EntityMinimum/EntityMaximum with inclusive exact bounds; Base automatic rule registration never implemented Range. Foundation supports integer, decimal, quantity; no new coercion from arbitrary strings. |
| Pattern, PatternRule | Explicit typed validateWith delegate using Phobos std.regex matchFirst, matching the Base search semantics (the domain must explicitly decide whether to require a complete match). Tested example in EMF validation. No duplicate regular expression engine or unreviewed regex metadata/catalog vocabulary. |
| Unique | Not enforced by the Base validator. Actual uniqueness needs a domain key and storage/transaction constraint; no misleading universal UDA added. |
| ReadOnly | EMF validateUpdate checks independent before/after snapshots and immutable identity. Not authorization or concurrent mutation protection. |
| DEntityValidator/addRule/fromEntityType | EMF validateEntity/validateWith on typed struct fields and structured ValidationResult. No mutable rule registry, class hierarchy or string attribute bag copied. |
| DEntity, EntityState, original attribute copies | EMF ChangeTracker/snapshotEntity/ChangeSet owns opt-in bounded typed snapshots and tracking: added, unchanged, modified, deleted (plus uninitialized). Accept only after confirmed persistence; not equivalent to a component start/stop Lifecycle. Base states New/Clean/Dirty/Deleted map conceptually to added/unchanged/modified/deleted, not source aliases. |
| DEntityCollection and DEntityRepository | Framework typed repository interfaces and in-memory adapter; domain-specific queries and transaction semantics remain application/persistence concerns. Do not copy UUID-only keyed collections or add a new repository engine. |
| EntityManager and eight event topics | Framework opt-in EntityLifecyclePublisher candidate; before/write/commit explicitly coordinated by application. No automatic success events on void repository methods. |

## Identity contract

Direct raw signed or unsigned integer keys are always present, including zero;
there is no unassigned value distinct from zero. Negative signed keys remain
allowed; explicit domain constraints can reject them. Composite IDs validate
every identity member, including required text. Canonical typed text, numeric
and UUID identifiers retain assignment state; a typed zero is assigned and
`TypedIdentifier.init` is not. Leading-zero strings remain distinct strings.
Use `UuidId!Tag` for UUID EMF identity (raw UUID is not an EMF identity kind).
Use the typed key for DB-generated IDs before the key becomes assigned.
Raw positive-only models should use `@EntityMinimum(1)`, and signed nonzero
models should supply an explicit custom rule.

The existing EMF validation spec formerly required raw integer keys to be
nonzero. This is an intentional behavior relaxation; no change to field
metadata, schema representation, equality or update immutability. Previously
valid keys remain valid; zero no longer triggers an implicit identity issue.
Document and review downstream models that used that implicit check.

## Verification and remaining ownership

Unit tests cover raw zero (signed, unsigned and composite), negative and
extreme integers, empty/leading-zero text, unassigned/assigned typed numeric,
text and UUID, identity immutability and explicit domain constraints; a
Phobos-backed custom validation example replaces the Base Pattern rule.
These cases supplement existing change tracking and validation tests.

This is sufficient to retire duplicate Base validation/tracking code when
consumer checks and the remaining retirement gates pass; it does not migrate
arbitrary legacy class APIs or guarantee hidden external consumers. No Base
archive/deletion, no new dependency, no claim of storage-level uniqueness,
no automatic regex metadata. See [retirement tracker #83](https://github.com/UIMSolutions/uim-foundation/issues/83).
