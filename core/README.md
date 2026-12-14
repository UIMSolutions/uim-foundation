# uim-foundation:core

Status: experimental bootstrap. No external dependencies. Public entry point: `uim.foundation.core`. Initial API: `FoundationVersion` and `foundationVersion`.

From root: `dub build :core --compiler=ldc2` and `dub test :core --compiler=ldc2`.

Existing `uim.core` modules remain in uim-framework until reviewed and migrated. No compatibility guarantee yet.

## Clock contracts

`IClock` exposes wall-clock time; `SystemClock` provides UTC and `FixedClock` permits deterministic tests via `setTime`. No transport dependencies. Do not use wall-clock time to measure elapsed intervals.

## Identifiers and enum names

`Id!kind` is a typed string identifier with an empty sentinel; validation belongs to the domain. `IIdGenerator` and `UuidGenerator` provide injectable identifier generation. UUIDs are not authentication tokens. `tryParseEnumName` accepts declared names with ASCII case folding and surrounding whitespace, not numeric ordinals or custom string values. Security classifications retain their explicit domain parser.
