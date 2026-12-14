# uim-foundation:core

Status: experimental bootstrap. No external dependencies. Public entry point: `uim.foundation.core`. Initial API: `FoundationVersion` and `foundationVersion`.

From root: `dub build :core --compiler=ldc2` and `dub test :core --compiler=ldc2`.

Existing `uim.core` modules remain in uim-framework until reviewed and migrated. No compatibility guarantee yet.

## Clock contracts

`IClock` exposes wall-clock time; `SystemClock` provides UTC and `FixedClock` permits deterministic tests via `setTime`. No transport dependencies. Do not use wall-clock time to measure elapsed intervals.
