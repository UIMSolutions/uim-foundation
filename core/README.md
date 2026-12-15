# uim-foundation:core

Status: experimental bootstrap. No external dependencies. Public entry point: `uim.foundation.core`. Includes versioning, clocks, identifiers, UUIDs, enums and explicit outcomes.

From root: `dub build :core --compiler=ldc2` and `dub test :core --compiler=ldc2`.

Existing `uim.core` modules remain in uim-framework until reviewed and migrated. No compatibility guarantee yet.

## Clock contracts

`IClock` exposes wall-clock time; `SystemClock` provides UTC and `FixedClock` permits deterministic tests via `setTime`. No transport dependencies. Do not use wall-clock time to measure elapsed intervals.

## Identifiers and enum names

`Id!kind` is a typed string identifier with an empty sentinel; validation belongs to the domain. `IIdGenerator` and `UuidGenerator` provide injectable identifier generation. UUIDs are not authentication tokens. `tryParseEnumName` accepts declared names with ASCII case folding and surrounding whitespace, not numeric ordinals or custom string values. Security classifications retain their explicit domain parser.

## Explicit outcomes and validation

`Option!T` defaults to none; `some` can hold zero or an empty string. `Result!(T,E)` defaults to an uninitialized state, not success; use `ok` or `err`. Checked access throws on the wrong state even in release builds. Both wrappers currently require default-initializable, assignable payloads and store payloads directly. `ValidationResult` collects issues, treats warnings as non-blocking and returns a snapshot of its issues. These primitives do not replace application-specific policy or HTTP error mapping.

## Additional portable helpers

Initial API: `FoundationVersion`, `foundationVersion`, sorting constants, `toggle`, `translateTo`, `allStartsWith`, `anyStartsWith`, `allEndsWith`, `anyEndsWith`.

See [migration batch 1](../docs/architecture/core-migration-batch-1.md). Existing modules remain in Framework. No compatibility guarantee yet.

## API consolidation

Prefer `uim.foundation.core.uuid` for UUID syntax, compact formatting and nil checks. Legacy UUID functions remain compatible wrappers. Enum name, exact wire and legacy display parsers deliberately retain different contracts. See [Core API consolidation](../docs/architecture/core-api-consolidation-0.1.md).
