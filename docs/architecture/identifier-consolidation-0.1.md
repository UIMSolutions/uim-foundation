# Identifier consolidation 0.1

Status: Proposed; no existing contract superseded until migration is validated.

## Current contracts

- core.identifiers.Id!kind: public mutable string value, empty sentinel, no validation.
- types.identifiers.Identifier!Tag: private UUID, nonempty tag, nil reserved for unassigned, checked value access, parsing and random generation.
- core.uuid: injectable textual IIdGenerator and UUID helpers backed by Phobos.
- Legacy UUID wrappers retain their distinct parsing and formatting contracts.

These are overlapping abstractions, not interchangeable implementations.

## Target

One canonical typed identifier abstraction in core, parameterized by tag and representation, with explicit validation and assignment policy. The experimental TypedIdentifier requires an explicit representation; no UUID default. StringId, IntId, LongId, ULongId and UuidId are convenience aliases, not separate implementations. Text preserves leading zeros; signed and unsigned integers retain their own ranges. Composite keys are experimental opt-in flat structs (enum isIdentifierKey = true) with string, integral or UUID fields. Domain validation remains the caller's responsibility. Structural equality and associative-array lookup are tested; custom equality/hash implementations must obey D's contract. No generic parse or toString for composite keys: codecs and wire representation require separate explicit contracts. Text and integer representations require explicit semantics; zero must not silently become an invalid business key. Keep domain-specific validation outside core. Prefer std.uuid for UUID operations. Generation is separate from value semantics; support injectable typed generation without breaking the existing textual generator.

## Migration gates

1. Inventory downstream usage in Foundation, Framework, Domains, Developer, Neko and Cloud PfM. Private consumers require authorized validation.
2. Prototype the canonical type and test tag isolation, assignment state, equality, parsing, hashing, invalid input and representation-specific behavior.
3. Preserve existing Id and Identifier APIs until source compatibility is proven. In particular public field mutation and checked UUID access differ. Do not assume aliases preserve template matching.
4. JSON mapping uses isInstanceOf!(Identifier,T), T.tag and UUID-specific decoding; preserve wire format and reject unsupported representations until explicit codecs exist. Inspect schema generation as well.
5. XML mapping uses template detection, toString and parse; preserve UUID wire behavior.
6. EMF metadata, relationship tags, validation and change tracking depend on Identifier, tag and isAssigned. Validate all these contracts and model identity behavior.
7. Run all Foundation CI, downstream builds and private ERP validation before switching public exports. No removal or deprecation until migration evidence is recorded.

## Non-goals

No new UUID implementation, no automatic conversion between tags, no implicit conversion between text and UUID, no persistence or authentication semantics. No changes to existing wire formats in this documentation batch.

## Acceptance

One canonical implementation after migration, explicit representation policy, unchanged existing UUID serialization, deterministic injectable generators, no dependency cycles, passing regression and ecosystem tests. This proposal does not claim that downstream compatibility has already been verified.

## Downstream inventory (initial)

- Neko Platform backend/source/neko/platform/domain/types/id.d duplicates the textual Id template (public string value, empty check and formatting). Preserve ServiceId, TransferId, AccountId and FileId aliases in the domain; verify nominal type identity and dependency pins before replacing implementation.
- Neko Platform backend/source/neko/platform/ports/services/idgenerator.d duplicates the textual IIdGenerator contract. Check implementations and mocks before aliasing the interface.
- UIM Domains domain/source/uim/domain/types/ids/user.d and common/source/uim/domains/common/globalaccounts/id.d use IdMixin and nominal structs. domain/source/uim/domain/types/ids/helper.d already provides toFoundationId/fromFoundationId with fullyQualifiedName tags and tests for type isolation and empty values. Preserve this bridge until mixin behavior and all consumers are inventoried. Files inspected at the indexed default-branch commit because main is not available in that repository.
- Framework search found legacy identifier-related interfaces; exact contracts remain to be inspected. Developer, ERP and Cloud PfM returned no direct Identifier search hits; this is not evidence of absence. Search for alternate ID names and validate builds, including private ERP.

No downstream code was changed. Do not replace domain-specific identity semantics with UUID-only policies.

## Explicit migration bridges

Legacy Id and Identifier retain distinct public source-level APIs. The textual Id retains its public string field. Identifier now delegates to UuidId internally; its private layout must not be assumed identical to the former UUID-backed struct.
For nonempty tags, Id.toTyped()/Id.fromTyped() bridge to StringId; an empty
legacy string maps to an unassigned typed value, and the reverse maps to the
legacy empty sentinel. Empty legacy tags have no bridge. Identifier.toTyped()
and Identifier.fromTyped() bridge to UuidId, preserving assigned values and
the nil/unassigned state. No implicit conversions between tags or representations
are introduced. Use explicit conversions at boundaries while migrating consumers.
These bridges do not establish ABI or downstream compatibility for replacing
the legacy types; that requires separate validation.

## Module relocation and compatibility evidence

PR #67 restores source-level forwarding modules after the relocation into core:

| Existing import | Implementation / forwarding destination |
| --- | --- |
| core.identifiers | core.identifiers (legacy text Id) |
| core.datatypes.identifiers.identifiers | core.identifiers |
| core.typedidentifier | core.datatypes.identifiers.typed |
| core.identifiergenerators | core.datatypes.identifiers.generators |
| core.uuid | core.datatypes.uuids.uuid |
| types.identifiers.identifier | core.datatypes.identifiers.identifier |

The core public package exports the typed identifier aliases and typed generators. The root convenience package retains the legacy textual Id and UUID generator exports; the types package retains Identifier.

Foundation CI (DMD, LDC and architecture) and documentation succeeded for merge commit 18c416ec05e2a773bf5af3b1cc98e59dd1e175f2. Consumer-side tests verify that forwarding and canonical imports resolve to the same current types and that the legacy migration bridges preserve values. These tests do not establish ABI compatibility across releases. Fully qualified template names can change when declarations move, so persisted EMF metadata, reflection identifiers and binaries need separate migration validation. Private ERP and other downstream builds remain separate gates. No legacy API removal is authorized by the Foundation CI result alone.

## Resource identifier helper — 2026-12-21

`newResourceId` uses the canonical Phobos-backed `generateUuid` and `compactUuid` functions. Its existing 16 lowercase hex character wire format is unchanged (a truncated UUID, not a full UUID, guaranteed unique identifier or authentication token). `idOrNew` trims requested resource IDs and preserves their text, including leading zeroes; this resource-specific ASCII validation is not a general rule for `StringId`, numeric IDs or composite keys. Explicit boundary tests cover the 64-character maximum, leading character constraints, invalid input, whitespace and generated format. No compatibility alias is removed.

For this consolidation the owner excluded `documenter`, `sueelx` and `neko-erp`; the historical ERP gate above is superseded for the current scope by [Framework PR #42](https://github.com/UIMSolutions/uim-framework/pull/42). Applicable public Foundation and Framework tests remain mandatory. No private consumer compatibility is claimed.
