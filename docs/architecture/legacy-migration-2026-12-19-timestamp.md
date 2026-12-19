# Legacy consolidation — batch 3: Unix timestamp units

Source baselines: uim 62ca6be30b0e44ec542df46ab64c1aba9af0189f (baselevel/core/uim/core/datatypes/datetime.d), Framework 8848eeccf73eb98ca31680d4d4d3cc814af39b96 (core/source/uim/core/datatypes/datetimes/timestamp.d), Foundation ee13b67c164dd9a2cf42f7b632cb096243fe2609 (types/datetime/systime.d).

## Decision
Foundation owns technology-independent epoch conversion and checked arithmetic, using Phobos SysTime. Existing Foundation seconds functions remain unchanged. No new timestamp representation or timezone library. Retain Apache-2.0 and author attribution from Framework and legacy.

| Representation | Units from 1970-01-01 UTC | API |
|---|---|---|
| Unix seconds | 1 s | existing fromUnixSeconds/toUnixSeconds, new checked tryFromUnixSeconds |
| JavaScript time | 1 ms | fromUnixMilliseconds/tryFromUnixMilliseconds/toUnixMilliseconds |
| Legacy uim | 100 ns | tryFromUnixHectonanoseconds/tryToUnixHectonanoseconds |
| Framework timestamp | 1 ns | fromUnixNanoseconds/toUnixNanoseconds/tryToUnixNanoseconds |

Phobos stdTime is **not** a Unix timestamp: it counts 100ns ticks from 0001-01-01 UTC. All new instant constructors use UTC. Unit conversion is independent of display timezone. Fractional milliseconds and sub-100ns nanosecond residuals truncate toward zero, including pre-epoch values. Checked conversions return false without modifying the supplied result; throwing convenience functions reject out-of-range values. Existing Phobos second rounding remains unchanged. Signed long is the wire value; nanosecond output has a smaller range than SysTime. Never guess a stored numeric timestamp's unit from its magnitude.

## Framework coordination
The Framework public timestamp API retains historical name, unit, local-zone return behavior and attribute contracts until its coordinated migration. Its currently pinned Foundation revision predates this API. A companion adapter candidate must use the exact approved Foundation revision; avoid an untested pin update or merging a Framework branch against an unmerged Foundation commit. Invalid legacy overflow behavior must be explicitly reviewed; new code should use checked APIs. Calendar formatting, JSON adapters, old unsigned Timestamp arithmetic and locale display are outside this batch.

Tests cover epoch, pre-epoch, timezone independence, truncation direction, signed long extremes, output preservation and overflow. Run LDC/DMD root and types tests, architecture and dependency checks. No external dependencies or legacy source removal.
